import 'package:drift/drift.dart';

import '../../core/time/period.dart';
import '../db/app_database.dart';
import 'todo_repo.dart';

/// 통계 화면 입력 (08-m5 3절).
class StatsRaw {
  const StatsRaw({
    required this.blocks,
    required this.categories,
    required this.running,
    required this.todos,
    required this.weeks,
    required this.months,
    required this.goals,
    required this.challenges,
    required this.checks,
    this.feedbacks = const [],
  });

  final List<TimeBlock> blocks;
  final Map<int, CategoryEntry> categories;
  final RunningTimer? running;
  final List<TodoView> todos;
  final Map<int, Week> weeks;
  final Map<int, Month> months;
  final List<MonthlyGoal> goals;
  final List<Challenge> challenges;
  final Map<int, Set<int>> checks;

  /// 주간·월간 피드백 전체 (회고 추세, 설계 11).
  final List<FeedbackEntry> feedbacks;
}

class StatsRepo {
  StatsRepo(this.db);

  final AppDatabase db;

  /// [range] 블록, [todoFrom]~[todoTo] 할 일, [monthKeys]의 월 데이터, 모든 weeks.
  Future<StatsRaw> load({required Span range, required int todoFrom, required int todoTo, required Set<int> monthKeys}) async {
    final blocks = await (db.select(db.timeBlocks)
          ..where((b) => b.startAt.isSmallerThanValue(range.end) & b.endAt.isBiggerThanValue(range.start)))
        .get();
    final cats = {for (final c in await db.select(db.categories).get()) c.id: c};
    final todos = await TodoRepo(db).range(todoFrom, todoTo);
    final weeks = {for (final w in await db.select(db.weeks).get()) w.weekKey: w};
    final months = {for (final m in await (db.select(db.months)..where((m) => m.monthKey.isIn(monthKeys))).get()) m.monthKey: m};
    final goals = await (db.select(db.monthlyGoals)..where((g) => g.monthKey.isIn(monthKeys))).get();
    final challenges = await (db.select(db.challenges)..where((c) => c.monthKey.isIn(monthKeys))).get();
    final checkRows = challenges.isEmpty
        ? const <ChallengeCheck>[]
        : await (db.select(db.challengeChecks)..where((c) => c.challengeId.isIn(challenges.map((c) => c.id)))).get();
    final checks = <int, Set<int>>{};
    for (final c in checkRows) {
      checks.putIfAbsent(c.challengeId, () => <int>{}).add(c.dateKey);
    }
    return StatsRaw(
      blocks: blocks,
      categories: cats,
      running: await db.select(db.runningTimers).getSingleOrNull(),
      todos: todos,
      weeks: weeks,
      months: months,
      goals: goals,
      challenges: challenges,
      checks: checks,
      feedbacks: await db.select(db.feedbacks).get(),
    );
  }
}
