import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/recurrence.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/data/repos/timer_repo.dart';
import 'package:time_tracker/data/repos/week_repo.dart';

/// 1차 검증 보강: 테스트가 없던 분기 + 5.17절 규칙.
int ms(int d, int h, [int m = 0]) => DateTime(2026, 12, d, h, m).millisecondsSinceEpoch;
Span sp(int d, int h1, int h2) => Span(ms(d, h1), ms(d, h2));

void main() {
  late AppDatabase db;
  late CategoryRepo cats;
  late BlockRepo blocks;
  late TimerRepo timer;
  final now = ms(1, 12);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    cats = CategoryRepo(db);
    blocks = BlockRepo(db);
    timer = TimerRepo(db, blocks);
  });
  tearDown(() => db.close());

  Future<int> focusCat([String name = '공부']) => cats.create(name: name, type: 'focus', color: 0, now: now);
  Future<List<TimeBlock>> all() => (db.select(db.timeBlocks)..orderBy([(b) => OrderingTerm.asc(b.startAt)])).get();
  Future<int> add(String kind, int c, Span s) async => (await blocks.insert(BlockDraft(kind: kind, categoryId: c, span: s), now: now)).single;
  Future<void> setThrough(int? key, {bool enabled = true}) => (db.update(db.appSettings)..where((t) => t.id.equals(1)))
      .write(AppSettingsCompanion(autoConfirmedThrough: Value(key), autoConfirmPlan: Value(enabled)));

  group('블록 수정 (updateBlock)', () {
    test('자기 자신과는 겹침으로 보지 않는다', () async {
      final c = await focusCat();
      final id = await add('actual', c, sp(1, 9, 11));
      expect(await blocks.conflicts('actual', sp(1, 10, 12), excludeId: id), isEmpty);
      expect(await blocks.updateBlock(id, BlockDraft(kind: 'actual', categoryId: c, span: sp(1, 10, 12)), now: now), isTrue);
      expect((await all()).single.startAt, ms(1, 10));
    });

    test('덮어쓰기: 다른 기록이 잘린다', () async {
      final c = await focusCat();
      final a = await add('actual', c, sp(1, 9, 11));
      final b = await add('actual', c, sp(1, 13, 14));
      await blocks.updateBlock(b, BlockDraft(kind: 'actual', categoryId: c, span: sp(1, 10, 14)), now: now);
      final rows = await all();
      expect(rows.map((r) => (r.id, r.startAt, r.endAt)), [(a, ms(1, 9), ms(1, 10)), (b, ms(1, 10), ms(1, 14))]);
    });

    test('빈 시간만 채우기: 여러 조각, 남는 시간이 없으면 false', () async {
      final c = await focusCat();
      await add('actual', c, sp(1, 10, 11));
      final b = await add('actual', c, sp(1, 15, 16));
      expect(await blocks.updateBlock(b, BlockDraft(kind: 'actual', categoryId: c, span: sp(1, 9, 12)), mode: OverlapMode.fillGaps, now: now), isTrue);
      expect((await all()).map((r) => (r.startAt, r.endAt)), [(ms(1, 9), ms(1, 10)), (ms(1, 10), ms(1, 11)), (ms(1, 11), ms(1, 12))]);
      expect(await blocks.updateBlock(b, BlockDraft(kind: 'actual', categoryId: c, span: sp(1, 10, 11)), mode: OverlapMode.fillGaps, now: now), isFalse);
    });

    test('목표끼리 덮어쓰기', () async {
      final c = await focusCat();
      await add('plan', c, sp(1, 9, 12));
      await add('plan', c, sp(1, 10, 11));
      expect((await all()).map((r) => (r.startAt, r.endAt)), [(ms(1, 9), ms(1, 10)), (ms(1, 10), ms(1, 11)), (ms(1, 11), ms(1, 12))]);
    });

    test('목표를 기록으로 바꾸면 반복 연결·상태가 지워진다', () async {
      final c = await focusCat();
      await blocks.createRecurring(BlockDraft(kind: 'plan', categoryId: c, span: sp(1, 7, 8)), rule: RepeatRule.daily, until: DateTime(2026, 12, 1), dayStartHour: 4, now: now);
      final id = (await all()).single.id;
      await blocks.updateBlock(id, BlockDraft(kind: 'actual', categoryId: c, span: sp(1, 7, 8)), now: now);
      final row = (await all()).single;
      expect((row.kind, row.planStatus, row.recurrenceId), ('actual', null, null));
    });
  });

  group('분할 (5.17절)', () {
    test('확정된 목표는 나누지 않는다', () async {
      final c = await focusCat();
      final p = await add('plan', c, sp(1, 9, 12));
      await blocks.markDone(p, now: now);
      expect(await blocks.split(p, ms(1, 10), now: now), isFalse);
    });

    test('기록은 나눌 수 있다', () async {
      final c = await focusCat();
      final a = await add('actual', c, sp(1, 9, 12));
      expect(await blocks.split(a, ms(1, 10), now: now), isTrue);
    });
  });

  group('자동 확정 보강', () {
    test('설정 OFF여도 처리 표시는 어제로 옮긴다', () async {
      await setThrough(20261128, enabled: false);
      await blocks.runAutoConfirm(today: DateTime(2026, 12, 2), dayStartHour: 4, now: ms(2, 5));
      expect((await db.select(db.appSettings).getSingle()).autoConfirmedThrough, 20261201);
    });

    test('여러 날을 한꺼번에 처리', () async {
      final c = await focusCat();
      await setThrough(20261128);
      await add('plan', c, Span(DateTime(2026, 11, 29, 9).millisecondsSinceEpoch, DateTime(2026, 11, 29, 10).millisecondsSinceEpoch));
      await add('plan', c, sp(1, 9, 10));
      expect(await blocks.runAutoConfirm(today: DateTime(2026, 12, 2), dayStartHour: 4, now: ms(2, 5)), 2);
    });

    test('하루 시작을 걸친 목표는 한 번만, 기록은 지금까지만 (5.17절)', () async {
      final c = await focusCat();
      await setThrough(20261130);
      // 12/1 논리적 날짜의 03:00~05:00 (= 12/2 03:00~05:00)
      final p = await add('plan', c, Span(ms(2, 3), ms(2, 5)));
      expect(await blocks.runAutoConfirm(today: DateTime(2026, 12, 2), dayStartHour: 4, now: ms(2, 4, 30)), 1);
      final actual = (await all()).firstWhere((r) => r.kind == 'actual');
      expect((actual.startAt, actual.endAt, actual.planBlockId), (ms(2, 3), ms(2, 4, 30), p));
      expect(await blocks.runAutoConfirm(today: DateTime(2026, 12, 3), dayStartHour: 4, now: ms(3, 5)), 0);
    });

    test('못 했어요를 되돌리면 pending', () async {
      final c = await focusCat();
      final p = await add('plan', c, sp(1, 9, 10));
      await blocks.markSkipped(p, now: now);
      await blocks.undoConfirm(p, now: now);
      expect((await blocks.byId(p))!.planStatus, 'pending');
    });
  });

  group('반복 겹침 (5.17절)', () {
    test('첫 회차 겹침 확인 + 겹친 회차는 건너뛰고 수를 돌려준다', () async {
      final c = await focusCat();
      await add('plan', c, sp(2, 7, 8));
      final draft = BlockDraft(kind: 'plan', categoryId: c, span: sp(2, 7, 8));
      expect(await blocks.firstOccurrenceConflicts(draft), isTrue);
      final r = await blocks.createRecurring(
        BlockDraft(kind: 'plan', categoryId: c, span: sp(1, 7, 8)),
        rule: RepeatRule.daily,
        until: DateTime(2026, 12, 3),
        dayStartHour: 4,
        now: now,
      );
      expect(r, (created: 2, skipped: 1));
    });

    test('모두 겹치면 0개, 규칙도 남기지 않는다', () async {
      final c = await focusCat();
      await add('plan', c, sp(1, 7, 8));
      final r = await blocks.createRecurring(
        BlockDraft(kind: 'plan', categoryId: c, span: sp(1, 7, 8)),
        rule: RepeatRule.daily,
        until: DateTime(2026, 12, 1),
        dayStartHour: 4,
        now: now,
      );
      expect(r.created, 0);
      expect(await db.select(db.recurrences).get(), isEmpty);
    });
  });

  group('종류 변경 (5.17절)', () {
    test('확정된 목표는 목표 표시만 지우고 기록은 남긴다', () async {
      final c = await focusCat();
      final p = await add('plan', c, sp(1, 9, 10));
      await blocks.markDone(p, now: now);
      await cats.changeType(c, 'waste', now: now);
      final rows = await all();
      expect(rows.single.kind, 'actual');
      expect(rows.single.planBlockId, isNull);
    });
  });

  group('타이머 보강', () {
    test('정지 시 겹친 기존 기록을 덮어쓴다', () async {
      final c = await focusCat();
      await add('actual', c, sp(1, 9, 11));
      await timer.start(categoryId: c, startAt: ms(1, 10), now: ms(1, 10));
      await timer.stop(now: ms(1, 12));
      expect((await all()).map((r) => (r.startAt, r.endAt)), [(ms(1, 9), ms(1, 10)), (ms(1, 10), ms(1, 12))]);
    });

    test('시간이 안 맞는 같은 카테고리 목표는 연결하지 않는다', () async {
      final c = await focusCat();
      await add('plan', c, sp(1, 14, 15));
      await timer.start(categoryId: c, startAt: ms(1, 10), now: ms(1, 10));
      expect((await timer.current())!.planBlockId, isNull);
    });

    test('전환 시 이전 타이머가 1분 미만이면 tooShort', () async {
      final c = await focusCat();
      await timer.start(categoryId: c, startAt: ms(1, 10), now: ms(1, 10));
      expect(await timer.start(categoryId: c, startAt: ms(1, 10) + 20000, now: ms(1, 10) + 20000), StopResult.tooShort);
    });

    test('1분 미만 정지면 연결된 목표는 pending 그대로', () async {
      final c = await focusCat();
      final p = await add('plan', c, sp(1, 10, 11));
      await timer.start(categoryId: c, startAt: ms(1, 10), now: ms(1, 10));
      await timer.stop(now: ms(1, 10) + 10000);
      expect((await blocks.byId(p))!.planStatus, 'pending');
    });

    test('시작 시각은 지금보다 늦을 수 없다, 실행 중이 없으면 none', () async {
      final c = await focusCat();
      expect(await timer.stop(now: now), StopResult.none);
      await timer.start(categoryId: c, startAt: ms(1, 10), now: ms(1, 10));
      await timer.setStart(ms(1, 11), now: ms(1, 10, 30));
      expect((await timer.current())!.startedAt, ms(1, 10, 30));
    });

    test('새 DB 연결에서도 실행 중 타이머가 남아 있다 (복원)', () async {
      final c = await focusCat();
      await timer.start(categoryId: c, startAt: ms(1, 10), now: ms(1, 10));
      final again = TimerRepo(db, BlockRepo(db));
      expect((await again.current())!.startedAt, ms(1, 10));
    });
  });

  test('주간 피드백 완료 주 목록', () async {
    final weeks = WeekRepo(db);
    await weeks.updateFeedback(20261129, const FeedbacksCompanion(q1Mark: Value('O'), q2Mark: Value('T'), q3Mark: Value('X')));
    await weeks.updateFeedback(20261206, const FeedbacksCompanion(q1Mark: Value('O')));
    expect(await weeks.doneWeekKeys(), {20261129});
  });
}
