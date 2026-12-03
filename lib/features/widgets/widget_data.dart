import '../../core/autofill.dart';
import '../../core/blocks/block_info.dart';
import '../../core/blocks/totals.dart';
import '../../core/format.dart';
import '../../core/month.dart';
import '../../core/time/day_boundary.dart';
import '../../core/time/period.dart';
import '../../core/time/week_of_month.dart';
import '../../data/db/app_database.dart';
import '../../data/repos/block_repo.dart';
import '../../data/repos/widget_repo.dart';
import '../diary/widgets/time_views.dart';

/// 홈 화면 위젯 데이터 (설계 09-m6 1절).

class WidgetBlock {
  const WidgetBlock({required this.day, required this.from, required this.to, required this.color, required this.plan, required this.type, this.label = ''});

  /// 요일 열 0~6.
  final int day;

  /// 하루 안 위치 0~1.
  final double from;
  final double to;
  final int color;
  final bool plan;
  final CategoryType type;

  /// 제목 또는 카테고리 이름 (앱 Weekly와 같음, 설계 22 1절).
  final String label;
}

/// 같은 날 기록과 겹치는 목표인가 — 겹치면 목표 이름은 쓰지 않는다 (설계 22 1·3절).
bool planCoveredByRecord(WidgetBlock b, Iterable<WidgetBlock> all) =>
    b.plan && all.any((o) => !o.plan && o.day == b.day && o.from < b.to && b.from < o.to);

class WeeklyWidgetData {
  const WeeklyWidgetData({
    required this.title,
    required this.focus,
    required this.rate,
    required this.dates,
    required this.blocks,
    required this.focusMinutes,
    required this.wasteMinutes,
    required this.todayIndex,
    required this.nowFraction,
    required this.dayStartHour,
  });

  final String title;
  final String? focus;
  final int? rate;
  final List<DateTime> dates;
  final List<WidgetBlock> blocks;
  final List<int> focusMinutes;
  final List<int> wasteMinutes;
  final int? todayIndex;
  final double? nowFraction;
  final int dayStartHour;
}

class MonthlyWidgetData {
  const MonthlyWidgetData({
    required this.year,
    required this.month,
    required this.goal,
    required this.rate,
    required this.grid,
    required this.levels,
    required this.memo,
    required this.events,
    required this.today,
    required this.weekStart,
  });

  final int year;
  final int month;

  /// "★ 자소서 10개 4/10".
  final String? goal;
  final int? rate;

  /// 6줄 × 7칸 날짜 (줄이 모자라면 null).
  final List<List<DateTime?>> grid;
  final Map<int, int> levels;
  final Set<int> memo;
  final Map<int, String> events;
  final DateTime today;
  final int weekStart;
}

/// DB → 위젯 데이터. [now] 기준 이번 주·이번 달(오늘이 속한 주의 달).
Future<(WeeklyWidgetData, MonthlyWidgetData)> loadWidgetData(AppDatabase db, DateTime now) async {
  final repo = WidgetRepo(db);
  final s = await repo.settings();
  final dsh = s.dayStartHour, ws = s.weekStart;
  final today = logicalDateOf(now, dayStartHour: dsh);
  final weekStart = weekStartOf(today, weekStart: ws);
  final wk = weekOfMonth(today, weekStart: ws);
  final mk = monthKeyOf(wk.year, wk.month);
  final grid = monthGrid(wk.year, wk.month, weekStart: ws);
  final first = grid.first.first.isBefore(weekStart) ? grid.first.first : weekStart;
  final lastDay = addDays(weekStart, 6).isAfter(grid.last.last) ? addDays(weekStart, 6) : grid.last.last;
  final range = Span(dayRange(first, dayStartHour: dsh).start, dayRange(lastDay, dayStartHour: dsh).end);

  final cats = await repo.categories();
  final rows = await BlockRepo(db).inRange(range);
  final running = await repo.running();
  final views = viewBlocksOf(rows, cats, running: running, nowMs: now.millisecondsSinceEpoch);
  final infos = views.map((v) => v.info).toList();

  // ── 주간 ──
  final dates = weekDates(weekStart);
  final blocks = <WidgetBlock>[];
  for (var i = 0; i < 7; i++) {
    final day = dayRange(dates[i], dayStartHour: dsh);
    for (final v in views) {
      final part = v.info.span.intersect(day);
      if (part == null) continue;
      blocks.add(WidgetBlock(
        day: i,
        from: (part.start - day.start) / day.length,
        to: (part.end - day.start) / day.length,
        color: v.category?.color ?? 0xFFA9ADA6,
        plan: v.info.kind == BlockKind.plan,
        type: v.info.type,
        label: v.label,
      ));
    }
  }
  final totals = [for (final d in dates) totalsIn(infos, dayRange(d, dayStartHour: dsh))];
  final week = await repo.week(dateKeyOf(weekStart));
  final plan = await repo.weekPlan(mk, wk.index);
  final month = await repo.month(mk);
  final target = week?.targetFocusMinutes ?? defaultWeeklyTarget(weeklyMinutes: month?.weeklyMinutes, dailyMinutes: month?.dailyMinutes);
  final weekFocus = totals.fold<int>(0, (a, t) => a + t.focus);
  final todayIndex = dates.indexOf(today);
  final todayRange = dayRange(today, dayStartHour: dsh);
  final weekly = WeeklyWidgetData(
    title: '${wk.month}월 ${wk.index}주차',
    focus: week?.weeklyFocus ?? plan,
    rate: percent(weekFocus, target),
    dates: dates,
    blocks: blocks,
    focusMinutes: totals.map((t) => t.focus).toList(),
    wasteMinutes: totals.map((t) => t.waste).toList(),
    todayIndex: todayIndex < 0 ? null : todayIndex,
    nowFraction: todayIndex < 0 ? null : (now.millisecondsSinceEpoch - todayRange.start) / todayRange.length,
    dayStartHour: dsh,
  );

  // ── 월간 ──
  final goal = await repo.focusGoal(mk);
  final weeksRows = await repo.weeks([for (final x in weeksOfMonth(wk.year, wk.month, weekStart: ws)) dateKeyOf(x)]);
  final per = <(int, int, int?, int?)>[
    for (final x in weeksOfMonth(wk.year, wk.month, weekStart: ws))
      () {
        final t = totalsIn(infos, weekRange(x, dayStartHour: dsh));
        final w = weeksRows[dateKeyOf(x)];
        return (t.focus, t.waste, w?.targetFocusMinutes ?? defaultWeeklyTarget(weeklyMinutes: month?.weeklyMinutes, dailyMinutes: month?.dailyMinutes), w?.wasteLimitMinutes);
      }(),
  ];
  final sums = monthRateSums(per);
  final notes = await repo.notes(dateKeyOf(grid.first.first), dateKeyOf(grid.last.last));
  final levels = <int, int>{};
  for (final r in grid) {
    for (final d in r) {
      levels[dateKeyOf(d)] = focusLevel(totalsIn(infos, dayRange(d, dayStartHour: dsh)).focus);
    }
  }
  final events = <int, String>{};
  for (final n in notes.where((n) => n.kind == 'event')) {
    events.putIfAbsent(n.dateKey, () => n.body.length > 4 ? n.body.substring(0, 4) : n.body);
  }
  String? goalLine;
  if (goal != null) {
    goalLine = goal.targetValue == null ? '★ ${goal.body}' : '★ ${goal.body} ${_num(goal.resultValue ?? 0)}/${_num(goal.targetValue!)}';
  }
  final monthly = MonthlyWidgetData(
    year: wk.year,
    month: wk.month,
    goal: goalLine,
    rate: sums.hasTarget ? percent(sums.focusForRate, sums.target) : null,
    grid: [for (var i = 0; i < 6; i++) i < grid.length ? grid[i].cast<DateTime?>() : List<DateTime?>.filled(7, null)],
    levels: levels,
    memo: {for (final n in notes.where((n) => n.kind == 'memo')) n.dateKey},
    events: events,
    today: today,
    weekStart: ws,
  );
  return (weekly, monthly);
}

String _num(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

/// 위젯 칸 날짜 문자열 (쉼표 구분 yyyymmdd, 빈 칸 = 빈 문자열) — Kotlin이 읽는다.
String encodeDates(Iterable<DateTime?> dates) => dates.map((d) => d == null ? '' : '${dateKeyOf(d)}').join(',');

/// F-WG07 오늘 타임라인 위젯 데이터 (설계 22 3절) — 주간 위젯이 계산한 오늘 블록을 그대로 쓴다.
class TodayTimelineData {
  const TodayTimelineData({
    required this.title,
    required this.date,
    required this.blocks,
    required this.focusMinutes,
    required this.wasteMinutes,
    required this.nowFraction,
    required this.dayStartHour,
  });

  final String title;
  final DateTime date;

  /// 오늘 블록 (`day`는 0으로 맞춤, 위치 0~1).
  final List<WidgetBlock> blocks;
  final int focusMinutes;
  final int wasteMinutes;
  final double? nowFraction;
  final int dayStartHour;

  /// 주간 데이터에서 오늘만. 오늘이 이번 주에 없으면(있을 수 없지만) null.
  static TodayTimelineData? fromWeekly(WeeklyWidgetData w) {
    final i = w.todayIndex;
    if (i == null) return null;
    final d = w.dates[i];
    return TodayTimelineData(
      title: '${d.month}월 ${d.day}일 (${weekdayNames[d.weekday - 1]})',
      date: d,
      blocks: [
        for (final b in w.blocks.where((b) => b.day == i))
          WidgetBlock(day: 0, from: b.from, to: b.to, color: b.color, plan: b.plan, type: b.type, label: b.label),
      ],
      focusMinutes: w.focusMinutes[i],
      wasteMinutes: w.wasteMinutes[i],
      nowFraction: w.nowFraction,
      dayStartHour: w.dayStartHour,
    );
  }
}
