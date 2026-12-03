import 'dart:io';

import 'package:csv/csv.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import '../core/blocks/block_info.dart';
import '../core/format.dart';
import '../core/time/day_boundary.dart';
import '../data/db/app_database.dart';
import '../data/db/sync_schema.dart';
import '../data/repos/block_repo.dart';

/// 백업·복원·CSV (06-m3 2절, F-S02).

/// 백업 파일 확장자 (공유 시트에서 다른 앱이 SQLite로 오인하지 않게).
const backupExtension = 'ttbak';

String _two(int v) => v.toString().padLeft(2, '0');

String backupFileName(DateTime now) =>
    'time_tracker_${now.year}${_two(now.month)}${_two(now.day)}_${_two(now.hour)}${_two(now.minute)}.$backupExtension';

/// 현재 DB를 [targetPath]에 일관된 사본으로 쓴다 (`VACUUM INTO`, 트랜잭션 밖).
Future<File> writeBackup(AppDatabase db, String targetPath) async {
  final f = File(targetPath);
  if (await f.exists()) await f.delete();
  await db.customStatement('VACUUM INTO ?', [targetPath]);
  return f;
}

enum BackupCheck { ok, corrupt, tooNew, notOurs }

const backupCheckMessages = {
  BackupCheck.ok: '복원할 수 있어요',
  BackupCheck.corrupt: '파일이 손상됐거나 백업 파일이 아니에요',
  BackupCheck.tooNew: '더 새 버전의 앱에서 만든 백업이에요. 앱을 업데이트한 뒤 복원해 주세요',
  BackupCheck.notOurs: '이 앱의 백업 파일이 아니에요',
};

/// 복원할 파일 검증: 무결성, 스키마 버전(≤ [maxVersion]), 핵심 테이블.
BackupCheck verifyBackup(String path, {required int maxVersion}) {
  sql.Database? d;
  try {
    d = sql.sqlite3.open(path, mode: sql.OpenMode.readOnly);
    final ok = d.select('PRAGMA integrity_check').first.values.first;
    if (ok != 'ok') return BackupCheck.corrupt;
    final version = d.select('PRAGMA user_version').first.values.first as int;
    if (version > maxVersion) return BackupCheck.tooNew;
    // 앱이 만든 DB는 항상 1 이상 (설계 24 2.6절)
    if (version < 1) return BackupCheck.notOurs;
    final tables = d.select("SELECT name FROM sqlite_master WHERE type = 'table'").map((r) => r['name'] as String).toSet();
    if (!tables.containsAll({'settings', 'categories', 'time_blocks'})) return BackupCheck.notOurs;
    return BackupCheck.ok;
  } catch (_) {
    return BackupCheck.corrupt;
  } finally {
    d?.close();
  }
}

/// 복원 직전 사본 이름: `before_restore_<날짜_시각>.sqlite` (설계 24 2.6절).
String safetyCopyPath(String dir, DateTime now) =>
    '$dir/before_restore_${now.year}${_two(now.month)}${_two(now.day)}_${_two(now.hour)}${_two(now.minute)}${_two(now.second)}.sqlite';

/// 복원 직전 사본은 최근 [keep]개만 남긴다(이름 = 시각 순).
Future<void> pruneSafetyCopies(String dir, {int keep = 2}) async {
  // 예전 이름(before_restore.sqlite)은 시각이 없어 가장 오래된 것으로 친다
  String key(File f) => RegExp(r'before_restore_(\d{8}_\d{6})\.sqlite$').firstMatch(f.path)?.group(1) ?? '';
  final files = [
    for (final f in Directory(dir).listSync())
      if (f is File && RegExp(r'before_restore(_\d{8}_\d{6})?\.sqlite$').hasMatch(f.path)) f,
  ]..sort((a, b) => key(b).compareTo(key(a)));
  for (final f in files.skip(keep)) {
    await f.delete();
  }
}

/// 복원: 현재 DB를 [safetyPath]에 남기고, DB를 닫은 뒤 [dbPath]를 [sourcePath]로 바꾼다.
/// 호출 뒤에는 DB를 쓸 수 없으므로 앱을 다시 시작해야 한다.
Future<void> replaceDatabase(AppDatabase db, {required String sourcePath, required String dbPath, required String safetyPath}) async {
  await writeBackup(db, safetyPath);
  await pruneSafetyCopies(File(safetyPath).parent.path);
  // 지금 앱 잠금이 켜져 있으면 복원한 데이터에서도 켜 둔다 (옛 백업으로 잠금이 풀리지 않게)
  final lockOn = (await db.customSelect('SELECT app_lock FROM settings WHERE id = 1').getSingleOrNull())?.read<bool>('app_lock') ?? false;
  await db.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
  await db.close();
  for (final suffix in const ['-wal', '-shm', '-journal']) {
    final f = File('$dbPath$suffix');
    if (await f.exists()) await f.delete();
  }
  final tmp = File('$dbPath.restoring');
  try {
    await File(sourcePath).copy(tmp.path);
    prepareRestored(tmp.path, keepAppLock: lockOn);
    await tmp.rename(dbPath);
  } catch (_) {
    if (await tmp.exists()) await tmp.delete();
    rethrow;
  }
}

/// 복원할 사본 손질 (설계 21 4-1절·설계 24 2.6절).
/// 1. 파일에 든 트리거·뷰를 **어떤 쓰기보다 먼저** 지운다(백업에 심긴 SQL이 앱 안에서 실행되지 않게).
///    동기화 표가 있으면 앱의 동기화 트리거만 다시 만들고 `applying`을 '0'으로.
/// 2. 다른 기기의 동기화 ID를 물려받지 않게 기기 ID를 새로, 받은 파일 기록·마지막 동기화·첫 연결 표시를 지운다. 연결 계정은 유지.
///    v6 이전 백업에는 `sync_meta`가 없어 건너뛴다(열 때 마이그레이션이 새 ID를 만든다).
/// 3. [keepAppLock]이면 앱 잠금을 켠다.
void prepareRestored(String path, {bool keepAppLock = false}) {
  final d = sql.sqlite3.open(path);
  try {
    d.execute('PRAGMA trusted_schema = OFF');
    for (final o in d.select("SELECT type, name FROM sqlite_master WHERE type IN ('trigger', 'view')").toList()) {
      final name = (o['name'] as String).replaceAll('"', '""');
      d.execute('DROP ${o['type'] == 'view' ? 'VIEW' : 'TRIGGER'} IF EXISTS "$name"');
    }
    final tables = d.select("SELECT name FROM sqlite_master WHERE type = 'table'").map((r) => r['name'] as String).toSet();
    // 추적 표가 둘 다 있을 때만 (한쪽이 빠진 파일에 트리거를 만들면 모든 쓰기가 실패)
    if (tables.contains('sync_meta') && tables.contains('sync_rows')) {
      d.execute("INSERT INTO sync_meta (k, v) VALUES ('applying', '0') ON CONFLICT (k) DO UPDATE SET v = '0'");
      for (final t in syncTables) {
        if (!tables.contains(t.name)) continue;
        for (final q in syncTriggerSql(t)) {
          d.execute(q);
        }
      }
      d.execute("UPDATE sync_meta SET v = lower(hex(randomblob(16))) WHERE k = 'device_id'");
      d.execute("DELETE FROM sync_meta WHERE k LIKE 'seen:%' OR k IN ('last_sync_at', 'first_zeroed')");
    }
    // v5 이전 백업에는 잠금 열이 없다 — 그때는 복원 뒤 설정에서 다시 켜야 함 (설계 24 2.6절 한계)
    final hasLock = d.select('PRAGMA table_info(settings)').any((c) => c['name'] == 'app_lock');
    if (keepAppLock && hasLock) d.execute('UPDATE settings SET app_lock = 1 WHERE id = 1');
  } finally {
    d.close();
  }
}

/// CSV 머리줄.
const csvHeader = ['날짜', '종류', '카테고리', '카테고리 종류', '시작', '끝', '분', '제목', '메모', '목표 상태', '원인'];

const _typeNames = {CategoryType.focus: '집중', CategoryType.waste: '낭비', CategoryType.neutral: '일반'};
const _statusNames = {'pending': '예정', 'done': '했음', 'skipped': '안 했음', 'auto': '자동'};

/// 글 칸이 수식으로 실행되지 않게 (설계 24 2.7절, OWASP CSV injection): `= + - @ 탭 CR`로 시작하면 앞에 `'`.
String csvText(String v) => v.isNotEmpty && const ['=', '+', '-', '@', '\t', '\r'].contains(v[0]) ? "'$v" : v;

/// 블록 → CSV 문자열 (UTF-8 BOM 포함, 엑셀 한글 깨짐 방지). 날짜는 논리적 날짜.
String buildCsv(List<TimeBlock> rows, Map<int, CategoryEntry> cats, {required int dayStartHour}) {
  String dt(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    return '${d.year}-${_two(d.month)}-${_two(d.day)} ${formatClock(d)}';
  }

  final data = <List<Object?>>[
    csvHeader,
    for (final b in rows)
      [
        () {
          final d = logicalDateOf(DateTime.fromMillisecondsSinceEpoch(b.startAt), dayStartHour: dayStartHour);
          return '${d.year}-${_two(d.month)}-${_two(d.day)}';
        }(),
        b.kind == 'plan' ? '목표' : '기록',
        csvText(cats[b.categoryId]?.name ?? ''),
        _typeNames[categoryTypeOf(cats[b.categoryId]?.type ?? 'neutral')],
        dt(b.startAt),
        dt(b.endAt),
        (b.endAt - b.startAt) ~/ 60000,
        csvText(b.title ?? ''),
        csvText(b.note ?? ''),
        b.planStatus == null ? '' : _statusNames[b.planStatus] ?? b.planStatus,
        csvText(decodeTags(b.tags).join(' ')),
      ],
  ];
  return '\uFEFF${csv.encode(data)}';
}
