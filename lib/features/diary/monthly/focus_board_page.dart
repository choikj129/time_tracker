import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_shape.dart';
import '../../../app/theme/app_text.dart';
import '../../../app/widgets/common.dart';
import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../../../data/repos/month_repo.dart';
import '../diary_state.dart';
import 'month_state.dart';

/// Step 2 사분면 (02-diary-analysis ① 지면 안내 문구).
const quadrants = [
  ('ui', '중요·긴급', '데드라인 임박, 지금 당장 해야 할 일'),
  ('in', '중요·긴급X', '시간을 미리 배정해서 미뤄지지 않게 챙겨야 할 일'),
  ('un', '긴급·중요X', '프로세스를 바꾸면 대체 가능한 일'),
  ('nn', '둘 다 X', '긴급/중요한 일을 못하게 하는 것'),
];

String? quadrantLabel(String? q) => q == null ? null : quadrants.firstWhere((x) => x.$1 == q, orElse: () => (q, q, '')).$2;

/// 연속 입력: 저장하면 창이 다시 열리고, 빈 값이면 끝 (05-m2-monthly 4.2절).
Future<void> addRepeatedly(BuildContext context, String title, String hint, Future<void> Function(String) add) async {
  while (true) {
    if (!context.mounted) return;
    final v = await askText(context, title: title, hint: hint, maxLength: 60);
    if (v == null || v.trim().isEmpty) return;
    await add(v);
  }
}

/// S-06 ① Focus board (F-M01, F-M02).
class FocusBoardPage extends ConsumerStatefulWidget {
  const FocusBoardPage({super.key});

  @override
  ConsumerState<FocusBoardPage> createState() => _FocusBoardPageState();
}

class _FocusBoardPageState extends ConsumerState<FocusBoardPage> {
  /// 밀어서 지운 항목은 저장소에서 지워지기 전에 화면에서 먼저 숨긴다 (4.8절).
  final _hidden = <int>{};

  @override
  Widget build(BuildContext context) {
    final mk = ref.watch(viewMonthKeyProvider);
    final items = (ref.watch(boardProvider(mk)).value ?? const <FocusBoardItem>[]).where((i) => !_hidden.contains(i.id)).toList();
    final goals = ref.watch(goalsProvider(mk)).value ?? const <MonthlyGoal>[];
    final repo = ref.read(monthRepoProvider);
    final unplaced = items.where((i) => i.quadrant == null).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        if (goals.isEmpty)
          PaperCard(
            color: AppColors.note,
            child: Text('이번 달 목표를 세워 볼까요? Step 1부터 차례로 적어 보세요.\n할 일 나열 → 중요도·긴급도 배치 → 목표 고르기', style: AppText.body),
          ),
        Row(
          children: [
            Expanded(child: Text('Step 1 이번 달 해야 할 일', style: AppText.body.copyWith(fontWeight: FontWeight.w700))),
            TextButton(
              onPressed: () => addRepeatedly(context, '이번 달 해야 할 일', '예: A사 자소서', (v) => repo.addBoardItem(mk, v)),
              child: const Text('+ 추가'),
            ),
          ],
        ),
        if (items.isEmpty) Text('생각나는 대로 모두 적어요. 길게 눌러 순서를 바꾸고, 밀어서 지워요.', style: AppText.label),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: (from, to) {
            final ids = items.map((i) => i.id).toList();
            ids.insert(to, ids.removeAt(from));
            repo.reorderBoard(ids);
          },
          children: [
            for (var i = 0; i < items.length; i++)
              ReorderableDelayedDragStartListener(
                key: ValueKey(items[i].id),
                index: i,
                child: Dismissible(
                  key: ValueKey('d-${items[i].id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(color: AppColors.tintPink, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), child: const Text('삭제')),
                  onDismissed: (_) async {
                    final removed = items[i];
                    final messenger = ScaffoldMessenger.of(context);
                    setState(() => _hidden.add(removed.id));
                    final linked = await repo.deleteBoardItem(removed.id);
                    if (mounted) setState(() => _hidden.remove(removed.id));
                    messenger
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(
                        content: Text('"${removed.body}"을 지웠어요'),
                        behavior: SnackBarBehavior.floating,
                        action: SnackBarAction(label: '되돌리기', onPressed: () => repo.restoreBoardItem(removed, linkedGoalIds: linked)),
                      ));
                  },
                  child: Material(
                    color: AppColors.paper,
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Text('·', style: AppText.body),
                      minLeadingWidth: 8,
                      title: Text(items[i].body, style: AppText.body),
                      trailing: Text(quadrantLabel(items[i].quadrant) ?? '미배치', style: AppText.label.copyWith(color: items[i].quadrant == null ? AppColors.sub : AppColors.pen)),
                      onTap: () async {
                        final v = await askText(context, title: '할 일 고치기', initial: items[i].body, maxLength: 60);
                        if (v != null && v.trim().isNotEmpty) await repo.editBoardItem(items[i].id, v);
                      },
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Step 2 중요도·긴급도 배치', style: AppText.body.copyWith(fontWeight: FontWeight.w700)),
        Text('항목을 길게 눌러 칸으로 끌어 놓아요. 미배치 항목은 탭해서 고를 수도 있어요.', style: AppText.label),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.95,
          children: [
            for (final q in quadrants)
              _DropZone(
                quadrant: q.$1,
                onDrop: (id) => repo.setQuadrant(id, q.$1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(q.$2, style: AppText.body.copyWith(fontWeight: FontWeight.w700, color: AppColors.pen)),
                    Text(q.$3, style: AppText.label.copyWith(fontSize: 11)),
                    const SizedBox(height: 6),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [for (final it in items.where((x) => x.quadrant == q.$1)) _ItemChip(item: it)],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        _DropZone(
          quadrant: null,
          onDrop: (id) => repo.setQuadrant(id, null),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('미배치', style: AppText.label.copyWith(color: AppColors.ink, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              if (unplaced.isEmpty) Text('모두 배치했어요', style: AppText.label),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final it in unplaced)
                    _ItemChip(item: it, onTap: () => showQuadrantPicker(context, ref, it)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => ref.read(diaryNavProvider.notifier).setMonthTab(MonthTab.focus),
            child: const Text('다음: 목표 고르기 →'),
          ),
        ),
      ],
    );
  }
}

class _DropZone extends StatelessWidget {
  const _DropZone({required this.quadrant, required this.onDrop, required this.child});

  final String? quadrant;
  final ValueChanged<int> onDrop;
  final Widget child;

  @override
  Widget build(BuildContext context) => DragTarget<int>(
        onAcceptWithDetails: (d) => onDrop(d.data),
        builder: (context, candidates, _) => Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: candidates.isNotEmpty ? AppColors.highlight.withValues(alpha: .3) : (quadrant == null ? AppColors.paper : AppColors.card),
            borderRadius: BorderRadius.circular(AppRadius.sticker),
            border: Border.all(color: candidates.isNotEmpty ? AppColors.ink : AppColors.rule),
          ),
          child: child,
        ),
      );
}

class _ItemChip extends StatelessWidget {
  const _ItemChip({required this.item, this.onTap});

  final FocusBoardItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: AppColors.tintBlue, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Text(item.body, style: AppText.label.copyWith(color: AppColors.ink, fontSize: 12)),
    );
    return LongPressDraggable<int>(
      data: item.id,
      feedback: Material(color: Colors.transparent, child: chip),
      childWhenDragging: Opacity(opacity: .3, child: chip),
      child: GestureDetector(onTap: onTap, child: chip),
    );
  }
}

/// P-08 사분면 고르기.
Future<void> showQuadrantPicker(BuildContext context, WidgetRef ref, FocusBoardItem item) => showAppSheet<void>(
      context,
      (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('"${item.body}" 어디에 둘까요?', style: AppText.sheetTitle),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.2,
            children: [
              for (final q in quadrants)
                PillButton(
                  label: q.$2,
                  filled: item.quadrant == q.$1,
                  onPressed: () async {
                    final nav = Navigator.of(ctx);
                    await ref.read(monthRepoProvider).setQuadrant(item.id, q.$1);
                    nav.pop();
                  },
                ),
            ],
          ),
          if (item.quadrant != null)
            TextButton(
              onPressed: () async {
                final nav = Navigator.of(ctx);
                await ref.read(monthRepoProvider).setQuadrant(item.id, null);
                nav.pop();
              },
              child: const Text('배치 빼기'),
            ),
        ],
      ),
    );

/// 목표 5개가 찼을 때 안내용.
String goalsFullMessage() => '목표는 $maxMonthlyGoals개까지예요';
