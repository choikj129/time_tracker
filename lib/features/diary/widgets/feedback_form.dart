import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text.dart';
import '../../../app/widgets/auto_save_field.dart';
import '../../../app/widgets/common.dart';
import '../../../core/format.dart';
import '../../../data/db/app_database.dart';
import 'numeric_goal_sheet.dart';

/// O / △ / X 저장값.
const marks = [('O', 'O'), ('△', 'T'), ('X', 'X')];

/// 피드백 질문 하나: (제목, 질문, 점검 서술 안내, "다음에는?" 안내).
typedef FeedbackQuestion = (String, String, String, String);

/// 피드백 완료 = Q1~Q3 모두 표시.
bool isFeedbackDone(FeedbackEntry? f) => f != null && f.q1Mark != null && f.q2Mark != null && f.q3Mark != null;

/// 결과 수치 (목표값이 있을 때).
class FeedbackNumbers {
  const FeedbackNumbers({required this.target, required this.result, this.unit, required this.onEdit});

  final double target;
  final double result;
  final String? unit;
  final VoidCallback onEdit;

  bool get achieved => result >= target;
}

/// 주간(S-05)·월간(S-10) 피드백 공통 본문 (04-m1-weekly 5.16절, 05-m2-monthly 4.6절).
/// 모양: 설계 13 / 디자인 가이드 6절 v3.4 — 요약 색 칸 → 목표 카드 → 질문 카드(도장) → 자유 노트.
class FeedbackForm extends StatelessWidget {
  const FeedbackForm({
    super.key,
    required this.periodKey,
    required this.guide,
    required this.stats,
    required this.goalLabel,
    required this.goalText,
    required this.emptyGoalText,
    required this.onGoalTap,
    required this.resultLabel,
    required this.numbers,
    required this.feedback,
    required this.previous,
    required this.previousLabel,
    required this.questions,
    required this.onSave,
    this.freeNote = false,
  });

  final int periodKey;
  final String? guide;
  final Widget stats;
  final String goalLabel;
  final String? goalText;
  final String emptyGoalText;
  final VoidCallback onGoalTap;
  final String resultLabel;
  final FeedbackNumbers? numbers;
  final FeedbackEntry? feedback;
  final FeedbackEntry? previous;
  final String previousLabel;
  final List<FeedbackQuestion> questions;
  final ValueChanged<FeedbacksCompanion> onSave;
  final bool freeNote;

  @override
  Widget build(BuildContext context) {
    final f = feedback;
    final n = numbers;
    final bool? achieved = n != null ? n.achieved : f?.achieved;
    final prevNext = [previous?.q1Next, previous?.q2Next, previous?.q3Next];
    final k = periodKey;
    final rate = n == null ? null : percent(n.result, n.target);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (guide != null) Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 8), child: Text(guide!, style: AppText.label)),
        stats,
        const SizedBox(height: 10),
        PaperCard(
          key: const ValueKey('fb-goal-card'),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(goalLabel, style: AppText.label),
              const SizedBox(height: 2),
              GestureDetector(
                onTap: onGoalTap,
                child: Text(goalText ?? emptyGoalText, style: AppText.goalTitle.copyWith(fontSize: 17, color: goalText == null ? AppColors.sub : AppColors.pen)),
              ),
              const SizedBox(height: 8),
              if (n != null) ...[
                InkWell(
                  onTap: n.onEdit,
                  child: Row(
                    children: [
                      Text('${formatNumber(n.result)} / ${formatNumber(n.target)}${n.unit ?? ''}', style: AppText.body.copyWith(fontFeatures: AppText.tabular)),
                      const Spacer(),
                      if (rate != null) Text('목표 달성률 $rate%', style: AppText.body.copyWith(color: AppColors.pen, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 6),
                      Text('입력', style: AppText.label),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    key: const ValueKey('fb-goal-bar'),
                    value: ((rate ?? 0) / 100).clamp(0, 1).toDouble(),
                    minHeight: 5,
                    color: AppColors.pen,
                    backgroundColor: AppColors.rule,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              AutoSaveField(
                key: ValueKey('result-$k'),
                value: f?.result,
                label: resultLabel,
                hint: n != null ? '결과에 대한 설명' : '예: 70% 달성, 자소서 1건 완성',
                minLines: 2,
                onSave: (v) => onSave(FeedbacksCompanion(result: Value(v))),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _Choice(
                      label: '달성',
                      selected: achieved == true,
                      color: AppColors.pen,
                      bg: AppColors.tintBlue,
                      onTap: n != null ? null : () => onSave(const FeedbacksCompanion(achieved: Value(true))),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _Choice(
                      label: '미달성',
                      selected: achieved == false,
                      color: AppColors.red,
                      bg: AppColors.tintPink,
                      onTap: n != null ? null : () => onSave(const FeedbacksCompanion(achieved: Value(false))),
                    ),
                  ),
                ],
              ),
              if (achieved == true) ...[
                const SizedBox(height: 8),
                AutoSaveField(
                  key: ValueKey('success-$k'),
                  value: f?.successPrinciple,
                  label: '왜 달성했나요? 다음에 적용할 성공 원리는?',
                  minLines: 2,
                  onSave: (v) => onSave(FeedbacksCompanion(successPrinciple: Value(v))),
                ),
              ],
              if (achieved == false) ...[
                const SizedBox(height: 8),
                AutoSaveField(
                  key: ValueKey('fail-$k'),
                  value: f?.failCause,
                  label: '왜 못 했나요?',
                  minLines: 2,
                  onSave: (v) => onSave(FeedbacksCompanion(failCause: Value(v))),
                ),
                const SizedBox(height: 8),
                AutoSaveField(
                  key: ValueKey('fix-$k'),
                  value: f?.fixAction,
                  label: '목표를 채울 액션은?',
                  minLines: 2,
                  onSave: (v) => onSave(FeedbacksCompanion(fixAction: Value(v))),
                ),
              ],
            ],
          ),
        ),
        for (var i = 0; i < 3; i++) ...[
          const SizedBox(height: 10),
          PaperCard(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: AppColors.tintBlue, shape: BoxShape.circle),
                      child: Text('Q${i + 1}', style: AppText.label.copyWith(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.pen)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(questions[i].$1, style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
                          Text(questions[i].$2, style: AppText.label),
                        ],
                      ),
                    ),
                    for (final m in marks)
                      Padding(
                        padding: const EdgeInsets.only(left: 5),
                        child: _Stamp(
                          key: ValueKey('stamp-q${i + 1}-${m.$2}'),
                          text: m.$1,
                          mark: m.$2,
                          selected: [f?.q1Mark, f?.q2Mark, f?.q3Mark][i] == m.$2,
                          onTap: () => onSave(switch (i) {
                            0 => FeedbacksCompanion(q1Mark: Value(m.$2)),
                            1 => FeedbacksCompanion(q2Mark: Value(m.$2)),
                            _ => FeedbacksCompanion(q3Mark: Value(m.$2)),
                          }),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                AutoSaveField(
                  key: ValueKey('q${i}r-$k'),
                  value: [f?.q1Reflect, f?.q2Reflect, f?.q3Reflect][i],
                  label: questions[i].$3,
                  onSave: (v) => onSave(switch (i) {
                    0 => FeedbacksCompanion(q1Reflect: Value(v)),
                    1 => FeedbacksCompanion(q2Reflect: Value(v)),
                    _ => FeedbacksCompanion(q3Reflect: Value(v)),
                  }),
                ),
                const SizedBox(height: 8),
                AutoSaveField(
                  key: ValueKey('q${i}n-$k'),
                  value: [f?.q1Next, f?.q2Next, f?.q3Next][i],
                  label: questions[i].$4,
                  onSave: (v) => onSave(switch (i) {
                    0 => FeedbacksCompanion(q1Next: Value(v)),
                    1 => FeedbacksCompanion(q2Next: Value(v)),
                    _ => FeedbacksCompanion(q3Next: Value(v)),
                  }),
                ),
              ],
            ),
          ),
        ],
        if (freeNote) ...[
          const SizedBox(height: 10),
          PaperCard(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: AutoSaveField(
              key: ValueKey('free-$k'),
              value: f?.freeNote,
              label: '자유 노트',
              minLines: 6,
              maxLines: 20,
              onSave: (v) => onSave(FeedbacksCompanion(freeNote: Value(v))),
            ),
          ),
        ],
        const SizedBox(height: 4),
        ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 4),
          title: Text(previousLabel, style: AppText.body.copyWith(color: AppColors.sub)),
          children: [
            if (prevNext.every((v) => v == null)) Text('지난 답변이 없어요', style: AppText.label),
            for (var i = 0; i < 3; i++)
              if (prevNext[i] != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text('Q${i + 1} ${questions[i].$1}', style: AppText.label),
                  subtitle: Text(prevNext[i]!, style: AppText.body),
                ),
          ],
        ),
      ],
    );
  }
}

/// O·△·X 도장 (원, 고르면 O pen · △ pencil · X red 채움).
class _Stamp extends StatelessWidget {
  const _Stamp({super.key, required this.text, required this.mark, required this.selected, required this.onTap});

  final String text;
  final String mark;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fill = switch (mark) {
      'O' => AppColors.pen,
      'T' => AppColors.pencil,
      _ => AppColors.red,
    };
    return Semantics(
      button: true,
      selected: selected,
      label: text,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? fill : null,
            border: selected ? null : Border.all(color: AppColors.rule, width: 1.5),
          ),
          child: ExcludeSemantics(
            child: Text(text, style: AppText.body.copyWith(fontWeight: FontWeight.w700, color: selected ? AppColors.onPen : AppColors.sub)),
          ),
        ),
      ),
    );
  }
}

/// [달성]/[미달성] 두 칸. [onTap]이 없으면(수치로 자동 결정) 누를 수 없음.
class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.selected, required this.color, required this.bg, this.onTap});

  final String label;
  final bool selected;
  final Color color;
  final Color bg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: onTap != null,
        selected: selected,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? bg : AppColors.paper,
              borderRadius: BorderRadius.circular(12),
              border: selected ? Border.all(color: color, width: 1.5) : null,
            ),
            child: Text(label, style: AppText.body.copyWith(fontSize: 13, color: selected ? color : AppColors.sub, fontWeight: selected ? FontWeight.w700 : FontWeight.w400)),
          ),
        ),
      );
}

/// 통계 요약 색 칸 (주간·월간 공통, 디자인 가이드 6절 v3.4): 집중 = tint-blue, 낭비 = tint-pink, 나머지 = card. 한 줄 4칸.
class StatsCard extends StatelessWidget {
  const StatsCard({super.key, required this.items});

  /// (라벨, 값, 색)
  final List<(String, String, Color)> items;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          const gap = 6.0;
          final w = (c.maxWidth - gap * 3) / 4;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final it in items)
                Container(
                  width: w,
                  padding: const EdgeInsets.fromLTRB(8, 7, 6, 7),
                  decoration: BoxDecoration(
                    color: switch (it.$1) {
                      '집중' => AppColors.tintBlue,
                      '낭비' => AppColors.tintPink,
                      _ => AppColors.card,
                    },
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(it.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.label.copyWith(fontSize: 10.5)),
                      const SizedBox(height: 1),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(it.$2, style: AppText.value.copyWith(fontSize: 15, color: it.$3)),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      );
}
