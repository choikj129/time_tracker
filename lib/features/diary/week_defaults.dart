import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/autofill.dart';
import '../../core/time/day_boundary.dart';
import '../../core/time/week_of_month.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import 'diary_state.dart';
import 'monthly/month_state.dart';

/// 그 주에 실제로 쓰는 Weekly focus·목표 집중 시간 (설계 07-m4 2절).
class WeekDefaults {
  const WeekDefaults({this.focus, this.focusFromPlan = false, this.targetMinutes, this.targetFromMonth = false});

  final String? focus;

  /// 월간 주간 계획에서 온 값(아직 그 주에 저장 안 함).
  final bool focusFromPlan;
  final int? targetMinutes;

  /// 월간 Step 5에서 온 값.
  final bool targetFromMonth;
}

final weekDefaultsProvider = Provider.autoDispose.family<WeekDefaults, int>((ref, weekKey) {
  final week = ref.watch(weekRowProvider(weekKey)).value;
  final w = weekOfMonth(dateFromKey(weekKey), weekStart: ref.watch(prefsProvider).weekStart);
  final mk = monthKeyOf(w.year, w.month);
  final plans = ref.watch(weekPlansProvider(mk)).value ?? const <WeekPlanText>[];
  final plan = plans.where((p) => p.weekIndex == w.index).firstOrNull?.body;
  final month = ref.watch(monthRowProvider(mk)).value;
  final monthTarget = defaultWeeklyTarget(weeklyMinutes: month?.weeklyMinutes, dailyMinutes: month?.dailyMinutes);
  final ownFocus = week?.weeklyFocus;
  final ownTarget = week?.targetFocusMinutes;
  return WeekDefaults(
    focus: ownFocus ?? plan,
    focusFromPlan: ownFocus == null && plan != null,
    targetMinutes: ownTarget ?? monthTarget,
    targetFromMonth: ownTarget == null && monthTarget != null,
  );
});
