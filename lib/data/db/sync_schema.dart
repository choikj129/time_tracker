import 'package:drift/drift.dart';

/// 동기화 추적 (설계 20 3.1절): `sync_rows`·`sync_meta` + 표마다 트리거.
/// Drift 테이블 정의·저장소 코드는 건드리지 않고 SQLite 트리거로 모든 저장을 추적한다.

/// 랜덤 uid (32자리 16진).
const _rand = 'lower(hex(randomblob(16)))';

/// 지금(ms). 테스트는 sync_meta 'now'로 고정할 수 있다.
const syncNowSql = "coalesce((SELECT CAST(v AS INTEGER) FROM sync_meta WHERE k = 'now'), CAST((julianday('now') - 2440587.5) * 86400000 AS INTEGER))";

/// 참조 대상의 uid. [r]은 행 별칭(`NEW.` 또는 `t.`).
String _fk(String table, String expr) => "(SELECT uid FROM sync_rows WHERE tbl = '$table' AND local_id = $expr)";

/// 동기화 대상 표 하나.
class SyncTable {
  const SyncTable(this.name, {this.fks = const {}, this.det, this.autoId = true, this.columns, this.later = const {}});

  final String name;

  /// FK 열 → 참조 표.
  final Map<String, String> fks;

  /// 합칠 때 행을 다 넣은 뒤 채우는 FK 열(자기 참조) → 참조 표.
  final Map<String, String> later;

  /// 결정적 uid SQL (r = 행 별칭 접두사). null이면 랜덤.
  final String Function(String r)? det;

  /// AUTOINCREMENT `id` 표: 로컬 id는 기기마다 달라 스냅샷에서 뺀다.
  final bool autoId;

  /// 일부 열만 동기화(settings).
  final List<String>? columns;

  String uidExpr(String r) {
    final d = det;
    if (d == null) return _rand;
    // 같은 결정적 uid를 다른 살아 있는 행이 이미 쓰면(이름이 같은 카테고리 등) 랜덤
    return "(CASE WHEN EXISTS (SELECT 1 FROM sync_rows WHERE tbl = '$name' AND uid = ${d(r)} AND deleted = 0 AND local_id <> ${r}rowid) THEN $_rand ELSE ${d(r)} END)";
  }
}

/// 기기마다 따로인 설정 말고, 다이어리 값만 (설계 20 2절).
const syncedSettingColumns = ['day_start_hour', 'week_start', 'grid_minutes', 'auto_confirm_plan', 'background', 'long_timer_minutes'];

/// 의존 순서 (참조되는 표가 먼저).
final syncTables = <SyncTable>[
  SyncTable('categories', det: (r) => "'cat:' || ${r}name"),
  const SyncTable('recurrences', fks: {'category_id': 'categories'}),
  SyncTable(
    'time_blocks',
    fks: const {'category_id': 'categories', 'recurrence_id': 'recurrences'},
    later: const {'plan_block_id': 'time_blocks'},
    det: (r) => "(CASE WHEN ${r}recurrence_id IS NOT NULL THEN 'tb:r:' || coalesce(${_fk('recurrences', '${r}recurrence_id')}, '?') || ':' || ${r}start_at "
        "WHEN ${r}kind = 'actual' AND ${r}plan_block_id IS NOT NULL THEN 'tb:p:' || coalesce(${_fk('time_blocks', '${r}plan_block_id')}, '?') || ':' || ${r}start_at "
        'ELSE $_rand END)',
  ),
  SyncTable('months', autoId: false, det: (r) => "'month:' || ${r}month_key"),
  const SyncTable('focus_board_items'),
  const SyncTable('monthly_goals', fks: {'source_item_id': 'focus_board_items'}),
  const SyncTable('action_items'),
  SyncTable('week_plan_texts', autoId: false, det: (r) => "'wpt:' || ${r}month_key || ':' || ${r}week_index"),
  const SyncTable('challenges'),
  SyncTable('challenge_checks',
      autoId: false, fks: const {'challenge_id': 'challenges'}, det: (r) => "'cc:' || coalesce(${_fk('challenges', '${r}challenge_id')}, '?') || ':' || ${r}date_key"),
  const SyncTable('calendar_notes'),
  SyncTable('weeks', autoId: false, det: (r) => "'week:' || ${r}week_key"),
  SyncTable('time_tracker_reviews', autoId: false, det: (r) => "'ttr:' || ${r}week_key"),
  const SyncTable('todo_items', later: {'carried_from_id': 'todo_items'}),
  SyncTable('daily_feedbacks', autoId: false, det: (r) => "'dfb:' || ${r}date_key"),
  SyncTable('feedbacks', det: (r) => "'fb:' || ${r}scope || ':' || ${r}period_key"),
  SyncTable('reminders', det: (r) => "(CASE WHEN ${r}target_id IS NULL AND ${r}type <> 'custom' THEN 'rem:' || ${r}type ELSE $_rand END)"),
  SyncTable('settings', autoId: false, columns: syncedSettingColumns, det: (_) => "'settings'"),
];

/// reminders.target_id 가 가리키는 표 (type별).
const reminderTargets = {'block': 'time_blocks', 'challenge': 'challenges', 'event': 'calendar_notes'};

/// sync_rows에 넣을 값 (tbl, uid, local_id, updated_at, deleted).
String _rowValues(SyncTable t, String r, String rowid) {
  // AUTOINCREMENT 표는 같은 id로 다시 넣은 경우(insertOrReplace) 기존 uid를 이어 쓴다.
  // (rowid를 재사용하는 표는 다른 행의 uid를 잘못 이어받을 수 있어 결정적 uid만 쓴다.)
  final uid = t.autoId ? "coalesce((SELECT uid FROM sync_rows WHERE tbl = '${t.name}' AND local_id = $rowid), ${t.uidExpr(r)})" : t.uidExpr(r);
  return "'${t.name}', $uid, $rowid, $syncNowSql, 0";
}

const _upsert = 'ON CONFLICT (tbl, uid) DO UPDATE SET local_id = excluded.local_id, updated_at = excluded.updated_at, deleted = 0';

String _insertRowSql(SyncTable t, String r, String rowid) =>
    'INSERT INTO sync_rows (tbl, uid, local_id, updated_at, deleted) VALUES (${_rowValues(t, r, rowid)}) $_upsert';

const _notApplying = "(SELECT v FROM sync_meta WHERE k = 'applying') = '0'";

/// 앱의 동기화 트리거 SQL (복원한 파일에 다시 만들 때도 씀, 설계 24 2.6절).
List<String> syncTriggerSql(SyncTable t) => _triggers(t);

List<String> _triggers(SyncTable t) {
  final n = t.name;
  final cols = t.columns;
  final changed = cols == null ? '' : ' AND (${cols.map((c) => 'OLD.$c IS NOT NEW.$c').join(' OR ')})';
  return [
    'CREATE TRIGGER IF NOT EXISTS sync_ins_$n AFTER INSERT ON $n WHEN $_notApplying BEGIN ${_insertRowSql(t, 'NEW.', 'NEW.rowid')}; END',
    'CREATE TRIGGER IF NOT EXISTS sync_upd_$n AFTER UPDATE ON $n WHEN $_notApplying$changed BEGIN '
        "UPDATE sync_rows SET updated_at = $syncNowSql WHERE tbl = '$n' AND local_id = NEW.rowid AND deleted = 0; END",
    'CREATE TRIGGER IF NOT EXISTS sync_del_$n AFTER DELETE ON $n WHEN $_notApplying BEGIN '
        "UPDATE sync_rows SET deleted = 1, updated_at = $syncNowSql WHERE tbl = '$n' AND local_id = OLD.rowid AND deleted = 0; END",
  ];
}

/// 추적 표·트리거를 만들고 기존 행을 모두 채운다 (onCreate 끝, v5→v6). 여러 번 불러도 된다.
Future<void> installSync(DatabaseConnectionUser db) async {
  await db.customStatement('CREATE TABLE IF NOT EXISTS sync_rows (tbl TEXT NOT NULL, uid TEXT NOT NULL, local_id INTEGER, '
      'updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0, PRIMARY KEY (tbl, uid))');
  await db.customStatement('CREATE INDEX IF NOT EXISTS idx_sync_rows_local ON sync_rows (tbl, local_id)');
  await db.customStatement('CREATE TABLE IF NOT EXISTS sync_meta (k TEXT NOT NULL PRIMARY KEY, v TEXT)');
  await db.customStatement("INSERT OR IGNORE INTO sync_meta (k, v) VALUES ('applying', '0')");
  await db.customStatement("INSERT OR IGNORE INTO sync_meta (k, v) VALUES ('device_id', $_rand)");
  for (final t in syncTables) {
    for (final sql in _triggers(t)) {
      await db.customStatement(sql);
    }
    // 기존 행: 트리거와 같은 규칙으로 한 행씩 (같은 결정적 uid 겹침을 행마다 확인하려고)
    final ids = await db.customSelect('SELECT rowid AS r FROM ${t.name} t WHERE rowid NOT IN '
        "(SELECT local_id FROM sync_rows WHERE tbl = '${t.name}' AND deleted = 0 AND local_id IS NOT NULL) ORDER BY rowid").get();
    for (final row in ids) {
      final id = row.read<int>('r');
      await db.customStatement('INSERT INTO sync_rows (tbl, uid, local_id, updated_at, deleted) SELECT ${_rowValues(t, 't.', 't.rowid')} FROM ${t.name} t WHERE t.rowid = $id $_upsert');
    }
  }
}
