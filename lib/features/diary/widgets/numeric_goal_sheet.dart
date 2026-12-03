import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text.dart';
import '../../../app/widgets/common.dart';
import '../../../core/format.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';

/// "10" / "2.5" (불필요한 .0 없이).
String formatNumber(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

/// P-07 수치 목표 / 결과 입력 — Weekly focus (04-m1-weekly 5.13절).
/// [defaultFocus] = 비어 있을 때 미리 채울 월간 주간 계획 문구 (07-m4 2절).
Future<void> showWeeklyGoalSheet(BuildContext context, {required int weekKey, Week? week, String? defaultFocus}) =>
    showAppSheet<void>(context, (_) => _WeeklyGoalSheet(weekKey: weekKey, week: week, defaultFocus: defaultFocus));

class _WeeklyGoalSheet extends ConsumerStatefulWidget {
  const _WeeklyGoalSheet({required this.weekKey, this.week, this.defaultFocus});

  final int weekKey;
  final Week? week;
  final String? defaultFocus;

  @override
  ConsumerState<_WeeklyGoalSheet> createState() => _WeeklyGoalSheetState();
}

class _WeeklyGoalSheetState extends ConsumerState<_WeeklyGoalSheet> {
  late final _goal = TextEditingController(text: widget.week?.weeklyFocus ?? widget.defaultFocus ?? '');
  late final _target = TextEditingController(text: widget.week?.targetValue == null ? '' : formatNumber(widget.week!.targetValue!));
  late final _unit = TextEditingController(text: widget.week?.unit ?? '');
  late double _result = widget.week?.resultValue ?? 0;

  @override
  void initState() {
    super.initState();
    _target.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _goal.dispose();
    _target.dispose();
    _unit.dispose();
    super.dispose();
  }

  double? get _targetValue => double.tryParse(_target.text.trim());

  Future<void> _save({required bool numeric}) async {
    final nav = Navigator.of(context);
    final t = numeric ? _targetValue : null;
    await ref.read(weekRepoProvider).updateWeek(
          widget.weekKey,
          WeeksCompanion(
            weeklyFocus: Value(_goal.text.trim().isEmpty ? null : _goal.text.trim()),
            targetValue: Value(t),
            unit: Value(t == null || _unit.text.trim().isEmpty ? null : _unit.text.trim()),
            resultValue: Value(t == null ? null : _result),
          ),
          weekStart: ref.read(prefsProvider).weekStart,
        );
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final rate = percent(_result, _targetValue);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('이번 주 집중 목표', style: AppText.sheetTitle),
        const FieldLabel('목표'),
        TextField(controller: _goal, decoration: const InputDecoration(hintText: '예: 자소서 2건 제출', isDense: true)),
        const FieldLabel('목표값 · 단위', trailing: '숫자로 세우면 달성률을 계산해요'),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('targetValue'),
                controller: _target,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                decoration: const InputDecoration(hintText: '2', isDense: true),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _unit, decoration: const InputDecoration(hintText: '건', isDense: true))),
          ],
        ),
        const FieldLabel('현재 결과'),
        Row(
          children: [
            IconButton(onPressed: _result <= 0 ? null : () => setState(() => _result = (_result - 1).clamp(0, double.infinity)), icon: const Icon(Icons.remove)),
            Text(formatNumber(_result), style: AppText.value),
            IconButton(onPressed: () => setState(() => _result += 1), icon: const Icon(Icons.add)),
            const Spacer(),
            Text(rate == null ? '' : '목표 달성률 $rate%', style: AppText.body.copyWith(color: AppColors.pen, fontWeight: FontWeight.w600)),
          ],
        ),
        SheetActions(
          primary: '저장',
          onPrimary: () => _save(numeric: true),
          leading: [TextButton(onPressed: () => _save(numeric: false), child: const Text('수치 없이 쓰기'))],
        ),
      ],
    );
  }
}
