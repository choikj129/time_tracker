import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:math' show min;
import 'dart:typed_data';

import 'package:drift/drift.dart';

import '../../data/db/app_database.dart';
import '../../data/db/sync_schema.dart';

/// 스냅샷의 한 행 (설계 20 3.2절).
class SyncRow {
  const SyncRow({required this.table, required this.uid, required this.at, this.deleted = false, this.cols});

  final String table;
  final String uid;
  final int at;
  final bool deleted;

  /// 열 → 값 (로컬 id 빼고, FK는 상대 uid). 삭제면 null.
  final Map<String, Object?>? cols;

  Map<String, Object?> toJson() => {'t': table, 'u': uid, 'at': at, if (deleted) 'd': 1, if (cols != null) 'c': cols};

  factory SyncRow.fromJson(Map<String, Object?> j) =>
      SyncRow(table: j['t']! as String, uid: j['u']! as String, at: (j['at']! as num).toInt(), deleted: j['d'] == 1, cols: (j['c'] as Map?)?.cast<String, Object?>());
}

class Snapshot {
  const Snapshot({required this.device, required this.exportedAt, required this.rows});

  final String device;
  final int exportedAt;
  final List<SyncRow> rows;

  List<int> encode() => gzip.encode(utf8.encode(jsonEncode({'v': 1, 'device': device, 'exportedAt': exportedAt, 'rows': rows.map((r) => r.toJson()).toList()})));

  /// 받은 파일·압축 푼 크기 상한 (설계 24 2.1절, 메모리 폭탄 방지).
  static const maxFileBytes = 20 << 20;
  static const maxJsonBytes = 50 << 20;

  /// 읽을 수 없는 파일(손상·형식·크기)은 [FormatException].
  static Snapshot decode(List<int> bytes) {
    try {
      return _decode(bytes);
    } on FormatException {
      rethrow;
    } catch (e) {
      throw FormatException('읽을 수 없는 동기화 파일 (${e.runtimeType})');
    }
  }

  static Snapshot _decode(List<int> bytes) {
    if (bytes.length > maxFileBytes) throw const FormatException('동기화 파일이 너무 큼');
    final j = jsonDecode(utf8.decode(_gunzip(bytes))) as Map<String, Object?>;
    if (j['v'] != 1) throw const FormatException('모르는 동기화 파일 버전');
    return Snapshot(device: j['device']! as String, exportedAt: (j['exportedAt']! as num).toInt(), rows: [for (final r in j['rows']! as List) SyncRow.fromJson((r as Map).cast<String, Object?>())]);
  }
}

/// 압축을 풀되 [Snapshot.maxJsonBytes]를 넘으면 그 자리에서 멈춘다.
List<int> _gunzip(List<int> bytes) {
  final out = _CappedSink(Snapshot.maxJsonBytes);
  final input = gzip.decoder.startChunkedConversion(out);
  const step = 64 * 1024;
  for (var i = 0; i < bytes.length; i += step) {
    input.add(bytes.sublist(i, min(i + step, bytes.length)));
  }
  input.close();
  return out.bytes.takeBytes();
}

class _CappedSink implements Sink<List<int>> {
  _CappedSink(this.cap);

  final int cap;
  final bytes = BytesBuilder(copy: false);

  @override
  void add(List<int> chunk) {
    if (bytes.length + chunk.length > cap) throw const FormatException('동기화 파일이 너무 큼');
    bytes.add(chunk);
  }

  @override
  void close() {}
}

/// 합치기 결과.
class MergeResult {
  const MergeResult(this.applied, this.skipped);

  /// 반영한 행 수 (추가·수정·삭제).
  final int applied;

  /// 참조 대상이 없어 다음으로 미뤘거나 잘못돼 건너뛴 행 수.
  final int skipped;
}

Future<String> deviceIdOf(AppDatabase db) async => (await db.customSelect("SELECT v FROM sync_meta WHERE k = 'device_id'").getSingle()).read<String>('v');

Future<String?> syncMeta(AppDatabase db, String key) async =>
    (await db.customSelect('SELECT v FROM sync_meta WHERE k = ?', variables: [Variable.withString(key)]).getSingleOrNull())?.read<String?>('v');

Future<void> setSyncMeta(AppDatabase db, String key, String? value) => value == null
    ? db.customStatement('DELETE FROM sync_meta WHERE k = ?', [key])
    : db.customStatement('INSERT INTO sync_meta (k, v) VALUES (?, ?) ON CONFLICT (k) DO UPDATE SET v = excluded.v', [key, value]);

/// 표의 동기화할 열 이름.
Future<List<String>> _columns(AppDatabase db, SyncTable t) async {
  if (t.columns != null) return t.columns!;
  final info = await db.customSelect('PRAGMA table_info(${t.name})').get();
  return [
    for (final c in info)
      if (!(t.autoId && c.read<String>('name') == 'id')) c.read<String>('name'),
  ];
}

/// local_id → uid (살아 있는 행).
Future<Map<int, String>> _uidsByLocal(AppDatabase db, String table) async {
  final rows = await db.customSelect('SELECT uid, local_id FROM sync_rows WHERE tbl = ? AND deleted = 0 AND local_id IS NOT NULL', variables: [Variable.withString(table)]).get();
  return {for (final r in rows) r.read<int>('local_id'): r.read<String>('uid')};
}

/// 이 기기의 전체 상태 (설계 20 3.2절).
Future<Snapshot> exportSnapshot(AppDatabase db, {required int now}) async {
  final out = <SyncRow>[];
  final uidCache = <String, Map<int, String>>{};
  Future<Map<int, String>> uids(String t) async => uidCache[t] ??= await _uidsByLocal(db, t);
  for (final t in syncTables) {
    final cols = await _columns(db, t);
    final own = await uids(t.name);
    final fkCols = {...t.fks, ...t.later};
    final rows = await db.customSelect('SELECT rowid AS __rowid, ${cols.join(', ')} FROM ${t.name}').get();
    final at = {
      for (final r in await db.customSelect('SELECT uid, updated_at FROM sync_rows WHERE tbl = ? AND deleted = 0', variables: [Variable.withString(t.name)]).get())
        r.read<String>('uid'): r.read<int>('updated_at'),
    };
    for (final r in rows) {
      final uid = own[r.read<int>('__rowid')];
      if (uid == null) continue;
      final c = <String, Object?>{};
      for (final col in cols) {
        Object? v = r.data[col];
        final ref = fkCols[col] ?? (t.name == 'reminders' && col == 'target_id' ? reminderTargets[r.data['type']] : null);
        if (ref != null && v != null) v = (await uids(ref))[v as int];
        c[col] = v;
      }
      out.add(SyncRow(table: t.name, uid: uid, at: at[uid] ?? now, cols: c));
    }
    final dead = await db.customSelect('SELECT uid, updated_at FROM sync_rows WHERE tbl = ? AND deleted = 1', variables: [Variable.withString(t.name)]).get();
    for (final d in dead) {
      out.add(SyncRow(table: t.name, uid: d.read<String>('uid'), at: d.read<int>('updated_at'), deleted: true));
    }
  }
  return Snapshot(device: await deviceIdOf(db), exportedAt: now, rows: out);
}

/// 받은 수정 시각의 상한: 지금 + 1일 (설계 24 2.1절, 미래 시각 행이 계속 이기지 않게).
const maxFutureMs = 24 * 60 * 60 * 1000;

/// 다른 기기 스냅샷을 합친다 (설계 20 3.3절). 같은 행은 수정 시각이 늦은 쪽이 이긴다.
/// 받은 열은 내보내는 열(허용 목록)만 쓰고, 잘못된 행은 그 행만 건너뛴다 (설계 24 2.1절).
Future<MergeResult> mergeSnapshot(AppDatabase db, Snapshot remote, {required int now}) async {
  var applied = 0, skipped = 0;
  await db.transaction(() async {
    await setSyncMeta(db, 'applying', '1');
    try {
      final byTable = <String, List<SyncRow>>{};
      for (final r in remote.rows) {
        final at = min(r.at, now + maxFutureMs);
        byTable.putIfAbsent(r.table, () => []).add(at == r.at ? r : SyncRow(table: r.table, uid: r.uid, at: at, deleted: r.deleted, cols: r.cols));
      }
      final allowed = {for (final t in syncTables) t.name: (await _columns(db, t)).toSet()};

      /// 행 하나를 SAVEPOINT 안에서: 실패하면 그 행만 되돌린다.
      Future<bool> guarded(Future<void> Function() body) async {
        await db.customStatement('SAVEPOINT sync_row');
        try {
          await body();
          await db.customStatement('RELEASE sync_row');
          return true;
        } catch (_) {
          await db.customStatement('ROLLBACK TO sync_row');
          await db.customStatement('RELEASE sync_row');
          return false;
        }
      }

      // 로컬 상태: (표, uid) → (local_id, at, deleted)
      final local = <String, Map<String, (int?, int, bool)>>{};
      for (final r in await db.customSelect('SELECT tbl, uid, local_id, updated_at, deleted FROM sync_rows').get()) {
        local.putIfAbsent(r.read<String>('tbl'), () => {})[r.read<String>('uid')] = (r.read<int?>('local_id'), r.read<int>('updated_at'), r.read<int>('deleted') == 1);
      }
      Future<void> track(String t, String uid, int? localId, int at, bool deleted) async {
        await db.customStatement(
          'INSERT INTO sync_rows (tbl, uid, local_id, updated_at, deleted) VALUES (?, ?, ?, ?, ?) '
          'ON CONFLICT (tbl, uid) DO UPDATE SET local_id = excluded.local_id, updated_at = excluded.updated_at, deleted = excluded.deleted',
          [t, uid, localId, at, deleted ? 1 : 0],
        );
        local.putIfAbsent(t, () => {})[uid] = (localId, at, deleted);
      }

      int? localIdOf(String table, Object? uid) {
        if (uid == null) return null;
        final e = local[table]?[uid as String];
        return e == null || e.$3 ? null : e.$1;
      }

      bool newer(SyncRow r) {
        final l = local[r.table]?[r.uid];
        return l == null || r.at > l.$2;
      }

      final deferred = <(SyncTable, int, String, Object?, String)>[]; // 표, 로컬 id, 열, 상대 uid, 참조 표
      final deletes = <SyncRow>[];

      // 1) 추가·수정 (의존 순서)
      for (final t in syncTables) {
        for (final r in byTable[t.name] ?? const <SyncRow>[]) {
          if (!newer(r)) continue;
          if (r.deleted) {
            // 설정 행은 지우지 않는다 (한 행 고정)
            if (t.name != 'settings') deletes.add(r);
            continue;
          }
          final ok = await guarded(() async {
            final allow = allowed[t.name]!;
            final c = {
              for (final e in (r.cols ?? const <String, Object?>{}).entries)
                if (allow.contains(e.key)) e.key: e.value,
            };
            // 받은 설정 값은 범위를 확인 — 벗어나면 이 행을 건너뜀 (설계 25 4절, 구 Q-25)
            if (t.name == 'settings' && !validSyncedSettings(c)) throw const FormatException('설정 값 범위 밖');
            var missing = false;
            for (final e in t.fks.entries) {
              if (c[e.key] == null) continue;
              final id = localIdOf(e.value, c[e.key]);
              if (id == null) missing = true;
              c[e.key] = id;
            }
            final later = <String, (Object?, String)>{};
            for (final e in t.later.entries) {
              later[e.key] = (c[e.key], e.value);
              c[e.key] = null;
            }
            if (t.name == 'reminders' && c['target_id'] != null) {
              final ref = reminderTargets[c['type']];
              later['target_id'] = (c['target_id'], ref ?? '');
              c['target_id'] = null;
            }
            // 필수 참조(카테고리 등)가 아직 없으면 미룬다 — 다음 동기화에서 다시
            if (missing && await _requiredMissing(db, t, c)) throw const _Deferred();
            final l = local[t.name]?[r.uid];
            var id = l == null || l.$3 ? null : l.$1;
            final cols = c.keys.toList();
            if (id != null && await _exists(db, t.name, id)) {
              if (cols.isNotEmpty) {
                await db.customStatement('UPDATE ${t.name} SET ${cols.map((k) => '$k = ?').join(', ')} WHERE rowid = ?', [...cols.map((k) => c[k]), id]);
              }
            } else if (t.name == 'settings') {
              await db.customStatement('UPDATE settings SET ${cols.map((k) => '$k = ?').join(', ')} WHERE id = 1', cols.map((k) => c[k]).toList());
              id = 1;
            } else {
              // 자연 키 표는 같은 키 행이 있으면 바꿔 쓴다
              final verb = t.autoId ? 'INSERT' : 'INSERT OR REPLACE';
              await db.customStatement('$verb INTO ${t.name} (${cols.join(', ')}) VALUES (${cols.map((_) => '?').join(', ')})', cols.map((k) => c[k]).toList());
              id = (await db.customSelect('SELECT last_insert_rowid() AS r').getSingle()).read<int>('r');
            }
            await track(t.name, r.uid, id, r.at, false);
            for (final e in later.entries) {
              if (e.value.$1 != null) deferred.add((t, id, e.key, e.value.$1, e.value.$2));
            }
          });
          if (ok) {
            applied++;
          } else {
            skipped++;
          }
        }
      }
      // 2) 자기 참조·알림 대상
      for (final (t, id, col, uid, ref) in deferred) {
        await guarded(() => db.customStatement('UPDATE ${t.name} SET $col = ? WHERE rowid = ?', [localIdOf(ref, uid), id]));
      }
      // 3) 삭제 (참조하는 표부터)
      final order = {for (var i = 0; i < syncTables.length; i++) syncTables[i].name: i};
      deletes.sort((a, b) => order[b.table]!.compareTo(order[a.table]!));
      for (final r in deletes) {
        final l = local[r.table]?[r.uid];
        // 아직 이 기기에서 참조하는 행(예: 기록이 남은 카테고리)은 남긴다
        final ok = await guarded(() async {
          if (l != null && !l.$3 && l.$1 != null) await db.customStatement('DELETE FROM ${r.table} WHERE rowid = ?', [l.$1]);
          await track(r.table, r.uid, l?.$1, r.at, true);
        });
        if (ok) {
          applied++;
        } else {
          skipped++;
        }
      }
      // 4) CASCADE로 함께 지워진 행 표시
      for (final t in syncTables) {
        await db.customStatement('UPDATE sync_rows SET deleted = 1, updated_at = ? WHERE tbl = ? AND deleted = 0 AND local_id NOT IN (SELECT rowid FROM ${t.name})', [now, t.name]);
      }
    } finally {
      await setSyncMeta(db, 'applying', '0');
    }
  });
  if (applied > 0) db.notifyUpdates({for (final t in db.allTables) TableUpdate.onTable(t)});
  return MergeResult(applied, skipped);
}

/// 동기화로 받은 설정 값이 앱이 쓰는 범위 안인가 (설계 25 4절). 없는 열은 확인하지 않는다.
bool validSyncedSettings(Map<String, Object?> c) {
  bool intIn(String k, int lo, int hi) => !c.containsKey(k) || (c[k] is int && (c[k]! as int) >= lo && (c[k]! as int) <= hi);
  bool oneOf(String k, Set<Object> allowed) => !c.containsKey(k) || allowed.contains(c[k]);
  return intIn('day_start_hour', 0, 23) &&
      intIn('week_start', 1, 7) &&
      oneOf('grid_minutes', const {10, 30, 60}) &&
      oneOf('auto_confirm_plan', const {0, 1}) &&
      oneOf('background', const {'plain', 'dot', 'line'}) &&
      intIn('long_timer_minutes', 15, 1440);
}

/// 필수 참조가 아직 없어 다음 동기화로 미루는 행.
class _Deferred implements Exception {
  const _Deferred();
}

Future<bool> _exists(AppDatabase db, String table, int id) async => (await db.customSelect('SELECT 1 FROM $table WHERE rowid = ?', variables: [Variable.withInt(id)]).getSingleOrNull()) != null;

/// NOT NULL FK가 비었는가.
Future<bool> _requiredMissing(AppDatabase db, SyncTable t, Map<String, Object?> c) async {
  final info = await db.customSelect('PRAGMA table_info(${t.name})').get();
  final notNull = {
    for (final i in info)
      if (i.read<int>('notnull') == 1) i.read<String>('name'),
  };
  return t.fks.keys.any((k) => notNull.contains(k) && c[k] == null);
}
