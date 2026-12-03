import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/blocks/auto_confirm.dart';
import 'package:time_tracker/core/blocks/block_info.dart';
import 'package:time_tracker/core/blocks/layout.dart';
import 'package:time_tracker/core/blocks/overlap.dart';
import 'package:time_tracker/core/blocks/totals.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/core/format.dart';
import 'package:time_tracker/core/recurrence.dart';
import 'package:time_tracker/core/time/period.dart';

int ms(int y, int m, int d, int h, [int min = 0]) => DateTime(y, m, d, h, min).millisecondsSinceEpoch;

Span at(int d, int h1, int h2, {int m1 = 0, int m2 = 0}) {
  final s = ms(2026, 12, d, h1, m1);
  // h2가 h1보다 작으면 다음 날
  final e = h2 > h1 || (h2 == h1 && m2 > m1) ? ms(2026, 12, d, h2, m2) : ms(2026, 12, d + 1, h2, m2);
  return Span(s, e);
}

BlockInfo blk(int id, BlockKind k, CategoryType t, Span s, {int cat = 1}) =>
    BlockInfo(id: id, kind: k, type: t, span: s, categoryId: cat);

void main() {
  group('범위 (period)', () {
    test('논리적 하루 = 04:00 ~ 다음 날 04:00', () {
      final r = dayRange(DateTime(2026, 12, 1));
      expect(r.start, ms(2026, 12, 1, 4));
      expect(r.end, ms(2026, 12, 2, 4));
    });

    test('주 범위 = 시작일 04시 ~ 7일 뒤 04시', () {
      final r = weekRange(DateTime(2026, 11, 29));
      expect(r.start, ms(2026, 11, 29, 4));
      expect(r.end, ms(2026, 12, 6, 4));
    });

    test('기록 단위 맞춤', () {
      expect(snapDown(DateTime(2026, 12, 1, 13, 47), 30), DateTime(2026, 12, 1, 13, 30));
      expect(snapUp(DateTime(2026, 12, 1, 13, 47), 30), DateTime(2026, 12, 1, 14, 0));
      expect(snapUp(DateTime(2026, 12, 1, 14, 0), 60), DateTime(2026, 12, 1, 14, 0));
      expect(snapUp(DateTime(2026, 12, 1, 23, 10), 60), DateTime(2026, 12, 2, 0, 0));
    });

    test('하루 시작 기준 분', () {
      expect(minuteOfLogicalDay(DateTime(2026, 12, 2, 1, 30), DateTime(2026, 12, 1)), 21 * 60 + 30);
      expect(timeAtMinute(DateTime(2026, 12, 1), 90), DateTime(2026, 12, 1, 5, 30));
    });
  });

  group('겹침 (overlap)', () {
    final base = at(1, 10, 14);

    test('앞·뒤·가운데·전부 잘라내기', () {
      expect(subtractSpans(base, [at(1, 9, 11)]), [at(1, 11, 14)]);
      expect(subtractSpans(base, [at(1, 13, 15)]), [at(1, 10, 13)]);
      expect(subtractSpans(base, [at(1, 11, 12)]), [at(1, 10, 11), at(1, 12, 14)]);
      expect(subtractSpans(base, [at(1, 9, 15)]), isEmpty);
      expect(subtractSpans(base, [at(1, 15, 16)]), [base]);
    });

    test('덮어쓰기: 겹친 블록만 바뀐다', () {
      final changes = overwrite(at(1, 11, 12), {1: base, 2: at(1, 15, 16)});
      expect(changes, hasLength(1));
      expect(changes.single.id, 1);
      expect(changes.single.pieces, [at(1, 10, 11), at(1, 12, 14)]);
    });

    test('빈 시간만 채우기', () {
      expect(fillGaps(at(1, 9, 17), [at(1, 10, 11), at(1, 14, 15)]), [at(1, 9, 10), at(1, 11, 14), at(1, 15, 17)]);
      expect(fillGaps(at(1, 10, 11), [at(1, 9, 12)]), isEmpty);
    });
  });

  group('배치 (layout)', () {
    final day = dayRange(DateTime(2026, 12, 1));

    test('목표·기록이 겹치면 좌/우, 아니면 전체', () {
      final placed = layoutDay([
        blk(1, BlockKind.plan, CategoryType.focus, at(1, 13, 16)),
        blk(2, BlockKind.actual, CategoryType.focus, at(1, 13, 14)),
        blk(3, BlockKind.actual, CategoryType.waste, at(1, 20, 21)),
      ], day);
      Side side(int id) => placed.firstWhere((p) => p.block.id == id).side;
      expect(side(1), Side.left);
      expect(side(2), Side.right);
      expect(side(3), Side.full);
    });

    test('필터: 목표만이면 겹침 분할 없음', () {
      final placed = layoutDay([
        blk(1, BlockKind.plan, CategoryType.focus, at(1, 13, 16)),
        blk(2, BlockKind.actual, CategoryType.focus, at(1, 13, 14)),
      ], day, filter: ViewFilter.plan);
      expect(placed, hasLength(1));
      expect(placed.single.side, Side.full);
    });

    test('하루 경계를 넘는 블록은 그날 범위로 잘린다', () {
      final placed = layoutDay([blk(1, BlockKind.actual, CategoryType.neutral, at(1, 2, 6, m1: 0))], day);
      // 12/1 02:00~06:00 → 12/1 하루(04시 시작)에는 04~06만
      expect(placed.single.visible, Span(ms(2026, 12, 1, 4), ms(2026, 12, 1, 6)));
    });
  });

  group('합계 (totals)', () {
    test('집중·낭비·목표 집중, 범위 밖은 잘라서', () {
      final day = dayRange(DateTime(2026, 12, 1));
      final t = totalsIn([
        blk(1, BlockKind.actual, CategoryType.focus, at(1, 9, 12)),
        blk(2, BlockKind.actual, CategoryType.waste, at(1, 23, 2)), // 다음 날 02시까지 → 하루 안
        blk(3, BlockKind.actual, CategoryType.focus, at(2, 3, 5)), // 12/2 03~05 → 12/1 하루엔 03~04만
        blk(4, BlockKind.plan, CategoryType.focus, at(1, 13, 16)),
        blk(5, BlockKind.actual, CategoryType.neutral, at(1, 12, 13)),
      ], day);
      expect(t.focus, 4 * 60);
      expect(t.waste, 3 * 60);
      expect(t.neutral, 60);
      expect(t.planFocus, 3 * 60);
    });

    test('낭비가 가장 많은 2시간 구간', () {
      final week = weekRange(DateTime(2026, 11, 29));
      final blocks = [
        blk(1, BlockKind.actual, CategoryType.waste, at(1, 23, 1)),
        blk(2, BlockKind.actual, CategoryType.waste, at(2, 23, 0)),
        blk(3, BlockKind.actual, CategoryType.waste, at(3, 15, 16)),
      ];
      expect(peakWasteHour(blocks, week), 23);
      expect(formatHourWindow(23), '23~01시');
      expect(peakWasteHour(const [], week), isNull);
    });

    test('낭비 시간대는 하루 끝과 다음 하루 시작을 잇지 않는다 (5.17절)', () {
      final week = weekRange(DateTime(2026, 11, 29));
      // 03~04시(하루 끝)와 04~05시(다음 하루 시작)에만 낭비 → 03~05시가 아니라 04~06시 구간이 뽑혀야 함
      final blocks = [
        blk(1, BlockKind.actual, CategoryType.waste, at(1, 3, 5)),
      ];
      expect(peakWasteHour(blocks, week), isNot(3));
    });

    test('가장 많이 쓴 낭비 카테고리, 가장 많은 값', () {
      final week = weekRange(DateTime(2026, 11, 29));
      final blocks = [
        blk(1, BlockKind.actual, CategoryType.waste, at(1, 20, 21), cat: 7),
        blk(2, BlockKind.actual, CategoryType.waste, at(1, 21, 0), cat: 8),
      ];
      expect(topWasteCategory(blocks, week), 8);
      expect(mostCommon(['a', 'b', 'b']), 'b');
      expect(mostCommon(<String>[]), isNull);
    });
  });

  group('자동 확정', () {
    test('조금도 겹치지 않는 목표만', () {
      final ids = plansToAutoConfirm(
        [PlanCandidate(1, at(1, 9, 10)), PlanCandidate(2, at(1, 13, 16)), PlanCandidate(3, at(1, 20, 21))],
        [at(1, 15, 17), at(1, 21, 22)],
      );
      expect(ids, [1, 3]);
    });

    test('처리할 날: through 다음 날 ~ 어제, 첫 실행은 없음', () {
      expect(daysToProcess(DateTime(2026, 11, 28), DateTime(2026, 12, 1)),
          [DateTime(2026, 11, 29), DateTime(2026, 11, 30)]);
      expect(daysToProcess(DateTime(2026, 11, 30), DateTime(2026, 12, 1)), isEmpty);
      expect(daysToProcess(null, DateTime(2026, 12, 1)), isEmpty);
    });
  });

  group('반복', () {
    final start = DateTime(2026, 12, 1); // 화

    test('매일·평일·요일', () {
      expect(occurrences(rule: RepeatRule.daily, start: start, from: start, to: DateTime(2026, 12, 3)), hasLength(3));
      final weekdays = occurrences(rule: RepeatRule.weekdays, start: start, from: start, to: DateTime(2026, 12, 7));
      expect(weekdays.map((d) => d.day), [1, 2, 3, 4, 7]);
      final monWed = occurrences(
        rule: RepeatRule.weekly,
        weekdayMask: weekdayBit(DateTime.monday) | weekdayBit(DateTime.wednesday),
        start: start,
        from: start,
        to: DateTime(2026, 12, 14),
      );
      expect(monWed.map((d) => d.day), [2, 7, 9, 14]);
    });

    test('끝나는 날·시작 전은 제외', () {
      final r = occurrences(
        rule: RepeatRule.daily,
        start: start,
        until: DateTime(2026, 12, 2),
        from: DateTime(2026, 11, 28),
        to: DateTime(2026, 12, 10),
      );
      expect(r, [DateTime(2026, 12, 1), DateTime(2026, 12, 2)]);
    });

    test('처음 생성 범위 = 8주 또는 끝나는 날', () {
      expect(initialHorizon(start, null), DateTime(2027, 1, 25));
      expect(initialHorizon(start, DateTime(2026, 12, 10)), DateTime(2026, 12, 10));
    });
  });

  group('아이콘·문구', () {
    test('이름 낱말로 추천, 없으면 종류 기본 묶음', () {
      expect(suggestIcons('토익 900', CategoryType.focus), ['📝', '🔤', '🎧', '📚']);
      expect(suggestIcons('헬스장', CategoryType.focus).first, '🏋️');
      expect(suggestIcons('zzz', CategoryType.waste), iconGroups['폰·쉼']!.take(4).toList());
      expect(initialOf('토익'), '토');
      expect(initialOf('sns'), 'S');
    });

    test('모든 묶음은 14개, 팔레트는 6색', () {
      for (final g in iconGroups.values) {
        expect(g, hasLength(14));
      }
      for (final p in categoryPalettes.values) {
        expect(p, hasLength(6));
      }
    });

    test('시간 문구', () {
      expect(formatDurationKo(190), '3시간 10분');
      expect(formatDurationKo(30), '30분');
      expect(formatDurationShort(190), '3h10');
      expect(formatDurationShort(180), '3h');
      expect(formatDurationShort(30), '30m');
      expect(formatDurationShort(0), '–');
      expect(formatElapsed(const Duration(hours: 1, minutes: 24, seconds: 10)), '01:24:10');
      expect(percent(18, 20), 90);
      expect(percent(9, 7), 128);
      expect(percent(5, null), isNull);
    });
  });
}
