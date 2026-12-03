/// 타임라인·Weekly 배치: 하루 범위로 자르고, 목표·기록이 겹치면 좌/우로 나눈다.
///
/// 설계: docs/design/04-m1-weekly.md 5.3절, 디자인 가이드 5절.
library;

import '../time/period.dart';
import 'block_info.dart';

enum ViewFilter { all, plan, actual }

enum Side { full, left, right }

class PlacedBlock {
  const PlacedBlock({required this.block, required this.visible, required this.side});

  final BlockInfo block;

  /// 하루 범위 안으로 자른 구간.
  final Span visible;
  final Side side;
}

/// [day] 범위에 걸친 블록을 배치한다.
/// 목표와 기록이 겹치면 목표 = 왼쪽, 기록 = 오른쪽. 같은 종류끼리는 겹치지 않는다고 가정.
List<PlacedBlock> layoutDay(List<BlockInfo> blocks, Span day, {ViewFilter filter = ViewFilter.all}) {
  final shown = blocks.where((b) {
    if (filter == ViewFilter.plan && b.kind != BlockKind.plan) return false;
    if (filter == ViewFilter.actual && b.kind != BlockKind.actual) return false;
    return b.span.overlaps(day);
  }).toList();

  return [
    for (final b in shown)
      PlacedBlock(
        block: b,
        visible: b.span.intersect(day)!,
        side: shown.any((o) => o.kind != b.kind && o.span.overlaps(b.span) && o.span.overlaps(day))
            ? (b.kind == BlockKind.plan ? Side.left : Side.right)
            : Side.full,
      ),
  ];
}
