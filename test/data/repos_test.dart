import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/core/recurrence.dart';
import 'package:time_tracker/core/time/day_boundary.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/data/repos/daily_feedback_repo.dart';
import 'package:time_tracker/data/repos/timer_repo.dart';
import 'package:time_tracker/data/repos/todo_repo.dart';
import 'package:time_tracker/data/repos/week_repo.dart';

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
  Future<int> wasteCat() => cats.create(name: 'SNS', type: 'waste', color: 0, now: now);

  Future<List<TimeBlock>> all() => (db.select(db.timeBlocks)..orderBy([(b) => OrderingTerm.asc(b.startAt)])).get();

  group('카테고리', () {
    test('첫 실행 추천으로 만들기 + 즐겨찾기 최대 4개', () async {
      await cats.createFromSeeds(onboardingSeeds, now: now);
      final list = await cats.active();
      expect(list, hasLength(onboardingSeeds.length));
      expect(list.where((c) => c.isFavorite), hasLength(4));
      expect(list.first.type, 'focus');
      final extra = list.firstWhere((c) => !c.isFavorite);
      expect(await cats.setFavorite(extra.id, true), isFalse);
    });

    test('보관하면 목록에서 빠지고 즐겨찾기도 꺼진다', () async {
      final id = await focusCat();
      await cats.setFavorite(id, true);
      await cats.setArchived(id, true);
      expect(await cats.active(), isEmpty);
      final row = await (db.select(db.categories)..where((c) => c.id.equals(id))).getSingle();
      expect(row.isFavorite, isFalse);
    });

    test('집중 → 낭비: pending 목표를 기록으로 바꾸기 / 삭제', () async {
      final a = await focusCat();
      await blocks.insert(BlockDraft(kind: 'plan', categoryId: a, span: sp(1, 9, 10)), now: now);
      await cats.changeType(a, 'waste', action: PendingPlanAction.toActual, now: now);
      var rows = await all();
      expect(rows.single.kind, 'actual');
      expect(rows.single.planStatus, isNull);

      final b = await focusCat('업무');
      await blocks.insert(BlockDraft(kind: 'plan', categoryId: b, span: sp(1, 13, 14)), now: now);
      await cats.changeType(b, 'neutral', action: PendingPlanAction.delete, now: now);
      rows = await all();
      expect(rows, hasLength(1));
    });

    test('순서 바꾸기', () async {
      final a = await focusCat('A');
      final b = await focusCat('B');
      await cats.reorder([b, a]);
      expect((await cats.active()).map((c) => c.name), ['B', 'A']);
    });
  });

  group('블록', () {
    test('덮어쓰기: 가운데가 겹치면 기존 기록이 둘로', () async {
      final c = await focusCat();
      await blocks.insert(BlockDraft(kind: 'actual', categoryId: c, span: sp(1, 9, 13)), now: now);
      await blocks.insert(BlockDraft(kind: 'actual', categoryId: c, span: sp(1, 10, 11), title: '새'), now: now);
      final rows = await all();
      expect(rows.map((r) => (r.startAt, r.endAt)), [(ms(1, 9), ms(1, 10)), (ms(1, 10), ms(1, 11)), (ms(1, 11), ms(1, 13))]);
    });

    test('빈 시간만 채우기: 남는 시간이 없으면 저장 안 함', () async {
      final c = await focusCat();
      await blocks.insert(BlockDraft(kind: 'actual', categoryId: c, span: sp(1, 9, 13)), now: now);
      expect(await blocks.insert(BlockDraft(kind: 'actual', categoryId: c, span: sp(1, 10, 11)), mode: OverlapMode.fillGaps, now: now), isEmpty);
      final ids = await blocks.insert(BlockDraft(kind: 'actual', categoryId: c, span: sp(1, 8, 14)), mode: OverlapMode.fillGaps, now: now);
      expect(ids, hasLength(2));
    });

    test('목표와 기록은 겹쳐도 된다', () async {
      final c = await focusCat();
      await blocks.insert(BlockDraft(kind: 'plan', categoryId: c, span: sp(1, 9, 12)), now: now);
      await blocks.insert(BlockDraft(kind: 'actual', categoryId: c, span: sp(1, 10, 11)), now: now);
      expect(await all(), hasLength(2));
    });

    test('분할', () async {
      final c = await focusCat();
      final id = (await blocks.insert(BlockDraft(kind: 'plan', categoryId: c, span: sp(1, 9, 12)), now: now)).single;
      expect(await blocks.split(id, ms(1, 10), now: now), isTrue);
      expect(await blocks.split(id, ms(1, 9), now: now), isFalse);
      final rows = await all();
      expect(rows, hasLength(2));
      expect(rows.every((r) => r.planStatus == 'pending'), isTrue);
    });

    test('했어요: 빈 시간에 기록 생성 + done, 되돌리기: 기록 삭제 + pending', () async {
      final c = await focusCat();
      final plan = (await blocks.insert(BlockDraft(kind: 'plan', categoryId: c, span: sp(1, 9, 12), title: '자소서'), now: now)).single;
      await blocks.insert(BlockDraft(kind: 'actual', categoryId: c, span: sp(1, 10, 11)), now: now);
      await blocks.markDone(plan, now: now);
      var rows = await all();
      final linked = rows.where((r) => r.planBlockId == plan).toList();
      expect(linked, hasLength(2)); // 9~10, 11~12
      expect(linked.first.title, '자소서');
      expect((await blocks.byId(plan))!.planStatus, 'done');

      await blocks.undoConfirm(plan, now: now);
      rows = await all();
      expect(rows.where((r) => r.planBlockId == plan), isEmpty);
      expect((await blocks.byId(plan))!.planStatus, 'pending');
    });

    test('못 했어요', () async {
      final c = await focusCat();
      final plan = (await blocks.insert(BlockDraft(kind: 'plan', categoryId: c, span: sp(1, 9, 12)), now: now)).single;
      await blocks.markSkipped(plan, now: now);
      expect((await blocks.byId(plan))!.planStatus, 'skipped');
    });

    test('기록을 목표로 바꾸면 pending이 된다', () async {
      final c = await focusCat();
      final id = (await blocks.insert(BlockDraft(kind: 'actual', categoryId: c, span: sp(1, 9, 10)), now: now)).single;
      await blocks.updateBlock(id, BlockDraft(kind: 'plan', categoryId: c, span: sp(1, 9, 10)), now: now);
      expect((await blocks.byId(id))!.planStatus, 'pending');
    });

    test('낭비 원인 태그 저장·후보', () async {
      final w = await wasteCat();
      await blocks.insert(BlockDraft(kind: 'actual', categoryId: w, span: sp(1, 22, 23), tags: const ['env:침대', 'emotion:피곤']), now: now);
      expect(await blocks.usedTags(), containsAll(['env:침대', 'emotion:피곤']));
      expect(decodeTags((await all()).single.tags), ['env:침대', 'emotion:피곤']);
    });
  });

  group('자동 확정', () {
    Future<void> setThrough(int? key, {bool enabled = true}) => (db.update(db.appSettings)..where((t) => t.id.equals(1)))
        .write(AppSettingsCompanion(autoConfirmedThrough: Value(key), autoConfirmPlan: Value(enabled)));

    test('겹치는 기록이 없는 목표만 auto, 겹치면 pending 유지', () async {
      final c = await focusCat();
      await setThrough(20261130);
      final p1 = (await blocks.insert(BlockDraft(kind: 'plan', categoryId: c, span: sp(1, 9, 10)), now: now)).single;
      final p2 = (await blocks.insert(BlockDraft(kind: 'plan', categoryId: c, span: sp(1, 13, 16)), now: now)).single;
      await blocks.insert(BlockDraft(kind: 'actual', categoryId: c, span: sp(1, 15, 17)), now: now);

      final n = await blocks.runAutoConfirm(today: DateTime(2026, 12, 2), dayStartHour: 4, now: ms(2, 5));
      expect(n, 1);
      expect((await blocks.byId(p1))!.planStatus, 'auto');
      expect((await blocks.byId(p2))!.planStatus, 'pending');
      final s = await db.select(db.appSettings).getSingle();
      expect(s.autoConfirmedThrough, 20261201);

      // 같은 날은 다시 처리하지 않는다 (되돌린 목표가 다시 확정되지 않음).
      await blocks.undoConfirm(p1, now: ms(2, 6));
      expect((await blocks.byId(p1))!.planStatus, 'skipped');
      expect(await blocks.runAutoConfirm(today: DateTime(2026, 12, 2), dayStartHour: 4, now: ms(2, 7)), 0);
    });

    test('첫 실행(값 없음)은 처리 없이 어제로 표시', () async {
      final c = await focusCat();
      final p = (await blocks.insert(BlockDraft(kind: 'plan', categoryId: c, span: sp(1, 9, 10)), now: now)).single;
      expect(await blocks.runAutoConfirm(today: DateTime(2026, 12, 2), dayStartHour: 4, now: now), 0);
      expect((await blocks.byId(p))!.planStatus, 'pending');
      expect((await db.select(db.appSettings).getSingle()).autoConfirmedThrough, 20261201);
    });

    test('설정 OFF면 처리하지 않는다', () async {
      final c = await focusCat();
      await setThrough(20261130, enabled: false);
      final p = (await blocks.insert(BlockDraft(kind: 'plan', categoryId: c, span: sp(1, 9, 10)), now: now)).single;
      expect(await blocks.runAutoConfirm(today: DateTime(2026, 12, 2), dayStartHour: 4, now: now), 0);
      expect((await blocks.byId(p))!.planStatus, 'pending');
    });
  });

  group('반복 목표', () {
    test('매일 반복: 8주 생성, 이후 주 열면 이어서 생성, 지운 회차는 다시 안 생김', () async {
      final c = await focusCat();
      final r = await blocks.createRecurring(
        BlockDraft(kind: 'plan', categoryId: c, span: sp(1, 7, 8), title: '영어', note: '단어 30개'),
        rule: RepeatRule.daily,
        dayStartHour: 4,
        now: now,
      );
      expect(r, (created: 56, skipped: 0));
      var rows = await all();
      expect(rows, hasLength(56));
      expect(rows.every((r) => r.recurrenceId != null && r.title == '영어' && r.note == '단어 30개'), isTrue);

      await blocks.delete(rows[1].id);
      await blocks.ensureRecurrences(DateTime(2027, 2, 1), dayStartHour: 4, now: now);
      rows = await all();
      expect(rows, hasLength(55 + 7)); // 1/26~2/1
      expect(rows.where((r) => r.startAt == ms(2, 7)), isEmpty);
      // 나중에 만든 회차에도 메모 (5.17절)
      expect(rows.last.note, '단어 30개');
    });

    test('이후 반복 모두 삭제', () async {
      final c = await focusCat();
      await blocks.createRecurring(
        BlockDraft(kind: 'plan', categoryId: c, span: sp(1, 7, 8)),
        rule: RepeatRule.daily,
        until: DateTime(2026, 12, 5),
        dayStartHour: 4,
        now: now,
      );
      var rows = await all();
      expect(rows, hasLength(5));
      await blocks.deleteRecurringFrom(rows[2].id);
      rows = await all();
      expect(rows, hasLength(2));
      await blocks.ensureRecurrences(DateTime(2026, 12, 31), dayStartHour: 4, now: now);
      expect(await all(), hasLength(2));
    });
  });

  group('타이머', () {
    test('시작 → 정지 = 기록, 1분 미만은 저장 안 함', () async {
      final c = await focusCat();
      await timer.start(categoryId: c, startAt: ms(1, 9), now: ms(1, 9));
      expect(await timer.stop(now: ms(1, 9) + 30 * 1000), StopResult.tooShort);
      expect(await all(), isEmpty);

      await timer.start(categoryId: c, title: '자소서', startAt: ms(1, 10), now: ms(1, 10));
      expect(await timer.stop(now: ms(1, 11)), StopResult.saved);
      final rows = await all();
      expect(rows.single.kind, 'actual');
      expect(rows.single.title, '자소서');
      expect(await timer.current(), isNull);
    });

    test('전환: 실행 중이던 타이머를 저장하고 새로 시작', () async {
      final a = await focusCat();
      final b = await wasteCat();
      await timer.start(categoryId: a, startAt: ms(1, 9), now: ms(1, 9));
      await timer.start(categoryId: b, startAt: ms(1, 10), now: ms(1, 10));
      expect((await all()).single.categoryId, a);
      expect((await timer.current())!.categoryId, b);
    });

    test('진행 중인 같은 카테고리 목표와 연결 → 정지 시 done', () async {
      final c = await focusCat();
      final plan = (await blocks.insert(BlockDraft(kind: 'plan', categoryId: c, span: sp(1, 9, 12)), now: now)).single;
      await timer.start(categoryId: c, startAt: ms(1, 9, 30), now: ms(1, 9, 30));
      expect((await timer.current())!.planBlockId, plan);
      await timer.stop(now: ms(1, 11));
      expect((await blocks.byId(plan))!.planStatus, 'done');
      expect((await all()).firstWhere((r) => r.kind == 'actual').planBlockId, plan);
    });

    test('취소·시작 시각 고치기', () async {
      final c = await focusCat();
      await timer.start(categoryId: c, startAt: ms(1, 9), now: ms(1, 9));
      await timer.setStart(ms(1, 8), now: ms(1, 9));
      expect((await timer.current())!.startedAt, ms(1, 8));
      await timer.cancel();
      expect(await timer.current(), isNull);
      expect(await all(), isEmpty);
    });
  });

  group('할 일', () {
    test('넘기기: 다음 날 새 항목 + 원래 항목 넘김 표시', () async {
      final todos = TodoRepo(db);
      final id = await todos.add(20261201, '공고 확인');
      await todos.carryToNextDay(id);
      await todos.carryToNextDay(id); // 두 번 넘겨도 하나
      final list = await todos.watchRange(20261201, 20261202).first;
      expect(list, hasLength(2));
      expect(list.first.carried, isTrue);
      expect(list.last.item.dateKey, 20261202);
      expect(list.last.item.carriedFromId, id);
    });

    test('어제 미완료 가져오기: 하루 한 번만 묻는다', () async {
      final todos = TodoRepo(db);
      await todos.add(20261130, 'A');
      final done = await todos.add(20261130, 'B');
      await todos.setDone(done, true);
      final today = DateTime(2026, 12, 1);
      expect((await todos.promptCandidates(today)).map((t) => t.body), ['A']);
      await todos.carryAllFrom(addDays(today, -1));
      await todos.markPrompted(today);
      expect(await todos.promptCandidates(today), isEmpty);
      expect((await todos.watchRange(20261201, 20261201).first).single.item.body, 'A');
    });
  });

  group('주·피드백', () {
    test('weeks 행 자동 생성(목요일 규칙) + 다음 주 Memo로', () async {
      final weeks = WeekRepo(db);
      await weeks.updateWeek(20261129, const WeeksCompanion(weeklyFocus: Value('자소서')), weekStart: DateTime.sunday);
      final w = (await weeks.week(20261129))!;
      expect(w.monthKey, 202612);
      expect(w.weekIndex, 1);
      await weeks.appendToNextWeekMemo(20261129, '폰은 다른 방에', weekStart: DateTime.sunday);
      await weeks.appendToNextWeekMemo(20261129, '22시 이후 SNS 금지', weekStart: DateTime.sunday);
      expect((await weeks.week(20261206))!.memo, '폰은 다른 방에\n22시 이후 SNS 금지');
    });

    test('회고·주간 피드백·일일 피드백 저장(두 번 써도 한 행)', () async {
      final weeks = WeekRepo(db);
      await weeks.updateReview(20261129, const TimeTrackerReviewsCompanion(env: Value('침대')));
      await weeks.updateReview(20261129, const TimeTrackerReviewsCompanion(emotion: Value('피곤')));
      final r = await weeks.watchReview(20261129).first;
      expect((r!.env, r.emotion), ('침대', '피곤'));

      await weeks.updateFeedback(20261129, const FeedbacksCompanion(q1Mark: Value('O')));
      await weeks.updateFeedback(20261129, const FeedbacksCompanion(q2Mark: Value('T')));
      final f = (await weeks.feedback(20261129))!;
      expect((f.q1Mark, f.q2Mark), ('O', 'T'));

      final daily = DailyFeedbackRepo(db);
      await daily.update(20261201, const DailyFeedbacksCompanion(observed: Value('늦잠')));
      await daily.update(20261201, const DailyFeedbacksCompanion(gratitude: Value('팀원')));
      final d = (await daily.watchRange(20261201, 20261201).first).single;
      expect((d.observed, d.gratitude), ('늦잠', '팀원'));
      expect(isDailyWritten(d), isTrue);
      expect(isDailyWritten(null), isFalse);
      expect(dateKeyOf(DateTime(2026, 12, 1)), 20261201);
    });
  });
}
