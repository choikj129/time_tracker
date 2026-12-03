import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/format.dart';
import '../../../core/time/day_boundary.dart';
import '../../../core/time/period.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../diary_state.dart';
import '../week_defaults.dart';
import '../tracker/week_stats.dart';
import '../widgets/feedback_form.dart';
import '../widgets/numeric_goal_sheet.dart';

export '../widgets/feedback_form.dart' show marks;

/// Q1~Q3 (02-diary-analysis, 주 단위).
const List<FeedbackQuestion> weeklyQuestions = [
  ('시간 계획 점검', '계획한 시간을 썼나요?', '계획 시간이 적절했나요? (시간대, 사용 시간)', '다음 주에는?'),
  ('집중 환경 점검', '확보한 시간에 집중했나요?', '집중 환경을 만들었나요? (체력, 집중도, 감정)', '다음 주에는?'),
  ('방해 요소 점검', '다른 일 하느라 시간을 낭비했나요?', '예상 못 한 일이 있었나요? (외부 요청, 갑작스러운 일정)', '다음 주에는?'),
];

/// 주간 피드백 완료 = Q1~Q3 모두 표시.
bool isWeeklyFeedbackDone(FeedbackEntry? f) => isFeedbackDone(f);

/// S-05 ⑥ Weekly feedback (04-m1-weekly 5.16절).
class WeeklyFeedbackPage extends ConsumerWidget {
  const WeeklyFeedbackPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekKey = ref.watch(viewWeekKeyProvider);
    final prevKey = dateKeyOf(addDays(dateFromKey(weekKey), -7));
    final stats = ref.watch(weekStatsProvider(weekKey));
    final week = ref.watch(weekRowProvider(weekKey)).value;
    final repo = ref.read(weekRepoProvider);

    return FeedbackForm(
      periodKey: weekKey,
      guide: '작심 한달을 위해 한 주를 피드백하여 개선하세요.',
      stats: StatsCard(items: [
        ('집중', formatDurationKo(stats.totals.focus), AppColors.pen),
        ('낭비', formatDurationKo(stats.totals.waste), AppColors.red),
        ('시간 달성률', stats.focusRate == null ? '–' : '${stats.focusRate}%', AppColors.pen),
        ('낭비율', stats.wasteRate == null ? '–' : '${stats.wasteRate}%', AppColors.red),
      ]),
      goalLabel: '이번 주 목표',
      goalText: ref.watch(weekDefaultsProvider(weekKey)).focus,
      emptyGoalText: 'Weekly 페이지에서 이번 주 집중 목표를 적어요',
      onGoalTap: () => ref.read(diaryNavProvider.notifier).setTab(DiaryTab.weekly),
      resultLabel: '이번 주 결과',
      numbers: week?.targetValue == null
          ? null
          : FeedbackNumbers(
              target: week!.targetValue!,
              result: week.resultValue ?? 0,
              unit: week.unit,
              onEdit: () => showWeeklyGoalSheet(context, weekKey: weekKey, week: week, defaultFocus: ref.read(weekDefaultsProvider(weekKey)).focus),
            ),
      feedback: ref.watch(weekFeedbackProvider(weekKey)).value,
      previous: ref.watch(weekFeedbackProvider(prevKey)).value,
      previousLabel: '지난주 "다음 주에는?" 답변 보기',
      questions: weeklyQuestions,
      onSave: (c) => repo.updateFeedback(weekKey, c),
    );
  }
}
