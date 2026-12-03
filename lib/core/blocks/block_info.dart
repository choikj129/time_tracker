/// core 계산에 쓰는 블록 요약 (DB 행과 분리된 순수 Dart 값).
library;

import '../time/period.dart';

enum BlockKind { plan, actual }

enum CategoryType { focus, waste, neutral }

CategoryType categoryTypeOf(String s) => switch (s) {
      'focus' => CategoryType.focus,
      'waste' => CategoryType.waste,
      _ => CategoryType.neutral,
    };

BlockKind blockKindOf(String s) => s == 'plan' ? BlockKind.plan : BlockKind.actual;

class BlockInfo {
  const BlockInfo({
    required this.id,
    required this.kind,
    required this.type,
    required this.span,
    this.categoryId = 0,
    this.planStatus,
    this.tags = const [],
  });

  final int id;
  final BlockKind kind;
  final CategoryType type;
  final Span span;
  final int categoryId;
  final String? planStatus;
  final List<String> tags;
}
