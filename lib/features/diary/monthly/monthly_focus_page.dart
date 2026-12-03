import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text.dart';
import '../../../app/widgets/auto_save_field.dart';
import '../../../app/widgets/common.dart';
import '../../../core/format.dart';
import '../../../core/month.dart';
import '../../../core/time/day_boundary.dart';
import '../../../core/time/period.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../../../data/repos/month_repo.dart';
import '../tracker/tracker_page.dart' show askHours;
import '../widgets/numeric_goal_sheet.dart';
import 'focus_board_page.dart';
import 'goal_sheet.dart';
import '../../notifications/reminder_sheet.dart';
import '../../../services/scheduler.dart';
import 'month_state.dart';

/// S-07 ① Monthly focus — Step 3~6 + SMART + 주간 계획 (05-m2-monthly 4.3절).
class MonthlyFocusPage extends ConsumerStatefulWidget {
  const MonthlyFocusPage({super.key});

  @override
  ConsumerState<MonthlyFocusPage> createState() => _MonthlyFocusPageState();
}

class _MonthlyFocusPageState extends ConsumerState<MonthlyFocusPage> {
  final _steps = List.generate(6, (_) => GlobalKey());

  void _goStep(int i) {
    final ctx = _steps[i].currentContext;
    if (ctx != null) Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 300), alignment: 0.05);
  }

  Widget _stepTitle(int index, String title, {String? trailing, int? next}) => Padding(
        key: _steps[index],
        padding: const EdgeInsets.only(top: 18, bottom: 6),
        child: Row(
          children: [
            Expanded(child: Text(title, style: AppText.body.copyWith(fontWeight: FontWeight.w700))),
            if (trailing != null) Text(trailing, style: AppText.label),
            if (next != null) TextButton(onPressed: () => _goStep(next), child: const Text('다음')),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final mk = ref.watch(viewMonthKeyProvider);
    final m = monthOfKey(mk);
    final prefs = ref.watch(prefsProvider);
    final repo = ref.read(monthRepoProvider);
    final month = ref.watch(monthRowProvider(mk)).value;
    final goals = ref.watch(goalsProvider(mk)).value ?? const <MonthlyGoal>[];
    final board = ref.watch(boardProvider(mk)).value ?? const <FocusBoardItem>[];
    final actions = ref.watch(actionsProvider(mk)).value ?? const <ActionItem>[];
    final plans = {for (final p in ref.watch(weekPlansProvider(mk)).value ?? const <WeekPlanText>[]) p.weekIndex: p.body};
    final focus = goals.where((g) => g.isFocus).firstOrNull;
    final weeks = weeksOfMonth(m.year, m.month, weekStart: prefs.weekStart);
    final slots = MonthRepo.decodeSlots(month?.timeSlots);

    void updateMonth(MonthsCompanion c) => repo.updateMonth(mk, c);

    // SMART 근거 (4.3절)
    final estSum = actions.where((a) => a.kind == 'todo').fold<int>(0, (s, a) => s + (a.estMinutes ?? 0));
    final available = availableMinutes(
      weeklyMinutes: month?.weeklyMinutes,
      dailyMinutes: month?.dailyMinutes,
      weekCount: weeks.length,
      dayCount: daysInMonth(m.year, m.month),
    );
    final notes = smartEvidence(
      hasTarget: focus?.targetValue != null,
      hasDeadline: focus?.deadlineDateKey != null,
      deadlineLabel: focus?.deadlineDateKey == null ? null : formatDateShort(dateFromKey(focus!.deadlineDateKey!)),
      estMinutes: estSum,
      availableMinutes: available,
      parentGoal: month?.smartParentGoal,
      formatMinutes: formatDurationKo,
    );
    final evidence = notes.map((n) => n.text).toList();
    final checks = [month?.smartS, month?.smartM, month?.smartA, month?.smartR, month?.smartT].map((v) => v ?? false).toList();
    final unchecked = [for (var i = 0; i < 5; i++) if (!checks[i]) smartItems[i].$1];

    // F-M12 지난달 피드백 참조 (설계 10)
    final prevFb = ref.watch(monthFeedbackProvider(prevMonthKey(mk))).value;
    final prevLines = [
      for (final (label, v) in [
        ('다음 달 시간 계획', prevFb?.q1Next),
        ('다음 달 환경', prevFb?.q2Next),
        ('방해요소 줄이기', prevFb?.q3Next),
        ('목표를 채울 액션', prevFb?.fixAction),
        ('성공 원칙', prevFb?.successPrinciple),
      ])
        if (v != null && v.trim().isNotEmpty) (label, v.trim()),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      children: [
        if (prevLines.isNotEmpty) ...[
          const SizedBox(height: 8),
          PaperCard(
            color: AppColors.note,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('지난달 피드백 — 다음 달은?', style: AppText.label.copyWith(color: AppColors.ink, fontWeight: FontWeight.w600)),
                for (final (label, v) in prevLines)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text.rich(TextSpan(children: [
                      TextSpan(text: '$label  ', style: AppText.label),
                      TextSpan(text: v, style: AppText.body),
                    ])),
                  ),
              ],
            ),
          ),
        ],
        // ── Step 3 ──
        _stepTitle(0, 'Step 3 나의 목표 5', trailing: '${goals.length}/$maxMonthlyGoals', next: 1),
        Text('Focus board 중 가장 중요한 목표 5가지. ☆를 눌러 집중 목표 하나를 정해요.', style: AppText.label),
        Row(
          children: [
            TextButton(onPressed: goals.length >= maxMonthlyGoals ? null : () => _pickFromBoard(mk, board, goals), child: const Text('Focus board에서 고르기')),
            TextButton(
              onPressed: goals.length >= maxMonthlyGoals
                  ? null
                  : () async {
                      final v = await askText(context, title: '목표 직접 입력', maxLength: 60);
                      if (v != null && v.trim().isNotEmpty) await repo.addGoal(mk, v);
                    },
              child: const Text('직접 입력'),
            ),
          ],
        ),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: (from, to) {
            final ids = goals.map((g) => g.id).toList();
            ids.insert(to, ids.removeAt(from));
            repo.reorderGoals(ids);
          },
          children: [
            for (var i = 0; i < goals.length; i++)
              ReorderableDelayedDragStartListener(
                key: ValueKey(goals[i].id),
                index: i,
                child: Dismissible(
                  key: ValueKey('g-${goals[i].id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(color: AppColors.tintPink, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), child: const Text('삭제')),
                  confirmDismiss: (_) => confirm(
                    context,
                    title: '"${goals[i].body}"을 지울까요?',
                    message: goals[i].isFocus ? '집중 목표의 수치·기한·결과도 함께 지워지고, 1위 목표가 집중 목표가 돼요.' : null,
                    ok: '삭제',
                  ),
                  onDismissed: (_) => repo.deleteGoal(goals[i].id),
                  child: Material(
                    color: AppColors.paper,
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Text('${goals[i].rank}.', style: AppText.body),
                      minLeadingWidth: 16,
                      title: Text(goals[i].body, style: AppText.body.copyWith(fontWeight: goals[i].isFocus ? FontWeight.w700 : FontWeight.w400)),
                      trailing: IconButton(
                        tooltip: '집중 목표로',
                        icon: Icon(goals[i].isFocus ? Icons.star_rounded : Icons.star_outline_rounded, color: goals[i].isFocus ? AppColors.pen : AppColors.sub),
                        onPressed: () => repo.setFocus(mk, goals[i].id),
                      ),
                      onTap: () async {
                        final v = await askText(context, title: '목표 고치기', initial: goals[i].body, maxLength: 60);
                        if (v != null && v.trim().isNotEmpty) await repo.editGoalText(goals[i].id, v);
                      },
                    ),
                  ),
                ),
              ),
          ],
        ),

        // ── Step 4 ──
        _stepTitle(1, 'Step 4 집중 목표', next: 2),
        PaperCard(
          onTap: focus == null ? null : () => showMonthGoalSheet(context, focus),
          child: focus == null
              ? Text('Step 3에서 ☆를 눌러 집중 목표를 정해요', style: AppText.label)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('★ ${focus.body}', style: AppText.goalTitle),
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (focus.targetValue != null) '목표값 ${formatNumber(focus.targetValue!)}${focus.unit ?? ''} · 결과 ${formatNumber(focus.resultValue ?? 0)}',
                        if (focus.deadlineDateKey != null) '기한 ${formatDateShort(dateFromKey(focus.deadlineDateKey!))}',
                        if (focus.targetValue == null && focus.deadlineDateKey == null) '수치 목표·기한을 적어요',
                      ].join(' · '),
                      style: AppText.label.copyWith(color: AppColors.pen),
                    ),
                  ],
                ),
        ),

        // ── Step 5 ──
        _stepTitle(2, 'Step 5 시간 계획', next: 3),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final s in timeSlots)
              FilterChip(
                label: Text(s.$1 == 'other' && (month?.timeSlotCustom ?? '').isNotEmpty ? '기타(${month!.timeSlotCustom})' : s.$2),
                selected: slots.contains(s.$1),
                showCheckmark: false,
                onSelected: (on) async {
                  if (s.$1 == 'other' && on) {
                    final v = await askText(context, title: '기타 시간대', initial: month?.timeSlotCustom, maxLength: 20);
                    if (v == null) return;
                    updateMonth(MonthsCompanion(timeSlotCustom: Value(v.trim().isEmpty ? null : v.trim())));
                  }
                  await repo.toggleTimeSlot(mk, s.$1, on);
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
        AutoSaveField(key: ValueKey('place-$mk'), value: month?.place, label: '장소', onSave: (v) => updateMonth(MonthsCompanion(place: Value(v)))),
        _row('시간', month?.planStartMinute == null ? '정해요' : '${_hm(month!.planStartMinute!)} ~ ${_hm(month.planEndMinute ?? month.planStartMinute!)}', () => _pickPlanTime(mk, month)),
        _row('매일', month?.dailyMinutes == null ? '– 시간' : formatDurationKo(month!.dailyMinutes!), () async {
          final v = await askHours(context, '매일 몇 시간?', month?.dailyMinutes);
          if (v != null) updateMonth(MonthsCompanion(dailyMinutes: Value(v < 0 ? null : v)));
        }),
        _row('일주일', month?.weeklyMinutes == null ? '– 시간' : formatDurationKo(month!.weeklyMinutes!), () async {
          final v = await askHours(context, '일주일 몇 시간?', month?.weeklyMinutes);
          if (v != null) updateMonth(MonthsCompanion(weeklyMinutes: Value(v < 0 ? null : v)));
        }),
        if (month?.planStartMinute != null)
          Builder(builder: (_) {
            final r = (ref.watch(remindersProvider).value ?? const <Reminder>[]).where((x) => x.type == 'time_plan' && x.targetId == null).firstOrNull;
            return SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text('🔔 이 시간에 알림', style: AppText.body),
              subtitle: Text('매일 ${_hm(month!.planStartMinute!)} "집중 목표 시간이에요" · 모든 달 공통 스위치', style: AppText.label),
              value: r?.enabled ?? false,
              onChanged: (v) async {
                final reminders = ref.read(reminderRepoProvider);
                await reminders.seedDefaults();
                final cur = (await reminders.all()).where((x) => x.type == 'time_plan' && x.targetId == null).firstOrNull;
                if (cur == null) {
                  await reminders.add(type: 'time_plan', page: 'monthly_focus', rule: const {}, enabled: v);
                } else {
                  await reminders.update(cur.id, enabled: v);
                }
                ref.read(schedulerProvider).schedule();
              },
            );
          }),

        // ── Step 6 ──
        _stepTitle(3, 'Step 6 실천 계획', next: 4),
        _ActionList(monthKey: mk, kind: 'todo', title: '해야 할 것', items: actions.where((a) => a.kind == 'todo').toList()),
        _ActionList(monthKey: mk, kind: 'obstacle', title: '방해요소', items: actions.where((a) => a.kind == 'obstacle').toList()),

        // ── SMART ──
        _stepTitle(4, '최종 SMART 목표', next: 5),
        AutoSaveField(
          key: ValueKey('smart-$mk'),
          value: month?.smartText,
          hint: '예: 12/31까지 자소서 10개 제출해 하반기 공채 지원',
          minLines: 2,
          onSave: (v) => updateMonth(MonthsCompanion(smartText: Value(v))),
        ),
        for (var i = 0; i < 5; i++)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            value: checks[i],
            activeColor: AppColors.pen,
            title: Text('${smartItems[i].$2} — ${smartItems[i].$3}', style: AppText.body),
            subtitle: evidence[i] == null ? null : Text(evidence[i]!, style: AppText.label.copyWith(color: notes[i].warn ? AppColors.red : AppColors.pen)),
            secondary: IconButton(tooltip: '도움말', icon: const Icon(Icons.info_outline, size: 20), onPressed: () => showSmartHelp(context, evidence)),
            onChanged: (v) => updateMonth(switch (i) {
              0 => MonthsCompanion(smartS: Value(v ?? false)),
              1 => MonthsCompanion(smartM: Value(v ?? false)),
              2 => MonthsCompanion(smartA: Value(v ?? false)),
              3 => MonthsCompanion(smartR: Value(v ?? false)),
              _ => MonthsCompanion(smartT: Value(v ?? false)),
            }),
          ),
        AutoSaveField(
          key: ValueKey('parent-$mk'),
          value: month?.smartParentGoal,
          label: '상위 목표 (선택)',
          hint: '예: 취업',
          onSave: (v) => updateMonth(MonthsCompanion(smartParentGoal: Value(v))),
        ),
        if (unchecked.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('체크하지 않은 항목: ${unchecked.join(', ')}', style: AppText.label),
          ),

        // ── 주간 계획 ──
        _stepTitle(5, '주간 계획'),
        for (var i = 0; i < weeks.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AutoSaveField(
              key: ValueKey('plan-$mk-$i'),
              value: plans[i + 1],
              label: '${i + 1}주 (${weeks[i].month}/${weeks[i].day}~${addDays(weeks[i], 6).month}/${addDays(weeks[i], 6).day})',
              onSave: (v) => repo.setWeekPlan(mk, i + 1, v),
            ),
          ),
      ],
    );
  }

  static String _hm(int minute) => '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';

  Widget _row(String k, String v, VoidCallback onTap) => ListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text(k, style: AppText.body),
        trailing: Text(v, style: AppText.body.copyWith(color: AppColors.sub)),
        onTap: onTap,
      );

  Future<void> _pickPlanTime(int mk, Month? month) async {
    final s = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: (month?.planStartMinute ?? 360) ~/ 60, minute: (month?.planStartMinute ?? 360) % 60),
      helpText: '시작 시각',
    );
    if (s == null || !mounted) return;
    final e = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: (month?.planEndMinute ?? 480) ~/ 60, minute: (month?.planEndMinute ?? 480) % 60),
      helpText: '끝 시각',
    );
    if (e == null) return;
    await ref.read(monthRepoProvider).updateMonth(
          mk,
          MonthsCompanion(planStartMinute: Value(s.hour * 60 + s.minute), planEndMinute: Value(e.hour * 60 + e.minute)),
        );
  }

  Future<void> _pickFromBoard(int mk, List<FocusBoardItem> board, List<MonthlyGoal> goals) async {
    final chosenSources = goals.map((g) => g.sourceItemId).whereType<int>().toSet();
    final chosenTexts = goals.map((g) => g.body.trim()).toSet();
    final candidates = board.where((b) => !chosenSources.contains(b.id) && !chosenTexts.contains(b.body.trim())).toList();
    if (candidates.isEmpty) {
      showToast(context, 'Focus board에 고를 항목이 없어요');
      return;
    }
    final left = maxMonthlyGoals - goals.length;
    final picked = await showAppSheet<List<FocusBoardItem>>(context, (_) => _BoardPicker(items: candidates, max: left));
    if (picked == null) return;
    for (final p in picked) {
      await ref.read(monthRepoProvider).addGoal(mk, p.body, sourceItemId: p.id);
    }
  }
}

/// Focus board에서 고르기 (체크 시트, 남은 칸만큼).
class _BoardPicker extends StatefulWidget {
  const _BoardPicker({required this.items, required this.max});

  final List<FocusBoardItem> items;
  final int max;

  @override
  State<_BoardPicker> createState() => _BoardPickerState();
}

class _BoardPickerState extends State<_BoardPicker> {
  final _picked = <FocusBoardItem>[];

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('목표 고르기 (${_picked.length}/${widget.max})', style: AppText.sheetTitle),
          for (final it in widget.items)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _picked.contains(it),
              title: Text(it.body, style: AppText.body),
              subtitle: it.quadrant == null ? null : Text(quadrantLabel(it.quadrant)!, style: AppText.label),
              onChanged: (v) => setState(() {
                if (v == true && _picked.length < widget.max) {
                  _picked.add(it);
                } else {
                  _picked.remove(it);
                }
              }),
            ),
          SheetActions(primary: '고르기', onPrimary: _picked.isEmpty ? null : () => Navigator.of(context).pop(_picked)),
        ],
      );
}

/// Step 6 목록: 해야 할 것(예상 소요시간) / 방해요소.
class _ActionList extends ConsumerWidget {
  const _ActionList({required this.monthKey, required this.kind, required this.title, required this.items});

  final int monthKey;
  final String kind;
  final String title;
  final List<ActionItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(monthRepoProvider);
    final isTodo = kind == 'todo';

    /// 반환: (바꿀지, 값). 취소하면 바꾸지 않음, 지우기(-1)는 null (4.8절).
    Future<(bool, int?)> askEst(int? current) async {
      final m = await askHours(context, '예상 소요시간 (시간, 30분 단위)', current);
      if (m == null) return (false, current);
      return (true, m < 0 ? null : roundTo30(m));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(title, style: AppText.label.copyWith(color: AppColors.ink, fontWeight: FontWeight.w600)),
            const Spacer(),
            TextButton(
              onPressed: () async {
                final v = await askText(context, title: title, maxLength: 60);
                if (v == null || v.trim().isEmpty || !context.mounted) return;
                final est = isTodo ? (await askEst(null)).$2 : null;
                await repo.addAction(monthKey, kind, v, estMinutes: est);
              },
              child: const Text('+ 추가'),
            ),
          ],
        ),
        for (final a in items)
          Dismissible(
            key: ValueKey('a-${a.id}'),
            direction: DismissDirection.endToStart,
            background: Container(color: AppColors.tintPink),
            onDismissed: (_) => repo.deleteAction(a.id),
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(a.body, style: AppText.body),
              trailing: isTodo ? Text(a.estMinutes == null ? '시간 –' : formatDurationKo(a.estMinutes!), style: AppText.label) : null,
              onTap: () async {
                final v = await askText(context, title: title, initial: a.body, maxLength: 60);
                if (v == null || v.trim().isEmpty || !context.mounted) return;
                final est = isTodo ? (await askEst(a.estMinutes)).$2 : null;
                await repo.editAction(a.id, v, estMinutes: est);
              },
            ),
          ),
      ],
    );
  }
}
