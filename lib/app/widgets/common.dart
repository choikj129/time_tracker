import 'package:flutter/material.dart';

import '../../core/category_icons.dart';
import '../theme/app_colors.dart';
import '../theme/app_shape.dart';
import '../theme/app_text.dart';

/// 카테고리 아이콘: 이모지, 없으면 이름 첫 글자를 카테고리 색 동그라미에 (디자인 가이드 7절).
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({super.key, required this.name, required this.color, this.icon, this.size = 22});

  final String name;
  final int color;
  final String? icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (icon != null && icon!.isNotEmpty) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(child: Text(icon!, style: TextStyle(fontSize: size * 0.82, height: 1))),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: Color(color), shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        initialOf(name),
        style: TextStyle(fontSize: size * 0.5, fontWeight: FontWeight.w700, color: Colors.white, height: 1),
      ),
    );
  }
}

/// 바텀시트 틀: 손잡이 + 위쪽 둥근 모서리(22) + 키보드만큼 올림.
Future<T?> showAppSheet<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
      builder: (ctx) => Padding(
        // 키보드 + 기기 내비게이션 바(3버튼) 위로 (실기기 피드백 2026-12-02, TC-NF-17).
        // 키보드가 열리면 padding.bottom은 0이 되므로 겹쳐 더해지지 않는다.
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom + MediaQuery.paddingOf(ctx).bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(color: AppColors.rule, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              Builder(builder: builder),
            ],
          ),
        ),
      ),
    );

/// 하단 버튼 줄: [닫기] + [주 행동].
class SheetActions extends StatelessWidget {
  const SheetActions({super.key, required this.primary, this.onPrimary, this.secondary = '닫기', this.onSecondary, this.leading = const []});

  final String primary;
  final VoidCallback? onPrimary;
  final String secondary;
  final VoidCallback? onSecondary;
  final List<Widget> leading;

  @override
  Widget build(BuildContext context) {
    final close = PillButton(label: secondary, onPressed: onSecondary ?? () => Navigator.of(context).maybePop());
    final main = PillButton(label: primary, filled: true, onPressed: onPrimary);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: leading.isEmpty
          ? Row(children: [Expanded(child: close), const SizedBox(width: 10), Expanded(flex: 2, child: main)])
          : Row(children: [...leading, const Spacer(), close, const SizedBox(width: 10), main]),
    );
  }
}

/// 알약 버튼. filled = 먹색 채움, 아니면 테두리.
class PillButton extends StatelessWidget {
  const PillButton({super.key, required this.label, this.onPressed, this.filled = false, this.dense = false});

  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final pad = dense ? const EdgeInsets.symmetric(horizontal: 12, vertical: 6) : const EdgeInsets.symmetric(horizontal: 18, vertical: 12);
    final style = TextStyle(fontFamily: AppText.fontFamily, fontSize: dense ? 13 : 14.5, fontWeight: FontWeight.w600);
    const shape = StadiumBorder();
    if (filled) {
      return FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.ink,
          foregroundColor: AppColors.onInk,
          disabledBackgroundColor: AppColors.rule,
          padding: pad,
          minimumSize: Size.zero,
          tapTargetSize: dense ? MaterialTapTargetSize.shrinkWrap : MaterialTapTargetSize.padded,
          shape: shape,
          textStyle: style,
        ),
        child: Text(label),
      );
    }
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        side: BorderSide(color: AppColors.rule, width: 1.2),
        padding: pad,
        minimumSize: Size.zero,
        tapTargetSize: dense ? MaterialTapTargetSize.shrinkWrap : MaterialTapTargetSize.padded,
        shape: shape,
        textStyle: style,
      ),
      child: Text(label),
    );
  }
}

/// 흰 카드 (모서리 16, 카드 그림자).
class PaperCard extends StatelessWidget {
  const PaperCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color, this.onTap});

  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: AppShadow.card,
      ),
      // 카드 안의 ListTile·InkWell이 바탕색 위에 물결을 그리도록.
      child: Material(type: MaterialType.transparency, child: child),
    );
    if (onTap == null) return box;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: box);
  }
}

/// 작은 라벨 + 오른쪽 보조.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Row(
          children: [
            Text(text, style: AppText.label.copyWith(color: AppColors.ink, fontWeight: FontWeight.w600)),
            const Spacer(),
            if (trailing != null) Text(trailing!, style: AppText.label),
          ],
        ),
      );
}

/// 토스트 (아래 짧은 안내).
void showToast(BuildContext context, String message) {
  // 시트·대화상자(PopupRoute) 안에서는 SnackBar가 그 아래 화면에 떠 가려진다 → 맨 위 오버레이에 띄운다 (04-m1 5.18절)
  if (ModalRoute.of(context) is PopupRoute) {
    _OverlayToast.show(context, message);
    return;
  }
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)));
}

/// 시트 위 안내 (SnackBar와 같은 모양, 2초).
class _OverlayToast {
  static OverlayEntry? _current;

  static void show(BuildContext context, String message) {
    final overlay = Overlay.of(context, rootOverlay: true);
    _current?.remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => Positioned(
        left: 16,
        right: 16,
        top: MediaQuery.of(ctx).padding.top + 16,
        child: IgnorePointer(
          child: Material(
            color: AppColors.ink,
            elevation: 6,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Text(message, style: AppText.body.copyWith(color: AppColors.onInk)),
            ),
          ),
        ),
      ),
    );
    _current = entry;
    overlay.insert(entry);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (_current == entry) _current = null;
      if (entry.mounted) entry.remove();
    });
  }
}

/// 확인 창. 결과 = 고른 버튼 값.
Future<T?> askChoice<T>(BuildContext context, {required String title, String? message, required List<(String, T)> choices}) =>
    showDialog<T>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: AppText.sheetTitle.copyWith(fontSize: 18)),
        content: message == null ? null : Text(message, style: AppText.body),
        actions: [
          for (final c in choices) TextButton(onPressed: () => Navigator.of(ctx).pop(c.$2), child: Text(c.$1)),
        ],
      ),
    );

Future<bool> confirm(BuildContext context, {required String title, String? message, String ok = '확인', String cancel = '취소'}) async =>
    await askChoice<bool>(context, title: title, message: message, choices: [(cancel, false), (ok, true)]) ?? false;

/// 한 줄/여러 줄 글 입력 창.
Future<String?> askText(BuildContext context, {required String title, String? initial, String? hint, int maxLines = 1, int? maxLength}) {
  final controller = TextEditingController(text: initial);
  final result = showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title, style: AppText.sheetTitle.copyWith(fontSize: 18)),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLines: maxLines,
        maxLength: maxLength,
        decoration: InputDecoration(hintText: hint),
        onSubmitted: maxLines == 1 ? (v) => Navigator.of(ctx).pop(v) : null,
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('취소')),
        TextButton(onPressed: () => Navigator.of(ctx).pop(controller.text), child: const Text('확인')),
      ],
    ),
  );
  // 창이 닫히는 애니메이션이 끝난 뒤 정리.
  result.whenComplete(() => Future<void>.delayed(const Duration(milliseconds: 400), controller.dispose));
  return result;
}

/// 점선 (세로·가로). 목표 블록, 빈 추가 칩.
class DashedLinePainter extends CustomPainter {
  const DashedLinePainter({required this.color, this.strokeWidth = 2, this.dash = 4, this.gap = 3, this.vertical = true});

  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;
  final bool vertical;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth;
    final length = vertical ? size.height : size.width;
    var pos = 0.0;
    while (pos < length) {
      final end = (pos + dash).clamp(0, length).toDouble();
      if (vertical) {
        canvas.drawLine(Offset(strokeWidth / 2, pos), Offset(strokeWidth / 2, end), paint);
      } else {
        canvas.drawLine(Offset(pos, strokeWidth / 2), Offset(end, strokeWidth / 2), paint);
      }
      pos += dash + gap;
    }
  }

  @override
  bool shouldRepaint(DashedLinePainter old) => old.color != color || old.strokeWidth != strokeWidth;
}

/// 점선 둥근 테두리 (빈 추가 칩).
class DashedBorderPainter extends CustomPainter {
  const DashedBorderPainter({required this.color, this.radius = 16});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
        d += 7;
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter old) => old.color != color;
}

/// 선택 탭·필터 밑줄 형광펜 (디자인 가이드 6절).
class Highlighted extends StatelessWidget {
  const Highlighted({super.key, required this.child, required this.on});

  final Widget child;
  final bool on;

  @override
  Widget build(BuildContext context) {
    if (!on) return child;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(left: -2, right: -2, bottom: 1, height: 7, child: Container(color: AppColors.highlight)),
        child,
      ],
    );
  }
}

/// 보기 필터: 전체 / 목표만 / 기록만.
class FilterTabs<T> extends StatelessWidget {
  const FilterTabs({super.key, required this.values, required this.labels, required this.selected, required this.onChanged});

  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          for (var i = 0; i < values.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(values[i]),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Highlighted(
                    on: values[i] == selected,
                    child: Text(
                      labels[i],
                      style: AppText.label.copyWith(
                        fontSize: 13,
                        color: values[i] == selected ? AppColors.ink : AppColors.sub,
                        fontWeight: values[i] == selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
}
