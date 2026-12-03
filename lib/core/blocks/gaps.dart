import '../time/period.dart';
import 'block_info.dart';
import 'overlap.dart';

/// 미기록 구간 (F-T08, 설계 15): [day] 안에서 지금([nowMs])까지 기록(실행 중 타이머 포함)이 없는 구간.
/// 목표 블록은 기록이 아니다. [minMinutes]보다 짧은 틈은 뺀다.
List<Span> unrecordedGaps(List<BlockInfo> blocks, Span day, int nowMs, {int minMinutes = 10}) {
  if (nowMs <= day.start) return const [];
  final until = Span(day.start, nowMs < day.end ? nowMs : day.end);
  final records = [
    for (final b in blocks)
      if (b.kind == BlockKind.actual) ?b.span.intersect(until),
  ];
  return subtractSpans(until, records).where((g) => g.length >= minMinutes * 60000).toList();
}
