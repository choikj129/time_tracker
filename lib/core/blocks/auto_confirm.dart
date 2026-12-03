/// 목표 자동 확정 대상 고르기 (F-T11).
///
/// 설계: docs/design/04-m1-weekly.md 5.5절.
library;

import '../time/period.dart';

class PlanCandidate {
  const PlanCandidate(this.id, this.span);

  final int id;
  final Span span;
}

/// `pending` 목표 [plans] 중 기록 [actuals]와 **조금도 겹치지 않는** 목표 id.
/// 일부라도 겹치면 비교용으로 남긴다.
List<int> plansToAutoConfirm(Iterable<PlanCandidate> plans, Iterable<Span> actuals) => [
      for (final p in plans)
        if (!actuals.any((a) => a.overlaps(p.span))) p.id,
    ];

/// 자동 확정을 처리할 논리적 날짜들: [through] 다음 날부터 [today] 전날까지.
/// [through]가 null(첫 실행)이면 처리하지 않는다.
List<DateTime> daysToProcess(DateTime? through, DateTime today) {
  if (through == null) return const [];
  final days = <DateTime>[];
  var d = addDays(through, 1);
  while (d.isBefore(today)) {
    days.add(d);
    d = addDays(d, 1);
  }
  return days;
}
