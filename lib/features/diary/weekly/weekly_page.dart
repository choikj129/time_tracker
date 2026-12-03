import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text.dart';
import '../../../app/widgets/auto_save_field.dart';
import '../../../app/widgets/common.dart';
import '../../../core/blocks/layout.dart';
import '../../../core/format.dart';
import '../../../core/time/day_boundary.dart';
import '../../../core/time/period.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../diary_state.dart';
import '../week_defaults.dart';
import '../widgets/block_sheet.dart';
import '../widgets/numeric_goal_sheet.dart';
import '../widgets/time_views.dart';
import '../widgets/todo_list.dart';

/// S-02 ④ Weekly (04-m1-weekly 5.8절).
class WeeklyPage extends ConsumerStatefulWidget {
  const WeeklyPage({super.key});

  @override
  ConsumerState<WeeklyPage> createState() => _WeeklyPageState();
}

class _WeeklyPageState extends ConsumerState<WeeklyPage> {
  bool _todosOpen = false;

  /// F-W08 지난주 목표 복사 (설계 10).
  Future<void> _copyPrevWeek(DateTime weekStart) async {
    final repo = ref.read(blockRepoProvider);
    final dayStartHour = ref.read(prefsProvider).dayStartHour;
    final n = await repo.prevWeekPlanCount(weekStart, dayStartHour: dayStartHour);
    if (!mounted) return;
    if (n == 0) {
      showToast(context, '지난주에 복사할 목표가 없어요');
      return;
    }
    final ok = await confirm(context, title: '지난주 목표 $n개를 이번 주로 복사할까요?', message: '겹치는 시간은 건너뛰어요. 반복 목표는 이미 이어서 생겨요.', ok: '복사');
    if (!ok || !mounted) return;
    final r = await repo.copyPlansFromPrevWeek(weekStart, dayStartHour: dayStartHour, now: ref.read(clockProvider)().millisecondsSinceEpoch);
    if (!mounted) return;
    showToast(context, r.created == 0 ? '모두 겹쳐서 복사하지 않았어요' : '목표 ${r.created}개를 복사했어요${r.skipped > 0 ? ' (겹친 ${r.skipped}개는 건너뜀)' : ''}');
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(prefsProvider);
    final weekStart = ref.watch(viewWeekStartProvider);
    final weekKey = ref.watch(viewWeekKeyProvider);
    final today = ref.watch(todayProvider);
    final nowMs = ref.watch(minuteTickProvider).millisecondsSinceEpoch;
    final cats = ref.watch(categoryMapProvider);
    final rows = ref.watch(weekBlocksProvider(weekKey)).value ?? const <TimeBlock>[];
    final running = ref.watch(runningTimerProvider).value;
    final blocks = viewBlocksOf(rows, cats, running: running, nowMs: nowMs);
    final week = ref.watch(weekRowProvider(weekKey)).value;
    final defaults = ref.watch(weekDefaultsProvider(weekKey));
    final todos = ref.watch(weekTodosProvider(weekKey)).value ?? const [];
    final filter = ref.watch(weeklyFilterProvider);
    final dates = weekDates(weekStart);
    final weekRepo = ref.read(weekRepoProvider);
    final weekStartDay = prefs.weekStart;

    final goalLine = week?.targetValue == null
        ? null
        : '${formatNumber(week!.resultValue ?? 0)} / ${formatNumber(week.targetValue!)}${week.unit ?? ''}'
            '${percent(week.resultValue ?? 0, week.targetValue) == null ? '' : ' · ${percent(week.resultValue ?? 0, week.targetValue)}%'}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        PaperCard(
          onTap: () => showWeeklyGoalSheet(context, weekKey: weekKey, week: week, defaultFocus: defaults.focus),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('이번 주 집중 (Weekly focus)', style: AppText.label),
                    const SizedBox(height: 2),
                    Text(defaults.focus ?? '이번 주 집중 목표를 적어요', style: AppText.goalTitle.copyWith(color: defaults.focus == null ? AppColors.sub : AppColors.pen)),
                    if (defaults.focusFromPlan) Text('월간 주간 계획에서 — 눌러서 이번 주 목표로 저장', style: AppText.label),
                    if (goalLine != null) Text(goalLine, style: AppText.label.copyWith(color: AppColors.pen)),
                  ],
                ),
              ),
              Icon(Icons.edit_outlined, size: 18, color: AppColors.sub),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // 공통 자동 저장 칸: 화면을 떠날 때도 저장 (5.17절).
        AutoSaveField(
          key: ValueKey('memo-$weekKey'),
          value: week?.memo,
          label: 'Memo',
          hint: '이번 주 메모',
          onSave: (v) => weekRepo.updateWeek(weekKey, WeeksCompanion(memo: Value(v)), weekStart: weekStartDay),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => setState(() => _todosOpen = !_todosOpen),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Text('요일별 할 일', style: AppText.label.copyWith(color: AppColors.ink, fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (final d in dates)
                        Builder(builder: (_) {
                          final list = todos.where((t) => t.item.dateKey == dateKeyOf(d) && !t.carried);
                          final done = list.where((t) => t.item.done).length;
                          return Column(
                            children: [
                              Text(weekdayNames[d.weekday - 1], style: AppText.label.copyWith(fontSize: 10)),
                              Text(list.isEmpty ? '-' : '$done/${list.length}', style: AppText.timeTick),
                            ],
                          );
                        }),
                    ],
                  ),
                ),
                Icon(_todosOpen ? Icons.expand_less : Icons.expand_more, color: AppColors.sub),
              ],
            ),
          ),
        ),
        if (_todosOpen)
          for (final d in dates) ...[
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(formatDateShort(d), style: AppText.label.copyWith(color: d == today ? AppColors.pen : AppColors.ink, fontWeight: FontWeight.w600)),
            ),
            TodoList(dateKey: dateKeyOf(d), items: todos.where((t) => t.item.dateKey == dateKeyOf(d)).toList(), dense: true),
          ],
        Row(
          children: [
            Text('타임테이블', style: AppText.label.copyWith(color: AppColors.ink, fontWeight: FontWeight.w600)),
            IconButton(
              tooltip: '지난주 목표 복사',
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.content_copy, size: 18, color: AppColors.sub),
              onPressed: () => _copyPrevWeek(weekStart),
            ),
            const Spacer(),
            FilterTabs<ViewFilter>(
              values: ViewFilter.values,
              labels: const ['전체', '목표만', '기록만'],
              selected: filter,
              onChanged: (f) => ref.read(weeklyFilterProvider.notifier).set(f),
            ),
          ],
        ),
        const SizedBox(height: 6),
        WeekGrid(
          nowMs: nowMs,
          weekStart: weekStart,
          today: today,
          blocks: blocks,
          filter: filter,
          dayStartHour: prefs.dayStartHour,
          gridMinutes: prefs.gridMinutes,
          onAdd: (date, span) => showBlockSheet(context, date: date, span: span),
          onEdit: (row) => showBlockSheet(
            context,
            date: logicalDateOf(DateTime.fromMillisecondsSinceEpoch(row.startAt), dayStartHour: prefs.dayStartHour),
            editing: row,
          ),
          onDayTap: (d) => ref.read(diaryNavProvider.notifier).selectDay(d, tab: DiaryTab.today),
        ),
      ],
    );
  }
}

/// 주의 범위 (다른 화면용).
Span weekSpanOf(DateTime weekStart, int dayStartHour) => weekRange(weekStart, dayStartHour: dayStartHour);
