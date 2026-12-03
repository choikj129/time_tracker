import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_shape.dart';
import '../../../app/theme/app_text.dart';
import '../../../app/widgets/common.dart';
import '../../../core/blocks/block_info.dart';
import '../../../core/blocks/gaps.dart';
import '../../../core/blocks/layout.dart';
import '../../../core/blocks/totals.dart';
import '../../../core/category_icons.dart';
import '../../../core/format.dart';
import '../../../core/time/period.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repos/block_repo.dart';

/// 화면에 그릴 블록: DB 행 또는 실행 중 타이머(live).
class ViewBlock {
  const ViewBlock({required this.info, this.row, this.category, this.live = false, this.title});

  final BlockInfo info;
  final TimeBlock? row;
  final CategoryEntry? category;
  final bool live;
  final String? title;

  String get label => title ?? category?.name ?? '';
}

/// DB 행 + 실행 중 타이머 → 화면 블록 목록.
List<ViewBlock> viewBlocksOf(List<TimeBlock> rows, Map<int, CategoryEntry> cats, {RunningTimer? running, int? nowMs}) => [
      for (final r in rows) ViewBlock(info: blockInfoOf(r, cats), row: r, category: cats[r.categoryId], title: r.title),
      if (running != null && nowMs != null && nowMs > running.startedAt)
        ViewBlock(
          info: BlockInfo(
            id: -1,
            kind: BlockKind.actual,
            type: categoryTypeOf(cats[running.categoryId]?.type ?? 'neutral'),
            span: Span(running.startedAt, nowMs),
            categoryId: running.categoryId,
          ),
          category: cats[running.categoryId],
          live: true,
          title: running.title,
        ),
    ];

Color _washOf(CategoryType t) => switch (t) {
      CategoryType.focus => AppColors.washFocus,
      CategoryType.waste => AppColors.washWaste,
      CategoryType.neutral => AppColors.washNeutral,
    };

Color _recFillOf(CategoryType t) => switch (t) {
      CategoryType.focus => AppColors.recFocus,
      CategoryType.waste => AppColors.recWaste,
      CategoryType.neutral => AppColors.recNeutral,
    };

/// 고른 구간 (탭 = 한 단위, 길게 눌러 끌기 = 범위).
class _Selection {
  _Selection(this.anchorMin, this.currentMin);

  final int anchorMin;
  int currentMin;
}

/// 분(하루 시작 기준) → 기록 단위로 맞춘 구간. [lo]·[hi]는 끌기 양 끝.
Span gridSpan(DateTime date, int lo, int hi, {required int dayStartHour, required int grid}) {
  final a = (lo < hi ? lo : hi).clamp(0, 24 * 60 - 1);
  final b = (lo < hi ? hi : lo).clamp(0, 24 * 60 - 1);
  final s = (a ~/ grid) * grid;
  final e = ((b ~/ grid) + 1) * grid;
  return Span(
    timeAtMinute(date, s, dayStartHour: dayStartHour).millisecondsSinceEpoch,
    timeAtMinute(date, e, dayStartHour: dayStartHour).millisecondsSinceEpoch,
  );
}

// ───────────────────────── 오늘 보기 타임라인 ─────────────────────────

/// S-01 세로 타임라인 (디자인 가이드 5절: 1시간 = 30px).
class DayTimeline extends StatefulWidget {
  const DayTimeline({
    super.key,
    required this.date,
    required this.blocks,
    required this.filter,
    required this.nowMs,
    required this.dayStartHour,
    required this.gridMinutes,
    required this.onAdd,
    required this.onEdit,
    this.scrollController,
  });

  static const hourHeight = 30.0;
  static const gutter = 40.0;

  final DateTime date;
  final List<ViewBlock> blocks;
  final ViewFilter filter;
  final int nowMs;
  final int dayStartHour;
  final int gridMinutes;
  final ValueChanged<Span> onAdd;
  final ValueChanged<TimeBlock> onEdit;
  final ScrollController? scrollController;

  @override
  State<DayTimeline> createState() => _DayTimelineState();
}

class _DayTimelineState extends State<DayTimeline> {
  _Selection? _sel;

  static const _h = DayTimeline.hourHeight;

  int _minAt(double y) => (y / _h * 60).floor();

  Span get _day => dayRange(widget.date, dayStartHour: widget.dayStartHour);

  void _finish(int lo, int hi) {
    final span = gridSpan(widget.date, lo, hi, dayStartHour: widget.dayStartHour, grid: widget.gridMinutes);
    setState(() => _sel = null);
    widget.onAdd(span);
  }

  @override
  Widget build(BuildContext context) {
    final day = _day;
    final infoById = {for (final b in widget.blocks) b.info.id: b};
    final placed = layoutDay(widget.blocks.map((b) => b.info).toList(), day, filter: widget.filter);
    final nowMin = (widget.nowMs - day.start) / 60000;
    final height = 24 * _h;

    return SizedBox(
      height: height + 8,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: DayTimeline.gutter,
            height: height,
            child: Stack(
              children: [
                // 시각 숫자는 모두 그 시간 칸 위쪽 안에 (5.18절)
                for (var i = 0; i < 24; i++)
                  Positioned(
                    top: i * _h + 1,
                    left: 0,
                    child: Text(((widget.dayStartHour + i) % 24).toString().padLeft(2, '0'), style: AppText.timeTick),
                  ),
              ],
            ),
          ),
          Expanded(
            child: LayoutBuilder(builder: (context, c) {
              final w = c.maxWidth;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => _finish(_minAt(d.localPosition.dy), _minAt(d.localPosition.dy)),
                onLongPressStart: (d) => setState(() => _sel = _Selection(_minAt(d.localPosition.dy), _minAt(d.localPosition.dy))),
                onLongPressMoveUpdate: (d) => setState(() => _sel?.currentMin = _minAt(d.localPosition.dy)),
                onLongPressEnd: (_) {
                  final s = _sel;
                  if (s != null) _finish(s.anchorMin, s.currentMin);
                },
                child: SizedBox(
                  height: height,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (var i = 0; i <= 24; i++)
                        Positioned(top: i * _h, left: 0, right: 0, child: Container(height: 1, color: AppColors.rule.withValues(alpha: .6))),
                      // 미기록 구간 빗금 (F-T08, 설계 15) — 블록 뒤
                      if (widget.filter != ViewFilter.plan)
                        for (final g in unrecordedGaps(widget.blocks.map((b) => b.info).toList(), day, widget.nowMs))
                          Positioned(
                            key: ValueKey('gap-${g.start}'),
                            top: (g.start - day.start) / 3600000 * _h,
                            height: g.length / 3600000 * _h,
                            left: 0,
                            right: 0,
                            child: const IgnorePointer(child: CustomPaint(painter: HatchPainter())),
                          ),
                      for (final p in placed) _dayBlock(p, infoById[p.block.id]!, day, w),
                      if (_sel != null) _selectionBox(_sel!, w),
                      if (nowMin >= 0 && nowMin <= 24 * 60) ...[
                        Positioned(top: nowMin / 60 * _h - 0.75, left: 0, right: 0, child: Container(height: 1.5, color: AppColors.red)),
                        Positioned(
                          top: nowMin / 60 * _h - 4,
                          left: -4,
                          child: Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.red, shape: BoxShape.circle)),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _selectionBox(_Selection s, double w) {
    final span = gridSpan(widget.date, s.anchorMin, s.currentMin, dayStartHour: widget.dayStartHour, grid: widget.gridMinutes);
    final top = (span.start - _day.start) / 3600000 * _h;
    final h = span.length / 3600000 * _h;
    return Positioned(
      top: top,
      left: 0,
      width: w,
      height: h,
      child: IgnorePointer(
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.highlight.withValues(alpha: .35),
            border: Border.all(color: AppColors.ink, width: 1.2),
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.topLeft,
          padding: const EdgeInsets.all(4),
          child: Text(formatClockRange(DateTime.fromMillisecondsSinceEpoch(span.start), DateTime.fromMillisecondsSinceEpoch(span.end)), style: AppText.label),
        ),
      ),
    );
  }

  Widget _dayBlock(PlacedBlock p, ViewBlock vb, Span day, double w) {
    final top = (p.visible.start - day.start) / 3600000 * _h;
    final h = (p.visible.length / 3600000 * _h).clamp(4.0, double.infinity);
    final left = p.side == Side.right ? w * .53 : 0.0;
    final width = p.side == Side.full ? w : w * .47;
    final isPlan = p.block.kind == BlockKind.plan;
    final catColor = Color(vb.category?.color ?? AppColors.soft.toARGB32());
    final status = vb.row?.planStatus;
    final faded = isPlan && status == 'skipped';
    final mark = switch (status) {
      'done' => ' ✓',
      'skipped' => ' ✕',
      'auto' => ' 자동',
      _ => '',
    };
    final showArrow = !vb.live && p.visible.end == p.block.span.end;
    final lineColor = isPlan ? AppColors.pencil : catColor;

    final label = Row(
      children: [
        if (vb.category != null && h >= 18) ...[
          CategoryIcon(name: vb.category!.name, color: vb.category!.color, icon: vb.category!.icon, size: 14),
          const SizedBox(width: 4),
        ],
        Expanded(
          child: Text(
            '${vb.label}$mark',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.blockLabel.copyWith(color: isPlan ? AppColors.sub : AppColors.ink),
          ),
        ),
      ],
    );

    return Positioned(
      top: top,
      left: left,
      width: width,
      height: h,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: vb.row == null ? null : () => widget.onEdit(vb.row!),
        child: Opacity(
          opacity: faded ? .45 : 1,
          child: Container(
            margin: const EdgeInsets.only(top: 1, bottom: 1),
            decoration: BoxDecoration(
              color: isPlan ? null : _washOf(p.block.type),
              borderRadius: const BorderRadius.horizontal(right: Radius.circular(AppRadius.timelineBlock)),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: showArrow ? 5 : 0,
                  width: isPlan ? 2 : 3,
                  child: isPlan
                      ? CustomPaint(painter: DashedLinePainter(color: AppColors.pencil, strokeWidth: 2))
                      : Container(color: lineColor),
                ),
                if (showArrow)
                  Positioned(left: -3, bottom: 0, child: CustomPaint(size: const Size(9, 6), painter: _ArrowHead(lineColor))),
                if (h >= 16) Padding(padding: const EdgeInsets.fromLTRB(9, 2, 6, 0), child: label),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ArrowHead extends CustomPainter {
  const _ArrowHead(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ArrowHead old) => old.color != color;
}

// ───────────────────────── Weekly 그리드 ─────────────────────────

/// S-02 7일 × 04~03시 (디자인 가이드 5절 Weekly).
class WeekGrid extends StatefulWidget {
  const WeekGrid({
    super.key,
    required this.weekStart,
    required this.today,
    required this.blocks,
    required this.filter,
    required this.dayStartHour,
    required this.gridMinutes,
    required this.onAdd,
    required this.onEdit,
    required this.onDayTap,
    this.nowMs,
  });

  static const hourHeight = 14.5;
  static const gutter = 26.0;

  final DateTime weekStart;
  final DateTime today;
  final List<ViewBlock> blocks;
  final ViewFilter filter;
  final int dayStartHour;
  final int gridMinutes;
  final void Function(DateTime date, Span span) onAdd;
  final ValueChanged<TimeBlock> onEdit;
  final ValueChanged<DateTime> onDayTap;

  /// 지금 — 있으면 미기록 구간 빗금을 그린다 (F-T08).
  final int? nowMs;

  @override
  State<WeekGrid> createState() => _WeekGridState();
}

class _WeekGridState extends State<WeekGrid> {
  int? _selDay;
  _Selection? _sel;

  static const _h = WeekGrid.hourHeight;

  int _minAt(double y) => (y / _h * 60).floor();

  void _finish(DateTime date, int lo, int hi) {
    setState(() {
      _sel = null;
      _selDay = null;
    });
    widget.onAdd(date, gridSpan(date, lo, hi, dayStartHour: widget.dayStartHour, grid: widget.gridMinutes));
  }

  @override
  Widget build(BuildContext context) {
    final dates = weekDates(widget.weekStart);
    final infos = widget.blocks.map((b) => b.info).toList();
    final byId = {for (final b in widget.blocks) b.info.id: b};
    final height = 24 * _h;

    Widget row(String label, List<Widget> cells) => Row(
          children: [
            SizedBox(width: WeekGrid.gutter, child: Text(label, style: AppText.timeTick.copyWith(fontSize: 10))),
            for (final c in cells) Expanded(child: c),
          ],
        );

    final totals = [for (final d in dates) totalsIn(infos, dayRange(d, dayStartHour: widget.dayStartHour))];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row('', [
          for (var i = 0; i < 7; i++)
            GestureDetector(
              onTap: () => widget.onDayTap(dates[i]),
              child: _dayHeader(dates[i], dates[i] == widget.today),
            ),
        ]),
        const SizedBox(height: 4),
        SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: WeekGrid.gutter,
                height: height,
                child: Stack(
                  children: [
                    for (var i = 0; i < 24; i += 2)
                      Positioned(
                        top: i * _h + 1,
                        child: Text(((widget.dayStartHour + i) % 24).toString().padLeft(2, '0'), style: AppText.timeTick.copyWith(fontSize: 10)),
                      ),
                  ],
                ),
              ),
              for (var i = 0; i < 7; i++)
                Expanded(child: _column(i, dates[i], layoutDay(infos, dayRange(dates[i], dayStartHour: widget.dayStartHour), filter: widget.filter), byId)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        row('집중', [for (final t in totals) _total(formatDurationShort(t.focus), AppColors.pen)]),
        row('낭비', [for (final t in totals) _total(formatDurationShort(t.waste), AppColors.red)]),
        row('목표', [for (final t in totals) _total(formatDurationShort(t.planFocus), AppColors.pencil)]),
      ],
    );
  }

  Widget _total(String v, Color c) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(v, textAlign: TextAlign.center, style: AppText.timeTick.copyWith(color: c, fontWeight: FontWeight.w600)),
      );

  Widget _dayHeader(DateTime d, bool isToday) => Column(
        children: [
          Text(weekdayNames[d.weekday - 1], style: AppText.label.copyWith(fontSize: 11)),
          const SizedBox(height: 2),
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: isToday ? BoxDecoration(color: AppColors.pen, shape: BoxShape.circle) : null,
            child: Text('${d.day}', style: AppText.label.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: isToday ? AppColors.onPen : AppColors.ink)),
          ),
        ],
      );

  Widget _column(int index, DateTime date, List<PlacedBlock> placed, Map<int, ViewBlock> byId) {
    final day = dayRange(date, dayStartHour: widget.dayStartHour);
    final isToday = date == widget.today;
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) => _finish(date, _minAt(d.localPosition.dy), _minAt(d.localPosition.dy)),
        onLongPressStart: (d) => setState(() {
          _selDay = index;
          _sel = _Selection(_minAt(d.localPosition.dy), _minAt(d.localPosition.dy));
        }),
        onLongPressMoveUpdate: (d) => setState(() => _sel?.currentMin = _minAt(d.localPosition.dy)),
        onLongPressEnd: (_) {
          final s = _sel;
          if (s != null) _finish(date, s.anchorMin, s.currentMin);
        },
        child: Container(
          height: 24 * _h,
          decoration: BoxDecoration(
            color: isToday ? AppColors.today : null,
            border: Border(left: BorderSide(color: AppColors.rule, width: .6)),
          ),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              for (var i = 2; i < 24; i += 2)
                Positioned(top: i * _h, left: 0, right: 0, child: Container(height: .6, color: AppColors.rule.withValues(alpha: .7))),
              if (widget.nowMs != null && widget.filter != ViewFilter.plan)
                for (final g in unrecordedGaps(widget.blocks.map((b) => b.info).toList(), day, widget.nowMs!))
                  Positioned(
                    key: ValueKey('wgap-$index-${g.start}'),
                    top: (g.start - day.start) / 3600000 * _h,
                    height: g.length / 3600000 * _h,
                    left: 0,
                    right: 0,
                    child: const IgnorePointer(child: CustomPaint(painter: HatchPainter(gap: 5))),
                  ),
              for (final p in placed) _weekBlock(p, byId[p.block.id]!, day, w),
              if (_selDay == index && _sel != null) _selection(date, day, w),
            ],
          ),
        ),
      );
    });
  }

  Widget _selection(DateTime date, Span day, double w) {
    final span = gridSpan(date, _sel!.anchorMin, _sel!.currentMin, dayStartHour: widget.dayStartHour, grid: widget.gridMinutes);
    return Positioned(
      top: (span.start - day.start) / 3600000 * _h,
      height: span.length / 3600000 * _h,
      left: 1,
      width: w - 2,
      child: IgnorePointer(
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.highlight.withValues(alpha: .5),
            border: Border.all(color: AppColors.ink),
            borderRadius: BorderRadius.circular(AppRadius.weeklyBlock),
          ),
        ),
      ),
    );
  }

  Widget _weekBlock(PlacedBlock p, ViewBlock vb, Span day, double w) {
    final top = (p.visible.start - day.start) / 3600000 * _h + 1;
    final h = (p.visible.length / 3600000 * _h - 2).clamp(3.0, double.infinity);
    final isPlan = p.block.kind == BlockKind.plan;
    final split = p.side != Side.full;
    final left = p.side == Side.right ? w / 2 + .5 : 1.5;
    final width = split ? w / 2 - 2 : w - 3;
    // 일반(휴식·수면 등)도 회색으로 이름 표시 (실기기 피드백 2026-12-02, TC-WK-11)
    final showName = h >= 22 && !split;
    final nameColor = isPlan
        ? AppColors.pen
        : switch (p.block.type) {
            CategoryType.waste => AppColors.red,
            CategoryType.neutral => AppColors.sub,
            _ => AppColors.pen,
          };
    return Positioned(
      top: top,
      left: left,
      width: width,
      height: h,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: vb.row == null ? null : () => widget.onEdit(vb.row!),
        child: Opacity(
          opacity: vb.row?.planStatus == 'skipped' ? .4 : 1,
          child: Container(
            decoration: BoxDecoration(
              color: isPlan ? null : _recFillOf(p.block.type),
              border: isPlan ? Border.all(color: AppColors.pen, width: 1.5) : null,
              borderRadius: BorderRadius.circular(AppRadius.weeklyBlock),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            alignment: Alignment.topCenter,
            child: showName
                ? Text(
                    vb.label,
                    maxLines: (h / 13).floor().clamp(1, 3),
                    overflow: TextOverflow.clip,
                    textAlign: TextAlign.center,
                    style: AppText.weeklyBlockLabel.copyWith(color: nameColor),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// 이모지 또는 첫 글자 (문자열용).
String iconOrInitial(CategoryEntry c) => c.icon ?? initialOf(c.name);

/// 미기록 구간 빗금 (F-T08, 설계 15): 45° 옅은 회색 선.
class HatchPainter extends CustomPainter {
  const HatchPainter({this.gap = 6});

  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.soft.withValues(alpha: .35)
      ..strokeWidth = 1;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var x = -size.height; x < size.width; x += gap) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(HatchPainter old) => old.gap != gap;
}
