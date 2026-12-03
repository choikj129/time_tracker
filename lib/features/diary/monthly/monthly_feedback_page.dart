import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/format.dart';
import '../../../core/month.dart';
import '../../../core/time/day_boundary.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../diary_state.dart';
import '../widgets/feedback_form.dart';
import 'goal_sheet.dart';
import 'month_state.dart';

/// Q1~Q3 (02-diary-analysis ②, 월 단위).
const List<FeedbackQuestion> monthlyQuestions = [
  ('시간 계획 점검', '계획한 시간을 썼나요?', '계획 시간이 적절했나요? (시간대, 사용 시간)', '다음 달 시간 계획은?'),
  ('집중 환경 점검', '확보한 시간에 집중했나요?', '집중 환경을 만들었나요? (체력, 집중도, 감정)', '다음 달 환경은?'),
  ('방해 요소 점검', '다른 일 하느라 시간을 낭비했나요?', '예상 못 한 일이 있었나요? (외부 요청, 갑작스러운 일정)', '다음 달 방해요소를 줄일 방법은?'),
];

/// S-10 ② Monthly feedback (05-m2-monthly 4.6절).
class MonthlyFeedbackPage extends ConsumerWidget {
  const MonthlyFeedbackPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mk = ref.watch(viewMonthKeyProvider);
    final m = monthOfKey(mk);
    final prevKey = monthKeyOf(DateTime(m.year, m.month - 1).year, DateTime(m.year, m.month - 1).month);
    final stats = ref.watch(monthStatsProvider(mk));
    final goals = ref.watch(goalsProvider(mk)).value ?? const <MonthlyGoal>[];
    final focus = goals.where((g) => g.isFocus).firstOrNull;
    final repo = ref.read(weekRepoProvider);

    return FeedbackForm(
      periodKey: mk,
      guide: null,
      stats: StatsCard(items: [
        ('집중', formatDurationKo(stats.focus), AppColors.pen),
        ('낭비', formatDurationKo(stats.waste), AppColors.red),
        ('시간 달성률', stats.focusRate == null ? '–' : '${stats.focusRate}%', AppColors.pen),
        ('낭비율', stats.wasteRate == null ? '–' : '${stats.wasteRate}%', AppColors.red),
        ('챌린지', stats.challengeRate == null ? '–' : '${stats.challengeRate}%', AppColors.pen),
      ]),
      goalLabel: '이번 달 목표',
      goalText: focus == null ? null : '★ ${focus.body}',
      emptyGoalText: 'Monthly focus에서 집중 목표를 정해요',
      onGoalTap: () => ref.read(diaryNavProvider.notifier).setMonthTab(MonthTab.focus),
      resultLabel: '이번 달 결과',
      numbers: focus?.targetValue == null
          ? null
          : FeedbackNumbers(
              target: focus!.targetValue!,
              result: focus.resultValue ?? 0,
              unit: focus.unit,
              onEdit: () => showMonthGoalSheet(context, focus),
            ),
      feedback: ref.watch(monthFeedbackProvider(mk)).value,
      previous: ref.watch(monthFeedbackProvider(prevKey)).value,
      previousLabel: '지난달 "다음 달은?" 답변 보기',
      questions: monthlyQuestions,
      freeNote: true,
      onSave: (c) => repo.updateFeedback(mk, c, scope: 'month'),
    );
  }
}
