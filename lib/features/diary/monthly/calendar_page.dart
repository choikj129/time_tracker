import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_shape.dart';
import '../../../app/theme/app_text.dart';
import '../../../app/widgets/common.dart';
import '../../../core/blocks/block_info.dart';
import '../../../core/blocks/totals.dart';
import '../../../core/format.dart';
import '../../../core/month.dart';
import '../../../core/notify/rules.dart';
import '../../../core/time/day_boundary.dart';
import '../../../core/time/period.dart';
import '../../../core/time/week_of_month.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../../../data/repos/block_repo.dart';
import '../../categories/category_edit_sheet.dart';
import '../../../services/scheduler.dart';
import '../diary_state.dart';
import '../widgets/block_sheet.dart' show endAfter;
import 'month_state.dart';

/// 캘린더 집중시간 색 표시 (앱 실행 동안만, 기본 ON).
final calendarHeatProvider = NotifierProvider<_Toggle, bool>(_Toggle.new);

class _Toggle extends Notifier<bool> {
  @override
  bool build() => true;

  void set(bool v) => state = v;
}

/// 캘린더에서 고른 날.
final calendarSelectedProvider = NotifierProvider<_SelectedDay, DateTime?>(_SelectedDay.new);

class _SelectedDay extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void set(DateTime? d) => state = d;
}

/// S-08 ③ Calendar (05-m2-monthly 4.4절).
class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mk = ref.watch(viewMonthKeyProvider);
    final m = monthOfKey(mk);
    final prefs = ref.watch(prefsProvider);
    final today = ref.watch(todayProvider);
    final heat = ref.watch(calendarHeatProvider);
    final infos = ref.watch(monthInfosProvider(mk));
    final notes = ref.watch(monthNotesProvider(mk)).value ?? const <CalendarNote>[];
    final grid = monthGrid(m.year, m.month, weekStart: prefs.weekStart);
    final inMonth = today.year == m.year && today.month == m.month;
    final selected = ref.watch(calendarSelectedProvider) ?? (inMonth ? today : DateTime(m.year, m.month, 1));
    final sel = selected.year == m.year && selected.month == m.month ? selected : DateTime(m.year, m.month, 1);
    final notesByDay = <int, List<CalendarNote>>{};
    for (final n in notes) {
      notesByDay.putIfAbsent(n.dateKey, () => []).add(n);
    }
    int focusOf(DateTime d) => totalsIn(infos, dayRange(d, dayStartHour: prefs.dayStartHour)).focus;
    final selNotes = notesByDay[dateKeyOf(sel)] ?? const <CalendarNote>[];
    final nav = ref.read(diaryNavProvider.notifier);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Row(
          children: [
            Text('집중시간 색 표시', style: AppText.label.copyWith(color: AppColors.ink)),
            const Spacer(),
            Switch(value: heat, onChanged: (v) => ref.read(calendarHeatProvider.notifier).set(v)),
          ],
        ),
        Row(
          children: [
            const SizedBox(width: 28),
            for (final d in grid.first) Expanded(child: Text(weekdayNames[d.weekday - 1], textAlign: TextAlign.center, style: AppText.label)),
          ],
        ),
        for (var r = 0; r < grid.length; r++)
          Row(
            children: [
              GestureDetector(
                key: ValueKey('weekRow-$r'),
                behavior: HitTestBehavior.opaque,
                onLongPress: () => nav.selectDay(grid[r].first, tab: DiaryTab.weekly),
                child: SizedBox(
                  width: 28,
                  height: 55,
                  child: Center(child: Text(_weekNo(grid[r].first, m.year, m.month, prefs.weekStart), style: AppText.label.copyWith(color: AppColors.pen))),
                ),
              ),
              for (final d in grid[r])
                Expanded(
                  child: _DayCell(
                    date: d,
                    inMonth: d.month == m.month,
                    isToday: d == today,
                    selected: d == sel,
                    level: heat ? focusLevel(focusOf(d)) : 0,
                    notes: notesByDay[dateKeyOf(d)] ?? const [],
                    onTap: () {
                      if (d.month != m.month) {
                        // 다른 달 날짜 → 그 달로 넘어가 선택 (4.8절)
                        ref.read(diaryNavProvider.notifier).openMonth(d, tab: MonthTab.calendar);
                        ref.read(calendarSelectedProvider.notifier).set(d);
                      } else if (d == sel) {
                        showNoteSheet(context, date: d);
                      } else {
                        ref.read(calendarSelectedProvider.notifier).set(d);
                      }
                    },
                  ),
                ),
            ],
          ),
        const SizedBox(height: 4),
        Text('날짜를 누르면 아래에, 한 번 더 누르면 메모·일정을 적어요. 왼쪽 주 번호를 길게 누르면 그 주 Weekly.', style: AppText.label),
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(formatDateShort(sel), style: AppText.body.copyWith(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text('집중 ${formatDurationKo(focusOf(sel))}', style: AppText.label.copyWith(color: AppColors.pen)),
                ],
              ),
              if (selNotes.isEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text('메모·일정 없음', style: AppText.label)),
              for (final n in selNotes)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Text(n.kind == 'memo' ? '•' : '◷', style: AppText.body),
                  minLeadingWidth: 12,
                  title: Text(n.body, style: AppText.body),
                  subtitle: n.startAt == null
                      ? null
                      : Text(formatClockRange(DateTime.fromMillisecondsSinceEpoch(n.startAt!), DateTime.fromMillisecondsSinceEpoch(n.endAt ?? n.startAt!)), style: AppText.label),
                  onTap: () => showNoteSheet(context, date: sel, editing: n),
                ),
              Row(
                children: [
                  TextButton(onPressed: () => showNoteSheet(context, date: sel), child: const Text('+ 메모/일정')),
                  const Spacer(),
                  TextButton(onPressed: () => nav.selectDay(sel, tab: DiaryTab.today), child: const Text('이 날 기록 보기')),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 줄의 주차 번호 (목요일 규칙). 다른 달에 속한 줄은 빈칸.
String _weekNo(DateTime weekStart, int year, int month, int weekStartDay) {
  final w = weekOfMonth(weekStart, weekStart: weekStartDay);
  return w.year == year && w.month == month ? '${w.index}' : '';
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.inMonth,
    required this.isToday,
    required this.selected,
    required this.level,
    required this.notes,
    required this.onTap,
  });

  final DateTime date;
  final bool inMonth;
  final bool isToday;
  final bool selected;
  final int level;
  final List<CalendarNote> notes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final event = notes.where((n) => n.kind == 'event').firstOrNull;
    final hasMemo = notes.any((n) => n.kind == 'memo');
    final label = event == null ? '' : (event.body.length > 4 ? event.body.substring(0, 4) : event.body);
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: inMonth ? 1 : .35,
        child: Container(
          height: 52,
          margin: const EdgeInsets.all(1.5),
          padding: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(
            color: level == 0 ? AppColors.card : AppColors.pen.withValues(alpha: focusLevelOpacity[level]),
            borderRadius: BorderRadius.circular(AppRadius.weeklyBlock),
            border: Border.all(color: isToday ? AppColors.ink : (selected ? AppColors.pen : AppColors.rule), width: isToday ? 2 : (selected ? 1.5 : .8)),
          ),
          child: Column(
            children: [
              Text('${date.day}', style: AppText.label.copyWith(color: level >= 3 ? AppColors.onPen : AppColors.ink, fontWeight: FontWeight.w600)),
              if (hasMemo) Text('•', style: AppText.label.copyWith(height: .8, color: level >= 3 ? AppColors.onPen : AppColors.pen)),
              if (label.isNotEmpty)
                Text(label, maxLines: 1, overflow: TextOverflow.clip, style: AppText.label.copyWith(fontSize: 9.5, color: level >= 3 ? AppColors.onPen : AppColors.ink)),
            ],
          ),
        ),
      ),
    );
  }
}

/// P-10 날짜 메모 · 일정.
Future<void> showNoteSheet(BuildContext context, {required DateTime date, CalendarNote? editing}) =>
    showAppSheet<void>(context, (_) => _NoteSheet(date: date, editing: editing));

class _NoteSheet extends ConsumerStatefulWidget {
  const _NoteSheet({required this.date, this.editing});

  final DateTime date;
  final CalendarNote? editing;

  @override
  ConsumerState<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends ConsumerState<_NoteSheet> {
  late String _kind = widget.editing?.kind ?? 'memo';
  late final _text = TextEditingController(text: widget.editing?.body ?? '');
  late DateTime _start = widget.editing?.startAt == null
      ? DateTime(widget.date.year, widget.date.month, widget.date.day, 14)
      : DateTime.fromMillisecondsSinceEpoch(widget.editing!.startAt!);
  late DateTime _end = widget.editing?.endAt == null ? _start.add(const Duration(hours: 1)) : DateTime.fromMillisecondsSinceEpoch(widget.editing!.endAt!);
  int? _blockCategory;

  /// 일정 알림: N분 전 (null = 없음).
  int? _before;
  bool _beforeLoaded = false;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
    final e = widget.editing;
    if (e != null) {
      ref.read(reminderRepoProvider).byTarget('event', e.id).then((r) {
        if (!mounted || _beforeLoaded) return;
        final b = r == null ? null : decodeRule(r.rule)['before'];
        setState(() {
          _before = b is int ? b : null;
          _beforeLoaded = true;
        });
      });
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final s = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_start), helpText: '시작 시각');
    if (s == null || !mounted) return;
    final e = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_end), helpText: '끝 시각');
    if (e == null) return;
    // 하루 시작 이전 시각은 다음 달력 날짜 (블록 시트와 같은 규칙, 4.8절).
    final dayStart = ref.read(prefsProvider).dayStartHour;
    final d = widget.date;
    final start = DateTime(d.year, d.month, d.day + (s.hour < dayStart ? 1 : 0), s.hour, s.minute);
    final end = endAfter(start, DateTime(d.year, d.month, d.day + (e.hour < dayStart ? 1 : 0), e.hour, e.minute));
    if (end == start) return;
    setState(() {
      _start = start;
      _end = end;
    });
  }

  Future<void> _save() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    final repo = ref.read(monthRepoProvider);
    final nav = Navigator.of(context);
    final span = Span(_start.millisecondsSinceEpoch, _end.millisecondsSinceEpoch);
    final key = dateKeyOf(widget.date);
    final noteId = widget.editing?.id ?? await repo.addNote(key, _kind, text, time: span);
    if (widget.editing != null) await repo.editNote(noteId, _kind, text, time: span);
    await ref.read(reminderRepoProvider).setForTarget('event', 'calendar', noteId, _kind == 'event' && _before != null ? {'before': _before} : null);
    ref.read(schedulerProvider).schedule();
    if (_kind == 'event' && _blockCategory != null) {
      await ref.read(blockRepoProvider).insert(
            BlockDraft(kind: 'plan', categoryId: _blockCategory!, span: span, title: text),
            mode: OverlapMode.fillGaps,
            now: ref.read(clockProvider)().millisecondsSinceEpoch,
          );
    }
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final focusCats = (ref.watch(categoriesProvider).value ?? const <CategoryEntry>[]).where((c) => c.type == CategoryType.focus.name).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text(formatDateShort(widget.date), style: AppText.sheetTitle),
            const Spacer(),
            SegmentedButton<String>(
              segments: const [ButtonSegment(value: 'memo', label: Text('메모')), ButtonSegment(value: 'event', label: Text('일정'))],
              selected: {_kind},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
          ],
        ),
        const FieldLabel('내용'),
        TextField(key: const Key('noteText'), controller: _text, autofocus: widget.editing == null, maxLength: 60, decoration: const InputDecoration(hintText: '예: 면접', isDense: true)),
        if (_kind == 'event') ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('시간', style: AppText.body),
            trailing: Text(formatClockRange(_start, _end), style: AppText.body.copyWith(color: AppColors.sub)),
            onTap: _pickTime,
          ),
          Row(
            children: [
              Expanded(child: Text('🔔 알림', style: AppText.body)),
              DropdownButton<int>(
                value: _before ?? -1,
                items: [for (final m in const [-1, 0, 10, 30, 60]) DropdownMenuItem(value: m, child: Text(m < 0 ? '없음' : (m == 0 ? '정시' : (m == 60 ? '1시간 전' : '$m분 전'))))],
                onChanged: (v) => setState(() => _before = (v == null || v < 0) ? null : v),
              ),
            ],
          ),
          if (focusCats.isNotEmpty) ...[
            const FieldLabel('타임테이블에 목표 블록으로도 추가', trailing: '집중 카테고리'),
            Wrap(
              spacing: 6,
              children: [
                ChoiceChip(label: const Text('안 함'), selected: _blockCategory == null, onSelected: (_) => setState(() => _blockCategory = null)),
                for (final c in focusCats)
                  ChoiceChip(label: Text(c.name), selected: _blockCategory == c.id, onSelected: (_) => setState(() => _blockCategory = c.id)),
              ],
            ),
          ],
        ],
        SheetActions(
          primary: '저장',
          // 기존 일정의 알림을 다 읽기 전에는 저장하지 않는다 (4.3절)
          onPrimary: _text.text.trim().isEmpty || (widget.editing != null && !_beforeLoaded) ? null : _save,
          leading: widget.editing == null
              ? const []
              : [
                  TextButton(
                    onPressed: () async {
                      final nav = Navigator.of(context);
                      await ref.read(monthRepoProvider).deleteNote(widget.editing!.id);
                      nav.pop();
                    },
                    child: Text('삭제', style: TextStyle(color: AppColors.red)),
                  ),
                ],
        ),
      ],
    );
  }
}

/// 카테고리 종류 라벨 재노출 (다른 화면 편의).
String typeLabel(CategoryType t) => categoryTypeLabels[t]!;
