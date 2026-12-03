import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/autofill.dart';
import '../../core/blocks/block_info.dart';
import '../../core/blocks/totals.dart';
import '../../core/format.dart';
import '../../core/month.dart';
import '../../core/stats.dart';
import '../../core/time/day_boundary.dart';
import '../../core/time/period.dart';
import '../../core/time/week_of_month.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../data/repos/stats_repo.dart';
import '../diary/widgets/time_views.dart';

/// 보고 있는 통계 기간 (기본 = 이번 주).
final statsPeriodProvider = NotifierProvider<StatsPeriodNotifier, StatsPeriod>(StatsPeriodNotifier.new);

class StatsPeriodNotifier extends Notifier<StatsPeriod> {
  int get _ws => ref.read(prefsProvider).weekStart;

  @override
  StatsPeriod build() => periodOf(PeriodKind.week, ref.read(todayProvider), weekStart: _ws);

  /// 기간 종류 바꾸기 (08-m5 4.1절): 보던 기간 기준으로.
  void setKind(PeriodKind kind) {
    final DateTime anchor;
    switch ((state.kind, kind)) {
      case (PeriodKind.week, PeriodKind.month):
        anchor = addDays(state.start, 3); // 그 주의 목요일 쪽
      case (PeriodKind.month, _):
        anchor = addDays(state.start, kind == PeriodKind.week ? 0 : 3);
      case (PeriodKind.custom, PeriodKind.day):
        anchor = state.end;
      default:
        anchor = state.start;
    }
    state = periodOf(kind, anchor, weekStart: _ws);
  }

  void shift(int n) => state = shiftPeriod(state, n, weekStart: _ws);

  void setCustom(DateTime start, DateTime end) => state = StatsPeriod(PeriodKind.custom, start, end);
}

/// 히트맵 종류 (집중 / 낭비).
final heatTypeProvider = NotifierProvider<_HeatType, CategoryType>(_HeatType.new);

class _HeatType extends Notifier<CategoryType> {
  @override
  CategoryType build() => CategoryType.focus;

  void set(CategoryType t) => state = t;
}

/// 추세 한 칸.
class TrendPoint {
  const TrendPoint({required this.label, required this.anchor, required this.focus, required this.waste, this.rate});

  final String label;

  /// 그 주 시작일(또는 그 달 1일) — 탭하면 이동.
  final DateTime anchor;
  final int focus;
  final int waste;
  final int? rate;
}

class ChallengeStat {
  const ChallengeStat({required this.title, required this.rate, required this.current, required this.longest, this.month});

  final String title;

  /// 걸친 달 라벨 ("12월") — 월 기간이면 null.
  final String? month;
  final int? rate;
  final int current;
  final int longest;
}

/// 통계 화면 전체 값.
class StatsView {
  const StatsView({
    required this.period,
    required this.summary,
    required this.trend,
    required this.distribution,
    required this.heat,
    required this.wasteHeat,
    this.wastePeak,
    required this.goals,
    required this.goalStatus,
    required this.challenges,
    required this.categories,
    required this.peakHour,
    this.causes = const [],
    this.reviews = const [],
  });

  final StatsPeriod period;
  final StatsSummary summary;
  final List<TrendPoint> trend;
  final List<({int categoryId, CategoryType type, int minutes})> distribution;
  final List<List<int>> heat;

  /// 낭비 히트맵 (화면에서 집중/낭비를 고른다 — 전환할 때 다시 읽지 않음, 4.1절).
  final List<List<int>> wasteHeat;
  final int? wastePeak;
  final List<GoalVsRecord> goals;
  final Map<String, int> goalStatus;
  final List<ChallengeStat> challenges;
  final Map<int, CategoryEntry> categories;
  final int? peakHour;

  /// 낭비 원인 빈도 상위 5 (F-A07).
  final List<({String group, String value, int count, int minutes})> causes;

  /// 회고 추세 열 (F-A08): 추세와 같은 기간, Q1~Q3 표시('O'·'T'·'X', 없으면 null).
  final List<ReviewColumn> reviews;
}

class ReviewColumn {
  const ReviewColumn({required this.label, required this.anchor, required this.marks, required this.monthly});

  final String label;
  final DateTime anchor;
  final List<String?> marks;
  final bool monthly;
}

/// 주 목표 집중 시간: 주 값 → 그 달 기본값 (07-m4).
int? _weekTarget(int weekKey, Map<int, Week> weeks, Map<int, Month> months, int weekStart) {
  final own = weeks[weekKey]?.targetFocusMinutes;
  if (own != null) return own;
  final w = weekOfMonth(dateFromKey(weekKey), weekStart: weekStart);
  final m = months[monthKeyOf(w.year, w.month)];
  return defaultWeeklyTarget(weeklyMinutes: m?.weeklyMinutes, dailyMinutes: m?.dailyMinutes);
}

/// 그 달 비율 (05-m2 4.8: 값이 있는 주만).
({int? timeRate, int? wasteRate}) _monthRates(int year, int month, List<BlockInfo> infos, Map<int, Week> weeks, Map<int, Month> months, int weekStart, int dayStartHour) {
  final per = <(int, int, int?, int?)>[];
  for (final ws in weeksOfMonth(year, month, weekStart: weekStart)) {
    final t = totalsIn(infos, weekRange(ws, dayStartHour: dayStartHour));
    final key = dateKeyOf(ws);
    per.add((t.focus, t.waste, _weekTarget(key, weeks, months, weekStart), weeks[key]?.wasteLimitMinutes));
  }
  final s = monthRateSums(per);
  return (timeRate: s.hasTarget ? percent(s.focusForRate, s.target) : null, wasteRate: s.hasLimit ? percent(s.wasteForRate, s.limit) : null);
}

final statsViewProvider = FutureProvider.autoDispose<StatsView>((ref) async {
  ref.watch(dbVersionProvider);
  final p = ref.watch(statsPeriodProvider);
  final prefs = ref.watch(prefsProvider);
  // 분 단위 갱신은 타이머가 실행 중일 때만 (4.1절)
  final running = ref.watch(runningTimerProvider).value != null;
  final now = running ? ref.watch(minuteTickProvider) : ref.read(clockProvider)();
  final today = ref.watch(todayProvider);
  final ws = prefs.weekStart, dsh = prefs.dayStartHour;
  final prev = shiftPeriod(p, -1, weekStart: ws);
  final monthly = p.kind == PeriodKind.month;

  // 추세 범위: 월 기간 = 최근 12개월, 그 밖 = 최근 12주
  final trendPeriods = p.kind == PeriodKind.custom
      ? const <StatsPeriod>[]
      : <StatsPeriod>[
          for (var i = 11; i >= 0; i--)
            monthly ? shiftPeriod(p, -i, weekStart: ws) : shiftPeriod(periodOf(PeriodKind.week, p.end, weekStart: ws), -i, weekStart: ws),
        ];
  final first = [prev.start, if (trendPeriods.isNotEmpty) trendPeriods.first.start, p.start].reduce((a, b) => a.isBefore(b) ? a : b);
  final range = Span(dayRange(first, dayStartHour: dsh).start, dayRange(p.end, dayStartHour: dsh).end);
  final monthKeys = <int>{};
  for (var d = DateTime(first.year, first.month); !d.isAfter(p.end); d = DateTime(d.year, d.month + 1)) {
    monthKeys.add(monthKeyOf(d.year, d.month));
  }
  final raw = await ref.read(statsRepoProvider).load(
        range: range,
        todoFrom: dateKeyOf(p.start),
        todoTo: dateKeyOf(p.end),
        monthKeys: monthKeys,
      );
  final infos = viewBlocksOf(raw.blocks, raw.categories, running: raw.running, nowMs: now.millisecondsSinceEpoch).map((b) => b.info).toList();
  final span = p.span(dsh);

  // 기간별 목표 (08-m5 2절)
  int? target;
  int? wasteLimit;
  ({double target, double result})? goal;
  var fromPlans = false;
  switch (p.kind) {
    case PeriodKind.week:
      final key = dateKeyOf(p.start);
      target = _weekTarget(key, raw.weeks, raw.months, ws);
      wasteLimit = raw.weeks[key]?.wasteLimitMinutes;
      final w = raw.weeks[key];
      if (w?.targetValue != null) goal = (target: w!.targetValue!, result: w.resultValue ?? 0);
    case PeriodKind.month:
      final m = monthOfPeriod(p, weekStart: ws);
      final r = _monthRates(m.year, m.month, infos, raw.weeks, raw.months, ws, dsh);
      final f = raw.goals.where((g) => g.monthKey == monthKeyOf(m.year, m.month) && g.isFocus).firstOrNull;
      if (f?.targetValue != null) goal = (target: f!.targetValue!, result: f.resultValue ?? 0);
      final todos = raw.todos.where((t) => !t.carried).toList();
      final s = summarize(
        blocks: infos,
        span: span,
        previous: infos,
        previousSpan: prev.span(dsh),
        nowMs: now.millisecondsSinceEpoch,
        goal: goal,
        todos: (done: todos.where((t) => t.item.done).length, total: todos.length),
      );
      return _view(ref, p, StatsSummary(
        focus: s.focus,
        waste: s.waste,
        neutral: s.neutral,
        unrecorded: s.unrecorded,
        planFocus: s.planFocus,
        timeRate: r.timeRate,
        wasteRate: r.wasteRate,
        goalRate: s.goalRate,
        execRate: s.execRate,
        autoShare: s.autoShare,
        todoRate: s.todoRate,
        focusDelta: s.focusDelta,
        wasteDelta: s.wasteDelta,
      ), raw, infos, trendPeriods, today, ws, dsh);
    case PeriodKind.day:
    case PeriodKind.custom:
      fromPlans = true;
  }
  final todos = raw.todos.where((t) => !t.carried).toList();
  final summary = summarize(
    blocks: infos,
    span: span,
    previous: infos,
    previousSpan: prev.span(dsh),
    nowMs: now.millisecondsSinceEpoch,
    target: target,
    targetFromPlans: fromPlans,
    wasteLimit: wasteLimit,
    goal: goal,
    todos: (done: todos.where((t) => t.item.done).length, total: todos.length),
  );
  return _view(ref, p, summary, raw, infos, trendPeriods, today, ws, dsh);
});

StatsView _view(Ref ref, StatsPeriod p, StatsSummary summary, StatsRaw raw, List<BlockInfo> infos, List<StatsPeriod> trendPeriods, DateTime today, int ws, int dsh) {
  final span = p.span(dsh);
  final trend = <TrendPoint>[
    for (final t in trendPeriods)
      () {
        final tt = totalsIn(infos, t.span(dsh));
        int? rate;
        String label;
        DateTime anchor;
        if (t.kind == PeriodKind.month) {
          final m = monthOfPeriod(t, weekStart: ws);
          rate = _monthRates(m.year, m.month, infos, raw.weeks, raw.months, ws, dsh).timeRate;
          label = '${m.month}월';
          anchor = DateTime(m.year, m.month);
        } else {
          rate = percent(tt.focus, _weekTarget(dateKeyOf(t.start), raw.weeks, raw.months, ws));
          final w = weekOfMonth(t.start, weekStart: ws);
          label = '${w.month}/${w.index}'; // 키·라벨 (화면은 "N주", 달이 바뀌면 "M월")
          anchor = t.start;
        }
        return TrendPoint(label: label, anchor: anchor, focus: tt.focus, waste: tt.waste, rate: rate);
      }(),
  ];
  final gv = goalVsRecord(infos, span, nowMs: ref.read(clockProvider)().millisecondsSinceEpoch);
  final monthOnly = p.kind == PeriodKind.month ? monthOfPeriod(p, weekStart: ws) : null;

  // 챌린지: 기간에 걸친 달
  final challenges = <ChallengeStat>[];
  for (final c in raw.challenges) {
    final m = monthOfKey(c.monthKey);
    final first = DateTime(m.year, m.month, 1), last = DateTime(m.year, m.month + 1, 0);
    // 월 기간은 그 달만, 그 밖은 걸친 달 (4.1절)
    if (monthOnly != null && (m.year != monthOnly.year || m.month != monthOnly.month)) continue;
    if (last.isBefore(p.start) || first.isAfter(p.end)) continue;
    final checked = raw.checks[c.id] ?? const <int>{};
    final days = elapsedDays(m.year, m.month, today);
    final anchor = streakAnchor(m.year, m.month, today);
    challenges.add(ChallengeStat(
      title: c.title,
      rate: percent(checked.length, days),
      current: anchor == null ? 0 : challengeStreak(checked, anchor, dateKeyOf),
      longest: longestStreak(checked, m.year, m.month, dateKeyOf),
      month: monthOnly == null ? '${m.month}월' : null,
    ));
  }

  // 회고 추세 (F-A08): 추세와 같은 열
  final fb = {for (final f in raw.feedbacks) '${f.scope}:${f.periodKey}': f};
  final reviews = [
    for (var i = 0; i < trendPeriods.length; i++)
      () {
        final t = trendPeriods[i];
        final monthly = t.kind == PeriodKind.month;
        final key = monthly ? 'month:${monthKeyOf(trend[i].anchor.year, trend[i].anchor.month)}' : 'week:${dateKeyOf(t.start)}';
        final f = fb[key];
        return ReviewColumn(label: trend[i].label, anchor: trend[i].anchor, marks: [f?.q1Mark, f?.q2Mark, f?.q3Mark], monthly: monthly);
      }(),
  ];

  return StatsView(
    causes: causeFrequency(infos, span),
    reviews: reviews,
    period: p,
    summary: summary,
    trend: trend,
    distribution: categoryDistribution(infos, span),
    heat: heatmap(infos, span, CategoryType.focus, dayStartHour: dsh, weekStart: ws),
    wasteHeat: heatmap(infos, span, CategoryType.waste, dayStartHour: dsh, weekStart: ws),
    wastePeak: peakWasteHour(infos, span, dayStartHour: dsh),
    goals: gv.rows,
    goalStatus: gv.status,
    challenges: challenges,
    categories: raw.categories,
    peakHour: peakWasteHour(infos.where((b) => b.type == CategoryType.focus).map((b) => BlockInfo(id: b.id, kind: b.kind, type: CategoryType.waste, span: b.span)).toList(), span, dayStartHour: dsh),
  );
}

/// 기간 이름: "12월 1일 (화)", "12월 1주차", "2026년 12월", "12/1 – 12/14".
String periodLabel(StatsPeriod p, int weekStart) {
  switch (p.kind) {
    case PeriodKind.day:
      return formatDateLong(p.start);
    case PeriodKind.week:
      final w = weekOfMonth(p.start, weekStart: weekStart);
      return '${w.month}월 ${w.index}주차';
    case PeriodKind.month:
      final m = monthOfPeriod(p, weekStart: weekStart);
      return '${m.year}년 ${m.month}월';
    case PeriodKind.custom:
      return '${p.start.month}/${p.start.day} – ${p.end.month}/${p.end.day}';
  }
}
