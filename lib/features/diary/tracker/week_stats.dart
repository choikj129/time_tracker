import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/blocks/block_info.dart';
import '../../../core/blocks/totals.dart';
import '../../../core/format.dart';
import '../../../core/time/period.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../widgets/time_views.dart';
import '../diary_state.dart';
import '../week_defaults.dart';

/// 한 주의 시간 통계 (S-04·S-05 공통, 04-m1-weekly 5.15·5.16절).
class WeekStats {
  const WeekStats({
    required this.totals,
    required this.targetFocus,
    required this.wasteLimit,
    this.peakHour,
    this.topWasteName,
    this.topTags = const {},
    this.targetFromMonth = false,
  });

  /// 목표 시간이 월간 Step 5 기본값인지 (07-m4 2절).
  final bool targetFromMonth;

  final Totals totals;
  final int? targetFocus;
  final int? wasteLimit;
  final int? peakHour;
  final String? topWasteName;

  /// 원인 묶음(env/person/emotion) → 가장 많이 쓴 값.
  final Map<String, String> topTags;

  int? get focusRate => percent(totals.focus, targetFocus);
  int? get wasteRate => percent(totals.waste, wasteLimit);
}

final weekStatsProvider = Provider.autoDispose.family<WeekStats, int>((ref, weekKey) {
  final prefs = ref.watch(prefsProvider);
  final cats = ref.watch(categoryMapProvider);
  final rows = ref.watch(weekBlocksProvider(weekKey)).value ?? const <TimeBlock>[];
  final week = ref.watch(weekRowProvider(weekKey)).value;
  final defaults = ref.watch(weekDefaultsProvider(weekKey));
  // 실행 중 타이머도 지금까지 포함 (Weekly 합계와 같은 값, 5.17절).
  final running = ref.watch(runningTimerProvider).value;
  final nowMs = ref.watch(minuteTickProvider).millisecondsSinceEpoch;
  final infos = viewBlocksOf(rows, cats, running: running, nowMs: nowMs).map((b) => b.info).toList();
  final range = weekRange(DateTime(weekKey ~/ 10000, (weekKey ~/ 100) % 100, weekKey % 100), dayStartHour: prefs.dayStartHour);
  final wasteTags = [
    for (final b in infos)
      if (b.kind == BlockKind.actual && b.type == CategoryType.waste && b.span.overlaps(range)) ...b.tags,
  ];
  final topTags = <String, String>{};
  for (final g in const ['env', 'person', 'medium', 'emotion']) {
    final v = mostCommon(wasteTags.where((t) => t.startsWith('$g:')).map((t) => t.substring(g.length + 1)));
    if (v != null) topTags[g] = v;
  }
  final topCat = topWasteCategory(infos, range);
  return WeekStats(
    totals: totalsIn(infos, range),
    targetFocus: defaults.targetMinutes,
    targetFromMonth: defaults.targetFromMonth,
    wasteLimit: week?.wasteLimitMinutes,
    peakHour: peakWasteHour(infos, range, dayStartHour: prefs.dayStartHour),
    topWasteName: topCat == null ? null : cats[topCat]?.name,
    topTags: topTags,
  );
});
