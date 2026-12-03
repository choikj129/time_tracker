import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text.dart';
import '../../../app/widgets/common.dart';
import '../../../core/blocks/block_info.dart';
import '../../../core/blocks/layout.dart';
import '../../../core/blocks/totals.dart';
import '../../../core/format.dart';
import '../../../core/time/day_boundary.dart';
import '../../../core/time/period.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../../../data/repos/daily_feedback_repo.dart';
import '../../timer/timer_widgets.dart';
import '../diary_state.dart';
import '../week_defaults.dart';
import '../monthly/goal_sheet.dart';
import '../monthly/month_state.dart';
import '../widgets/numeric_goal_sheet.dart';
import '../widgets/block_sheet.dart';
import '../widgets/time_views.dart';
import '../widgets/todo_list.dart';

/// S-01 오늘 보기 — ④ Weekly의 하루 확대 (04-m1-weekly 5.2절).
class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key});

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  final _scroll = ScrollController();
  final _timelineKey = GlobalKey();
  DateTime? _scrolledFor;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// 처음 열 때(또는 날짜가 바뀔 때) 현재 시각(오늘이 아니면 09시) 근처로.
  void _autoScroll(DateTime day, int nowMs, int dayStartHour) {
    if (_scrolledFor == day) return;
    _scrolledFor = day;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _timelineKey.currentContext;
      if (ctx == null || !_scroll.hasClients) {
        _scrolledFor = null; // 아직 안 그려졌으면 다음 빌드에서 다시 시도
        return;
      }
      final box = ctx.findRenderObject() as RenderBox?;
      final scrollBox = context.findRenderObject() as RenderBox?;
      if (box == null || scrollBox == null) return;
      final timelineTop = box.localToGlobal(Offset.zero, ancestor: scrollBox).dy + _scroll.offset;
      final range = dayRange(day, dayStartHour: dayStartHour);
      final minute = nowMs >= range.start && nowMs < range.end ? (nowMs - range.start) / 60000 : ((9 - dayStartHour) % 24) * 60.0;
      final target = timelineTop + minute / 60 * DayTimeline.hourHeight - 160;
      _scroll.jumpTo(target.clamp(0, _scroll.position.maxScrollExtent));
    });
  }

  @override
  Widget build(BuildContext context) {
    final nav = ref.watch(diaryNavProvider);
    final day = nav.day;
    final prefs = ref.watch(prefsProvider);
    final today = ref.watch(todayProvider);
    final weekKey = ref.watch(viewWeekKeyProvider);
    final nowMs = ref.watch(minuteTickProvider).millisecondsSinceEpoch;
    final cats = ref.watch(categoryMapProvider);
    final rows = ref.watch(weekBlocksProvider(weekKey)).value ?? const <TimeBlock>[];
    final running = ref.watch(runningTimerProvider).value;
    final blocks = viewBlocksOf(rows, cats, running: running, nowMs: nowMs);
    final range = dayRange(day, dayStartHour: prefs.dayStartHour);
    final totals = totalsIn(blocks.map((b) => b.info), range);
    final filter = ref.watch(todayFilterProvider);
    final weekFocus = ref.watch(weekDefaultsProvider(weekKey)).focus;
    final dayMonth = ref.watch(dayMonthKeyProvider);
    final monthGoals = ref.watch(goalsProvider(dayMonth)).value;
    final focusGoal = monthGoals?.where((g) => g.isFocus).firstOrNull;
    final dayKey = dateKeyOf(day);
    final todos = (ref.watch(weekTodosProvider(weekKey)).value ?? const []).where((t) => t.item.dateKey == dayKey).toList();
    final dailies = ref.watch(weekDailyFeedbacksProvider(weekKey)).value ?? const <DailyFeedback>[];
    final written = isDailyWritten(dailies.where((d) => d.dateKey == dayKey).firstOrNull);
    final autoConfirm = ref.watch(settingsProvider).value?.autoConfirmPlan ?? true;
    final favorites = (ref.watch(categoriesProvider).value ?? const <CategoryEntry>[]).where((c) => c.isFavorite).take(4).toList();

    // 확인 안 한 목표: 그날 시작해 이미 끝난 pending 목표.
    final unconfirmed = rows
        .where((r) => r.kind == 'plan' && r.planStatus == 'pending' && r.endAt <= nowMs && r.startAt >= range.start && r.startAt < range.end)
        .toList();

    _autoScroll(day, nowMs, prefs.dayStartHour);

    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      children: [
        Row(
          children: [
            IconButton(tooltip: '전날', onPressed: () => ref.read(diaryNavProvider.notifier).shiftDay(-1), icon: const Icon(Icons.chevron_left)),
            Expanded(
              child: Text(
                formatDateShort(day) + (day == today ? ' 오늘' : ''),
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(tooltip: '다음 날', onPressed: () => ref.read(diaryNavProvider.notifier).shiftDay(1), icon: const Icon(Icons.chevron_right)),
          ],
        ),
        // 이번 달 집중 목표가 없으면 배너 (05-m2-monthly 4.7절).
        if (monthGoals != null && focusGoal == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PaperCard(
              color: AppColors.note,
              onTap: () => ref.read(diaryNavProvider.notifier).openMonth(DateTime(dayMonth ~/ 100, dayMonth % 100), tab: MonthTab.board),
              child: Row(
                children: [
                  Expanded(child: Text('이번 달 목표 세우기', style: AppText.body.copyWith(fontWeight: FontWeight.w600))),
                  Icon(Icons.chevron_right, color: AppColors.sub),
                ],
              ),
            ),
          ),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (focusGoal != null) ...[
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showMonthGoalSheet(context, focusGoal),
                  child: _FocusGoalRow(goal: focusGoal),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(child: _TotalCell(label: day == today ? '오늘 집중' : '집중', value: formatDurationKo(totals.focus), color: AppColors.tintBlue)),
                  const SizedBox(width: 8),
                  Expanded(child: _TotalCell(label: day == today ? '오늘 낭비' : '낭비', value: formatDurationKo(totals.waste), color: AppColors.tintPink)),
                ],
              ),
            ],
          ),
        ),
        if (weekFocus != null) ...[
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => ref.read(diaryNavProvider.notifier).setTab(DiaryTab.weekly),
            child: Row(
              children: [
                Text('이번 주 집중', style: AppText.label),
                const SizedBox(width: 8),
                Expanded(child: Text(weekFocus, style: AppText.body.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),
        ],
        for (final p in unconfirmed) ...[
          const SizedBox(height: 10),
          _PendingStrip(plan: p, category: cats[p.categoryId]),
        ],
        if (unconfirmed.isNotEmpty && autoConfirm)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('확인하지 않으면 내일 ${prefs.dayStartHour.toString().padLeft(2, '0')}:00에 기록으로 자동 확정돼요', style: AppText.label),
          ),
        FieldLabel(todos.isEmpty ? '할 일' : '할 일 ${todos.where((t) => t.item.done).length}/${todos.where((t) => !t.carried).length}'),
        TodoList(dateKey: dayKey, items: todos),
        const SizedBox(height: 4),
        Row(
          children: [
            Text('타임라인', style: AppText.label.copyWith(color: AppColors.ink, fontWeight: FontWeight.w600)),
            const Spacer(),
            FilterTabs<ViewFilter>(
              values: ViewFilter.values,
              labels: const ['전체', '목표만', '기록만'],
              selected: filter,
              onChanged: (f) => ref.read(todayFilterProvider.notifier).set(f),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DayTimeline(
          key: _timelineKey,
          date: day,
          blocks: blocks,
          filter: filter,
          nowMs: nowMs,
          dayStartHour: prefs.dayStartHour,
          gridMinutes: prefs.gridMinutes,
          onAdd: (span) => showBlockSheet(context, date: day, span: span),
          onEdit: (row) => showBlockSheet(context, date: day, editing: row),
        ),
        const FieldLabel('빠른 시작', trailing: '누르면 바로 기록이 시작돼요'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in favorites)
              ActionChip(
                avatar: CategoryIcon(name: c.name, color: c.color, icon: c.icon, size: 18),
                label: Text(c.name),
                onPressed: () => startTimer(context, ref, categoryId: c.id),
              ),
            ActionChip(label: const Text('더보기'), onPressed: () => showTimerStartSheet(context)),
          ],
        ),
        const SizedBox(height: 16),
        PaperCard(
          onTap: () => ref.read(diaryNavProvider.notifier).setTab(DiaryTab.daily),
          child: Row(
            children: [
              Expanded(child: Text(written ? 'Daily feedback 작성 완료 ✓' : '오늘 피드백 쓰기', style: AppText.body.copyWith(fontWeight: FontWeight.w600))),
              Icon(Icons.chevron_right, color: AppColors.sub),
            ],
          ),
        ),
      ],
    );
  }
}

/// 요약 카드 맨 위: ★ 집중 목표 + 결과/목표값 + 진행 막대 (디자인 가이드 6절).
class _FocusGoalRow extends StatelessWidget {
  const _FocusGoalRow({required this.goal});

  final MonthlyGoal goal;

  @override
  Widget build(BuildContext context) {
    final t = goal.targetValue;
    final r = goal.resultValue ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('이번 달 집중 목표', style: AppText.label),
        const SizedBox(height: 2),
        Row(
          children: [
            Expanded(child: Text(goal.body, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.goalTitle)),
            if (t != null) Text('${formatNumber(r)}/${formatNumber(t)}', style: AppText.value.copyWith(color: AppColors.pen)),
          ],
        ),
        if (t != null && t > 0) ...[
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(value: (r / t).clamp(0, 1).toDouble(), minHeight: 6, color: AppColors.pen, backgroundColor: AppColors.rule),
          ),
        ],
      ],
    );
  }
}

class _TotalCell extends StatelessWidget {
  const _TotalCell({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppText.label),
            const SizedBox(height: 2),
            Text(value, style: AppText.value),
          ],
        ),
      );
}

/// 확인 안 한 목표 띠 (디자인 가이드 6절): note 바탕, [했어요] [못 했어요].
class _PendingStrip extends ConsumerWidget {
  const _PendingStrip({required this.plan, this.category});

  final TimeBlock plan;
  final CategoryEntry? category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(blockRepoProvider);
    final now = ref.read(clockProvider)().millisecondsSinceEpoch;
    final s = DateTime.fromMillisecondsSinceEpoch(plan.startAt);
    final e = DateTime.fromMillisecondsSinceEpoch(plan.endAt);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(color: AppColors.note, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('확인 안 한 목표', style: AppText.label.copyWith(fontSize: 11)),
                Text('${formatClockRange(s, e)} ${plan.title ?? category?.name ?? ''}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          PillButton(label: '했어요', filled: true, dense: true, onPressed: () => repo.markDone(plan.id, now: now)),
          const SizedBox(width: 6),
          PillButton(label: '못 했어요', dense: true, onPressed: () => repo.markSkipped(plan.id, now: now)),
        ],
      ),
    );
  }
}

/// 다른 화면에서 쓰는 블록 유형 판정.
bool isFocusCategory(CategoryEntry? c) => c != null && categoryTypeOf(c.type) == CategoryType.focus;
