import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text.dart';
import '../../app/widgets/common.dart';
import '../../core/format.dart';
import '../../core/notify/rules.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../services/scheduler.dart';

final remindersProvider = StreamProvider<List<Reminder>>((ref) => ref.watch(reminderRepoProvider).watchAll());

/// 반복 규칙 한 줄 설명 ("매일 22:30", "주 마지막날 21:00", "1일~3일 09:00").
String describeRule(String type, Map<String, dynamic> r) {
  final time = r['time'] as String? ?? '';
  if (type == 'time_plan') return 'Step 5 시작 시각';
  if (type == 'checkin') {
    final every = r['every'] is int ? r['every'] as int : 120;
    return '${r['from'] ?? '09:00'}~${r['to'] ?? '22:00'} ${every % 60 == 0 ? '${every ~/ 60}시간' : '$every분'}마다';
  }
  if (r['weekDay'] == 'start') return '주 시작일 $time';
  if (r['weekDay'] == 'end') return '주 마지막날 $time';
  if (r['monthEnd'] == true) return '말일 $time';
  if (r['day'] is int) {
    final u = r['untilDay'];
    return u is int && u != r['day'] ? '${r['day']}일~$u일 $time' : '매월 ${r['day']}일 $time';
  }
  final days = r['days'];
  if (days is List && days.isNotEmpty) return '${days.map((d) => weekdayNames[(d as int) - 1]).join('·')} $time';
  return '매일 $time';
}

/// 다이어리 페이지 🔔 (F-N07): 그 페이지의 반복 알림. 하나면 바로 P-05, 여럿이면 고르기.
Future<void> showPageReminders(BuildContext context, WidgetRef ref, String page) async {
  final types = pageReminderTypes[page];
  if (types == null) {
    showToast(context, page == 'calendar' ? '일정마다 알림을 정해요 (날짜를 눌러 일정 편집)' : '챌린지마다 알림을 정해요 (제목을 눌러 편집)');
    return;
  }
  await ref.read(reminderRepoProvider).seedDefaults();
  final all = await ref.read(reminderRepoProvider).all();
  final list = all.where((r) => types.contains(r.type) && r.targetId == null).toList();
  if (!context.mounted || list.isEmpty) return;
  // 종류가 여럿이면 고르기 (예: Weekly = 주간 계획 · 기록 체크인, 설계 16)
  final pick = list.length == 1
      ? list.first
      : await askChoice<Reminder>(context, title: '${pageTitles[page] ?? ''} 알림', choices: [for (final r in list) (reminderNames[r.type] ?? r.type, r)]);
  if (pick == null || !context.mounted) return;
  await showReminderSheet(context, pick);
}

/// P-05 알림 설정.
Future<void> showReminderSheet(BuildContext context, Reminder? reminder, {String? newPage}) =>
    showAppSheet<void>(context, (_) => _ReminderSheet(reminder: reminder, newPage: newPage));

class _ReminderSheet extends ConsumerStatefulWidget {
  const _ReminderSheet({this.reminder, this.newPage});

  final Reminder? reminder;
  final String? newPage;

  @override
  ConsumerState<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends ConsumerState<_ReminderSheet> {
  late final Map<String, dynamic> _rule = widget.reminder == null ? {'time': '20:00'} : decodeRule(widget.reminder!.rule);
  late bool _on = widget.reminder?.enabled ?? true;
  late String _page = widget.reminder?.page ?? widget.newPage ?? 'today';
  late final _message = TextEditingController(text: widget.reminder?.message ?? '');

  String get _type => widget.reminder?.type ?? 'custom';
  bool get _custom => _type == 'custom';

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  /// 기록 체크인 시작·끝 시각 (설계 16).
  Future<void> _pickKey(String key, int fallback) async {
    final m = parseHm(_rule[key]) ?? fallback;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60));
    if (t != null) setState(() => _rule[key] = formatHm(t.hour * 60 + t.minute));
  }

  Future<void> _pickTime() async {
    final m = parseHm(_rule['time']) ?? 20 * 60;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60));
    if (t != null) setState(() => _rule['time'] = formatHm(t.hour * 60 + t.minute));
  }

  Future<void> _save() async {
    final repo = ref.read(reminderRepoProvider);
    final nav = Navigator.of(context);
    final msg = _message.text.trim();
    if (widget.reminder == null) {
      await repo.add(type: 'custom', page: _page, rule: _rule, message: msg.isEmpty ? null : msg, enabled: _on);
    } else {
      await repo.update(widget.reminder!.id, rule: _rule, enabled: _on, message: msg.isEmpty ? null : msg, clearMessage: msg.isEmpty);
    }
    ref.read(schedulerProvider).schedule();
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final page = _page;
    final isWrite = writeTypes.contains(_type);
    final days = (_rule['days'] as List?)?.cast<int>() ?? const <int>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('${pageTitles[page] ?? ''} ${reminderNames[_type] ?? ''}', style: AppText.sheetTitle.copyWith(fontSize: 18)),
            ),
            Switch(key: const Key('reminderOn'), value: _on, onChanged: (v) => setState(() => _on = v)),
          ],
        ),
        if (_type == 'time_plan')
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('Monthly focus Step 5에 적은 시작 시각에 매일 알려요.', style: AppText.label),
          )
        else if (_type == 'checkin') ...[
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('정한 시간마다 직전 구간에 기록이 없을 때만 알려요.', style: AppText.label),
          ),
          ListTile(
            key: const Key('checkinFrom'),
            contentPadding: EdgeInsets.zero,
            title: Text('시작', style: AppText.body),
            trailing: Text(_rule['from'] as String? ?? '09:00', style: AppText.value),
            onTap: () => _pickKey('from', 9 * 60),
          ),
          ListTile(
            key: const Key('checkinTo'),
            contentPadding: EdgeInsets.zero,
            title: Text('끝', style: AppText.body),
            trailing: Text(_rule['to'] as String? ?? '22:00', style: AppText.value),
            onTap: () => _pickKey('to', 22 * 60),
          ),
          Row(
            children: [
              Expanded(child: Text('간격', style: AppText.body)),
              DropdownButton<int>(
                key: const Key('checkinEvery'),
                value: (_rule['every'] as int?) ?? 120,
                items: const [
                  DropdownMenuItem(value: 60, child: Text('1시간')),
                  DropdownMenuItem(value: 120, child: Text('2시간')),
                  DropdownMenuItem(value: 180, child: Text('3시간')),
                ],
                onChanged: (v) => setState(() => _rule['every'] = v ?? 120),
              ),
            ],
          ),
          const FieldLabel('문구'),
          TextField(controller: _message, decoration: InputDecoration(hintText: '예: 09:00–11:00 기록이 비어 있어요', isDense: true)),
        ] else ...[
          if (_custom && widget.reminder == null) ...[
            const FieldLabel('붙일 페이지', trailing: '알림을 누르면 이 페이지가 열려요'),
            DropdownButton<String>(
              value: _page,
              isExpanded: true,
              items: [for (final e in pageTitles.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
              onChanged: (v) => setState(() => _page = v ?? _page),
            ),
          ],
          const FieldLabel('반복'),
          if (_custom)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('매일'),
                  selected: days.isEmpty && _rule['day'] == null && _rule['monthEnd'] != true,
                  onSelected: (_) => setState(() => _rule..remove('days')..remove('day')..remove('monthEnd')),
                ),
                ChoiceChip(
                  label: Text(_rule['day'] is int ? '매월 ${_rule['day']}일' : '매월 N일'),
                  selected: _rule['day'] is int,
                  onSelected: (_) async {
                    final v = await askText(context, title: '매월 며칠?', initial: '${_rule['day'] ?? 1}', hint: '1~28');
                    final d = int.tryParse(v ?? '');
                    if (d == null || d < 1 || d > 28) return;
                    setState(() => _rule
                      ..remove('days')
                      ..remove('monthEnd')
                      ..remove('untilDay')
                      ..['day'] = d);
                  },
                ),
                ChoiceChip(
                  label: const Text('말일'),
                  selected: _rule['monthEnd'] == true,
                  onSelected: (_) => setState(() => _rule
                    ..remove('days')
                    ..remove('day')
                    ..['monthEnd'] = true),
                ),
                for (var d = 1; d <= 7; d++)
                  FilterChip(
                    label: Text(weekdayNames[d - 1]),
                    selected: days.contains(d),
                    showCheckmark: false,
                    onSelected: (on) => setState(() {
                      final next = {...days};
                      on ? next.add(d) : next.remove(d);
                      _rule.remove('day');
                      _rule.remove('monthEnd');
                      next.isEmpty ? _rule.remove('days') : _rule['days'] = (next.toList()..sort());
                    }),
                  ),
              ],
            )
          else
            Text(describeRule(_type, _rule).replaceFirst(RegExp(r' \d\d:\d\d$'), ''), style: AppText.body),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('시간', style: AppText.body),
            trailing: Text(_rule['time'] as String? ?? '', style: AppText.value),
            onTap: _pickTime,
          ),
          const FieldLabel('문구'),
          TextField(controller: _message, decoration: InputDecoration(hintText: defaultMessages[_type] ?? '', isDense: true)),
        ],
        if (isWrite) ...[
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _rule['skipIfDone'] == true,
            title: Text('작성 완료 시 생략', style: AppText.body),
            onChanged: (v) => setState(() => _rule['skipIfDone'] = v ?? false),
          ),
          if (_type != 'goal_month' && _rule['skipIfDone'] == true)
            Row(
              children: [
                Expanded(child: Text('미작성 시 다시 알림', style: AppText.body)),
                DropdownButton<int>(
                  value: (_rule['retry'] as int?) ?? 0,
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('안 함')),
                    DropdownMenuItem(value: 30, child: Text('30분 뒤')),
                    DropdownMenuItem(value: 60, child: Text('1시간 뒤')),
                  ],
                  onChanged: (v) => setState(() => _rule['retry'] = v ?? 0),
                ),
              ],
            )
          else
            Text('미작성이면 3일까지 매일 알려요', style: AppText.label),
        ],
        SheetActions(
          primary: '저장',
          onPrimary: _save,
          leading: _custom && widget.reminder != null
              ? [
                  TextButton(
                    onPressed: () async {
                      final nav = Navigator.of(context);
                      await ref.read(reminderRepoProvider).delete(widget.reminder!.id);
                      ref.read(schedulerProvider).schedule();
                      nav.pop();
                    },
                    child: Text('이 알림 삭제', style: TextStyle(color: AppColors.red)),
                  ),
                ]
              : const [],
        ),
      ],
    );
  }
}

/// 블록 알림 고르기 (P-02 ⏰, 카테고리 기본 알림). 결과 = 고른 규칙(취소면 null).
Future<BlockAlarm?> showBlockAlarmSheet(BuildContext context, BlockAlarm initial, {String title = '목표 알림'}) =>
    showAppSheet<BlockAlarm>(context, (_) => _BlockAlarmSheet(initial: initial, title: title));

class _BlockAlarmSheet extends StatefulWidget {
  const _BlockAlarmSheet({required this.initial, required this.title});

  final BlockAlarm initial;
  final String title;

  @override
  State<_BlockAlarmSheet> createState() => _BlockAlarmSheetState();
}

class _BlockAlarmSheetState extends State<_BlockAlarmSheet> {
  late bool _start = widget.initial.start;
  late int? _before = widget.initial.before;
  late bool _end = widget.initial.end;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.title, style: AppText.sheetTitle),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: Text('시작 시', style: AppText.body), subtitle: Text('[▶ 타이머 시작] [건너뛰기]', style: AppText.label), value: _start, onChanged: (v) => setState(() => _start = v)),
          Row(
            children: [
              Expanded(child: Text('미리 알림', style: AppText.body)),
              DropdownButton<int>(
                value: _before ?? 0,
                items: [for (final m in const [0, 5, 10, 15, 30]) DropdownMenuItem(value: m, child: Text(m == 0 ? '안 함' : '$m분 전'))],
                onChanged: (v) => setState(() => _before = (v == null || v == 0) ? null : v),
              ),
            ],
          ),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: Text('종료 시', style: AppText.body), subtitle: Text('[✓ 했음] [✕ 안 했음] [15분 연장]', style: AppText.label), value: _end, onChanged: (v) => setState(() => _end = v)),
          SheetActions(primary: '확인', onPrimary: () => Navigator.of(context).pop(BlockAlarm(start: _start, before: _before, end: _end))),
        ],
      );
}

/// 시각 고르기 (없음 포함). 결과: 분, -1 = 없음, null = 취소.
Future<int?> pickOptionalTime(BuildContext context, {int? current, String help = '알림 시각'}) async {
  final choice = await askChoice<String>(context, title: help, choices: [('취소', 'cancel'), ('없음', 'none'), ('시각 고르기', 'pick')]);
  if (choice == null || choice == 'cancel') return null;
  if (choice == 'none') return -1;
  if (!context.mounted) return null;
  final m = current ?? 21 * 60;
  final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60), helpText: help);
  return t == null ? null : t.hour * 60 + t.minute;
}

/// 다른 화면에서 쓰는 라벨.
String reminderTitle(Reminder r) => '${pageTitles[r.page] ?? ''} · ${reminderNames[r.type] ?? r.type}';

/// 색 재노출 (S-12 목록).
Color get reminderOffColor => AppColors.sub;
