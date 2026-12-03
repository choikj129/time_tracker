import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/blocks/block_info.dart';
import 'package:time_tracker/core/blocks/gaps.dart';
import 'package:time_tracker/core/time/period.dart';

/// 설계 15 (F-T08). 하루 시작 04시.
void main() {
  int ms(int d, int h, [int m = 0]) => DateTime(2026, 12, d, h, m).millisecondsSinceEpoch;
  BlockInfo rec(int id, int d, int h1, int m1, int h2, int m2) =>
      BlockInfo(id: id, kind: BlockKind.actual, type: CategoryType.focus, span: Span(ms(d, h1, m1), ms(d, h2, m2)));
  final day1 = dayRange(DateTime(2026, 12, 1), dayStartHour: 4);

  test('미기록 구간 (TC-TD-11)', () {
    final blocks = [
      rec(1, 1, 9, 0, 11, 0),
      rec(2, 1, 11, 5, 12, 0),
      rec(3, 1, 13, 0, 13, 30), // 실행 중 타이머(지금까지)
      BlockInfo(id: 4, kind: BlockKind.plan, type: CategoryType.focus, span: Span(ms(1, 15), ms(1, 16))),
    ];
    final now = ms(1, 13, 30);
    expect(unrecordedGaps(blocks, day1, now), [Span(ms(1, 4), ms(1, 9)), Span(ms(1, 12), ms(1, 13))]);
    // 지난 날: 하루 끝까지
    final later = ms(3, 10);
    expect(unrecordedGaps(blocks, day1, later).last, Span(ms(1, 13, 30), ms(2, 4)));
    // 미래 날: 없음
    expect(unrecordedGaps(blocks, dayRange(DateTime(2026, 12, 2), dayStartHour: 4), now), isEmpty);
    // 목표만 있는 지난 시간도 빗금
    expect(unrecordedGaps(blocks, day1, ms(1, 17)).last, Span(ms(1, 13, 30), ms(1, 17)));
  });

  test('짧은 틈 조절', () {
    final blocks = [rec(1, 1, 4, 0, 5, 0), rec(2, 1, 5, 12, 6, 0)];
    expect(unrecordedGaps(blocks, day1, ms(1, 6)), [Span(ms(1, 5), ms(1, 5, 12))]);
    expect(unrecordedGaps(blocks, day1, ms(1, 6), minMinutes: 15), isEmpty);
  });
}
