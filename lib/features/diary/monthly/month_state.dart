import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/blocks/block_info.dart';
import '../../../core/blocks/totals.dart';
import '../../../core/autofill.dart';
import '../../../core/format.dart';
import '../../../core/month.dart';
import '../../../core/time/day_boundary.dart';
import '../../../core/time/period.dart';
import '../../../core/time/week_of_month.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../diary_state.dart';
import '../widgets/time_views.dart';

/// 월 단위 Provider (05-m2-monthly 5절).

/// 보고 있는 달의 monthKey. 월간 모드가 아니면 보던 주가 속한 달.
final viewMonthKeyProvider = Provider<int>((ref) {
  final nav = ref.watch(diaryNavProvider);
  if (nav.mode == DiaryMode.monthly && nav.month != null) return monthKeyOf(nav.month!.year, nav.month!.month);
  final w = weekOfMonth(nav.day, weekStart: ref.watch(prefsProvider).weekStart);
  return monthKeyOf(w.year, w.month);
});

/// 오늘 보기용: 보고 있는 날이 속한 주의 달.
final dayMonthKeyProvider = Provider<int>((ref) {
  final day = ref.watch(diaryNavProvider.select((s) => s.day));
  final w = weekOfMonth(day, weekStart: ref.watch(prefsProvider).weekStart);
  return monthKeyOf(w.year, w.month);
});

final monthRowProvider = StreamProvider.autoDispose.family<Month?, int>((ref, mk) => ref.watch(monthRepoProvider).watchMonth(mk));
final boardProvider = StreamProvider.autoDispose.family<List<FocusBoardItem>, int>((ref, mk) => ref.watch(monthRepoProvider).watchBoard(mk));
final goalsProvider = StreamProvider.autoDispose.family<List<MonthlyGoal>, int>((ref, mk) => ref.watch(monthRepoProvider).watchGoals(mk));
final actionsProvider = StreamProvider.autoDispose.family<List<ActionItem>, int>((ref, mk) => ref.watch(monthRepoProvider).watchActions(mk));
final weekPlansProvider = StreamProvider.autoDispose.family<List<WeekPlanText>, int>((ref, mk) => ref.watch(monthRepoProvider).watchWeekPlans(mk));
final challengesProvider = StreamProvider.autoDispose.family<List<Challenge>, int>((ref, mk) => ref.watch(monthRepoProvider).watchChallenges(mk));
final checksProvider = StreamProvider.autoDispose.family<Map<int, Set<int>>, int>((ref, mk) => ref.watch(monthRepoProvider).watchChecks(mk));
final monthFeedbackProvider =
    StreamProvider.autoDispose.family<FeedbackEntry?, int>((ref, mk) => ref.watch(weekRepoProvider).watchFeedback(mk, scope: 'month'));

/// 달력 격자 범위의 메모·일정.
final monthNotesProvider = StreamProvider.autoDispose.family<List<CalendarNote>, int>((ref, mk) {
  final m = monthOfKey(mk);
  final grid = monthGrid(m.year, m.month, weekStart: ref.watch(prefsProvider).weekStart);
  return ref.watch(monthRepoProvider).watchNotes(dateKeyOf(grid.first.first), dateKeyOf(grid.last.last));
});

/// 달력 격자 범위의 블록.
final monthBlocksProvider = StreamProvider.autoDispose.family<List<TimeBlock>, int>((ref, mk) {
  final m = monthOfKey(mk);
  final prefs = ref.watch(prefsProvider);
  final grid = monthGrid(m.year, m.month, weekStart: prefs.weekStart);
  final range = Span(
    dayRange(grid.first.first, dayStartHour: prefs.dayStartHour).start,
    dayRange(grid.last.last, dayStartHour: prefs.dayStartHour).end,
  );
  return ref.watch(blockRepoProvider).watchRange(range);
});

/// 그 달에 속한 주들의 weeks 행.
/// 그 달에 속한 주들(지금 주 시작 설정의 목요일 규칙)의 weeks 행 — weekKey로 찾는다 (07-m4 리뷰 반영).
final monthWeeksProvider = StreamProvider.autoDispose.family<List<Week>, int>((ref, mk) {
  final m = monthOfKey(mk);
  final keys = [for (final ws in weeksOfMonth(m.year, m.month, weekStart: ref.watch(prefsProvider).weekStart)) dateKeyOf(ws)];
  return ref.watch(weekRepoProvider).watchWeeks(keys);
});

/// 격자 범위 블록 + 실행 중 타이머 → core 값.
final monthInfosProvider = Provider.autoDispose.family<List<BlockInfo>, int>((ref, mk) {
  final rows = ref.watch(monthBlocksProvider(mk)).value ?? const <TimeBlock>[];
  final cats = ref.watch(categoryMapProvider);
  final running = ref.watch(runningTimerProvider).value;
  final nowMs = ref.watch(minuteTickProvider).millisecondsSinceEpoch;
  return viewBlocksOf(rows, cats, running: running, nowMs: nowMs).map((b) => b.info).toList();
});

/// 월 통계 (05-m2-monthly 4.1절).
class MonthStats {
  const MonthStats({required this.focus, required this.waste, this.focusRate, this.wasteRate, this.challengeRate});

  /// 모든 주의 합 (카드 표시).
  final int focus;
  final int waste;

  /// 값이 있는 주만으로 계산한 비율 (4.8절).
  final int? focusRate;
  final int? wasteRate;
  final int? challengeRate;
}

final monthStatsProvider = Provider.autoDispose.family<MonthStats, int>((ref, mk) {
  final m = monthOfKey(mk);
  final prefs = ref.watch(prefsProvider);
  final infos = ref.watch(monthInfosProvider(mk));
  final weekRows = {for (final w in ref.watch(monthWeeksProvider(mk)).value ?? const <Week>[]) w.weekKey: w};
  final month = ref.watch(monthRowProvider(mk)).value;
  final today = ref.watch(todayProvider);
  var focus = 0, waste = 0;
  final perWeek = <(int, int, int?, int?)>[];
  for (final ws in weeksOfMonth(m.year, m.month, weekStart: prefs.weekStart)) {
    final t = totalsIn(infos, weekRange(ws, dayStartHour: prefs.dayStartHour));
    focus += t.focus;
    waste += t.waste;
    final w = weekRows[dateKeyOf(ws)];
    perWeek.add((t.focus, t.waste, w?.targetFocusMinutes ?? defaultWeeklyTarget(weeklyMinutes: month?.weeklyMinutes, dailyMinutes: month?.dailyMinutes), w?.wasteLimitMinutes));
  }
  final sums = monthRateSums(perWeek);
  // 챌린지 달성률
  final challenges = (ref.watch(challengesProvider(mk)).value ?? const <Challenge>[]);
  final checks = ref.watch(checksProvider(mk)).value ?? const <int, Set<int>>{};
  final days = elapsedDays(m.year, m.month, today);
  int? rate;
  if (challenges.isNotEmpty && days > 0) {
    final done = challenges.fold<int>(0, (s, c) => s + (checks[c.id]?.length ?? 0));
    rate = percent(done, challenges.length * days);
  }
  return MonthStats(
    focus: focus,
    waste: waste,
    focusRate: sums.hasTarget ? percent(sums.focusForRate, sums.target) : null,
    wasteRate: sums.hasLimit ? percent(sums.wasteForRate, sums.limit) : null,
    challengeRate: rate,
  );
});

/// "2026년 12월".
String monthTitle(int mk) {
  final m = monthOfKey(mk);
  return '${m.year}년 ${m.month}월';
}
