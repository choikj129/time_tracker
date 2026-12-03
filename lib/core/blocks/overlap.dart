/// 같은 종류 블록 겹침 처리: 덮어쓰기 / 빈 시간만 채우기.
///
/// 설계: docs/design/04-m1-weekly.md 5.4절.
library;

import '../time/period.dart';

/// [a]에서 [cuts]를 뺀 나머지 구간들(시간 순).
List<Span> subtractSpans(Span a, Iterable<Span> cuts) {
  var pieces = <Span>[a];
  for (final c in cuts) {
    final next = <Span>[];
    for (final p in pieces) {
      if (!p.overlaps(c)) {
        next.add(p);
        continue;
      }
      if (p.start < c.start) next.add(Span(p.start, c.start));
      if (c.end < p.end) next.add(Span(c.end, p.end));
    }
    pieces = next;
  }
  pieces.sort((x, y) => x.start.compareTo(y.start));
  return pieces;
}

/// 덮어쓰기 결과: 기존 블록 하나가 어떻게 바뀌는지.
class OverwriteChange {
  const OverwriteChange(this.id, this.pieces);

  final int id;

  /// 남는 구간. 비면 삭제, 1개면 수정, 2개면 수정 + 새 행.
  final List<Span> pieces;
}

/// 새 구간 [incoming]이 [existing](id → 구간)을 덮어쓸 때 바뀌는 블록들.
/// 겹치지 않는 블록은 결과에 없다.
List<OverwriteChange> overwrite(Span incoming, Map<int, Span> existing) => [
      for (final e in existing.entries)
        if (e.value.overlaps(incoming)) OverwriteChange(e.key, subtractSpans(e.value, [incoming])),
    ];

/// 빈 시간만 채우기: [incoming] 중 [existing]과 겹치지 않는 구간들.
List<Span> fillGaps(Span incoming, Iterable<Span> existing) => subtractSpans(incoming, existing);
