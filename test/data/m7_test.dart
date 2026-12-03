import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/core/month.dart';
import 'package:time_tracker/core/recurrence.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/data/repos/month_repo.dart';
import 'package:time_tracker/data/repos/todo_repo.dart';

/// 설계 10 (M7-1 입력 편의) — 데이터 규칙.
void main() {
  late AppDatabase db;
  late Map<String, int> cats;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
    cats = {for (final c in await db.select(db.categories).get()) c.name: c.id};
  });
  tearDown(() => db.close());

  test('prevMonthKey', () {
    expect(prevMonthKey(202612), 202611);
    expect(prevMonthKey(202601), 202512);
  });

  group('적용할 것 → 다음 날 할 일 (F-D03)', () {
    test('적용할 것 → 다음 날 할 일 (TC-DF-05)', () async {
      final r = await TodoRepo(db).addLines(20261202, '일찍 자기\n\n  물 2L  ');
      expect(r, (added: 2, skipped: 0));
      final rows = await (db.select(db.todoItems)..where((t) => t.dateKey.equals(20261202))).get();
      expect(rows.map((t) => t.body), ['일찍 자기', '물 2L']);
    });

    test('같은 할 일은 건너뜀 (TC-DF-06)', () async {
      final repo = TodoRepo(db);
      await repo.add(20261202, '물 2L');
      expect(await repo.addLines(20261202, '물 2L\n스트레칭'), (added: 1, skipped: 1));
      expect(await repo.addLines(20261202, '물 2L\n스트레칭'), (added: 0, skipped: 2));
    });
  });

  test('지난주 목표 복사 (TC-WK-08·09)', () async {
    final repo = BlockRepo(db);
    int at(int d, int h) => DateTime(2026, 12, d, h).millisecondsSinceEpoch;
    // 지난주(11/29 주) — 이번 주는 12/6 주
    await repo.insert(BlockDraft(kind: 'plan', categoryId: cats['공부']!, span: Span(at(1, 9), at(1, 11)), title: '자소서', note: '메모'), now: 0);
    await repo.insert(BlockDraft(kind: 'plan', categoryId: cats['공부']!, span: Span(at(2, 14), at(2, 15))), now: 0);
    await repo.insert(BlockDraft(kind: 'actual', categoryId: cats['공부']!, span: Span(at(3, 9), at(3, 10))), now: 0);
    final done = (await repo.insert(BlockDraft(kind: 'plan', categoryId: cats['공부']!, span: Span(at(4, 9), at(4, 10))), now: 0)).single;
    await repo.markDone(done, now: 0);
    await repo.createRecurring(
      BlockDraft(kind: 'plan', categoryId: cats['공부']!, span: Span(at(3, 20), at(3, 21))),
      rule: RepeatRule.daily,
      until: DateTime(2026, 12, 3),
      dayStartHour: 4,
      now: 0,
    );
    // 보관된 카테고리 목표는 건너뜀
    final sns = cats['SNS']!;
    await (db.update(db.categories)..where((c) => c.id.equals(sns))).write(const CategoriesCompanion(type: Value('focus')));
    await repo.insert(BlockDraft(kind: 'plan', categoryId: sns, span: Span(at(5, 9), at(5, 10))), now: 0);
    await (db.update(db.categories)..where((c) => c.id.equals(sns))).write(const CategoriesCompanion(archived: Value(true)));
    // 이번 주에 이미 있는 목표와 겹침 (12/9 14:30)
    await repo.insert(BlockDraft(kind: 'plan', categoryId: cats['공부']!, span: Span(at(9, 14), at(9, 16))), now: 0);

    final weekStart = DateTime(2026, 12, 6);
    expect(await repo.prevWeekPlanCount(weekStart, dayStartHour: 4), 3); // 9시·14시·완료한 목표 (반복·보관·기록 제외)
    final r = await repo.copyPlansFromPrevWeek(weekStart, dayStartHour: 4, now: 1);
    expect(r, (created: 2, skipped: 1));
    final copied = await (db.select(db.timeBlocks)..where((b) => b.createdAt.equals(1))).get();
    expect(copied.map((b) => (b.startAt, b.endAt)), [(at(8, 9), at(8, 11)), (at(11, 9), at(11, 10))]);
    expect(copied.first.title, '자소서');
    expect(copied.first.note, '메모');
    expect(copied.every((b) => b.planStatus == 'pending' && b.recurrenceId == null && b.kind == 'plan'), isTrue);
  });

  test('챌린지 이월 (TC-CH-04)', () async {
    final m = MonthRepo(db);
    for (final t in ['A', 'B', 'C']) {
      await m.addChallenge(202611, t);
    }
    final b = await m.addChallenge(202612, 'B');
    final prevA = (await (db.select(db.challenges)..where((c) => c.title.equals('A'))).getSingle()).id;
    await m.toggleCheck(prevA, 20261130);
    expect(await m.carryableChallenges(202611, 202612, slots: 3), 2);
    expect(await m.carryChallenges(202611, 202612, slots: 3), 2);
    final now = await (db.select(db.challenges)..where((c) => c.monthKey.equals(202612))).get();
    expect(now.map((c) => c.title), ['B', 'A', 'C']);
    expect(now.first.id, b);
    final carriedIds = now.skip(1).map((c) => c.id).toList();
    expect(await (db.select(db.challengeChecks)..where((k) => k.challengeId.isIn(carriedIds))).get(), isEmpty);
    expect(await m.carryableChallenges(202611, 202612, slots: 3), 0);
    expect(await m.carryChallenges(202611, 202612, slots: 3), 0);
  });

  test('챌린지 5개 제한·이월 빈 자리 5 기준 (TC-CH-07·08)', () async {
    final m = MonthRepo(db);
    for (final t in ['A', 'B', 'C', 'D', 'E']) {
      await m.addChallenge(202611, t);
    }
    await m.addChallenge(202612, 'X');
    await m.addChallenge(202612, 'Y');
    expect(await m.carryableChallenges(202611, 202612, slots: maxChallenges), 3);
    expect(await m.carryChallenges(202611, 202612, slots: maxChallenges), 3);
    final dec = await (db.select(db.challenges)..where((c) => c.monthKey.equals(202612))).get();
    expect(dec.map((c) => c.title), ['X', 'Y', 'A', 'B', 'C']);
    expect(await m.addChallenge(202612, 'Z'), isNull); // 5개면 추가 안 됨
    expect(await (db.select(db.challenges)..where((c) => c.monthKey.equals(202612))).get(), hasLength(5));
    expect(await m.carryableChallenges(202611, 202612, slots: maxChallenges), 0);
  });
}
