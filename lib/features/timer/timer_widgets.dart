import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_shape.dart';
import '../../app/theme/app_text.dart';
import '../../app/widgets/common.dart';
import '../../core/blocks/block_info.dart';
import '../../core/format.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../data/repos/timer_repo.dart';
import '../categories/category_edit_sheet.dart';

/// 타이머 시작 (전환 포함). 1분 미만이던 이전 타이머는 안내.
Future<void> startTimer(BuildContext context, WidgetRef ref, {required int categoryId, String? title, DateTime? startAt}) async {
  final now = ref.read(clockProvider)();
  final prev = await ref.read(timerRepoProvider).start(
        categoryId: categoryId,
        title: title,
        startAt: (startAt ?? now).millisecondsSinceEpoch,
        now: now.millisecondsSinceEpoch,
      );
  if (prev == StopResult.tooShort && context.mounted) showToast(context, '1분이 안 돼서 기록하지 않았어요');
}

Future<void> stopTimer(BuildContext context, WidgetRef ref) async {
  final r = await ref.read(timerRepoProvider).stop(now: ref.read(clockProvider)().millisecondsSinceEpoch);
  if (!context.mounted) return;
  if (r == StopResult.saved) showToast(context, '기록했어요');
  if (r == StopResult.tooShort) showToast(context, '1분이 안 돼서 기록하지 않았어요');
}

/// 하단 타이머 바 (디자인 가이드 6절): 흰 알약, 빨간 점 + 이모지·이름 + 경과 + [멈추기].
class TimerBar extends ConsumerStatefulWidget {
  const TimerBar({super.key});

  @override
  ConsumerState<TimerBar> createState() => _TimerBarState();
}

class _TimerBarState extends ConsumerState<TimerBar> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && ref.read(runningTimerProvider).value != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(runningTimerProvider).value;
    if (t == null) return const SizedBox.shrink();
    final cat = ref.watch(categoryMapProvider)[t.categoryId];
    final elapsed = ref.read(clockProvider)().difference(DateTime.fromMillisecondsSinceEpoch(t.startedAt));
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      child: GestureDetector(
        onTap: () => showTimerDetailSheet(context),
        child: Container(
          key: const Key('timerBar'),
          padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(AppRadius.pill), boxShadow: AppShadow.floating),
          child: Row(
            children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.red, shape: BoxShape.circle)),
              const SizedBox(width: 10),
              if (cat != null) ...[CategoryIcon(name: cat.name, color: cat.color, icon: cat.icon, size: 18), const SizedBox(width: 6)],
              Expanded(
                child: Text('${t.title ?? cat?.name ?? ''} 하는 중', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
              ),
              Text(formatElapsed(elapsed), style: AppText.value.copyWith(fontSize: 15)),
              const SizedBox(width: 8),
              PillButton(label: '멈추기', filled: true, dense: true, onPressed: () => stopTimer(context, ref)),
            ],
          ),
        ),
      ),
    );
  }
}

/// P-03 타이머 시작 – 카테고리 고르기.
Future<void> showTimerStartSheet(BuildContext context) => showAppSheet<void>(context, (_) => const _TimerStartSheet());

class _TimerStartSheet extends ConsumerStatefulWidget {
  const _TimerStartSheet();

  @override
  ConsumerState<_TimerStartSheet> createState() => _TimerStartSheetState();
}

class _TimerStartSheetState extends ConsumerState<_TimerStartSheet> {
  final _title = TextEditingController();
  int _minutesAgo = 0;
  DateTime? _custom;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  DateTime get _startAt {
    final now = ref.read(clockProvider)();
    return _custom ?? now.subtract(Duration(minutes: _minutesAgo));
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryEntry>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('무엇을 시작할까요?', style: AppText.sheetTitle),
        for (final t in CategoryType.values)
          if (cats.any((c) => c.type == t.name)) ...[
            FieldLabel(categoryTypeLabels[t]!),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.15,
              children: [
                for (final c in cats.where((c) => c.type == t.name))
                  CategorySticker.of(c, onTap: () async {
                    final nav = Navigator.of(context);
                    await startTimer(context, ref, categoryId: c.id, title: _title.text, startAt: _startAt);
                    nav.pop();
                  }),
              ],
            ),
          ],
        const FieldLabel('이름 (선택)'),
        TextField(controller: _title, decoration: const InputDecoration(hintText: '예: 자소서', isDense: true)),
        const FieldLabel('시작 시각', trailing: '깜빡했으면 앞으로 당겨요'),
        Wrap(
          spacing: 6,
          children: [
            for (final m in const [0, 10, 20, 30])
              ChoiceChip(
                label: Text(m == 0 ? '지금' : '$m분 전'),
                selected: _custom == null && _minutesAgo == m,
                onSelected: (_) => setState(() {
                  _custom = null;
                  _minutesAgo = m;
                }),
              ),
            ChoiceChip(
              label: Text(_custom == null ? '직접' : formatClock(_custom!)),
              selected: _custom != null,
              onSelected: (_) async {
                final now = ref.read(clockProvider)();
                final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(now));
                if (t == null) return;
                var d = DateTime(now.year, now.month, now.day, t.hour, t.minute);
                if (d.isAfter(now)) d = d.subtract(const Duration(days: 1));
                setState(() => _custom = d);
              },
            ),
          ],
        ),
      ],
    );
  }
}

/// P-04 실행 중 타이머.
Future<void> showTimerDetailSheet(BuildContext context) => showAppSheet<void>(context, (_) => _TimerDetailSheet(host: context));

class _TimerDetailSheet extends ConsumerWidget {
  const _TimerDetailSheet({required this.host});

  /// 시트를 연 화면의 context (시트를 닫은 뒤 다음 시트를 열 때 사용).
  final BuildContext host;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(runningTimerProvider).value;
    if (t == null) return const SizedBox(height: 40);
    final cat = ref.watch(categoryMapProvider)[t.categoryId];
    final started = DateTime.fromMillisecondsSinceEpoch(t.startedAt);
    final nav = Navigator.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (cat != null) ...[CategoryIcon(name: cat.name, color: cat.color, icon: cat.icon, size: 22), const SizedBox(width: 8)],
            Expanded(child: Text([cat?.name, t.title].whereType<String>().join(' · '), style: AppText.sheetTitle)),
          ],
        ),
        const SizedBox(height: 4),
        Text('${formatClock(started)} 시작', style: AppText.label),
        const SizedBox(height: 16),
        PillButton(
          label: '멈추기',
          filled: true,
          onPressed: () async {
            await stopTimer(context, ref);
            nav.pop();
          },
        ),
        const SizedBox(height: 8),
        PillButton(
          label: '다른 걸로 바꾸기',
          onPressed: () {
            nav.pop();
            if (host.mounted) showTimerStartSheet(host);
          },
        ),
        const SizedBox(height: 8),
        PillButton(
          label: '시작 시각 고치기',
          onPressed: () async {
            final now = ref.read(clockProvider)();
            final picked = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(started));
            if (picked == null) return;
            var d = DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
            if (d.isAfter(now)) d = d.subtract(const Duration(days: 1));
            await ref.read(timerRepoProvider).setStart(d.millisecondsSinceEpoch, now: now.millisecondsSinceEpoch);
          },
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () async {
            final ok = await confirm(context, title: '기록하지 않고 끝낼까요?', ok: '끝내기');
            if (!ok) return;
            await ref.read(timerRepoProvider).cancel();
            nav.pop();
          },
          child: Text('취소 (기록 안 함)', style: TextStyle(color: AppColors.red)),
        ),
      ],
    );
  }
}
