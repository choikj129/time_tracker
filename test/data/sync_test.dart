import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/core/recurrence.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/data/repos/month_repo.dart';
import 'package:time_tracker/data/repos/timer_repo.dart';
import 'package:time_tracker/services/sync/remote.dart';
import 'package:time_tracker/services/sync/sync_engine.dart';
import 'package:time_tracker/services/sync/sync_service.dart';

/// 설계 20 (P2 기기 간 동기화).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  int at(int d, int h, [int m = 0]) => DateTime(2026, 12, d, h, m).millisecondsSinceEpoch;

  Future<void> clock(AppDatabase db, int ms) => setSyncMeta(db, 'now', '$ms');

  Future<AppDatabase> device() async {
    final db = AppDatabase(NativeDatabase.memory());
    await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
    await clock(db, 1000);
    return db;
  }

  Future<Map<String, int>> cats(AppDatabase db) async => {for (final c in await db.select(db.categories).get()) c.name: c.id};

  Future<List<Map<String, Object?>>> tracked(AppDatabase db, String t) async =>
      [for (final r in await db.customSelect('SELECT * FROM sync_rows WHERE tbl = ? ORDER BY rowid', variables: [Variable.withString(t)]).get()) r.data];

  /// a의 스냅샷을 b에 합친다.
  Future<MergeResult> push(AppDatabase a, AppDatabase b, {int now = 5000}) async => mergeSnapshot(b, await exportSnapshot(a, now: now), now: now);

  group('추적 트리거', () {
    test('추가·수정·삭제 (TC-SY-01)', () async {
      final db = await device();
      final c = (await cats(db))['공부']!;
      final r = BlockRepo(db);
      final id = (await r.insert(BlockDraft(kind: 'actual', categoryId: c, span: Span(at(1, 9), at(1, 10))), now: 0)).single;
      var rows = await tracked(db, 'time_blocks');
      expect(rows.single['local_id'], id);
      expect(rows.single['updated_at'], 1000);
      expect((rows.single['uid'] as String).length, 32);
      await clock(db, 2000);
      await (db.update(db.timeBlocks)..where((b) => b.id.equals(id))).write(const TimeBlocksCompanion(note: Value('메모')));
      expect((await tracked(db, 'time_blocks')).single['updated_at'], 2000);
      await clock(db, 3000);
      await (db.delete(db.timeBlocks)..where((b) => b.id.equals(id))).go();
      rows = await tracked(db, 'time_blocks');
      expect((rows.single['deleted'], rows.single['updated_at']), (1, 3000));
      // 기본 카테고리는 이름 uid
      expect((await tracked(db, 'categories')).map((r) => r['uid']), contains('cat:공부'));
      await db.close();
    });

    test('CASCADE·같은 id로 바꿔 넣기·설정은 다이어리 값만 (TC-SY-02)', () async {
      final db = await device();
      final m = MonthRepo(db);
      final ch = (await m.addChallenge(202612, '달리기'))!;
      await m.toggleCheck(ch, 20261201);
      expect((await tracked(db, 'challenge_checks')).single['uid'], startsWith('cc:'));
      await clock(db, 2000);
      await m.deleteChallenge(ch);
      expect((await tracked(db, 'challenge_checks')).single['deleted'], 1);
      // insertOrReplace(같은 id) → uid 유지
      final item = (await db.into(db.focusBoardItems).insertReturning(FocusBoardItemsCompanion.insert(monthKey: 202612, body: 'A')));
      final uid = (await tracked(db, 'focus_board_items')).single['uid'];
      await db.into(db.focusBoardItems).insert(item.copyWith(body: 'B').toCompanion(true), mode: InsertMode.insertOrReplace);
      final fb = await tracked(db, 'focus_board_items');
      expect(fb.where((r) => r['deleted'] == 0).single['uid'], uid);
      // 화면 모드만 바꾸면 settings 수정 시각 그대로, 주 시작은 바뀜
      final before = (await tracked(db, 'settings')).single['updated_at'];
      await clock(db, 3000);
      await db.update(db.appSettings).write(const AppSettingsCompanion(themeMode: Value('dark')));
      expect((await tracked(db, 'settings')).single['updated_at'], before);
      await db.update(db.appSettings).write(const AppSettingsCompanion(weekStart: Value(1)));
      expect((await tracked(db, 'settings')).single['updated_at'], 3000);
      await db.close();
    });
  });

  group('두 기기 합치기', () {
    test('새 행·참조 유지 (TC-SY-04)', () async {
      final a = await device(), b = await device();
      final ca = await cats(a);
      await BlockRepo(a).insert(BlockDraft(kind: 'actual', categoryId: ca['유튜브']!, span: Span(at(1, 21), at(1, 22)), tags: const ['env:집']), now: 0);
      await a.into(a.dailyFeedbacks).insert(DailyFeedbacksCompanion.insert(dateKey: const Value(20261201), observed: const Value('집중 잘 됨')));
      final res = await push(a, b);
      expect(res.applied, greaterThan(0));
      final blocks = await b.select(b.timeBlocks).get();
      expect(blocks.single.categoryId, (await cats(b))['유튜브']);
      expect(blocks.single.tags, contains('env:집'));
      expect((await b.select(b.dailyFeedbacks).getSingle()).observed, '집중 잘 됨');
      // 다시 합쳐도 그대로 (같은 행)
      expect((await push(a, b)).applied, 0);
      expect(await b.select(b.timeBlocks).get(), hasLength(1));
      await a.close();
      await b.close();
    });

    test('같은 행은 나중 수정이 이김 (TC-SY-05)', () async {
      final a = await device(), b = await device();
      final id = (await BlockRepo(a).insert(BlockDraft(kind: 'actual', categoryId: (await cats(a))['공부']!, span: Span(at(1, 9), at(1, 10))), now: 0)).single;
      await push(a, b);
      final bid = (await b.select(b.timeBlocks).getSingle()).id;
      await clock(a, 10000);
      await (a.update(a.timeBlocks)..where((x) => x.id.equals(id))).write(const TimeBlocksCompanion(note: Value('A')));
      await clock(b, 10500);
      await (b.update(b.timeBlocks)..where((x) => x.id.equals(bid))).write(const TimeBlocksCompanion(note: Value('B')));
      await push(a, b);
      await push(b, a);
      expect((await a.select(a.timeBlocks).getSingle()).note, 'B');
      expect((await b.select(b.timeBlocks).getSingle()).note, 'B');
      await a.close();
      await b.close();
    });

    test('삭제 전파, 그 뒤 수정한 쪽은 남음 (TC-SY-06)', () async {
      final a = await device(), b = await device();
      final r = BlockRepo(a);
      final c = (await cats(a))['공부']!;
      final x = (await r.insert(BlockDraft(kind: 'actual', categoryId: c, span: Span(at(1, 9), at(1, 10))), now: 0)).single;
      final y = (await r.insert(BlockDraft(kind: 'actual', categoryId: c, span: Span(at(1, 11), at(1, 12))), now: 0)).single;
      await push(a, b);
      await clock(a, 20000);
      await (a.delete(a.timeBlocks)..where((t) => t.id.isIn([x, y]))).go();
      // b는 y를 a의 삭제보다 나중에 고침
      final by = (await (b.select(b.timeBlocks)..where((t) => t.startAt.equals(at(1, 11)))).getSingle()).id;
      await clock(b, 30000);
      await (b.update(b.timeBlocks)..where((t) => t.id.equals(by))).write(const TimeBlocksCompanion(note: Value('살림')));
      await push(a, b);
      final left = await b.select(b.timeBlocks).get();
      expect(left.single.note, '살림');
      // 다시 a로: y가 되살아남
      await push(b, a);
      expect((await a.select(a.timeBlocks).getSingle()).note, '살림');
      await a.close();
      await b.close();
    });

    test('자기 참조: 목표→기록, 할 일 이월 (TC-SY-07)', () async {
      final a = await device(), b = await device();
      final r = BlockRepo(a);
      // b에 먼저 블록을 하나 만들어 id가 a와 어긋나게
      await BlockRepo(b).insert(BlockDraft(kind: 'actual', categoryId: (await cats(b))['SNS']!, span: Span(at(2, 9), at(2, 10))), now: 0);
      final p = (await r.insert(BlockDraft(kind: 'plan', categoryId: (await cats(a))['공부']!, span: Span(at(1, 13), at(1, 15))), now: 0)).single;
      await r.markDone(p, now: 0);
      final t1 = await a.into(a.todoItems).insert(TodoItemsCompanion.insert(dateKey: 20261201, body: '자소서'));
      await a.into(a.todoItems).insert(TodoItemsCompanion.insert(dateKey: 20261202, body: '자소서', carriedFromId: Value(t1)));
      await push(a, b);
      final plan = await (b.select(b.timeBlocks)..where((x) => x.kind.equals('plan'))).getSingle();
      final actual = await (b.select(b.timeBlocks)..where((x) => x.planBlockId.isNotNull())).getSingle();
      expect(actual.planBlockId, plan.id);
      expect(plan.planStatus, 'done');
      final todos = await (b.select(b.todoItems)..orderBy([(x) => OrderingTerm.asc(x.dateKey)])).get();
      expect(todos[1].carriedFromId, todos[0].id);
      await a.close();
      await b.close();
    });
  });

  group('중복 없이 합쳐짐', () {
    test('기본 카테고리·같은 날 피드백 (TC-SY-08)', () async {
      final a = await device(), b = await device();
      await clock(a, 2000);
      await a.into(a.dailyFeedbacks).insert(DailyFeedbacksCompanion.insert(dateKey: const Value(20261201), observed: const Value('A')));
      await clock(b, 3000);
      await b.into(b.dailyFeedbacks).insert(DailyFeedbacksCompanion.insert(dateKey: const Value(20261201), observed: const Value('B')));
      await push(a, b);
      await push(b, a);
      for (final d in [a, b]) {
        final names = (await d.select(d.categories).get()).map((c) => c.name).toList();
        expect(names.toSet().length, names.length);
        expect((await d.select(d.dailyFeedbacks).getSingle()).observed, 'B');
      }
      // 반복 목표: 같은 반복을 받은 두 기기가 각자 펼쳐도 하나
      final rec = await BlockRepo(a).createRecurring(BlockDraft(kind: 'plan', categoryId: (await cats(a))['공부']!, span: Span(at(1, 7), at(1, 8))),
          rule: RepeatRule.daily, dayStartHour: 4, now: 0);
      expect(rec.created, greaterThan(1));
      await push(a, b);
      // 두 기기가 각자 더 펼친다
      await BlockRepo(b).ensureRecurrences(DateTime(2027, 3, 1), dayStartHour: 4, now: 0);
      await BlockRepo(a).ensureRecurrences(DateTime(2027, 3, 1), dayStartHour: 4, now: 0);
      await push(a, b);
      await push(b, a);
      final na = await (a.select(a.timeBlocks)..where((x) => x.recurrenceId.isNotNull())).get();
      final nb = await (b.select(b.timeBlocks)..where((x) => x.recurrenceId.isNotNull())).get();
      expect(nb.length, na.length);
      expect(nb.map((x) => x.startAt).toSet().length, nb.length);
      await a.close();
      await b.close();
    });

    test('기기별 설정·타이머는 넘어가지 않음 (TC-SY-09)', () async {
      final a = await device(), b = await device();
      // 설치 때 기록된 실제 시각보다 나중으로
      await clock(a, DateTime(2100).millisecondsSinceEpoch);
      await a.update(a.appSettings).write(const AppSettingsCompanion(themeMode: Value('dark'), appLock: Value(true), weekStart: Value(1)));
      await TimerRepo(a, BlockRepo(a)).start(categoryId: (await cats(a))['공부']!, startAt: at(1, 9), now: at(1, 9));
      await push(a, b, now: DateTime(2100).millisecondsSinceEpoch); // 받은 시각 상한(now+1일, 설계 24) 안
      final s = await b.select(b.appSettings).getSingle();
      expect((s.themeMode, s.appLock, s.weekStart), ('system', false, 1));
      expect(await b.select(b.runningTimers).get(), isEmpty);
      await a.close();
      await b.close();
    });
  });

  test('스냅샷 인코딩 왕복', () async {
    final a = await device();
    final snap = await exportSnapshot(a, now: 1);
    final back = Snapshot.decode(snap.encode());
    expect((back.device, back.rows.length), (snap.device, snap.rows.length));
    await a.close();
  });

  group('원격 왕복', () {
    test('A → B → A, 바뀐 파일만 받음 (TC-SY-10)', () async {
      final remote = MemoryRemote();
      final a = await device(), b = await device();
      await BlockRepo(a).insert(BlockDraft(kind: 'actual', categoryId: (await cats(a))['공부']!, span: Span(at(1, 9), at(1, 10))), now: 0);
      await BlockRepo(b).insert(BlockDraft(kind: 'actual', categoryId: (await cats(b))['SNS']!, span: Span(at(1, 20), at(1, 21))), now: 0);
      expect((await syncOnce(a, remote, now: 100)).ok, isTrue);
      final rb = await syncOnce(b, remote, now: 200);
      expect(rb.received, greaterThan(0));
      final ra = await syncOnce(a, remote, now: 300);
      expect(ra.ok, isTrue);
      expect(remote.files, hasLength(2));
      Future<Set<int>> starts(AppDatabase d) async => {for (final x in await d.select(d.timeBlocks).get()) x.startAt};
      expect(await starts(a), {at(1, 9), at(1, 20)});
      expect(await starts(b), await starts(a));
      expect((await a.select(a.categories).get()).length, (await b.select(b.categories).get()).length);
      // 아무도 안 바꿨으면 다시 받지 않는다
      final before = remote.downloads;
      await syncOnce(a, remote, now: 400);
      expect(remote.downloads, before);
      await a.close();
      await b.close();
    });

    test('원격 오류면 실패, DB 그대로 (TC-SY-11)', () async {
      final remote = MemoryRemote()..failing = true;
      final a = await device();
      final out = await syncOnce(a, remote, now: 1);
      expect(out.ok, isFalse);
      expect(await syncMeta(a, 'last_sync_at'), isNull);
      expect(await syncMeta(a, 'applying'), '0');
      await a.close();
    });
  });
}
