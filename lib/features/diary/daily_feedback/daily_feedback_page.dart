import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text.dart';
import '../../../app/widgets/auto_save_field.dart';
import '../../../app/widgets/common.dart';
import '../../../core/format.dart';
import '../../../core/time/day_boundary.dart';
import '../../../core/time/period.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../../../data/repos/daily_feedback_repo.dart';
import '../diary_state.dart';

/// S-03 ⑤ Daily feedback (04-m1-weekly 5.14절).
class DailyFeedbackPage extends ConsumerStatefulWidget {
  const DailyFeedbackPage({super.key});

  @override
  ConsumerState<DailyFeedbackPage> createState() => _DailyFeedbackPageState();
}

class _DailyFeedbackPageState extends ConsumerState<DailyFeedbackPage> {
  final _open = <int>{};

  /// 저장 전이라도 지금 칸에 적힌 "적용할 것" (F-D03 버튼용).
  final _applyDraft = <int, String>{};

  @override
  Widget build(BuildContext context) {
    final weekStart = ref.watch(viewWeekStartProvider);
    final weekKey = ref.watch(viewWeekKeyProvider);
    final today = ref.watch(todayProvider);
    final week = ref.watch(weekRowProvider(weekKey)).value;
    final list =
        ref.watch(weekDailyFeedbacksProvider(weekKey)).value ??
        const <DailyFeedback>[];
    final byKey = {for (final d in list) d.dateKey: d};
    // 자동 저장은 화면이 닫힐 때도 불리므로 ref를 미리 풀어 둔다.
    final repo = ref.read(dailyFeedbackRepoProvider);
    final weekRepo = ref.read(weekRepoProvider);
    final weekStartDay = ref.read(prefsProvider).weekStart;
    final todoRepo = ref.read(todoRepoProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        AutoSaveField(
          key: ValueKey('free-$weekKey'),
          value: week?.freeMemo,
          label: '주간 자유 메모',
          hint: '이번 주 전체에 대한 메모',
          minLines: 2,
          filled: true,
          onSave: (v) => weekRepo.updateWeek(
            weekKey,
            WeeksCompanion(freeMemo: Value(v)),
            weekStart: weekStartDay,
          ),
        ),
        const SizedBox(height: 12),
        for (final d in weekDates(weekStart))
          Builder(
            builder: (_) {
              final key = dateKeyOf(d);
              final f = byKey[key];
              final isToday = d == today;
              final future = d.isAfter(today);
              final open = isToday || _open.contains(key);
              final written = isDailyWritten(f);
              // 작성 점 3개 (설계 13): 보고 느낀 것 · 적용할 것 · 감사한 일
              final filledDots = [
                f?.observed,
                f?.apply,
                f?.gratitude,
              ].map((v) => v != null && v.trim().isNotEmpty).toList();
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Opacity(
                  opacity: future ? .45 : 1,
                  child: PaperCard(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: future || isToday
                              ? null
                              : () => setState(
                                  () =>
                                      open ? _open.remove(key) : _open.add(key),
                                ),
                          child: Row(
                            children: [
                              Text(
                                formatDateShort(d),
                                style: AppText.body.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: future ? AppColors.sub : AppColors.ink,
                                ),
                              ),
                              if (isToday)
                                Container(
                                  margin: const EdgeInsets.only(left: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.tintBlue,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '오늘',
                                    style: AppText.label.copyWith(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.pen,
                                    ),
                                  ),
                                ),
                              const Spacer(),
                              if (!future)
                                Semantics(
                                  label: written
                                      ? '작성 ${filledDots.where((x) => x).length}/3'
                                      : '미작성',
                                  child: Row(
                                    key: ValueKey('dots-$key'),
                                    children: [
                                      for (final on in filledDots)
                                        Container(
                                          width: 7,
                                          height: 7,
                                          margin: const EdgeInsets.only(
                                            left: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: on ? AppColors.pen : null,
                                            border: on
                                                ? null
                                                : Border.all(
                                                    color: AppColors.soft,
                                                    width: 1.2,
                                                  ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (open && !future) ...[
                          const SizedBox(height: 10),
                          AutoSaveField(
                            key: ValueKey('o-$key'),
                            value: f?.observed,
                            label: '보고 느낀 것',
                            icon: '👀',
                            onSave: (v) => repo.update(
                              key,
                              DailyFeedbacksCompanion(observed: Value(v)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          AutoSaveField(
                            key: ValueKey('a-$key'),
                            value: f?.apply,
                            label: '적용할 것',
                            icon: '✅',
                            onSave: (v) => repo.update(
                              key,
                              DailyFeedbacksCompanion(apply: Value(v)),
                            ),
                            onChanged: (v) =>
                                setState(() => _applyDraft[key] = v),
                          ),
                          Builder(
                            builder: (context) {
                              final apply = _applyDraft[key] ?? f?.apply ?? '';
                              return Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: apply.trim().isEmpty
                                      ? null
                                      : () async {
                                          // F-D03: 적용할 것 → 다음 날 할 일 (설계 10)
                                          final r = await todoRepo.addLines(
                                            dateKeyOf(addDays(d, 1)),
                                            apply,
                                          );
                                          if (!context.mounted) return;
                                          showToast(
                                            context,
                                            r.added == 0
                                                ? '이미 내일 할 일에 있어요'
                                                : '내일 할 일에 ${r.added}개 넣었어요',
                                          );
                                        },
                                  child: const Text('내일 할 일로'),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          AutoSaveField(
                            key: ValueKey('g-$key'),
                            value: f?.gratitude,
                            label: '감사한 일',
                            icon: '🙏',
                            onSave: (v) => repo.update(
                              key,
                              DailyFeedbacksCompanion(gratitude: Value(v)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
