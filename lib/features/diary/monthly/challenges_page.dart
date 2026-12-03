import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text.dart';
import '../../../app/widgets/common.dart';
import '../../../core/month.dart';
import '../../../core/time/day_boundary.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../../../data/repos/month_repo.dart' show challengeSlots, maxChallenges;
import '../../../core/notify/rules.dart';
import '../../../services/scheduler.dart';
import '../../notifications/reminder_sheet.dart';
import 'month_state.dart';

/// S-09 ③ 30 days Challenges.
class ChallengesPage extends ConsumerWidget {
  const ChallengesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mk = ref.watch(viewMonthKeyProvider);
    final list = ref.watch(challengesProvider(mk)).value ?? const <Challenge>[];
    final checks = ref.watch(checksProvider(mk)).value ?? const <int, Set<int>>{};
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text('30 days Challenges — 매일 체크해요', style: AppText.label),
        // F-M13 챌린지 이월 (설계 10)
        if (list.length < maxChallenges) _CarryButton(monthKey: mk),
        const SizedBox(height: 8),
        for (var i = 0; i < challengeSlots; i++) ...[
          if (i < list.length)
            _ChallengeCard(monthKey: mk, challenge: list[i], checked: checks[list[i].id] ?? const {})
          else
            PaperCard(
              onTap: () => showChallengeSheet(context, ref, monthKey: mk),
              child: Row(
                children: [
                  Text('${i + 1}', style: AppText.label),
                  const SizedBox(width: 10),
                  Text('챌린지를 적어요', style: AppText.body.copyWith(color: AppColors.sub)),
                ],
              ),
            ),
          const SizedBox(height: 10),
        ],
        // 지면 3칸 뒤 4·5번째 (설계 19)
        for (final c in list.skip(challengeSlots)) ...[
          _ChallengeCard(monthKey: mk, challenge: c, checked: checks[c.id] ?? const {}),
          const SizedBox(height: 10),
        ],
        if (list.length >= challengeSlots && list.length < maxChallenges)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const ValueKey('add-challenge'),
              onPressed: () => showChallengeSheet(context, ref, monthKey: mk),
              icon: const Icon(Icons.add, size: 18),
              label: Text('챌린지 추가 (${list.length}/$maxChallenges)'),
            ),
          ),
      ],
    );
  }
}

class _ChallengeCard extends ConsumerWidget {
  const _ChallengeCard({required this.monthKey, required this.challenge, required this.checked});

  final int monthKey;
  final Challenge challenge;
  final Set<int> checked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = monthOfKey(monthKey);
    final today = ref.watch(todayProvider);
    final days = daysInMonth(m.year, m.month);
    final elapsed = elapsedDays(m.year, m.month, today);
    final anchor = streakAnchor(m.year, m.month, today);
    final streak = anchor == null ? 0 : challengeStreak(checked, anchor, dateKeyOf);
    final repo = ref.read(monthRepoProvider);
    return PaperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: () => showChallengeSheet(context, ref, monthKey: monthKey, editing: challenge),
            child: Row(
              children: [
                Expanded(child: Text(challenge.title, style: AppText.body.copyWith(fontWeight: FontWeight.w700))),
                Text('연속 $streak일 · 달성 ${checked.length}/$elapsed', style: AppText.label.copyWith(color: AppColors.pen)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            children: [
              for (var d = 1; d <= days; d++)
                Builder(builder: (_) {
                  final date = DateTime(m.year, m.month, d);
                  final key = dateKeyOf(date);
                  final on = checked.contains(key);
                  final future = date.isAfter(today);
                  return GestureDetector(
                    onTap: future ? null : () => repo.toggleCheck(challenge.id, key),
                    child: Opacity(
                      opacity: future ? .35 : 1,
                      child: Container(
                        key: ValueKey('ch-${challenge.id}-$d'),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: on ? AppColors.pen : AppColors.card,
                          shape: BoxShape.circle,
                          border: Border.all(color: date == today ? AppColors.ink : AppColors.rule, width: date == today ? 1.8 : 1),
                        ),
                        child: Text('$d', style: AppText.label.copyWith(fontSize: 11, color: on ? AppColors.onPen : AppColors.ink)),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ],
      ),
    );
  }
}

/// P-11 챌린지 편집: 한 시트에 제목 + [삭제] + [저장] (4.8절).
Future<void> showChallengeSheet(BuildContext context, WidgetRef ref, {required int monthKey, Challenge? editing}) =>
    showAppSheet<void>(context, (_) => _ChallengeSheet(monthKey: monthKey, editing: editing));

class _ChallengeSheet extends ConsumerStatefulWidget {
  const _ChallengeSheet({required this.monthKey, this.editing});

  final int monthKey;
  final Challenge? editing;

  @override
  ConsumerState<_ChallengeSheet> createState() => _ChallengeSheetState();
}

class _ChallengeSheetState extends ConsumerState<_ChallengeSheet> {
  late final _title = TextEditingController(text: widget.editing?.title ?? '');
  int? _time;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
    final e = widget.editing;
    if (e != null) {
      ref.read(reminderRepoProvider).byTarget('challenge', e.id).then((r) {
        if (mounted && r != null) setState(() => _time = parseHm(decodeRule(r.rule)['time']));
      });
    }
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(monthRepoProvider);
    final e = widget.editing;
    final nav = Navigator.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(e == null ? '새 챌린지' : '챌린지', style: AppText.sheetTitle),
        const FieldLabel('Title'),
        TextField(key: const Key('challengeTitle'), controller: _title, autofocus: e == null, maxLength: 40, decoration: const InputDecoration(hintText: '예: 아침 7시 기상', isDense: true)),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('🔔 체크 알림', style: AppText.body),
          subtitle: Text('오늘 체크하지 않았을 때만 와요', style: AppText.label),
          trailing: Text(_time == null ? '없음' : '매일 ${formatHm(_time!)}', style: AppText.body.copyWith(color: AppColors.sub)),
          onTap: () async {
            final t = await pickOptionalTime(context, current: _time, help: '체크 알림 시각');
            if (t != null) setState(() => _time = t < 0 ? null : t);
          },
        ),
        SheetActions(
          primary: '저장',
          onPrimary: _title.text.trim().isEmpty
              ? null
              : () async {
                  final id = e?.id ?? await repo.addChallenge(widget.monthKey, _title.text);
                  if (id == null) return nav.pop(); // 그 달 5개 (화면에서 이미 막음)
                  if (e != null) await repo.renameChallenge(e.id, _title.text);
                  await ref.read(reminderRepoProvider).setForTarget('challenge', 'challenges', id, _time == null ? null : {'time': formatHm(_time!)});
                  ref.read(schedulerProvider).schedule();
                  nav.pop();
                },
          leading: e == null
              ? const []
              : [
                  TextButton(
                    onPressed: () async {
                      final ok = await confirm(context, title: '"${e.title}"을 지울까요?', message: '체크한 날도 함께 지워져요.', ok: '삭제');
                      if (!ok) return;
                      await repo.deleteChallenge(e.id);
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

/// [지난달 챌린지 가져오기] — 가져올 것이 있을 때만 보인다.
class _CarryButton extends ConsumerWidget {
  const _CarryButton({required this.monthKey});

  final int monthKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 이번 달 챌린지가 바뀌면 다시 센다.
    ref.watch(challengesProvider(monthKey));
    final repo = ref.read(monthRepoProvider);
    final from = prevMonthKey(monthKey);
    return FutureBuilder<int>(
      future: repo.carryableChallenges(from, monthKey, slots: maxChallenges),
      builder: (context, snap) {
        final n = snap.data ?? 0;
        if (n == 0) return const SizedBox.shrink();
        return Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () async {
              final added = await repo.carryChallenges(from, monthKey, slots: maxChallenges);
              if (context.mounted) showToast(context, '챌린지 $added개를 가져왔어요');
            },
            child: Text('지난달 챌린지 가져오기 ($n개)'),
          ),
        );
      },
    );
  }
}
