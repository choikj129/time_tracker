import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text.dart';
import '../../../app/widgets/auto_save_field.dart';
import '../../../app/widgets/common.dart';
import '../../../core/blocks/totals.dart';
import '../../../core/format.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../../../core/time/day_boundary.dart';
import '../../../core/time/week_of_month.dart';
import '../diary_state.dart';
import '../monthly/month_state.dart';
import 'week_stats.dart';

/// "18시간" 입력 → 분.
Future<int?> askHours(BuildContext context, String title, int? currentMinutes) async {
  final v = await askText(
    context,
    title: title,
    initial: currentMinutes == null ? null : (currentMinutes / 60).toStringAsFixed(currentMinutes % 60 == 0 ? 0 : 1),
    hint: '시간 (예: 20)',
  );
  if (v == null) return null;
  final h = double.tryParse(v.trim());
  if (h == null || h < 0) return -1; // 지우기
  return (h * 60).round();
}

/// S-04 ⑥ Time tracker (04-m1-weekly 5.15절).
class TrackerPage extends ConsumerWidget {
  const TrackerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekKey = ref.watch(viewWeekKeyProvider);
    final stats = ref.watch(weekStatsProvider(weekKey));
    final r = ref.watch(weekReviewProvider(weekKey)).value;
    final weekRepo = ref.read(weekRepoProvider);
    final weekStartDay = ref.read(prefsProvider).weekStart;
    // 이번 달 방해요소 (F-M06) → "발생 이유" 추천 (05-m2-monthly 2.1절)
    final weekMonth = weekOfMonth(dateFromKey(weekKey), weekStart: weekStartDay);
    final obstacles = [
      for (final a in ref.watch(actionsProvider(monthKeyOf(weekMonth.year, weekMonth.month))).value ?? const <ActionItem>[])
        if (a.kind == 'obstacle') a.body,
    ];

    void save(TimeTrackerReviewsCompanion c) => weekRepo.updateReview(weekKey, c);

    Future<void> setTarget(bool focus) async {
      final m = await askHours(context, focus ? '이번 주 목표 집중 시간' : '이번 주 허용 낭비 시간', focus ? stats.targetFocus : stats.wasteLimit);
      if (m == null) return;
      final v = Value<int?>(m < 0 ? null : m);
      await weekRepo.updateWeek(weekKey, focus ? WeeksCompanion(targetFocusMinutes: v) : WeeksCompanion(wasteLimitMinutes: v), weekStart: weekStartDay);
    }

    Widget field(String label, String? value, TimeTrackerReviewsCompanion Function(String?) make, {String? suggestion, String? hint}) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AutoSaveField(key: ValueKey('$label-$weekKey'), value: value, label: label, hint: hint, onSave: (v) => save(make(v))),
              if (suggestion != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: ActionChip(
                    visualDensity: VisualDensity.compact,
                    label: Text('추천: $suggestion'),
                    onPressed: () {
                      final merged = (value == null || value.trim().isEmpty) ? suggestion : '$value, $suggestion';
                      save(make(merged));
                    },
                  ),
                ),
            ],
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        _HoursCard(
          title: 'Focus hours',
          sub: '목표 달성 분석',
          used: stats.totals.focus,
          target: stats.targetFocus,
          rateLabel: '시간 달성률',
          rate: stats.focusRate,
          targetLabel: stats.targetFromMonth ? '목표 시간 (월간 계획)' : '목표 시간',
          onEditTarget: () => setTarget(true),
          color: AppColors.pen,
        ),
        const SizedBox(height: 8),
        AutoSaveField(
          key: ValueKey('focusNote-$weekKey'),
          value: r?.focusNote,
          label: '사용한 시간에 대해 느낀 점',
          minLines: 2,
          onSave: (v) => save(TimeTrackerReviewsCompanion(focusNote: Value(v))),
        ),
        const SizedBox(height: 14),
        _HoursCard(
          title: 'Waste hours',
          sub: '낭비 시간 분석',
          used: stats.totals.waste,
          target: stats.wasteLimit,
          rateLabel: '시간 낭비율',
          rate: stats.wasteRate,
          targetLabel: '목표(허용) 시간',
          onEditTarget: () => setTarget(false),
          color: AppColors.red,
          warn: (stats.wasteRate ?? 0) > 100,
        ),
        const FieldLabel('원인 분석'),
        field('낭비 시간이 생긴 이유', r?.wasteReason, (v) => TimeTrackerReviewsCompanion(wasteReason: Value(v)), suggestion: obstacles.isEmpty ? null : obstacles.join(', ')),
        field('낭비 시간을 만드는 환경', r?.env, (v) => TimeTrackerReviewsCompanion(env: Value(v)), suggestion: stats.topTags['env']),
        field('유혹이 가장 많은 시간대', r?.peakHour, (v) => TimeTrackerReviewsCompanion(peakHour: Value(v)),
            suggestion: stats.peakHour == null ? null : formatHourWindow(stats.peakHour!)),
        field('낭비 시간을 만드는 사람', r?.person, (v) => TimeTrackerReviewsCompanion(person: Value(v)), suggestion: stats.topTags['person']),
        field('낭비 시간 매개체', r?.medium, (v) => TimeTrackerReviewsCompanion(medium: Value(v)), suggestion: stats.topWasteName ?? stats.topTags['medium']),
        field('낭비 시간을 만드는 감정', r?.emotion, (v) => TimeTrackerReviewsCompanion(emotion: Value(v)), suggestion: stats.topTags['emotion']),
        const FieldLabel('해결 방안'),
        field('환경', r?.fixEnv, (v) => TimeTrackerReviewsCompanion(fixEnv: Value(v))),
        field('시간', r?.fixTime, (v) => TimeTrackerReviewsCompanion(fixTime: Value(v))),
        field('사람', r?.fixPerson, (v) => TimeTrackerReviewsCompanion(fixPerson: Value(v))),
        field('제거 요소', r?.fixRemove, (v) => TimeTrackerReviewsCompanion(fixRemove: Value(v))),
        field('감정', r?.fixEmotion, (v) => TimeTrackerReviewsCompanion(fixEmotion: Value(v))),
        const FieldLabel('다음 주에 적용할 것'),
        AutoSaveField(
          key: ValueKey('next-$weekKey'),
          value: r?.nextWeekApply,
          minLines: 2,
          onSave: (v) => save(TimeTrackerReviewsCompanion(nextWeekApply: Value(v))),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: (r?.nextWeekApply ?? '').trim().isEmpty
                ? null
                : () async {
                    await weekRepo.appendToNextWeekMemo(weekKey, r!.nextWeekApply!, weekStart: weekStartDay);
                    if (context.mounted) showToast(context, '다음 주 Memo에 넣었어요');
                  },
            child: const Text('다음 주 Memo로'),
          ),
        ),
      ],
    );
  }
}

class _HoursCard extends StatelessWidget {
  const _HoursCard({
    required this.title,
    required this.sub,
    required this.used,
    required this.target,
    required this.rateLabel,
    required this.rate,
    required this.targetLabel,
    required this.onEditTarget,
    required this.color,
    this.warn = false,
  });

  final String title;
  final String sub;
  final int used;
  final int? target;
  final String rateLabel;
  final int? rate;
  final String targetLabel;
  final VoidCallback onEditTarget;
  final Color color;
  final bool warn;

  @override
  Widget build(BuildContext context) => PaperCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(title, style: AppText.goalTitle.copyWith(color: color)),
                const SizedBox(width: 8),
                Text(sub, style: AppText.label),
              ],
            ),
            const SizedBox(height: 8),
            _row('사용 시간', formatDurationKo(used), trailing: '자동'),
            InkWell(
              onTap: onEditTarget,
              child: _row(targetLabel, target == null ? '적어 주세요' : formatDurationKo(target!), trailing: '수정'),
            ),
            _row(rateLabel, rate == null ? '–' : '$rate%${warn ? ' ⚠' : ''}', valueColor: warn ? AppColors.red : color),
          ],
        ),
      );

  Widget _row(String k, String v, {String? trailing, Color? valueColor}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(k, style: AppText.body)),
            Text(v, style: AppText.value.copyWith(color: valueColor ?? AppColors.ink)),
            if (trailing != null) ...[const SizedBox(width: 8), Text(trailing, style: AppText.label)],
          ],
        ),
      );
}
