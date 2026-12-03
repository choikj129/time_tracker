import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text.dart';
import '../../app/widgets/common.dart';
import '../../core/blocks/block_info.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../data/repos/category_repo.dart';
import 'category_edit_sheet.dart';

/// S-14 카테고리 관리 (F-T06).
class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(allCategoriesProvider).value ?? const <CategoryEntry>[];
    final active = all.where((c) => !c.archived).toList();
    final archived = all.where((c) => c.archived).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text('카테고리', style: AppText.pageTitle),
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        actions: [
          TextButton(onPressed: () => showCategoryEditSheet(context), child: const Text('+ 추가')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          Text('☆는 오늘 보기 빠른 시작에 나와요 (최대 $maxFavorites개). 길게 눌러 순서를 바꿔요.', style: AppText.label),
          for (final t in CategoryType.values) _TypeSection(type: t, items: active.where((c) => c.type == t.name).toList()),
          if (archived.isNotEmpty) ...[
            const FieldLabel('보관함'),
            for (final c in archived)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CategoryIcon(name: c.name, color: c.color, icon: c.icon),
                title: Text(c.name, style: AppText.body.copyWith(color: AppColors.sub)),
                trailing: TextButton(
                  onPressed: () => ref.read(categoryRepoProvider).setArchived(c.id, false),
                  child: const Text('되살리기'),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _TypeSection extends ConsumerWidget {
  const _TypeSection({required this.type, required this.items});

  final CategoryType type;
  final List<CategoryEntry> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(categoryTypeLabels[type]!, trailing: type == CategoryType.focus ? '목표·기록' : '기록만'),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('아직 없어요', style: AppText.label),
          ),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: (from, to) {
            final ids = items.map((c) => c.id).toList();
            final moved = ids.removeAt(from);
            ids.insert(to, moved);
            ref.read(categoryRepoProvider).reorder(ids);
          },
          children: [
            for (var i = 0; i < items.length; i++)
              ReorderableDelayedDragStartListener(
                key: ValueKey(items[i].id),
                index: i,
                child: Material(
                  color: AppColors.paper,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CategoryIcon(name: items[i].name, color: items[i].color, icon: items[i].icon, size: 26),
                    title: Text(items[i].name, style: AppText.body),
                    onTap: () => showCategoryEditSheet(context, editing: items[i]),
                    trailing: IconButton(
                      tooltip: '빠른 시작에 표시',
                      icon: Icon(items[i].isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: items[i].isFavorite ? AppColors.pen : AppColors.sub),
                      onPressed: () async {
                        final ok = await ref.read(categoryRepoProvider).setFavorite(items[i].id, !items[i].isFavorite);
                        if (!ok && context.mounted) showToast(context, '빠른 시작은 $maxFavorites개까지예요');
                      },
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
