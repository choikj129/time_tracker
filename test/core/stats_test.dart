import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/blocks/block_info.dart';
import 'package:time_tracker/core/stats.dart';
import 'package:time_tracker/core/time/day_boundary.dart';
import 'package:time_tracker/core/time/period.dart';

/// 08-m5 5절 C4.
int ms(int d, int h, [int m = 0]) => DateTime(2026, 12, d, h, m).millisecondsSinceEpoch;
Span sp(int d1, int h1, int d2, int h2) => Span(ms(d1, h1), ms(d2, h2));
BlockInfo b(int id, BlockKind k, CategoryType t, Span s, {int cat = 1, String? status}) =>
    BlockInfo(id: id, kind: k, type: t, span: s, categoryId: cat, planStatus: status);

void main() {
  group('기간', () {
    test('일·주·월·직접과 이전 기간', () {
      final day = periodOf(PeriodKind.day, DateTime(2026, 12, 1));
      expect((day.start, day.end), (DateTime(2026, 12, 1), DateTime(2026, 12, 1)));
      expect(shiftPeriod(day, -1).start, DateTime(2026, 11, 30));

      final week = periodOf(PeriodKind.week, DateTime(2026, 12, 3));
      expect((week.start, week.end), (DateTime(2026, 11, 29), DateTime(2026, 12, 5)));
      expect(shiftPeriod(week, -1).start, DateTime(2026, 11, 22));

      final month = periodOf(PeriodKind.month, DateTime(2026, 12, 3));
      expect((month.start, month.end), (DateTime(2026, 11, 29), DateTime(2027, 1, 2)));
      expect(monthOfPeriod(month), (year: 2026, month: 12));
      final prev = shiftPeriod(month, -1);
      expect(monthOfPeriod(prev), (year: 2026, month: 11));
      final next = shiftPeriod(month, 1);
      expect(monthOfPeriod(next), (year: 2027, month: 1));
      expect(next.start, DateTime(2027, 1, 3));

      final custom = StatsPeriod(PeriodKind.custom, DateTime(2026, 12, 1), DateTime(2026, 12, 14));
      expect(custom.dayCount, 14);
      expect(shiftPeriod(custom, -1).start, DateTime(2026, 11, 17));
    });

    test('범위 = 하루 시작 04시 기준', () {
      final p = periodOf(PeriodKind.day, DateTime(2026, 12, 1));
      expect(p.span(4), Span(ms(1, 4), ms(2, 4)));
    });
  });

  group('요약', () {
    final span = sp(1, 4, 2, 4);
    final blocks = [
      b(1, BlockKind.actual, CategoryType.focus, sp(1, 9, 1, 12)),
      b(2, BlockKind.actual, CategoryType.waste, sp(1, 22, 1, 23)),
      b(3, BlockKind.actual, CategoryType.neutral, sp(1, 4, 1, 8)),
      b(4, BlockKind.plan, CategoryType.focus, sp(1, 9, 1, 11), status: 'done'),
      b(5, BlockKind.plan, CategoryType.focus, sp(1, 13, 1, 14), status: 'auto'),
      b(6, BlockKind.plan, CategoryType.focus, sp(1, 15, 1, 16), status: 'skipped'),
      b(7, BlockKind.plan, CategoryType.focus, sp(1, 20, 1, 21), status: 'pending'), // 아직 안 끝남
      b(8, BlockKind.actual, CategoryType.focus, Span(DateTime(2026, 11, 30, 9).millisecondsSinceEpoch, DateTime(2026, 11, 30, 10).millisecondsSinceEpoch)),
    ];

    test('합계·목표 집중·수행률·자동 비중·증감·미기록', () {
      final s = summarize(
        blocks: blocks,
        span: span,
        previous: blocks,
        previousSpan: Span(DateTime(2026, 11, 30, 4).millisecondsSinceEpoch, ms(1, 4)),
        nowMs: ms(1, 18),
        targetFromPlans: true,
        todos: (done: 3, total: 4),
      );
      expect((s.focus, s.waste, s.neutral, s.planFocus), (180, 60, 240, 300));
      expect(s.timeRate, 60); // 180 / 300
      expect(s.execRate, 75); // (했음 120 + 자동 60) / 끝난 목표 240 (20시 목표는 아직)
      expect(s.autoShare, 33); // 60 / 180
      expect(s.todoRate, 75);
      expect(s.focusDelta, 120); // 180 − 60
      expect(s.unrecorded, 14 * 60 - (180 + 60 + 240)); // 04~18시 = 14h
    });

    test('목표 지정·허용 낭비·수치 목표', () {
      final s = summarize(
        blocks: blocks,
        span: span,
        previous: const [],
        previousSpan: span,
        nowMs: ms(2, 5),
        target: 600,
        wasteLimit: 30,
        goal: (target: 10, result: 4),
      );
      expect((s.timeRate, s.wasteRate, s.goalRate), (30, 200, 40));
    });
  });

  test('카테고리 분포·히트맵(하루 경계 넘는 블록)·목표 vs 기록·최장 연속', () {
    final week = periodOf(PeriodKind.week, DateTime(2026, 12, 1)).span(4);
    final blocks = [
      b(1, BlockKind.actual, CategoryType.focus, sp(1, 9, 1, 12), cat: 1),
      b(2, BlockKind.actual, CategoryType.focus, sp(2, 9, 2, 10), cat: 2),
      b(3, BlockKind.actual, CategoryType.waste, sp(1, 23, 2, 2), cat: 3), // 화 23시 ~ 수 02시 → 논리적 화요일
      b(4, BlockKind.plan, CategoryType.focus, sp(1, 9, 1, 13), cat: 1, status: 'done'),
      b(5, BlockKind.plan, CategoryType.focus, sp(3, 9, 3, 10), cat: 2),
    ];
    final dist = categoryDistribution(blocks, week);
    expect(dist.map((d) => (d.categoryId, d.minutes)), [(1, 180), (3, 180), (2, 60)]);

    final heat = heatmap(blocks, week, CategoryType.waste);
    // 주 시작 일요일 → 화요일 = 행 2, 23시 = 열 19, 0·1시 = 열 20·21
    expect((heat[2][19], heat[2][20], heat[2][21]), (60, 60, 60));
    expect(heat[3].every((m) => m == 0), isTrue);
    expect(heatLevel(60, 60), 4);
    expect(heatLevel(0, 60), 0);

    final gv = goalVsRecord(blocks, week);
    expect(gv.rows.map((r) => (r.categoryId, r.plan, r.actual)), [(1, 240, 180), (2, 60, 60)]);
    expect(gv.status, {'done': 240, 'auto': 0, 'skipped': 0, 'pending': 60});

    expect(longestStreak({20261201, 20261202, 20261204, 20261205, 20261206}, 2026, 12, dateKeyOf), 3);
    expect(formatDelta(120), '▲2h');
    expect(formatDelta(-30), '▼30m');
    expect(formatDelta(0), '±0');
  });

  test('목표 vs 기록: 끝난 목표만 (4.1절)', () {
    final week = periodOf(PeriodKind.week, DateTime(2026, 12, 1)).span(4);
    final blocks = [
      b(1, BlockKind.plan, CategoryType.focus, sp(1, 9, 1, 11), status: 'done'),
      b(2, BlockKind.plan, CategoryType.focus, sp(3, 9, 3, 11)), // 아직 안 끝남
      b(3, BlockKind.actual, CategoryType.focus, sp(1, 9, 1, 10)),
      b(4, BlockKind.actual, CategoryType.focus, sp(2, 9, 2, 12)), // 지금 이후 기록은 비교 안 함
    ];
    final gv = goalVsRecord(blocks, week, nowMs: ms(2, 0));
    expect(gv.status, {'done': 120, 'auto': 0, 'skipped': 0, 'pending': 0});
    expect(gv.rows.single.plan, 120);
    expect(gv.rows.single.actual, 60);
  });

  test('낭비 원인 빈도 (TC-SS-11)', () {
    final span = sp(1, 4, 8, 4);
    BlockInfo w(int id, Span s, List<String> tags, {BlockKind k = BlockKind.actual, CategoryType t = CategoryType.waste}) =>
        BlockInfo(id: id, kind: k, type: t, span: s, tags: tags);
    final list = causeFrequency([
      w(1, sp(1, 21, 1, 23), ['env:집', 'emotion:피곤']),
      w(2, Span(ms(1, 1), ms(1, 5)), ['env:집']), // 기간 시작 전에 걸침 → 1시간만
      w(3, sp(2, 20, 2, 21), ['person:친구']),
      w(4, sp(2, 9, 2, 12), ['env:집'], t: CategoryType.focus), // 집중 기록 제외
      w(5, sp(2, 9, 2, 12), ['env:집'], k: BlockKind.plan), // 목표 제외
      w(6, sp(3, 9, 3, 10), ['옛태그']),
    ], span);
    expect(list.first, (group: 'env', value: '집', count: 2, minutes: 180));
    expect(list.map((c) => (c.group, c.value, c.count)).skip(1), [('emotion', '피곤', 1), ('person', '친구', 1), ('etc', '옛태그', 1)]);
    expect(causeFrequency([], span), isEmpty);
  });
}
