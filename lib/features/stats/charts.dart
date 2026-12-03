import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text.dart';
import '../../core/format.dart';
import '../../core/stats.dart';
import 'stats_state.dart';

/// 통계 차트 (08-m5 3절): 라이브러리 없이 디자인 가이드 색으로 그린다.

/// 추세: 집중·낭비 막대 + 시간 달성률 선. 막대 묶음 탭 → [onTap].
class TrendChart extends StatelessWidget {
  const TrendChart({super.key, required this.points, required this.onTap});

  final List<TrendPoint> points;
  final ValueChanged<TrendPoint> onTap;

  static const _height = 140.0;

  @override
  Widget build(BuildContext context) {
    final maxMin = points.fold<int>(60, (m, p) => [m, p.focus, p.waste].reduce((a, b) => a > b ? a : b));
    final maxRate = points.fold<int>(100, (m, p) => (p.rate ?? 0) > m ? p.rate! : m);
    return Column(
      children: [
        SizedBox(
          height: _height,
          child: Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final p in points)
                    Expanded(
                      child: GestureDetector(
                        key: ValueKey('trend-${p.label}'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onTap(p),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _bar(p.focus / maxMin, AppColors.pen),
                            const SizedBox(width: 2),
                            _bar(p.waste / maxMin, AppColors.red),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _RateLine(points.map((p) => p.rate).toList(), maxRate)))),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 0; i < points.length; i++) Expanded(child: Text(_axisLabel(i), textAlign: TextAlign.center, style: AppText.timeTick.copyWith(fontSize: 9.5))),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _legend(AppColors.pen, '집중'),
            _legend(AppColors.red, '낭비'),
            _legend(AppColors.pencil, '시간 달성률'),
          ],
        ),
      ],
    );
  }

  /// "M/N" 키 → "N주"(달이 바뀌는 칸만 "M월\nN주"), 월 추세는 그대로.
  String _axisLabel(int i) {
    final l = points[i].label;
    if (!l.contains('/')) return l;
    final parts = l.split('/');
    final prevMonth = i == 0 ? null : points[i - 1].label.split('/').first;
    return prevMonth == parts[0] ? '${parts[1]}주' : '${parts[0]}월\n${parts[1]}주';
  }

  Widget _bar(double ratio, Color c) => Container(
        width: 6,
        height: (ratio.clamp(0, 1) * (_height - 10)).toDouble() + (ratio > 0 ? 2 : 0),
        decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)),
      );

  Widget _legend(Color c, String label) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          children: [
            Container(width: 10, height: 3, color: c),
            const SizedBox(width: 4),
            Text(label, style: AppText.label.copyWith(fontSize: 11)),
          ],
        ),
      );
}

class _RateLine extends CustomPainter {
  _RateLine(this.rates, this.max);

  final List<int?> rates;
  final int max;

  @override
  void paint(Canvas canvas, Size size) {
    if (rates.isEmpty) return;
    final w = size.width / rates.length;
    final paint = Paint()
      ..color = AppColors.pencil
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    final dot = Paint()..color = AppColors.pencil;
    Offset? prev;
    for (var i = 0; i < rates.length; i++) {
      final r = rates[i];
      if (r == null) {
        prev = null;
        continue;
      }
      final pt = Offset(w * i + w / 2, size.height - 6 - (r / max).clamp(0, 1) * (size.height - 12));
      if (prev != null) canvas.drawLine(prev, pt, paint);
      canvas.drawCircle(pt, 2.2, dot);
      prev = pt;
    }
    // 100% 기준선
    final y = size.height - 6 - (100 / max) * (size.height - 12);
    canvas.drawLine(Offset(0, y), Offset(size.width, y), Paint()
      ..color = AppColors.rule
      ..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(_RateLine old) => old.rates != rates || old.max != max;
}

/// 가로 막대 한 줄: 이름 · 막대 · 시간.
class HBar extends StatelessWidget {
  const HBar({super.key, required this.label, required this.minutes, required this.max, required this.color, this.leading});

  final String label;
  final int minutes;
  final int max;
  final Color color;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 6)],
            SizedBox(width: 72, child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body.copyWith(fontSize: 13))),
            Expanded(
              child: LayoutBuilder(
                builder: (_, c) => Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    height: 10,
                    width: max <= 0 ? 0 : (minutes / max).clamp(0, 1) * c.maxWidth,
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(width: 56, child: Text(formatDurationShort(minutes), textAlign: TextAlign.right, style: AppText.timeTick.copyWith(color: AppColors.ink))),
          ],
        ),
      );
}

/// 요일 × 시 히트맵.
class HeatmapGrid extends StatelessWidget {
  const HeatmapGrid({super.key, required this.grid, required this.color, required this.dayStartHour, required this.weekStart});

  final List<List<int>> grid;
  final Color color;
  final int dayStartHour;
  final int weekStart;

  static const _opacity = [0.0, 0.18, 0.38, 0.6, 0.85];

  @override
  Widget build(BuildContext context) {
    final max = grid.expand((r) => r).fold<int>(0, (m, v) => v > m ? v : m);
    return Column(
      children: [
        for (var r = 0; r < 7; r++)
          Row(
            children: [
              SizedBox(width: 18, child: Text(weekdayNames[(weekStart - 1 + r) % 7], style: AppText.label.copyWith(fontSize: 10))),
              for (var c = 0; c < 24; c++)
                Expanded(
                  child: Container(
                    height: 14,
                    margin: const EdgeInsets.all(0.7),
                    decoration: BoxDecoration(
                      color: heatLevel(grid[r][c], max) == 0 ? AppColors.rule.withValues(alpha: .35) : color.withValues(alpha: _opacity[heatLevel(grid[r][c], max)]),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ],
          ),
        const SizedBox(height: 2),
        Row(
          children: [
            const SizedBox(width: 18),
            for (var c = 0; c < 24; c += 6)
              Expanded(
                flex: 6,
                child: Text(((dayStartHour + c) % 24).toString().padLeft(2, '0'), style: AppText.timeTick.copyWith(fontSize: 9.5)),
              ),
          ],
        ),
      ],
    );
  }
}

/// 비율 막대 (목표 처리 상태).
class RatioBar extends StatelessWidget {
  const RatioBar({super.key, required this.parts});

  /// (라벨, 값, 색)
  final List<(String, int, Color)> parts;

  @override
  Widget build(BuildContext context) {
    final total = parts.fold<int>(0, (s, p) => s + p.$2);
    if (total == 0) return Text('목표가 없어요', style: AppText.label);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Row(
            children: [
              for (final p in parts)
                if (p.$2 > 0) Expanded(flex: p.$2, child: Container(height: 12, color: p.$3)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 12,
          children: [
            for (final p in parts) Text('${p.$1} ${percent(p.$2, total)}%', style: AppText.label.copyWith(color: AppColors.ink)),
          ],
        ),
      ],
    );
  }
}

/// 회고 추세 (F-A08, 설계 11): 행 Q1~Q3, 열 = 추세 기간. O = pen, △ = pencil, X = red, 없음 = 빈 원. 열 탭 → [onTap].
class ReviewDots extends StatelessWidget {
  const ReviewDots({super.key, required this.columns, required this.onTap});

  final List<ReviewColumn> columns;
  final ValueChanged<ReviewColumn> onTap;

  static const rows = ['Q1 시간', 'Q2 집중', 'Q3 방해'];

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (var r = 0; r < 3; r++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(width: 52, child: Text(rows[r], style: AppText.timeTick.copyWith(fontSize: 10))),
                  for (final c in columns)
                    Expanded(
                      child: GestureDetector(
                        key: ValueKey('review-${c.label}-$r'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onTap(c),
                        child: Center(child: _dot(c.marks[r])),
                      ),
                    ),
                ],
              ),
            ),
          Row(
            children: [
              const SizedBox(width: 52),
              for (var i = 0; i < columns.length; i++)
                Expanded(child: Text(_axis(i), textAlign: TextAlign.center, style: AppText.timeTick.copyWith(fontSize: 9.5))),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (m, l) in const [('O', 'O'), ('T', '△'), ('X', 'X'), (null, '없음')])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(children: [_dot(m), const SizedBox(width: 4), Text(l, style: AppText.label.copyWith(fontSize: 11))]),
                ),
            ],
          ),
        ],
      );

  String _axis(int i) {
    final l = columns[i].label;
    if (!l.contains('/')) return l;
    final parts = l.split('/');
    final prev = i == 0 ? null : columns[i - 1].label.split('/').first;
    return prev == parts[0] ? '${parts[1]}주' : '${parts[0]}월\n${parts[1]}주';
  }

  static Widget _dot(String? mark) {
    final color = switch (mark) {
      'O' => AppColors.pen,
      'T' => AppColors.pencil,
      'X' => AppColors.red,
      _ => null,
    };
    return Semantics(
      label: switch (mark) { 'O' => 'O', 'T' => '△', 'X' => 'X', _ => '없음' },
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: color == null ? Border.all(color: AppColors.rule, width: 1.4) : null,
        ),
      ),
    );
  }
}
