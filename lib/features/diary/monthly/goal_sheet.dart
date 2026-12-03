import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text.dart';
import '../../../app/widgets/common.dart';
import '../../../core/format.dart';
import '../../../core/time/day_boundary.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../widgets/numeric_goal_sheet.dart';

/// P-07 수치 목표 / 결과 입력 — 월 집중 목표 (목표값·단위·기한·결과, 05-m2-monthly 4.3절).
Future<void> showMonthGoalSheet(BuildContext context, MonthlyGoal goal) => showAppSheet<void>(context, (_) => _MonthGoalSheet(goal: goal));

class _MonthGoalSheet extends ConsumerStatefulWidget {
  const _MonthGoalSheet({required this.goal});

  final MonthlyGoal goal;

  @override
  ConsumerState<_MonthGoalSheet> createState() => _MonthGoalSheetState();
}

class _MonthGoalSheetState extends ConsumerState<_MonthGoalSheet> {
  late final _text = TextEditingController(text: widget.goal.body);
  late final _target = TextEditingController(text: widget.goal.targetValue == null ? '' : formatNumber(widget.goal.targetValue!));
  late final _unit = TextEditingController(text: widget.goal.unit ?? '');
  late double _result = widget.goal.resultValue ?? 0;
  late int? _deadline = widget.goal.deadlineDateKey;

  @override
  void initState() {
    super.initState();
    _target.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _target.dispose();
    _unit.dispose();
    super.dispose();
  }

  double? get _targetValue => double.tryParse(_target.text.trim());

  Future<void> _save({required bool numeric}) async {
    if (_text.text.trim().isEmpty) return;
    if (numeric && _target.text.trim().isNotEmpty && _targetValue == null) {
      showToast(context, '목표값은 숫자로 적어 주세요');
      return;
    }
    final nav = Navigator.of(context);
    final t = numeric ? _targetValue : null;
    await ref
        .read(monthRepoProvider)
        .setGoalNumbers(
          widget.goal.id,
          text: _text.text,
          targetValue: t,
          unit: _unit.text,
          resultValue: _result,
          deadlineDateKey: _deadline,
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
        Text('수치 목표', style: AppText.sheetTitle),
        const FieldLabel('목표'),
        TextField(controller: _text, decoration: const InputDecoration(isDense: true)),
        const FieldLabel('목표값 · 단위', trailing: '예: 신청서 100건'),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('monthTarget'),
                controller: _target,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                decoration: const InputDecoration(hintText: '10', isDense: true),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _unit,
                decoration: const InputDecoration(hintText: '개', isDense: true),
              ),
            ),
          ],
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('기한', style: AppText.body),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_deadline == null ? '없음' : formatDateShort(dateFromKey(_deadline!)), style: AppText.body.copyWith(color: AppColors.sub)),
              if (_deadline != null) TextButton(onPressed: () => setState(() => _deadline = null), child: const Text('지우기')),
            ],
          ),
          onTap: () async {
            final now = ref.read(todayProvider);
            final d = await showDatePicker(
              context: context,
              initialDate: _deadline == null ? DateTime(now.year, now.month + 1, 0) : dateFromKey(_deadline!),
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            );
            if (d != null) setState(() => _deadline = dateKeyOf(d));
          },
        ),
        if (_targetValue != null) const FieldLabel('현재 결과'),
        if (_targetValue != null)
          Row(
            children: [
              IconButton(onPressed: _result <= 0 ? null : () => setState(() => _result -= 1), icon: const Icon(Icons.remove)),
              Text(formatNumber(_result), style: AppText.value),
              IconButton(onPressed: () => setState(() => _result += 1), icon: const Icon(Icons.add)),
              const Spacer(),
              if (rate != null)
                Text(
                  '목표 달성률 $rate%',
                  style: AppText.body.copyWith(color: AppColors.pen, fontWeight: FontWeight.w600),
                ),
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

/// SMART 항목 (02-diary-analysis ⑦: 인쇄본 라벨 + 강의 정의).
const smartItems = [
  ('S', 'Specific', '목표가 구체적인가', '달성하려는 대상과 최종 결과물이 명시되어 있나요?'),
  ('M', 'Measurable', '측정 가능한가', '객관적인 수치·결과물로 달성 여부를 확인할 수 있나요?'),
  ('A', 'Action Oriented', '실천 계획이 포함되었나', '과제별 예상 소요시간 합이 실제 가용시간 이내인가요?'),
  ('R', 'Realistic', '현실적인가', '달성하면 상위 목표(취업, 프로젝트 KPI)에 실질적으로 기여하나요?'),
  ('T', 'Time Based', '시간에 기반했나', '완료 날짜가 명시되어 있나요?'),
];

/// P-09 SMART 도움말. [evidence] = 항목별 판단 근거 문구(없으면 null).
Future<void> showSmartHelp(BuildContext context, List<String?> evidence) => showAppSheet<void>(
  context,
  (ctx) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('목표 체크리스트', style: AppText.sheetTitle),
      const SizedBox(height: 4),
      Text('체크는 직접 해요. 앱은 입력한 값으로 판단 근거만 보여 줘요.', style: AppText.label),
      for (var i = 0; i < smartItems.length; i++) ...[
        const SizedBox(height: 12),
        Text('${smartItems[i].$1} ${smartItems[i].$2} — ${smartItems[i].$3}', style: AppText.body.copyWith(fontWeight: FontWeight.w700)),
        Text('강의: ${smartItems[i].$4}', style: AppText.body),
        if (evidence[i] != null) Text(evidence[i]!, style: AppText.label.copyWith(color: AppColors.pen)),
      ],
      SheetActions(primary: '닫기', onPrimary: () => Navigator.of(ctx).pop(), secondary: '확인'),
    ],
  ),
);
