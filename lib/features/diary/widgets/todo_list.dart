import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text.dart';
import '../../../app/widgets/common.dart';
import '../../../core/format.dart';
import '../../../core/time/day_boundary.dart';
import '../../../data/providers.dart';
import '../../../data/repos/todo_repo.dart';
import '../../../services/scheduler.dart';

/// 하루의 할 일 체크리스트 (F-W03). 오늘 보기·Weekly 펼침에서 같이 쓴다.
class TodoList extends ConsumerWidget {
  const TodoList({super.key, required this.dateKey, required this.items, this.dense = false});

  final int dateKey;
  final List<TodoView> items;
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(todoRepoProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final t in items)
          InkWell(
            onTap: () => showTodoSheet(context, t),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: dense ? 0 : 2),
              child: Row(
                children: [
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: Checkbox(
                      value: t.item.done,
                      activeColor: AppColors.pen,
                      onChanged: t.carried ? null : (v) => repo.setDone(t.item.id, v ?? false),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      t.item.body,
                      style: AppText.body.copyWith(
                        color: t.item.done || t.carried ? AppColors.sub : AppColors.ink,
                        decoration: t.item.done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  if (t.carried) Text('→ 넘김', style: AppText.label),
                ],
              ),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () async {
              final v = await askText(context, title: '할 일 추가', hint: '예: 공고 확인', maxLength: 60);
              if (v != null && v.trim().isNotEmpty) await repo.add(dateKey, v);
            },
            child: const Text('+ 추가'),
          ),
        ),
      ],
    );
  }
}

/// P-06 할 일 편집.
Future<void> showTodoSheet(BuildContext context, TodoView t) =>
    showAppSheet<void>(context, (_) => _TodoSheet(view: t));

class _TodoSheet extends ConsumerStatefulWidget {
  const _TodoSheet({required this.view});

  final TodoView view;

  @override
  ConsumerState<_TodoSheet> createState() => _TodoSheetState();
}

class _TodoSheetState extends ConsumerState<_TodoSheet> {
  late final TextEditingController _text = TextEditingController(text: widget.view.item.body);
  late DateTime _date = dateFromKey(widget.view.item.dateKey);
  late DateTime? _remind = widget.view.item.remindAt == null ? null : DateTime.fromMillisecondsSinceEpoch(widget.view.item.remindAt!);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(todoRepoProvider);
    final item = widget.view.item;
    final nav = Navigator.of(context);
    final canCarry = !item.done && !widget.view.carried;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('할 일', style: AppText.sheetTitle),
        const SizedBox(height: 8),
        TextField(controller: _text, maxLength: 60, decoration: const InputDecoration(isDense: true)),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('날짜', style: AppText.body),
          trailing: Text(formatDateShort(_date), style: AppText.body.copyWith(color: AppColors.sub)),
          onTap: () async {
            final d = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime(2100));
            if (d == null) return;
            setState(() {
              _date = d;
              final r = _remind;
              if (r != null) _remind = DateTime(d.year, d.month, d.day, r.hour, r.minute);
            });
          },
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('🔔 알림', style: AppText.body),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_remind == null ? '없음' : '${formatDateShort(_remind!)} ${formatClock(_remind!)}', style: AppText.body.copyWith(color: AppColors.sub)),
              if (_remind != null) IconButton(tooltip: '알림 지우기', icon: const Icon(Icons.close, size: 18), onPressed: () => setState(() => _remind = null)),
            ],
          ),
          onTap: () async {
            final base = _remind ?? DateTime(_date.year, _date.month, _date.day, 9);
            final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(base), helpText: '${formatDateShort(_date)} 알림 시각');
            if (t != null) setState(() => _remind = DateTime(_date.year, _date.month, _date.day, t.hour, t.minute));
          },
        ),
        SheetActions(
          primary: '저장',
          onPrimary: () async {
            if (_text.text.trim().isEmpty) return;
            await repo.edit(item.id, text: _text.text, dateKey: dateKeyOf(_date));
            await repo.setRemindAt(item.id, _remind?.millisecondsSinceEpoch);
            ref.read(schedulerProvider).schedule();
            nav.pop();
          },
          leading: [
            if (canCarry)
              TextButton(
                onPressed: () async {
                  await repo.carryToNextDay(item.id);
                  nav.pop();
                },
                child: const Text('내일로 넘기기'),
              ),
            TextButton(
              onPressed: () async {
                await repo.delete(item.id);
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
