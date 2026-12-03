import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../core/blocks/block_info.dart';
import '../../core/format.dart';
import '../../core/month.dart';
import '../../core/time/day_boundary.dart';
import 'widget_data.dart';

/// 홈 화면 위젯 그림 (설계 09-m6 2절). 논리 320×320, 칸 위치는 Kotlin 레이아웃의 투명 칸과 같은 비율.
/// 주간: 머리 0~56, 그리드 x 22~309(열 41씩), 합계 줄 포함. 월간: 머리 0~56, 요일 56~74, 6줄 74~314(40씩), x 6~314(칸 44씩).
/// 위 세로 좌표는 높이 320 기준이고, 실제 그림은 위젯 칸 비율에 맞춘 높이로 그리며 세로 좌표만 비례해 늘린다 (09-m6 2절 "위젯 비율").
const widgetSize = Size(320, 320);

/// 위젯 그림은 앱 화면 모드와 무관하게 밝은 색 (설계 12).
const _light = AppPalette.light;

/// 위젯 칸 세로/가로 비율 → 그림 크기 (폭 320, 비율 0.6~1.8).
Size widgetSizeFor(double? aspect) {
  final a = (aspect == null || aspect.isNaN || aspect <= 0) ? 1.0 : aspect.clamp(0.6, 1.8);
  return Size(widgetSize.width, (widgetSize.width * a).roundToDouble());
}

TextStyle _t(double size, {FontWeight w = FontWeight.w400, Color? c}) =>
    TextStyle(fontFamily: 'Pretendard', fontSize: size, fontWeight: w, color: c ?? _light.ink, height: 1.15, decoration: TextDecoration.none);

/// 위젯 그림 공통 틀 (흰 카드, 모서리 16).
class _Frame extends StatelessWidget {
  const _Frame({required this.size, required this.child});

  final Size size;
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery(
        data: MediaQueryData(size: size),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Container(
            width: size.width,
            height: size.height,
            decoration: BoxDecoration(color: _light.card, borderRadius: BorderRadius.circular(16)),
            child: child,
          ),
        ),
      );
}

class WeeklyWidgetImage extends StatelessWidget {
  const WeeklyWidgetImage({super.key, required this.data, this.size = widgetSize});

  final WeeklyWidgetData data;
  final Size size;

  static const _gutter = 22.0, _col = 41.0;

  double get _k => size.height / widgetSize.height;
  double get _top => 56 * _k;
  double get _dayH => 14 * _k;
  double get _gridH => 216 * _k;

  Color _fill(WidgetBlock b) => switch (b.type) {
        CategoryType.focus => _light.recFocus,
        CategoryType.waste => _light.recWaste,
        CategoryType.neutral => _light.recNeutral,
      };

  /// 1시간 이상 블록에 이름 (설계 22 1절). 기록과 겹친 목표는 생략.
  Widget? _label(WidgetBlock b, double h) {
    if (b.label.isEmpty || h < _gridH / 24 - 0.01 || planCoveredByRecord(b, data.blocks)) return null;
    final color = b.plan ? _light.pen : (b.type == CategoryType.neutral ? _light.sub : _light.ink);
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 1, 1, 0),
      child: Text(
        b.label,
        maxLines: ((h - 2) / 8.2).floor().clamp(1, 20),
        overflow: TextOverflow.clip,
        style: _t(7, c: color, w: FontWeight.w600).copyWith(height: 1.1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _Frame(
        size: size,
        child: Stack(
          children: [
            // 머리
            Positioned(
              left: 12,
              right: 12,
              top: 8 * _k,
              height: 44,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(data.title, style: _t(14, w: FontWeight.w700)),
                      const Spacer(),
                      if (data.rate != null) Text('시간 달성률 ${data.rate}%', style: _t(11, c: _light.pen, w: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(data.focus ?? '이번 주 집중 목표를 적어요', maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(12, c: data.focus == null ? _light.sub : _light.pen, w: FontWeight.w600)),
                ],
              ),
            ),
            // 요일 머리
            for (var i = 0; i < 7; i++)
              Positioned(
                left: _gutter + _col * i,
                width: _col,
                top: _top,
                height: _dayH,
                child: Center(
                  child: Text(
                    '${weekdayNames[data.dates[i].weekday - 1]} ${data.dates[i].day}',
                    style: _t(9.5, w: i == data.todayIndex ? FontWeight.w700 : FontWeight.w400, c: i == data.todayIndex ? _light.pen : _light.sub),
                  ),
                ),
              ),
            // 오늘 열 바탕
            if (data.todayIndex != null)
              Positioned(left: _gutter + _col * data.todayIndex!, width: _col, top: _top + _dayH, height: _gridH, child: Container(color: _light.today)),
            // 시간 눈금 (6시간마다)
            for (var h = 0; h <= 24; h += 6)
              Positioned(
                left: 0,
                width: _gutter - 2,
                top: _top + _dayH + _gridH * h / 24 - 5,
                child: Text(((data.dayStartHour + h) % 24).toString().padLeft(2, '0'), textAlign: TextAlign.right, style: _t(8, c: _light.sub)),
              ),
            for (var h = 0; h <= 24; h += 6)
              Positioned(left: _gutter, width: _col * 7, top: _top + _dayH + _gridH * h / 24, height: .6, child: Container(color: _light.rule)),
            // 블록
            for (final b in data.blocks)
              Positioned(
                left: _gutter + _col * b.day + (b.plan ? 2 : 3),
                width: _col - (b.plan ? 4 : 6),
                top: _top + _dayH + _gridH * b.from,
                height: ((b.to - b.from) * _gridH).clamp(1.5, _gridH),
                child: Container(
                  decoration: BoxDecoration(
                    color: b.plan ? null : _fill(b),
                    border: b.plan ? Border.all(color: _light.pen, width: 1) : Border(left: BorderSide(color: Color(b.color), width: 2)),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: _label(b, (b.to - b.from) * _gridH),
                ),
              ),
            // 지금
            if (data.todayIndex != null && data.nowFraction != null && data.nowFraction! >= 0 && data.nowFraction! <= 1)
              Positioned(left: _gutter + _col * data.todayIndex!, width: _col, top: _top + _dayH + _gridH * data.nowFraction!, height: 1.5, child: Container(color: _light.red)),
            // 합계
            for (var i = 0; i < 7; i++)
              Positioned(
                left: _gutter + _col * i,
                width: _col,
                top: _top + _dayH + _gridH + 4 * _k,
                child: Column(
                  children: [
                    Text(formatDurationShort(data.focusMinutes[i]), style: _t(9, c: _light.pen, w: FontWeight.w600)),
                    Text(formatDurationShort(data.wasteMinutes[i]), style: _t(9, c: _light.red, w: FontWeight.w600)),
                  ],
                ),
              ),
            Positioned(left: 2, top: _top + _dayH + _gridH + 4 * _k, child: Text('집중\n낭비', style: _t(7.5, c: _light.sub))),
          ],
        ),
      );
}

class MonthlyWidgetImage extends StatelessWidget {
  const MonthlyWidgetImage({super.key, required this.data, this.size = widgetSize});

  final MonthlyWidgetData data;
  final Size size;

  static const _left = 6.0, _cell = 44.0;

  double get _k => size.height / widgetSize.height;
  double get _rowH => 40 * _k;
  double get _top => 74 * _k;

  @override
  Widget build(BuildContext context) {
    final header = data.goal ?? '';
    return _Frame(
      size: size,
      child: Stack(
        children: [
          Positioned(
            left: 12,
            right: 12,
            top: 8 * _k,
            height: 44,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('${data.month}월', style: _t(14, w: FontWeight.w700)),
                    const Spacer(),
                    if (data.rate != null) Text('시간 달성률 ${data.rate}%', style: _t(11, c: _light.pen, w: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 3),
                Text(header.isEmpty ? '이번 달 목표를 세워 보세요' : header, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(11, c: header.isEmpty ? _light.sub : _light.pen, w: FontWeight.w600)),
              ],
            ),
          ),
          for (var c = 0; c < 7; c++)
            Positioned(
              left: _left + _cell * c,
              width: _cell,
              top: 58 * _k,
              child: Center(child: Text(weekdayNames[(data.weekStart - 1 + c) % 7], style: _t(9.5, c: _light.sub))),
            ),
          for (var r = 0; r < 6; r++)
            for (var c = 0; c < 7; c++)
              if (data.grid[r][c] != null) _cellAt(r, c, data.grid[r][c]!),
        ],
      ),
    );
  }

  Widget _cellAt(int r, int c, DateTime d) {
    final key = dateKeyOf(d);
    final level = data.levels[key] ?? 0;
    final inMonth = d.month == data.month;
    final isToday = d == data.today;
    final dark = level >= 3;
    return Positioned(
      left: _left + _cell * c + 1,
      width: _cell - 2,
      top: _top + _rowH * r + _k,
      height: _rowH - 2 * _k,
      child: Opacity(
        opacity: inMonth ? 1 : .35,
        child: Container(
          decoration: BoxDecoration(
            color: level == 0 ? _light.paper : _light.pen.withValues(alpha: focusLevelOpacity[level]),
            borderRadius: BorderRadius.circular(5),
            border: isToday ? Border.all(color: _light.ink, width: 1.6) : null,
          ),
          padding: const EdgeInsets.only(top: 2),
          child: Column(
            children: [
              Text('${d.day}', style: _t(10, w: FontWeight.w600, c: dark ? Colors.white : _light.ink)),
              if (data.memo.contains(key)) Text('•', style: _t(9, c: dark ? Colors.white : _light.pen)),
              if (data.events[key] != null) Text(data.events[key]!, maxLines: 1, overflow: TextOverflow.clip, style: _t(7.5, c: dark ? Colors.white : _light.ink)),
            ],
          ),
        ),
      ),
    );
  }
}

/// 주간 요약 위젯 크기 (설계 17): 폭 320, 높이 = 320 × 비율(0.35~1.0, 없으면 0.5).
Size summarySizeFor(double? aspect) {
  final a = (aspect == null || aspect.isNaN || aspect <= 0) ? .5 : aspect.clamp(.35, 1.0);
  return Size(widgetSize.width, (widgetSize.width * a).roundToDouble());
}

/// F-WG06 주간 요약 (4×2): 요일별 집중·낭비 막대 + 머리·합계 (설계 17). 높이 160 기준 좌표를 비례.
class WeeklySummaryImage extends StatelessWidget {
  const WeeklySummaryImage({super.key, required this.data, this.size = const Size(320, 160)});

  final WeeklyWidgetData data;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final k = size.height / 160;
    final maxMin = [60, ...data.focusMinutes, ...data.wasteMinutes].reduce((a, b) => a > b ? a : b);
    final chartTop = 34 * k, chartH = size.height - chartTop - 40 * k;
    const left = 14.0, col = (320 - 28) / 7;
    final focus = data.focusMinutes.fold<int>(0, (a, b) => a + b), waste = data.wasteMinutes.fold<int>(0, (a, b) => a + b);
    double barH(int m) => m <= 0 ? 0 : (m / maxMin * chartH).clamp(2, chartH).toDouble();
    return _Frame(
      size: size,
      child: Stack(
        children: [
          Positioned(
            left: 12,
            right: 12,
            top: 8 * k,
            child: Row(
              children: [
                Text(data.title, style: _t(13, w: FontWeight.w700)),
                const Spacer(),
                if (data.rate != null) Text('시간 달성률 ${data.rate}%', style: _t(10.5, c: _light.pen, w: FontWeight.w600)),
              ],
            ),
          ),
          if (data.todayIndex != null)
            Positioned(
              left: left + col * data.todayIndex!,
              width: col,
              top: chartTop - 4,
              height: chartH + 18 * k + 4,
              child: Container(decoration: BoxDecoration(color: _light.today, borderRadius: BorderRadius.circular(6))),
            ),
          Positioned(left: left, right: left, top: chartTop + chartH, height: .8, child: Container(color: _light.rule)),
          for (var i = 0; i < 7; i++) ...[
            Positioned(
              key: ValueKey('sum-focus-$i'),
              left: left + col * i + col / 2 - 9,
              width: 8,
              top: chartTop + chartH - barH(data.focusMinutes[i]),
              height: barH(data.focusMinutes[i]),
              child: Container(decoration: BoxDecoration(color: _light.pen, borderRadius: BorderRadius.circular(2))),
            ),
            Positioned(
              key: ValueKey('sum-waste-$i'),
              left: left + col * i + col / 2 + 1,
              width: 8,
              top: chartTop + chartH - barH(data.wasteMinutes[i]),
              height: barH(data.wasteMinutes[i]),
              child: Container(decoration: BoxDecoration(color: _light.red, borderRadius: BorderRadius.circular(2))),
            ),
            Positioned(
              left: left + col * i,
              width: col,
              top: chartTop + chartH + 3 * k,
              child: Text(
                weekdayNames[data.dates[i].weekday - 1],
                textAlign: TextAlign.center,
                style: _t(9.5, w: i == data.todayIndex ? FontWeight.w700 : FontWeight.w400, c: i == data.todayIndex ? _light.pen : _light.sub),
              ),
            ),
          ],
          Positioned(
            left: 12,
            right: 12,
            bottom: 8 * k,
            child: Text('집중 ${formatDurationShort(focus)} · 낭비 ${formatDurationShort(waste)}', style: _t(10.5, c: _light.sub)),
          ),
        ],
      ),
    );
  }
}

/// F-WG07 오늘 타임라인 (설계 22 3절): 오늘 보기 축소판, 하루를 12시간씩 두 줄.
/// 높이 320 기준: 머리 0~44, 본문 48~312(1시간 = 22px). 줄마다 눈금 20 + 레인 128, 줄 사이 8.
class TodayTimelineImage extends StatelessWidget {
  const TodayTimelineImage({super.key, required this.data, this.size = widgetSize});

  final TodayTimelineData data;
  final Size size;

  static const _gutterW = 20.0, _laneW = 128.0, _colW = 156.0, _left = 8.0;

  double get _k => size.height / widgetSize.height;
  double get _top => 48 * _k;
  double get _bodyH => 264 * _k;

  double _gx(int c) => _left + _colW * c;
  double _lx(int c) => _gx(c) + _gutterW;

  /// 하루 안 위치(0~1) → 줄 c 안의 세로 위치.
  double _y(int c, double f) => _top + (f - c / 2) * 2 * _bodyH;

  Color _fill(WidgetBlock b) => switch (b.type) {
        CategoryType.focus => _light.recFocus,
        CategoryType.waste => _light.recWaste,
        CategoryType.neutral => _light.recNeutral,
      };

  Widget? _label(WidgetBlock b, double h) {
    if (b.label.isEmpty || h < 11 || planCoveredByRecord(b, data.blocks)) return null;
    final color = b.plan ? _light.pen : (b.type == CategoryType.neutral ? _light.sub : _light.ink);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 1, 2, 0),
      child: Text(b.label, maxLines: h >= 22 ? 2 : 1, overflow: TextOverflow.ellipsis, style: _t(9, c: color, w: FontWeight.w600).copyWith(height: 1.1)),
    );
  }

  /// 블록을 줄 경계에서 나눈 조각들.
  Iterable<(int, double, double, WidgetBlock)> _segments(bool plan) sync* {
    for (final b in data.blocks.where((b) => b.plan == plan)) {
      for (var c = 0; c < 2; c++) {
        final from = b.from < c / 2 ? c / 2 : b.from;
        final to = b.to > (c + 1) / 2 ? (c + 1) / 2 : b.to;
        if (to > from) yield (c, from, to, b);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hourH = _bodyH / 12;
    final now = data.nowFraction;
    return _Frame(
      size: size,
      child: Stack(
        children: [
          // 머리: 날짜 + 오늘 집중·낭비
          Positioned(
            left: 12,
            right: 12,
            top: 10 * _k,
            child: Row(
              children: [
                Text(data.title, style: _t(14, w: FontWeight.w700)),
                const Spacer(),
                Text('집중 ${formatDurationShort(data.focusMinutes)}', style: _t(11, c: _light.pen, w: FontWeight.w600)),
                Text(' · ', style: _t(11, c: _light.sub)),
                Text('낭비 ${formatDurationShort(data.wasteMinutes)}', style: _t(11, c: _light.red, w: FontWeight.w600)),
              ],
            ),
          ),
          for (var c = 0; c < 2; c++) ...[
            // 1시간 눈금
            for (var h = 0; h <= 12; h++)
              Positioned(left: _lx(c), width: _laneW, top: _top + hourH * h, height: .5, child: Container(color: _light.rule)),
            // 2시간마다 숫자
            for (var h = 0; h < 12; h += 2)
              Positioned(
                left: _gx(c),
                width: _gutterW - 3,
                top: _top + hourH * h - 5,
                child: Text(((data.dayStartHour + c * 12 + h) % 24).toString().padLeft(2, '0'), textAlign: TextAlign.right, style: _t(8, c: _light.sub)),
              ),
          ],
          // 기록 (채움 + 카테고리 색 막대)
          for (final (c, from, to, b) in _segments(false))
            Positioned(
              left: _lx(c) + 2,
              width: _laneW - 4,
              top: _y(c, from),
              height: ((to - from) * 2 * _bodyH).clamp(1.5, _bodyH),
              child: Container(
                decoration: BoxDecoration(color: _fill(b), border: Border(left: BorderSide(color: Color(b.color), width: 2.5)), borderRadius: BorderRadius.circular(3)),
                child: _label(b, (to - from) * 2 * _bodyH),
              ),
            ),
          // 목표 (테두리) — 기록 위에 그려 겹쳐도 보이게
          for (final (c, from, to, b) in _segments(true))
            Positioned(
              left: _lx(c) + 1,
              width: _laneW - 2,
              top: _y(c, from),
              height: ((to - from) * 2 * _bodyH).clamp(1.5, _bodyH),
              child: Container(
                decoration: BoxDecoration(border: Border.all(color: _light.pen, width: 1), borderRadius: BorderRadius.circular(3)),
                child: _label(b, (to - from) * 2 * _bodyH),
              ),
            ),
          // 지금
          if (now != null && now >= 0 && now <= 1)
            Positioned(
              key: const ValueKey('timeline-now'),
              left: _lx(now < .5 ? 0 : 1),
              width: _laneW,
              top: _y(now < .5 ? 0 : 1, now),
              height: 1.5,
              child: Container(color: _light.red),
            ),
        ],
      ),
    );
  }
}
