import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sqlite3/sqlite3.dart' as sql;
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/services/backup.dart';
import 'package:time_tracker/services/home_widgets.dart';
import 'package:time_tracker/services/log.dart';
import 'package:time_tracker/services/notify_actions.dart';
import 'package:time_tracker/services/sync/remote.dart';
import 'package:time_tracker/services/sync/sync_engine.dart';
import 'package:time_tracker/services/sync/sync_service.dart';

/// 설계 24 (앱 전체 보안 검토 반영) — TC-SC-01~06, 08~10. TC-SC-07은 app/app_lock.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('tt_sc'));
  tearDown(() async => dir.delete(recursive: true));

  int at(int h) => DateTime(2026, 12, 1, h).millisecondsSinceEpoch;
  // 기본 카테고리·설정은 실제 시각으로 추적되므로, 받은 행이 이기도록 그보다 뒤
  final now = DateTime(2030).millisecondsSinceEpoch;

  Future<AppDatabase> device() async {
    final db = AppDatabase(NativeDatabase.memory());
    await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
    await setSyncMeta(db, 'now', '1000');
    return db;
  }

  Future<int> catId(AppDatabase db, String name) async => (await (db.select(db.categories)..where((c) => c.name.equals(name))).getSingle()).id;

  Future<Map<String, Object?>> settingsRow(AppDatabase db) async => (await db.customSelect('SELECT * FROM settings WHERE id = 1').getSingle()).data;

  /// A의 스냅샷에서 [edit]로 행을 바꿔 B에 합친다.
  Future<MergeResult> mergeEdited(AppDatabase a, AppDatabase b, List<SyncRow> Function(List<SyncRow>) edit) async {
    final s = await exportSnapshot(a, now: now);
    return mergeSnapshot(b, Snapshot(device: s.device, exportedAt: s.exportedAt, rows: edit(s.rows)), now: now);
  }

  SyncRow withCols(SyncRow r, Map<String, Object?> extra, {int? atMs}) =>
      SyncRow(table: r.table, uid: r.uid, at: atMs ?? r.at, deleted: r.deleted, cols: {...?r.cols, ...extra});

  group('동기화 합치기 입력 검증', () {
    test('열 허용 목록: 주입 열 이름·자동 id·동기화 대상 아닌 설정은 버림 (TC-SC-01)', () async {
      final a = await device();
      final b = await device();
      await BlockRepo(a).insert(BlockDraft(kind: 'actual', categoryId: await catId(a, '공부'), span: Span(at(9), at(10)), title: '보고서'), now: 0);
      final before = await settingsRow(b);
      final out = await mergeEdited(a, b, (rows) => [
            for (final r in rows)
              if (r.table == 'time_blocks')
                withCols(r, {"title = 'x'; DROP TABLE categories; --": 1, 'id': 999}, atMs: now)
              else if (r.table == 'settings')
                withCols(r, {'app_lock': 1, 'theme_mode': 'dark', 'day_start_hour': 5}, atMs: now)
              else
                r,
          ]);
      expect(out.applied, greaterThan(0));
      final blocks = await b.select(b.timeBlocks).get();
      expect(blocks.single.title, '보고서');
      expect(blocks.single.id, isNot(999));
      expect(await b.select(b.categories).get(), isNotEmpty);
      final after = await settingsRow(b);
      expect(after['app_lock'], before['app_lock']);
      expect(after['theme_mode'], before['theme_mode']);
      expect(after['day_start_hour'], 5); // 동기화 대상 열은 반영
      await a.close();
      await b.close();
    });

    test('잘못된 행만 건너뜀, 설정 삭제 무시, 미래 수정 시각은 now+1일로 (TC-SC-02)', () async {
      final a = await device();
      final b = await device();
      final study = await catId(a, '공부');
      await BlockRepo(a).insert(BlockDraft(kind: 'actual', categoryId: study, span: Span(at(9), at(10)), title: '좋은 행'), now: 0);
      await BlockRepo(a).insert(BlockDraft(kind: 'actual', categoryId: study, span: Span(at(11), at(12)), title: '나쁜 행'), now: 0);
      final out = await mergeEdited(a, b, (rows) => [
            for (final r in rows)
              if (r.table == 'time_blocks' && r.cols!['title'] == '나쁜 행')
                withCols(r, {'kind': null})
              else if (r.table == 'time_blocks')
                withCols(r, {}, atMs: now + 10 * 24 * 3600 * 1000)
              else
                r,
            SyncRow(table: 'settings', uid: 'settings', at: now * 10, deleted: true),
          ]);
      expect(out.skipped, 1);
      expect((await b.select(b.timeBlocks).get()).map((x) => x.title), ['좋은 행']);
      expect(await b.customSelect('SELECT 1 FROM settings WHERE id = 1').get(), hasLength(1));
      final tracked = await b.customSelect("SELECT updated_at FROM sync_rows WHERE tbl = 'time_blocks' AND deleted = 0").get();
      expect(tracked.single.read<int>('updated_at'), now + maxFutureMs);
      await a.close();
      await b.close();
    });

    test('손상 파일은 건너뛰고 내 업로드는 계속, 첫 연결 0 처리는 한 번만 (TC-SC-03)', () async {
      final remote = _FlakyRemote();
      final a = await device();
      await BlockRepo(a).insert(BlockDraft(kind: 'actual', categoryId: await catId(a, '공부'), span: Span(at(9), at(10))), now: 0);
      expect((await syncOnce(a, remote, now: now)).ok, isTrue);
      await remote.upload(syncFileName('bad0'), [1, 2, 3]); // 손상
      await remote.upload(syncFileName('big0'), List.filled(Snapshot.maxFileBytes + 1, 0)); // 너무 큼

      final b = await device();
      remote.failUpload = true;
      expect((await syncOnce(b, remote, now: now)).ok, isFalse); // 받기는 됐지만 올리기 실패
      expect(await b.select(b.timeBlocks).get(), hasLength(1));
      // 실패 뒤 새로 쓴 기록 — 다시 시도할 때 0으로 바뀌지 않아야 함
      await setSyncMeta(b, 'now', '5000');
      await BlockRepo(b).insert(BlockDraft(kind: 'actual', categoryId: await catId(b, '공부'), span: Span(at(13), at(14)), title: '새 기록'), now: 0);
      remote.failUpload = false;
      final out = await syncOnce(b, remote, now: now);
      expect(out.ok, isTrue);
      final fresh = await b.customSelect(
          "SELECT s.updated_at FROM sync_rows s JOIN time_blocks t ON t.rowid = s.local_id WHERE s.tbl = 'time_blocks' AND t.title = '새 기록'").getSingle();
      expect(fresh.read<int>('updated_at'), 5000);
      // 내 파일이 올라감, 손상 파일은 seen 표시 없음(다음에 다시 시도)
      final me = await deviceIdOf(b);
      expect(remote.files.values.any((f) => f.$1 == syncFileName(me)), isTrue);
      final badId = remote.files.entries.firstWhere((e) => e.value.$1 == syncFileName('bad0')).key;
      expect(await syncMeta(b, 'seen:$badId'), isNull);
      await a.close();
      await b.close();
    });

    test('받은 설정 값 범위 밖이면 그 행 건너뜀, 범위 안은 반영 (TC-SC-15)', () async {
      final a = await device();
      for (final bad in <Map<String, Object?>>[
        {'day_start_hour': 24},
        {'week_start': 0},
        {'grid_minutes': 45},
        {'background': 'x'},
        {'long_timer_minutes': 0},
        {'day_start_hour': '5'},
        {'auto_confirm_plan': 2},
      ]) {
        final b = await device();
        final before = await settingsRow(b);
        final out = await mergeEdited(a, b, (rows) => [for (final r in rows) if (r.table == 'settings') withCols(r, bad, atMs: now) else r]);
        expect(out.skipped, greaterThanOrEqualTo(1), reason: '$bad');
        expect(await settingsRow(b), before, reason: '$bad');
        await b.close();
      }
      expect(validSyncedSettings({'day_start_hour': 5, 'week_start': 1, 'grid_minutes': 30, 'auto_confirm_plan': 0, 'background': 'dot', 'long_timer_minutes': 120}), isTrue);
      await a.close();
    });

    test('압축을 풀면 너무 커지는 파일은 거부', () {
      final bomb = gzipBytes(List.filled(Snapshot.maxJsonBytes + 10, 0x20));
      expect(bomb.length, lessThan(Snapshot.maxFileBytes));
      expect(() => Snapshot.decode(bomb), throwsFormatException);
    });
  });

  test('로그 요약: 예외 종류만 (TC-SC-04)', () {
    final e = StateError('UNIQUE constraint failed: 비밀 일기 제목');
    expect(logError(e), 'StateError');
    expect(logError(e), isNot(contains('비밀')));
    expect(logError(http.ClientException('토큰 ya29.…')), 'ClientException');
  });

  test('알림 응답: 앱 isolate에서는 탭·쓰기·전환만 이동, 상태 바꾸는 버튼은 무시 (TC-SC-05)', () {
    for (final a in ['stopTimer', 'done', 'notDone', 'extend15', 'check', 'startFocus', 'confirm', 'anything']) {
      expect(appIsolateRoute(a, 'challenges:20261203:1'), isNull, reason: a);
    }
    expect(appIsolateRoute(null, 'weekly:20261203')?.target, 'weekly:20261203');
    expect(appIsolateRoute('write', 'daily:20261203')?.target, 'daily:20261203');
    expect(appIsolateRoute('switchTimer', null)?.target, 'timer-switch');
  });

  test('이동 날짜: 실제 날짜만, 아니면 날짜 없이 (TC-SC-06)', () {
    expect(routeOf('weekly:20261203')?.date, DateTime(2026, 12, 3));
    for (final p in ['x:99999999:1', 'x:20261332:1', 'x:2026120:1', 'x:20260230', 'x:19991231', 'x:+2026120']) {
      expect(routeOf(p)?.date, isNull, reason: p);
    }
    expect(NotifyPayload.parse('challenges:20261332:7')?.targetId, 7);
    expect(widgetUriToPayload(Uri.parse('timetracker://weekly/20261203')), 'weekly:20261203');
    expect(widgetUriToPayload(Uri.parse('timetracker://weekly/abc')), 'weekly');
    expect(widgetUriToPayload(Uri.parse('timetracker://weekly/20261399')), 'weekly');
  });

  group('백업 복원', () {
    test('파일에 든 트리거·뷰 제거, 동기화 트리거 복구, applying 0, 앱 잠금 유지 (TC-SC-08)', () async {
      final src = await device();
      await CategoryRepo(src).create(name: '백업 속', type: 'focus', color: 0, now: 0);
      final backup = await writeBackup(src, '${dir.path}/evil.ttbak');
      await src.close();
      final d = sql.sqlite3.open(backup.path);
      d.execute("CREATE TRIGGER evil AFTER INSERT ON time_blocks BEGIN UPDATE categories SET name = 'hacked'; END");
      d.execute('CREATE VIEW v_evil AS SELECT 1');
      d.execute('DROP TRIGGER sync_ins_time_blocks');
      d.execute("UPDATE sync_meta SET v = '1' WHERE k = 'applying'");
      d.execute('UPDATE settings SET app_lock = 0');
      d.close();

      final dbPath = '${dir.path}/live.sqlite';
      final live = AppDatabase(NativeDatabase(File(dbPath)));
      await live.customStatement('UPDATE settings SET app_lock = 1 WHERE id = 1');
      await replaceDatabase(live, sourcePath: backup.path, dbPath: dbPath, safetyPath: safetyCopyPath(dir.path, DateTime(2026, 12, 3, 9)));

      final db = AppDatabase(NativeDatabase(File(dbPath)));
      final names = {for (final r in await db.customSelect("SELECT name FROM sqlite_master WHERE type IN ('trigger', 'view')").get()) r.read<String>('name')};
      expect(names, isNot(contains('evil')));
      expect(names, isNot(contains('v_evil')));
      expect(names, contains('sync_ins_time_blocks'));
      expect(await syncMeta(db, 'applying'), '0');
      expect((await settingsRow(db))['app_lock'], 1);
      final id = await BlockRepo(db).insert(BlockDraft(kind: 'actual', categoryId: await catId(db, '백업 속'), span: Span(at(9), at(10))), now: 0);
      expect((await db.select(db.categories).get()).map((c) => c.name), isNot(contains('hacked')));
      expect(await db.customSelect("SELECT 1 FROM sync_rows WHERE tbl = 'time_blocks' AND local_id = ?", variables: [Variable.withInt(id.first)]).get(), hasLength(1));
      await db.close();
      expect(File('$dbPath.restoring').existsSync(), isFalse);
    });

    test('추적 표 하나가 빠진 백업: 동기화 트리거를 만들지 않아 쓰기가 됨 (TC-SC-08 보강)', () async {
      final src = await device();
      await CategoryRepo(src).create(name: '백업 속', type: 'focus', color: 0, now: 0);
      final backup = await writeBackup(src, '${dir.path}/half.ttbak');
      await src.close();
      final d = sql.sqlite3.open(backup.path);
      d.execute('DROP TABLE sync_rows');
      d.close();
      final dbPath = '${dir.path}/live3.sqlite';
      final live = AppDatabase(NativeDatabase(File(dbPath)));
      await live.customStatement('UPDATE settings SET app_lock = 1 WHERE id = 1');
      await replaceDatabase(live, sourcePath: backup.path, dbPath: dbPath, safetyPath: safetyCopyPath(dir.path, DateTime(2026, 12, 3, 10)));
      final db = AppDatabase(NativeDatabase(File(dbPath)));
      final ids = await BlockRepo(db).insert(BlockDraft(kind: 'actual', categoryId: await catId(db, '백업 속'), span: Span(at(9), at(10))), now: 0);
      expect(ids, isNotEmpty);
      expect((await settingsRow(db))['app_lock'], 1);
      await db.close();
    });

    test('user_version 0 거부, 복원 직전 사본은 최근 2개 (TC-SC-09)', () async {
      final raw = sql.sqlite3.open('${dir.path}/plain.sqlite');
      raw.execute('CREATE TABLE settings (id INTEGER); CREATE TABLE categories (id INTEGER); CREATE TABLE time_blocks (id INTEGER);');
      raw.close();
      expect(verifyBackup('${dir.path}/plain.sqlite', maxVersion: 99), BackupCheck.notOurs);

      final src = await device();
      final backup = await writeBackup(src, '${dir.path}/b.ttbak');
      await src.close();
      final safeDir = await Directory('${dir.path}/docs').create();
      File('${safeDir.path}/before_restore.sqlite').writeAsStringSync('예전 이름');
      final dbPath = '${dir.path}/live2.sqlite';
      for (var s = 1; s <= 3; s++) {
        final live = AppDatabase(NativeDatabase(File(dbPath)));
        await replaceDatabase(live, sourcePath: backup.path, dbPath: dbPath, safetyPath: safetyCopyPath(safeDir.path, DateTime(2026, 12, 3, 9, 0, s)));
      }
      final left = safeDir.listSync().map((f) => f.uri.pathSegments.last).toList()..sort();
      expect(left, ['before_restore_20261203_090002.sqlite', 'before_restore_20261203_090003.sqlite']);
    });
  });

  test('CSV: 글 칸이 수식 기호로 시작하면 앞에 \' (TC-SC-10)', () async {
    final db = await device();
    final study = await catId(db, '공부');
    for (final (h, t, n) in [(9, '=HYPERLINK("http://x")', '+1'), (11, '-3', '@a'), (13, '보통', '중간=')]) {
      await BlockRepo(db).insert(BlockDraft(kind: 'actual', categoryId: study, span: Span(at(h), at(h + 1)), title: t, note: n), now: 0);
    }
    final rows = await db.select(db.timeBlocks).get();
    final cats = {for (final c in await db.select(db.categories).get()) c.id: c};
    final out = buildCsv(rows, cats, dayStartHour: 4);
    expect(out, contains("'=HYPERLINK"));
    expect(out, contains("'+1"));
    expect(out, contains("'-3"));
    expect(out, contains("'@a"));
    expect(out, contains(',보통,중간=,'));
    expect(out, contains(',60,')); // 숫자 칸은 그대로
    expect(csvText('\tx'), "'\tx");
    await db.close();
  });
}

List<int> gzipBytes(List<int> data) => gzip.encode(data);

/// 올리기만 실패시킬 수 있는 원격.
class _FlakyRemote extends MemoryRemote {
  bool failUpload = false;

  @override
  Future<String> upload(String name, List<int> bytes, {String? existingId}) {
    if (failUpload) throw http.ClientException('올리기 실패');
    return super.upload(name, bytes, existingId: existingId);
  }
}
