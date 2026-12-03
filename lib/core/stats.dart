/// 통계 계산 (순수 함수). 설계: docs/design/08-m5-stats.md 2절, 07-analytics 지표.
library;

import 'blocks/block_info.dart';
import 'format.dart';
import 'month.dart';
import 'time/period.dart';
import 'time/week_of_month.dart';

enum PeriodKind { day, week, month, custom }

/// 통계 기간: 논리적 날짜 [start]~[end] (둘 다 포함).
class StatsPeriod {
  const StatsPeriod(this.kind, this.start, this.end);

  final PeriodKind kind;
  final DateTime start;
  final DateTime end;

  int get dayCount => end.difference(start).inDays + 1;

  List<DateTime> get dates => [for (var i = 0; i < dayCount; i++) addDays(start, i)];

  Span span(int dayStartHour) => Span(dayRange(start, dayStartHour: dayStartHour).start, dayRange(end, dayStartHour: dayStartHour).end);

  @override
  bool operator ==(Object other) => other is StatsPeriod && other.kind == kind && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(kind, start, end);
}

/// [anchor]가 속한 기간. 월은 그 달에 속한 주들(목요일 규칙).
StatsPeriod periodOf(PeriodKind kind, DateTime anchor, {int weekStart = DateTime.sunday}) {
  final d = DateTime(anchor.year, anchor.month, anchor.day);
  switch (kind) {
    case PeriodKind.day:
    case PeriodKind.custom:
      return StatsPeriod(kind, d, d);
    case PeriodKind.week:
      final s = weekStartOf(d, weekStart: weekStart);
      return StatsPeriod(kind, s, addDays(s, 6));
    case PeriodKind.month:
      final w = weekOfMonth(d, weekStart: weekStart);
      return monthPeriod(w.year, w.month, weekStart: weekStart);
  }
}

StatsPeriod monthPeriod(int year, int month, {int weekStart = DateTime.sunday}) {
  final weeks = weeksOfMonth(year, month, weekStart: weekStart);
  return StatsPeriod(PeriodKind.month, weeks.first, addDays(weeks.last, 6));
}

/// 그 달 (월 기간의 소속 달).
({int year, int month}) monthOfPeriod(StatsPeriod p, {int weekStart = DateTime.sunday}) {
  final w = weekOfMonth(addDays(p.start, 3), weekStart: weekStart);
  return (year: w.year, month: w.month);
}

/// 바로 앞(또는 [n]칸 뒤) 기간.
StatsPeriod shiftPeriod(StatsPeriod p, int n, {int weekStart = DateTime.sunday}) {
  switch (p.kind) {
    case PeriodKind.day:
      final d = addDays(p.start, n);
      return StatsPeriod(p.kind, d, d);
    case PeriodKind.week:
      return StatsPeriod(p.kind, addDays(p.start, 7 * n), addDays(p.end, 7 * n));
    case PeriodKind.month:
      final m = monthOfPeriod(p, weekStart: weekStart);
      final t = DateTime(m.year, m.month + n);
      return monthPeriod(t.year, t.month, weekStart: weekStart);
    case PeriodKind.custom:
      final len = p.dayCount;
      return StatsPeriod(p.kind, addDays(p.start, len * n), addDays(p.end, len * n));
  }
}

class StatsSummary {
  const StatsSummary({
    this.focus = 0,
    this.waste = 0,
    this.neutral = 0,
    this.unrecorded = 0,
    this.planFocus = 0,
    this.timeRate,
    this.wasteRate,
    this.goalRate,
    this.execRate,
    this.autoShare,
    this.todoRate,
    this.focusDelta = 0,
    this.wasteDelta = 0,
  });

  final int focus;
  final int waste;
  final int neutral;
  final int unrecorded;
  final int planFocus;
  final int? timeRate;
  final int? wasteRate;
  final int? goalRate;
  final int? execRate;
  final int? autoShare;
  final int? todoRate;
  final int focusDelta;
  final int wasteDelta;
}

int _min(int ms) => ms ~/ 60000;

/// 요약 (08-m5 2절). [target]이 없으면 기간 목표 집중 합을 목표로.
StatsSummary summarize({
  required List<BlockInfo> blocks,
  required Span span,
  required List<BlockInfo> previous,
  required Span previousSpan,
  required int nowMs,
  int? target,
  bool targetFromPlans = false,
  int? wasteLimit,
  ({double target, double result})? goal,
  ({int done, int total})? todos,
}) {
  var focus = 0, waste = 0, neutral = 0, plan = 0;
  var done = 0, auto = 0, ended = 0;
  for (final b in blocks) {
    final v = b.span.intersect(span);
    if (v == null) continue;
    if (b.kind == BlockKind.plan) {
      if (b.type == CategoryType.focus) plan += v.length;
      if (b.span.end <= nowMs && b.span.start >= span.start && b.span.start < span.end) {
        ended += b.span.length;
        if (b.planStatus == 'done') done += b.span.length;
        if (b.planStatus == 'auto') auto += b.span.length;
      }
      continue;
    }
    switch (b.type) {
      case CategoryType.focus:
        focus += v.length;
      case CategoryType.waste:
        waste += v.length;
      case CategoryType.neutral:
        neutral += v.length;
    }
  }
  var pf = 0, pw = 0;
  for (final b in previous) {
    if (b.kind != BlockKind.actual) continue;
    final v = b.span.intersect(previousSpan);
    if (v == null) continue;
    if (b.type == CategoryType.focus) pf += v.length;
    if (b.type == CategoryType.waste) pw += v.length;
  }
  final elapsedEnd = nowMs < span.end ? nowMs : span.end;
  final elapsed = elapsedEnd > span.start ? elapsedEnd - span.start : 0;
  final recorded = focus + waste + neutral;
  final t = target ?? (targetFromPlans ? _min(plan) : null);
  return StatsSummary(
    focus: _min(focus),
    waste: _min(waste),
    neutral: _min(neutral),
    unrecorded: elapsed > recorded ? _min(elapsed - recorded) : 0,
    planFocus: _min(plan),
    timeRate: percent(_min(focus), t),
    wasteRate: percent(_min(waste), wasteLimit),
    goalRate: goal == null ? null : percent(goal.result, goal.target),
    execRate: percent(done + auto, ended),
    autoShare: percent(auto, done + auto),
    todoRate: todos == null ? null : percent(todos.done, todos.total),
    focusDelta: _min(focus) - _min(pf),
    wasteDelta: _min(waste) - _min(pw),
  );
}

/// 카테고리별 기록 시간(분), 많은 순.
List<({int categoryId, CategoryType type, int minutes})> categoryDistribution(List<BlockInfo> blocks, Span span) {
  final m = <int, (CategoryType, int)>{};
  for (final b in blocks) {
    if (b.kind != BlockKind.actual) continue;
    final v = b.span.intersect(span);
    if (v == null) continue;
    final cur = m[b.categoryId];
    m[b.categoryId] = (b.type, (cur?.$2 ?? 0) + v.length);
  }
  final list = [for (final e in m.entries) (categoryId: e.key, type: e.value.$1, minutes: _min(e.value.$2))];
  list.sort((a, b) => b.minutes.compareTo(a.minutes));
  return list.where((x) => x.minutes > 0).toList();
}

/// 원인 묶음 순서 (block_sheet causeGroups와 같은 키).
const causeGroupOrder = ['env', 'person', 'medium', 'emotion'];

/// 낭비 원인 빈도 (F-A07, 설계 11): 기간과 겹친 낭비 기록의 태그(`묶음:값`)별 횟수·분. 횟수 → 분 → 묶음 순 → 값 순, 상위 [top].
/// 묶음이 없는 태그는 group = 'etc'.
List<({String group, String value, int count, int minutes})> causeFrequency(List<BlockInfo> blocks, Span span, {int top = 5}) {
  final count = <String, int>{}, ms = <String, int>{};
  for (final b in blocks) {
    if (b.kind != BlockKind.actual || b.type != CategoryType.waste) continue;
    final v = b.span.intersect(span);
    if (v == null) continue;
    for (final t in b.tags.toSet()) {
      count[t] = (count[t] ?? 0) + 1;
      ms[t] = (ms[t] ?? 0) + v.length;
    }
  }
  final list = [
    for (final t in count.keys)
      () {
        final i = t.indexOf(':');
        final g = i > 0 && causeGroupOrder.contains(t.substring(0, i)) ? t.substring(0, i) : 'etc';
        return (group: g, value: g == 'etc' ? t : t.substring(i + 1), count: count[t]!, minutes: _min(ms[t]!));
      }(),
  ];
  int order(String g) => g == 'etc' ? causeGroupOrder.length : causeGroupOrder.indexOf(g);
  list.sort((a, b) {
    final c = b.count.compareTo(a.count);
    if (c != 0) return c;
    final m = b.minutes.compareTo(a.minutes);
    if (m != 0) return m;
    final g = order(a.group).compareTo(order(b.group));
    return g != 0 ? g : a.value.compareTo(b.value);
  });
  return list.take(top).toList();
}

/// 시간대 히트맵: [요일 행(주 시작부터 0~6)][하루 시작 기준 시 0~23] 분.
List<List<int>> heatmap(List<BlockInfo> blocks, Span span, CategoryType type, {int dayStartHour = 4, int weekStart = DateTime.sunday}) {
  final grid = List.generate(7, (_) => List<int>.filled(24, 0));
  for (final b in blocks) {
    if (b.kind != BlockKind.actual || b.type != type) continue;
    final v = b.span.intersect(span);
    if (v == null) continue;
    var t = DateTime.fromMillisecondsSinceEpoch(v.start);
    final end = DateTime.fromMillisecondsSinceEpoch(v.end);
    while (t.isBefore(end)) {
      final next = DateTime(t.year, t.month, t.day, t.hour + 1);
      final segEnd = next.isBefore(end) ? next : end;
      // 논리적 날짜의 요일 (하루 시작 전 시각은 전날)
      final logical = t.hour < dayStartHour ? DateTime(t.year, t.month, t.day - 1) : DateTime(t.year, t.month, t.day);
      final row = (logical.weekday - weekStart + 7) % 7;
      final col = (t.hour - dayStartHour + 24) % 24;
      grid[row][col] += segEnd.difference(t).inMinutes;
      t = segEnd;
    }
  }
  return grid;
}

/// 히트맵 단계 0~4 (그 격자의 최댓값 기준).
int heatLevel(int minutes, int max) {
  if (minutes <= 0 || max <= 0) return 0;
  return ((minutes / max) * 4).ceil().clamp(1, 4);
}

class GoalVsRecord {
  const GoalVsRecord({required this.categoryId, required this.plan, required this.actual});

  final int categoryId;
  final int plan;
  final int actual;

  int get diff => actual - plan;
}

/// 목표 vs 기록: 카테고리별(목표가 있는 집중 카테고리), 처리 상태별 목표 시간(분).
/// 처리 비율·차이는 [nowMs]까지 끝난 목표만 (목표 수행률과 같은 기준, 08-m5 4.1절). 기록도 그 목표들이 끝난 시각까지만 비교.
({List<GoalVsRecord> rows, Map<String, int> status}) goalVsRecord(List<BlockInfo> blocks, Span span, {int? nowMs}) {
  final plan = <int, int>{}, actual = <int, int>{};
  final status = <String, int>{'done': 0, 'auto': 0, 'skipped': 0, 'pending': 0};
  final cut = nowMs == null || nowMs > span.end ? span : Span(span.start, nowMs < span.start ? span.start : nowMs);
  for (final b in blocks) {
    if (b.kind == BlockKind.plan && nowMs != null && b.span.end > nowMs) continue;
    final v = b.span.intersect(cut);
    if (v == null) continue;
    if (b.kind == BlockKind.plan) {
      plan[b.categoryId] = (plan[b.categoryId] ?? 0) + v.length;
      final s = b.planStatus ?? 'pending';
      status[s] = (status[s] ?? 0) + _min(v.length);
    } else if (b.type == CategoryType.focus) {
      actual[b.categoryId] = (actual[b.categoryId] ?? 0) + v.length;
    }
  }
  final rows = [
    for (final id in {...plan.keys, ...actual.keys})
      if (plan.containsKey(id)) GoalVsRecord(categoryId: id, plan: _min(plan[id] ?? 0), actual: _min(actual[id] ?? 0)),
  ]..sort((a, b) => b.diff.abs().compareTo(a.diff.abs()));
  return (rows: rows, status: status);
}

/// 그 달 안 가장 긴 연속 체크 일수.
int longestStreak(Set<int> checked, int year, int month, int Function(DateTime) dateKeyOf) {
  var best = 0, run = 0;
  for (var d = 1; d <= daysInMonth(year, month); d++) {
    if (checked.contains(dateKeyOf(DateTime(year, month, d)))) {
      run++;
      if (run > best) best = run;
    } else {
      run = 0;
    }
  }
  return best;
}

/// "+2h", "−30m", "0".
String formatDelta(int minutes) {
  if (minutes == 0) return '±0';
  final sign = minutes > 0 ? '▲' : '▼';
  return '$sign${formatDurationShort(minutes.abs())}';
}
