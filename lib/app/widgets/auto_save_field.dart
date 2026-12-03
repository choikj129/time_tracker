import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// 입력 후 0.6초 뒤 자동 저장되는 칸 (04-m1-weekly 5.14절).
/// 빈 값은 null로 저장. 밖에서 값이 바뀌면(다른 주로 이동 등) 입력 중이 아닐 때 반영.
///
/// 모양 = 줄 노트 (디자인 가이드 6절 v3.4, 설계 13): 질문([label])은 칸 위 작은 글씨, 적는 자리는 옅은 공책 줄,
/// 밑줄은 빈 칸 `rule` · 쓴 칸 `pen` · 쓰는 중 `pen` 굵게 + 옅은 남색 바탕. [filled] = 노란 메모지.
class AutoSaveField extends StatefulWidget {
  const AutoSaveField({
    super.key,
    required this.value,
    required this.onSave,
    this.label,
    this.hint,
    this.icon,
    this.minLines = 1,
    this.maxLines = 5,
    this.enabled = true,
    this.filled = false,
    this.onChanged,
  });

  final String? value;
  final ValueChanged<String?> onSave;
  final String? label;
  final String? hint;

  /// 질문 앞 아이콘(이모지, 예: 👀).
  final String? icon;
  final int minLines;
  final int maxLines;
  final bool enabled;

  /// 노란 메모지 (주간 자유 메모 등).
  final bool filled;

  /// 입력할 때마다 바로 (저장 전 값이 필요한 버튼용, 설계 10).
  final ValueChanged<String>? onChanged;

  /// 줄 간격.
  static const lineHeight = 22.0;

  @override
  State<AutoSaveField> createState() => _AutoSaveFieldState();
}

class _AutoSaveFieldState extends State<AutoSaveField> {
  late final _c = TextEditingController(text: widget.value ?? '');
  final _focus = FocusNode();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(AutoSaveField old) {
    super.didUpdateWidget(old);
    if (_debounce == null && (widget.value ?? '') != _c.text) _c.text = widget.value ?? '';
  }

  @override
  void dispose() {
    final pending = _debounce != null;
    _debounce?.cancel();
    if (pending) _flush();
    _focus.removeListener(_refresh);
    _focus.dispose();
    _c.dispose();
    super.dispose();
  }

  void _flush() {
    final v = _c.text.trim();
    widget.onSave(v.isEmpty ? null : _c.text);
  }

  void _changed(String v) {
    widget.onChanged?.call(v);
    setState(() {}); // 밑줄 색
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      _debounce = null;
      _flush();
    });
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    final written = _c.text.trim().isNotEmpty;
    final memo = widget.filled;
    final lineColor = memo ? AppColors.sub.withValues(alpha: .22) : AppColors.rule;
    final underline = memo
        ? BorderSide.none
        : BorderSide(color: focused || written ? AppColors.pen : AppColors.rule, width: focused ? 2 : 1.5);
    final style = AppText.body.copyWith(height: AutoSaveField.lineHeight / 14);

    final field = Container(
      key: const ValueKey('auto-save-area'),
      decoration: BoxDecoration(
        color: focused && !memo ? AppColors.tintBlue : null,
        borderRadius: underline == BorderSide.none ? null : const BorderRadius.vertical(top: Radius.circular(8)),
        border: Border(bottom: underline),
      ),
      padding: const EdgeInsets.fromLTRB(4, 3, 4, 4),
      child: CustomPaint(
        painter: _RuledLines(color: lineColor, lineHeight: AutoSaveField.lineHeight),
        child: TextField(
          controller: _c,
          focusNode: _focus,
          enabled: widget.enabled,
          minLines: widget.minLines,
          maxLines: widget.maxLines,
          onChanged: _changed,
          style: style,
          cursorColor: AppColors.pen,
          decoration: InputDecoration.collapsed(
            hintText: widget.hint,
            hintStyle: style.copyWith(color: AppColors.soft),
          ),
        ),
      ),
    );

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 2),
            child: Row(
              children: [
                if (widget.icon != null) ...[Text(widget.icon!, style: const TextStyle(fontSize: 12)), const SizedBox(width: 6)],
                Flexible(child: Text(widget.label!, style: AppText.label)),
              ],
            ),
          ),
        field,
      ],
    );
    if (!memo) return column;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      decoration: BoxDecoration(color: AppColors.note, borderRadius: BorderRadius.circular(14)),
      child: column,
    );
  }
}

/// 공책 줄 (글자 줄 높이마다 아래쪽 옅은 선).
class _RuledLines extends CustomPainter {
  const _RuledLines({required this.color, required this.lineHeight});

  final Color color;
  final double lineHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var y = lineHeight - .5; y < size.height - 1; y += lineHeight) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(_RuledLines old) => old.color != color || old.lineHeight != lineHeight;
}
