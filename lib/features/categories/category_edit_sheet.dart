import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_shape.dart';
import '../../app/theme/app_text.dart';
import '../../app/widgets/common.dart';
import '../../core/blocks/block_info.dart';
import '../../core/category_icons.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../core/notify/rules.dart';
import '../../data/repos/category_repo.dart';
import '../notifications/reminder_sheet.dart';

const categoryTypeLabels = {
  CategoryType.focus: '집중',
  CategoryType.waste: '낭비',
  CategoryType.neutral: '일반',
};

/// 새 카테고리 / 카테고리 편집 시트 (디자인 가이드 6절, 04-m1-weekly 5.9절).
/// 결과 = 만든(또는 고친) 카테고리 id, 보관·닫기면 null.
Future<int?> showCategoryEditSheet(BuildContext context, {CategoryEntry? editing, CategoryType? initialType}) =>
    showAppSheet<int>(context, (_) => _CategoryEditSheet(editing: editing, initialType: initialType));

class _CategoryEditSheet extends ConsumerStatefulWidget {
  const _CategoryEditSheet({this.editing, this.initialType});

  final CategoryEntry? editing;
  final CategoryType? initialType;

  @override
  ConsumerState<_CategoryEditSheet> createState() => _CategoryEditSheetState();
}

class _CategoryEditSheetState extends ConsumerState<_CategoryEditSheet> {
  late final TextEditingController _name;
  late CategoryType _type;
  String? _icon;
  late int _color;
  late String _group;
  late BlockAlarm _defaultAlarm = BlockAlarm.fromRule(decodeRule(widget.editing?.defaultAlarm));

  bool get _isEdit => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _name = TextEditingController(text: e?.name ?? '')..addListener(() => setState(() {}));
    _type = e != null ? categoryTypeOf(e.type) : (widget.initialType ?? CategoryType.focus);
    _icon = e?.icon;
    _color = e?.color ?? categoryPalettes[_type]!.first;
    _group = defaultGroupFor(_type);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _setType(CategoryType t) => setState(() {
        _type = t;
        if (!categoryPalettes[t]!.contains(_color)) _color = categoryPalettes[t]!.first;
        _group = defaultGroupFor(t);
      });

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final repo = ref.read(categoryRepoProvider);
    final now = ref.read(clockProvider)().millisecondsSinceEpoch;
    final nav = Navigator.of(context);
    final e = widget.editing;
    if (e == null) {
      final id = await repo.create(name: name, type: _type.name, color: _color, icon: _icon, now: now);
      if (_type == CategoryType.focus && !_defaultAlarm.isEmpty) await repo.setDefaultAlarm(id, encodeRule(_defaultAlarm.toRule()));
      nav.pop(id);
      return;
    }
    if (e.type != _type.name) {
      var action = PendingPlanAction.toActual;
      final pending = _type != CategoryType.focus ? await repo.pendingPlanCount(e.id) : 0;
      if (!mounted) return;
      if (pending > 0) {
        final choice = await askChoice<PendingPlanAction?>(
          context,
          title: '아직 확인 안 한 목표가 $pending개 있어요',
          message: '${categoryTypeLabels[_type]}은 목표를 둘 수 없어요. 이 목표들을 어떻게 할까요?\n이미 확인한 목표는 목표 표시만 지워지고 기록은 남아요. 지난 통계도 바뀌어요.',
          choices: [('취소', null), ('삭제', PendingPlanAction.delete), ('기록으로 바꾸기', PendingPlanAction.toActual)],
        );
        if (choice == null) return;
        action = choice;
      } else {
        final ok = await confirm(
          context,
          title: '종류를 바꿀까요?',
          message: _type == CategoryType.focus ? '지난 통계도 바뀌어요.' : '이미 확인한 목표는 목표 표시만 지워지고 기록은 남아요. 지난 통계도 바뀌어요.',
          ok: '바꾸기',
        );
        if (!ok) return;
      }
      await repo.changeType(e.id, _type.name, action: action, now: now);
    }
    await repo.updateBasics(e.id, name: name, color: _color, icon: _icon);
    await repo.setDefaultAlarm(e.id, _type == CategoryType.focus && !_defaultAlarm.isEmpty ? encodeRule(_defaultAlarm.toRule()) : null);
    nav.pop(e.id);
  }

  Future<void> _archive() async {
    final e = widget.editing!;
    final nav = Navigator.of(context);
    final ok = await confirm(context, title: '"${e.name}"을 보관할까요?', message: '지난 기록은 그대로 남고, 입력 목록에서만 빠져요. 보관함에서 되살릴 수 있어요.', ok: '보관');
    if (!ok) return;
    await ref.read(categoryRepoProvider).setArchived(e.id, true);
    nav.pop();
  }

  Future<void> _typeEmoji() async {
    final v = await askText(context, title: '이모지 직접 넣기', hint: '예: 🎯', maxLength: 8);
    if (v != null && v.trim().isNotEmpty) setState(() => _icon = v.trim());
  }

  @override
  Widget build(BuildContext context) {
    final name = _name.text.trim();
    final suggestions = suggestIcons(name, _type);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_isEdit ? '카테고리 고치기' : '새 카테고리', style: AppText.sheetTitle),
        const FieldLabel('이름'),
        TextField(
          key: const Key('categoryName'),
          controller: _name,
          maxLength: 20,
          autofocus: !_isEdit,
          decoration: const InputDecoration(hintText: '예: 토익', isDense: true),
        ),
        const FieldLabel('종류', trailing: '목표는 집중에서만 쓸 수 있어요'),
        Row(
          children: [
            for (final t in CategoryType.values) ...[
              Expanded(
                child: _SegButton(
                  label: categoryTypeLabels[t]!,
                  sub: t == CategoryType.focus ? '목표·기록' : '기록만',
                  selected: _type == t,
                  onTap: () => _setType(t),
                ),
              ),
              if (t != CategoryType.neutral) const SizedBox(width: 8),
            ],
          ],
        ),
        FieldLabel('아이콘', trailing: name.isEmpty ? null : '"$name"에 어울리는 것'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in suggestions) _IconChoice(selected: _icon == e, onTap: () => setState(() => _icon = e), child: Text(e, style: const TextStyle(fontSize: 20))),
            _IconChoice(
              selected: _icon == null,
              onTap: () => setState(() => _icon = null),
              child: CategoryIcon(name: name.isEmpty ? '?' : name, color: _color, size: 24),
            ),
            _IconChoice(selected: false, wide: true, onTap: _typeEmoji, child: Text('이모지 직접', style: AppText.label.copyWith(color: AppColors.ink))),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final g in iconGroups.keys)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: GestureDetector(
                    onTap: () => setState(() => _group = g),
                    child: Highlighted(
                      on: _group == g,
                      child: Text(g, style: AppText.label.copyWith(color: _group == g ? AppColors.ink : AppColors.sub, fontWeight: _group == g ? FontWeight.w600 : FontWeight.w400)),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          children: [
            for (final e in iconGroups[_group]!)
              _IconChoice(selected: _icon == e, onTap: () => setState(() => _icon = e), child: Text(e, style: const TextStyle(fontSize: 20))),
          ],
        ),
        FieldLabel('색', trailing: switch (_type) {
          CategoryType.focus => '집중은 파랑 계열',
          CategoryType.waste => '낭비는 빨강·분홍 계열',
          CategoryType.neutral => '일반은 회색·초록 계열',
        }),
        Row(
          children: [
            for (final c in categoryPalettes[_type]!)
              GestureDetector(
                onTap: () => setState(() => _color = c),
                child: Container(
                  width: 30,
                  height: 30,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: Color(c),
                    shape: BoxShape.circle,
                    border: _color == c ? Border.all(color: AppColors.ink, width: 2.5) : null,
                    boxShadow: _color == c ? [BoxShadow(color: AppColors.paper, spreadRadius: -4)] : null,
                  ),
                ),
              ),
          ],
        ),
        if (_type == CategoryType.focus)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('기본 알림', style: AppText.body),
            subtitle: Text('이 카테고리의 새 목표에 쓰여요', style: AppText.label),
            trailing: Text(_defaultAlarm.label, style: AppText.body.copyWith(color: AppColors.sub)),
            onTap: () async {
              final a = await showBlockAlarmSheet(context, _defaultAlarm, title: '기본 알림');
              if (a != null) setState(() => _defaultAlarm = a);
            },
          ),
        const SizedBox(height: 14),
        Row(
          children: [
            Text('미리보기', style: AppText.label),
            const SizedBox(width: 10),
            CategorySticker(name: name.isEmpty ? '이름' : name, icon: _icon, color: _color, type: _type, selected: true),
          ],
        ),
        SheetActions(
          primary: _isEdit ? '저장' : '만들기',
          onPrimary: name.isEmpty ? null : _save,
          leading: _isEdit ? [TextButton(onPressed: _archive, child: const Text('보관'))] : const [],
        ),
      ],
    );
  }
}

class _SegButton extends StatelessWidget {
  const _SegButton({required this.label, required this.sub, required this.selected, required this.onTap});

  final String label;
  final String sub;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.sticker),
            border: Border.all(color: selected ? AppColors.ink : AppColors.rule, width: 1.2),
          ),
          child: Column(
            children: [
              Text(label, style: AppText.body.copyWith(fontWeight: FontWeight.w600, color: selected ? AppColors.onInk : AppColors.ink)),
              Text(sub, style: AppText.label.copyWith(fontSize: 11, color: selected ? AppColors.onInk.withValues(alpha: .7) : AppColors.sub)),
            ],
          ),
        ),
      );
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({required this.child, required this.selected, required this.onTap, this.wide = false});

  final Widget child;
  final bool selected;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: wide ? null : 42,
          height: 42,
          padding: wide ? const EdgeInsets.symmetric(horizontal: 12) : null,
          alignment: wide ? null : Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? AppColors.ink : Colors.transparent, width: 2),
          ),
          child: wide ? Row(mainAxisSize: MainAxisSize.min, children: [child]) : child,
        ),
      );
}

/// 카테고리 스티커 (입력 시트·미리보기). 종류에 따라 바탕 형광펜 색.
class CategorySticker extends StatelessWidget {
  const CategorySticker({
    super.key,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
    this.selected = false,
    this.onTap,
    this.onLongPress,
  });

  final String name;
  final String? icon;
  final int color;
  final CategoryType type;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  factory CategorySticker.of(CategoryEntry c, {bool selected = false, VoidCallback? onTap, VoidCallback? onLongPress}) =>
      CategorySticker(
        name: c.name,
        icon: c.icon,
        color: c.color,
        type: categoryTypeOf(c.type),
        selected: selected,
        onTap: onTap,
        onLongPress: onLongPress,
      );

  @override
  Widget build(BuildContext context) {
    final tint = switch (type) {
      CategoryType.focus => AppColors.tintBlue,
      CategoryType.waste => AppColors.tintPink,
      CategoryType.neutral => AppColors.recNeutral,
    };
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? tint : AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.sticker),
          border: Border.all(color: selected ? AppColors.ink : AppColors.rule, width: selected ? 1.8 : 1.2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CategoryIcon(name: name, color: color, icon: icon, size: 24),
            const SizedBox(height: 4),
            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.label.copyWith(color: AppColors.ink, fontSize: 12.5)),
          ],
        ),
      ),
    );
  }
}
