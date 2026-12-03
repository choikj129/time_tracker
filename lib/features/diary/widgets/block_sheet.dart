import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_shape.dart';
import '../../../app/theme/app_text.dart';
import '../../../app/widgets/common.dart';
import '../../../core/blocks/block_info.dart';
import '../../../core/format.dart';
import '../../../core/recurrence.dart';
import '../../../core/time/day_boundary.dart';
import '../../../core/time/period.dart';
import '../../../core/time/week_of_month.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../../../data/repos/block_repo.dart';
import '../../../core/notify/rules.dart';
import '../../../services/scheduler.dart';
import '../../categories/category_edit_sheet.dart';
import '../../notifications/reminder_sheet.dart';

/// 낭비 원인 묶음 (02-data-model 9절 tags 형식).
const causeGroups = {'env': '환경', 'person': '사람', 'medium': '매개체', 'emotion': '감정'};

/// 직접 고른 시각을 기록 단위의 가장 가까운 값으로 (04-m1 5.18절, 결정 2026-12-01). 24:00은 00:00.
TimeOfDay snapTimeOfDay(TimeOfDay t, int gridMinutes) {
  if (gridMinutes <= 1) return t;
  final m = t.hour * 60 + t.minute;
  final snapped = ((m + gridMinutes ~/ 2) ~/ gridMinutes) * gridMinutes % (24 * 60);
  return TimeOfDay(hour: snapped ~/ 60, minute: snapped % 60);
}

/// 끝 시각이 시작보다 이르면 다음 날로 (24시간 이하, 5.17절).
/// 시계상 같은 시각이면 [start]를 돌려줘 거절하게 한다.
DateTime endAfter(DateTime start, DateTime end) {
  if (end.hour == start.hour && end.minute == start.minute) return start;
  if (end.isAfter(start)) {
    return end.difference(start) > const Duration(hours: 24) ? DateTime(end.year, end.month, end.day - 1, end.hour, end.minute) : end;
  }
  final next = DateTime(end.year, end.month, end.day + 1, end.hour, end.minute);
  return next.isAfter(start) ? next : start;
}

/// 반복 선택.
class RepeatChoice {
  const RepeatChoice(this.rule, {this.weekdayMask = 0, this.until});

  final RepeatRule rule;
  final int weekdayMask;
  final DateTime? until;

  String get label {
    final base = switch (rule) {
      RepeatRule.daily => '매일',
      RepeatRule.weekdays => '평일',
      RepeatRule.weekly => [for (var d = 1; d <= 7; d++) if (weekdayMask & weekdayBit(d) != 0) weekdayNames[d - 1]].join('·'),
    };
    return until == null ? base : '$base, ${until!.month}/${until!.day}까지';
  }
}

/// P-02 입력/편집 시트 (04-m1-weekly 5.4절).
/// [date] = 논리적 날짜(시각 선택의 기준), [span] = 추가할 구간, [editing] = 고칠 블록.
Future<void> showBlockSheet(BuildContext context, {required DateTime date, Span? span, TimeBlock? editing}) =>
    showAppSheet<void>(context, (_) => _BlockSheet(date: date, span: span ?? Span(editing!.startAt, editing.endAt), editing: editing));

class _BlockSheet extends ConsumerStatefulWidget {
  const _BlockSheet({required this.date, required this.span, this.editing});

  final DateTime date;
  final Span span;
  final TimeBlock? editing;

  @override
  ConsumerState<_BlockSheet> createState() => _BlockSheetState();
}

class _BlockSheetState extends ConsumerState<_BlockSheet> {
  int? _categoryId;
  late String _kind;
  String? _title;
  String? _note;
  late List<String> _tags;
  RepeatChoice? _repeat;

  /// 목표 알림 (06-m3 5절). null = 아직 손대지 않음(카테고리 기본 알림을 따름).
  BlockAlarm? _alarm;
  late DateTime _start;
  late DateTime _end;
  bool _more = false;
  Map<int, int> _lastUsed = const {};
  List<String> _usedTags = const [];
  List<String> _obstacles = const [];

  TimeBlock? get _editing => widget.editing;
  bool get _isEdit => _editing != null;

  @override
  void initState() {
    super.initState();
    final e = _editing;
    _categoryId = e?.categoryId;
    _kind = e?.kind ?? (ref.read(settingsProvider).value?.lastEntryKind ?? 'plan');
    _title = e?.title;
    _note = e?.note;
    _tags = decodeTags(e?.tags).toList();
    _start = DateTime.fromMillisecondsSinceEpoch(widget.span.start);
    _end = DateTime.fromMillisecondsSinceEpoch(widget.span.end);
    _more = e != null && (e.title != null || e.note != null);
    final blocks = ref.read(blockRepoProvider);
    ref.read(categoryRepoProvider).lastUsed().then((v) => mounted ? setState(() => _lastUsed = v) : null);
    if (e != null) {
      ref.read(reminderRepoProvider).byTarget('block', e.id).then((r) {
        if (mounted && r != null) setState(() => _savedAlarm = BlockAlarm.fromRule(decodeRule(r.rule)));
      });
    }
    blocks.usedTags().then((v) => mounted ? setState(() => _usedTags = [..._usedTags, ...v.where((t) => !_usedTags.contains(t))]) : null);
    // 이번 달 방해요소(F-M06)를 원인 후보로 (05-m2-monthly 2.1절): 아직 어느 묶음에도 안 쓴 값만 묶음마다 보여 준다.
    final w = weekOfMonth(widget.date, weekStart: ref.read(prefsProvider).weekStart);
    ref.read(monthRepoProvider).obstacles(monthKeyOf(w.year, w.month)).then((list) {
      if (!mounted || list.isEmpty) return;
      setState(() => _obstacles = list);
    });
  }

  CategoryEntry? get _category => _categoryId == null ? null : ref.read(categoryMapProvider)[_categoryId];

  CategoryType? get _type => _category == null ? null : categoryTypeOf(_category!.type);

  /// 집중이 아니면 기록 고정.
  String get _effectiveKind => _type == CategoryType.focus ? _kind : 'actual';

  int get _now => ref.read(clockProvider)().millisecondsSinceEpoch;

  Span get _span => Span(_start.millisecondsSinceEpoch, _end.millisecondsSinceEpoch);

  // ── 시간 ──

  DateTime _onLogicalDay(TimeOfDay t) {
    final dayStart = ref.read(prefsProvider).dayStartHour;
    final d = widget.date;
    // 하루 시작 이전 시각(예: 01:00)은 다음 달력 날짜.
    return DateTime(d.year, d.month, d.day + (t.hour < dayStart ? 1 : 0), t.hour, t.minute);
  }

  Future<void> _pickTimes() async {
    final s = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_start), helpText: '시작 시각');
    if (s == null || !mounted) return;
    final e = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_end), helpText: '끝 시각');
    if (e == null || !mounted) return;
    // 직접 입력도 기록 단위에 맞춤 (5.18절)
    final grid = ref.read(prefsProvider).gridMinutes;
    final s2 = snapTimeOfDay(s, grid), e2 = snapTimeOfDay(e, grid);
    final start = _onLogicalDay(s2);
    // 끝 ≤ 시작이면 다음 날 (하루 경계를 넘는 블록, 24시간 이하, 5.17절).
    final end = endAfter(start, _onLogicalDay(e2));
    if (end == start) {
      showToast(context, '끝 시각은 시작과 달라야 해요');
      return;
    }
    if (s2 != s || e2 != e) showToast(context, '기록 단위(${_gridLabel(grid)})에 맞췄어요');
    setState(() {
      _start = start;
      _end = end;
    });
  }

  String _gridLabel(int grid) => grid % 60 == 0 ? '${grid ~/ 60}시간' : '$grid분';

  // ── 저장·삭제 ──

  Future<void> _save() async {
    final cat = _category;
    if (cat == null) return;
    final repo = ref.read(blockRepoProvider);
    final kind = _effectiveKind;
    final draft = BlockDraft(kind: kind, categoryId: cat.id, span: _span, title: _title, note: _note, tags: kind == 'actual' && _type == CategoryType.waste ? _tags : const []);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    void toast(String m) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)));

    if (!_isEdit && kind == 'plan' && _repeat != null) {
      if (await repo.firstOccurrenceConflicts(draft)) {
        if (!mounted) return;
        final go = await confirm(context, title: '이 시간에 이미 목표가 있어요', message: '겹치는 날은 건너뛰고 만들까요?', ok: '건너뛰고 만들기');
        if (!go) return;
      }
      final r = await repo.createRecurring(
        draft,
        rule: _repeat!.rule,
        weekdayMask: _repeat!.weekdayMask,
        until: _repeat!.until,
        dayStartHour: ref.read(prefsProvider).dayStartHour,
        now: _now,
      );
      if (r.created == 0) {
        toast('겹쳐서 만들지 않았어요');
        return;
      }
      await ref.read(settingsRepoProvider).setLastEntryKind(_kind);
      nav.pop();
      toast(r.skipped == 0 ? '목표 ${r.created}개를 적었어요' : '목표 ${r.created}개를 적었어요 (겹친 ${r.skipped}개는 건너뜀)');
      return;
    } else {
      final conflicts = await repo.conflicts(kind, _span, excludeId: _editing?.id);
      var mode = OverlapMode.overwrite;
      if (conflicts.isNotEmpty) {
        if (!mounted) return;
        final choice = await askChoice<OverlapMode?>(
          context,
          title: '이 시간에 이미 ${kind == 'plan' ? '목표' : '기록'}가 있어요',
          message: '덮어쓰면 겹친 부분이 지워져요.',
          choices: [('취소', null), ('빈 시간만 채우기', OverlapMode.fillGaps), ('덮어쓰기', OverlapMode.overwrite)],
        );
        if (choice == null) return;
        mode = choice;
      }
      if (_isEdit) {
        final ok = await repo.updateBlock(_editing!.id, draft, mode: mode, now: _now);
        if (!ok) {
          toast('빈 시간이 없어서 바꾸지 않았어요');
          return;
        }
        await _saveAlarm([_editing!.id], kind);
      } else {
        final ids = await repo.insert(draft, mode: mode, now: _now);
        if (ids.isEmpty) {
          toast('빈 시간이 없어서 적지 않았어요');
          return;
        }
        await _saveAlarm(ids, kind);
      }
    }
    if (_type == CategoryType.focus) await ref.read(settingsRepoProvider).setLastEntryKind(_kind);
    nav.pop();
    toast(_isEdit ? '저장했어요' : (kind == 'plan' ? '목표로 적었어요' : '기록했어요'));
  }

  /// 직접 고른 알림만 블록별로 저장 (기록으로 바꾸면 지움).
  Future<void> _saveAlarm(List<int> ids, String kind) async {
    final reminders = ref.read(reminderRepoProvider);
    for (final id in ids) {
      if (kind != 'plan') {
        await reminders.setForTarget('block', 'tracker', id, null);
      } else if (_alarm != null) {
        await reminders.setForTarget('block', 'tracker', id, _alarm!.toRule());
      }
    }
    ref.read(schedulerProvider).schedule();
  }

  /// 지금 적용될 알림: 직접 고른 것 > 이 블록에 저장된 것 > 카테고리 기본.
  BlockAlarm get _currentAlarm => _alarm ?? _savedAlarm ?? BlockAlarm.fromRule(decodeRule(_category?.defaultAlarm));
  BlockAlarm? _savedAlarm;

  Future<void> _editAlarm() async {
    final a = await showBlockAlarmSheet(context, _currentAlarm);
    if (a != null) setState(() => _alarm = a);
  }

  Future<void> _delete() async {
    final e = _editing!;
    final repo = ref.read(blockRepoProvider);
    final nav = Navigator.of(context);
    if (e.recurrenceId != null) {
      final choice = await askChoice<String?>(
        context,
        title: '반복 목표를 지울까요?',
        choices: [('취소', null), ('이후 반복 모두', 'all'), ('이 블록만', 'one')],
      );
      if (choice == null) return;
      if (choice == 'all') {
        await repo.deleteRecurringFrom(e.id, dayStartHour: ref.read(prefsProvider).dayStartHour);
      } else {
        await repo.delete(e.id);
      }
    } else {
      if (!await confirm(context, title: '지울까요?', ok: '삭제')) return;
      await repo.delete(e.id);
    }
    nav.pop();
  }

  Future<void> _split() async {
    final e = _editing!;
    final grid = ref.read(prefsProvider).gridMinutes;
    final mid = snapDown(DateTime.fromMillisecondsSinceEpoch(e.startAt + (e.endAt - e.startAt) ~/ 2), grid);
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(mid), helpText: '나눌 시각');
    if (picked == null || !mounted) return;
    final t = snapTimeOfDay(picked, grid); // 5.18절
    // 블록 시작보다 이르면 다음 날 같은 시각 (경계를 넘는 블록, 5.17절).
    var atTime = _onLogicalDay(t);
    if (atTime.millisecondsSinceEpoch <= e.startAt) atTime = DateTime(atTime.year, atTime.month, atTime.day + 1, t.hour, t.minute);
    final at = atTime.millisecondsSinceEpoch;
    final nav = Navigator.of(context);
    final ok = await ref.read(blockRepoProvider).split(e.id, at, now: _now);
    if (!mounted) return;
    if (!ok) {
      showToast(context, '블록 안의 시각을 골라 주세요');
      return;
    }
    nav.pop();
  }

  Future<void> _confirmPlan(String action) async {
    final e = _editing!;
    final repo = ref.read(blockRepoProvider);
    final nav = Navigator.of(context);
    switch (action) {
      case 'done':
        await repo.markDone(e.id, now: _now);
      case 'skipped':
        await repo.markSkipped(e.id, now: _now);
      default:
        await repo.undoConfirm(e.id, now: _now);
    }
    nav.pop();
  }

  // ── 추가 칩 ──

  Future<void> _editTitle() async {
    final v = await askText(context, title: '이름', initial: _title, hint: '예: 자소서 신규 문항', maxLength: 40);
    if (v != null) setState(() => _title = v.trim().isEmpty ? null : v.trim());
  }

  Future<void> _editNote() async {
    final v = await askText(context, title: '메모', initial: _note, maxLines: 4);
    if (v != null) setState(() => _note = v.trim().isEmpty ? null : v.trim());
  }

  Future<void> _editRepeat() async {
    final r = await showAppSheet<RepeatChoice?>(context, (_) => _RepeatSheet(initial: _repeat, date: widget.date));
    if (r != null) setState(() => _repeat = r.rule == RepeatRule.weekly && r.weekdayMask == 0 ? null : r);
  }

  Future<void> _addTag(String group) async {
    final v = await askText(context, title: '${causeGroups[group]} 추가', maxLength: 20);
    if (v == null || v.trim().isEmpty) return;
    final tag = '$group:${v.trim()}';
    setState(() {
      if (!_usedTags.contains(tag)) _usedTags = [..._usedTags, tag];
      if (!_tags.contains(tag)) _tags.add(tag);
    });
  }

  // ── 화면 ──

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryEntry>[];
    final type = _type;
    final mins = _span.length ~/ 60000;
    final now = _now;
    final e = _editing;
    final pastPlan = e != null && e.kind == 'plan' && e.endAt <= now;

    final sorted = [...cats]..sort((a, b) {
        final t = a.type.compareTo(b.type) == 0 ? 0 : _typeRank(a.type).compareTo(_typeRank(b.type));
        if (t != 0) return t;
        return (_lastUsed[b.id] ?? 0).compareTo(_lastUsed[a.id] ?? 0);
      });
    // 편집 중인 블록의 카테고리가 보관됐어도 보이게.
    final current = _category;
    if (current != null && !sorted.any((c) => c.id == current.id)) sorted.insert(0, current);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: _pickTimes,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(formatClockRange(_start, _end), style: AppText.sheetTitle),
              const SizedBox(width: 8),
              Text(formatDurationKo(mins), style: AppText.label),
              const Spacer(),
              Icon(Icons.edit_outlined, size: 16, color: AppColors.sub),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(_isEdit ? '무엇을 했나요?' : '무엇을 할까요?', style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        if (sorted.isEmpty)
          Text('카테고리가 없어요. 아래에서 새로 만들어요.', style: AppText.label)
        else
          // 종류별 묶음: 집중 / 낭비 / 일반 (실기기 피드백 2026-12-02, TC-BS-21)
          for (final (key, label, color) in [('focus', '집중', AppColors.pen), ('waste', '낭비', AppColors.red), ('neutral', '일반', AppColors.soft)])
            if (sorted.any((c) => c.type == key)) ...[
              Padding(
                key: ValueKey('cat-group-$key'),
                padding: const EdgeInsets.only(top: 4, bottom: 6),
                child: _legend(color, label),
              ),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.15,
                children: [
                  for (final c in sorted.where((c) => c.type == key))
                    CategorySticker.of(
                      c,
                      selected: c.id == _categoryId,
                      onTap: () => setState(() => _categoryId = c.id),
                      onLongPress: () => showCategoryEditSheet(context, editing: c),
                    ),
                ],
              ),
              const SizedBox(height: 6),
            ],
        const SizedBox(height: 2),
        Row(
          children: [
            const Spacer(),
            GestureDetector(
              onTap: () async {
                final id = await showCategoryEditSheet(context);
                if (id != null && mounted) setState(() => _categoryId = id);
              },
              child: Text('+ 새 카테고리', style: AppText.label.copyWith(color: AppColors.ink, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        if (type == CategoryType.focus) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _ToolButton(plan: true, selected: _kind == 'plan', onTap: () => setState(() => _kind = 'plan'))),
              const SizedBox(width: 10),
              Expanded(child: _ToolButton(plan: false, selected: _kind == 'actual', onTap: () => setState(() => _kind = 'actual'))),
            ],
          ),
          if (!_isEdit && ref.read(settingsProvider).value?.lastEntryKind == _kind)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('지난번처럼 ${_kind == 'plan' ? '목표' : '기록'}로 시작했어요', style: AppText.label),
            ),
        ],
        if (type == CategoryType.waste) ...[
          const FieldLabel('원인', trailing: '골라도 되고 안 골라도 돼요'),
          for (final g in causeGroups.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(width: 48, child: Text(g.value, style: AppText.label)),
                  for (final t in [
                    ..._usedTags.where((t) => t.startsWith('${g.key}:')),
                    for (final o in _obstacles)
                      if (!_usedTags.any((u) => u.endsWith(':$o'))) '${g.key}:$o',
                  ])
                    _TagChip(
                      label: t.substring(g.key.length + 1),
                      selected: _tags.contains(t),
                      onTap: () => setState(() => _tags.contains(t) ? _tags.remove(t) : _tags.add(t)),
                    ),
                  _TagChip(label: '+', selected: false, onTap: () => _addTag(g.key)),
                ],
              ),
            ),
        ],
        if (type != null) ...[
          const SizedBox(height: 12),
          if (type == CategoryType.neutral && !_more)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(onPressed: () => setState(() => _more = true), child: const Text('더보기 (이름·메모)')),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ExtraChip(icon: '✎', label: _title ?? '이름', set: _title != null, onTap: _editTitle),
                if (_effectiveKind == 'plan' && !_isEdit)
                  _ExtraChip(icon: '↻', label: _repeat?.label ?? '반복하기', set: _repeat != null, onTap: _editRepeat),
                if (_effectiveKind == 'plan')
                  _ExtraChip(icon: '⏰', label: _currentAlarm.isEmpty ? '시작·끝날 때 알림' : _currentAlarm.label, set: !_currentAlarm.isEmpty, onTap: _editAlarm),
                _ExtraChip(icon: '✐', label: _note == null ? '메모' : '메모 있음', set: _note != null, onTap: _editNote),
              ],
            ),
        ],
        if (pastPlan) ...[
          const FieldLabel('목표 확인'),
          Row(
            children: [
              Text(switch (e.planStatus) {
                'done' => '✓ 했어요',
                'skipped' => '✕ 못 했어요',
                'auto' => '자동으로 기록했어요',
                _ => '예정',
              }, style: AppText.body),
              const Spacer(),
              if (e.planStatus == 'pending') ...[
                PillButton(label: '했어요', filled: true, dense: true, onPressed: () => _confirmPlan('done')),
                const SizedBox(width: 6),
                PillButton(label: '못 했어요', dense: true, onPressed: () => _confirmPlan('skipped')),
              ] else
                PillButton(label: '되돌리기', dense: true, onPressed: () => _confirmPlan('undo')),
            ],
          ),
          if (e.planStatus == 'pending')
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('했어요 = 같은 시간에 기록이 생겨요', style: AppText.label),
            ),
        ],
        SheetActions(
          primary: _isEdit ? '저장' : (_effectiveKind == 'plan' ? '목표로 적기' : '기록하기'),
          onPrimary: _categoryId == null ? null : _save,
          leading: _isEdit
              ? [
                  // 확정된 목표는 나누지 않는다 (5.17절).
                  if (e!.kind == 'actual' || e.planStatus == 'pending') TextButton(onPressed: _split, child: const Text('분할')),
                  TextButton(onPressed: _delete, child: Text('삭제', style: TextStyle(color: AppColors.red))),
                ]
              : const [],
        ),
      ],
    );
  }

  static int _typeRank(String t) => switch (t) {
        'focus' => 0,
        'waste' => 1,
        _ => 2,
      };

  Widget _legend(Color c, String label) => Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
            const SizedBox(width: 4),
            Text(label, style: AppText.label),
          ],
        ),
      );
}

/// 목표(연필) / 기록(펜) 선택.
class _ToolButton extends StatelessWidget {
  const _ToolButton({required this.plan, required this.selected, required this.onTap});

  final bool plan;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.paper : AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.sticker),
            border: Border.all(color: selected ? (plan ? AppColors.pencil : AppColors.pen) : AppColors.rule, width: selected ? 2 : 1.2),
          ),
          child: Row(
            children: [
              Icon(plan ? Icons.edit_outlined : Icons.create, size: 20, color: plan ? AppColors.pencil : AppColors.pen),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(plan ? '목표' : '기록', style: AppText.body.copyWith(fontWeight: FontWeight.w700)),
                  Text(plan ? '미리 계획해요' : '한 일을 적어요', style: AppText.label.copyWith(fontSize: 11)),
                ],
              ),
            ],
          ),
        ),
      );
}

/// 추가 칩: 비면 점선, 채우면 실선 (디자인 가이드 6절).
class _ExtraChip extends StatelessWidget {
  const _ExtraChip({required this.icon, required this.label, required this.set, required this.onTap});

  final String icon;
  final String label;
  final bool set;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: Text('$icon $label', style: AppText.label.copyWith(color: set ? AppColors.ink : AppColors.sub, fontSize: 13)),
    );
    return GestureDetector(
      onTap: onTap,
      child: set
          ? Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: AppColors.ink, width: 1.2),
              ),
              child: content,
            )
          : CustomPaint(painter: DashedBorderPainter(color: AppColors.pencil), child: content),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: selected ? AppColors.tintPink : AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: selected ? AppColors.red : AppColors.rule),
          ),
          child: Text(label, style: AppText.label.copyWith(color: AppColors.ink, fontSize: 12.5)),
        ),
      );
}

/// 반복 고르기: 안 함 / 매일 / 평일 / 요일 + 끝나는 날.
class _RepeatSheet extends StatefulWidget {
  const _RepeatSheet({this.initial, required this.date});

  final RepeatChoice? initial;
  final DateTime date;

  @override
  State<_RepeatSheet> createState() => _RepeatSheetState();
}

class _RepeatSheetState extends State<_RepeatSheet> {
  RepeatRule? _rule;
  int _mask = 0;
  DateTime? _until;

  @override
  void initState() {
    super.initState();
    _rule = widget.initial?.rule;
    _mask = widget.initial?.weekdayMask ?? weekdayBit(widget.date.weekday);
    _until = widget.initial?.until;
  }

  @override
  Widget build(BuildContext context) {
    Widget option(String label, RepeatRule? rule) => RadioListTile<RepeatRule?>(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(label, style: AppText.body),
          value: rule,
          // ignore: deprecated_member_use
          groupValue: _rule,
          // ignore: deprecated_member_use
          onChanged: (v) => setState(() => _rule = v),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('반복하기', style: AppText.sheetTitle),
        option('안 함', null),
        option('매일', RepeatRule.daily),
        option('평일 (월~금)', RepeatRule.weekdays),
        option('요일 고르기', RepeatRule.weekly),
        if (_rule == RepeatRule.weekly)
          Wrap(
            spacing: 6,
            children: [
              for (var d = 1; d <= 7; d++)
                FilterChip(
                  label: Text(weekdayNames[d - 1]),
                  selected: _mask & weekdayBit(d) != 0,
                  showCheckmark: false,
                  onSelected: (on) => setState(() => _mask = on ? _mask | weekdayBit(d) : _mask & ~weekdayBit(d)),
                ),
            ],
          ),
        if (_rule != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('끝나는 날', style: AppText.body),
            trailing: Text(_until == null ? '없음' : formatDateShort(_until!), style: AppText.body.copyWith(color: AppColors.sub)),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _until ?? addDays(widget.date, 28),
                firstDate: widget.date,
                lastDate: addDays(widget.date, 365 * 3),
              );
              if (d != null) setState(() => _until = d);
            },
          ),
        SheetActions(
          primary: '확인',
          onPrimary: () => Navigator.of(context).pop(_rule == null ? const RepeatChoice(RepeatRule.weekly) : RepeatChoice(_rule!, weekdayMask: _mask, until: _until)),
        ),
      ],
    );
  }
}
