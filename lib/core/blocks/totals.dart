/// 합계와 추천: 일·주 집중/낭비/목표 집중, 낭비가 가장 많은 시간대, 많이 쓴 값.
///
/// 설계: docs/design/04-m1-weekly.md 5.8·5.15절.
library;

import '../time/period.dart';
import 'block_info.dart';

class Totals {
  const Totals({this.focus = 0, this.waste = 0, this.neutral = 0, this.planFocus = 0});

  /// 분 단위.
  final int focus;
  final int waste;
  final int neutral;

  /// 목표(집중) 합계. `skipped` 목표도 계획한 시간이라 포함한다.
  final int planFocus;
}

int _minutes(int ms) => ms ~/ 60000;

/// [range] 안의 합계. 범위를 넘는 블록은 잘라서 센다.
Totals totalsIn(Iterable<BlockInfo> blocks, Span range) {
  var focusMs = 0, wasteMs = 0, neutralMs = 0, planMs = 0;
  for (final b in blocks) {
    final v = b.span.intersect(range);
    if (v == null) continue;
    if (b.kind == BlockKind.plan) {
      if (b.type == CategoryType.focus) planMs += v.length;
      continue;
    }
    switch (b.type) {
      case CategoryType.focus:
        focusMs += v.length;
      case CategoryType.waste:
        wasteMs += v.length;
      case CategoryType.neutral:
        neutralMs += v.length;
    }
  }
  return Totals(
    focus: _minutes(focusMs),
    waste: _minutes(wasteMs),
    neutral: _minutes(neutralMs),
    planFocus: _minutes(planMs),
  );
}

/// 낭비 기록이 가장 많은 연속 2시간 구간의 시작 시(0~23, 로컬). 낭비 기록이 없으면 null.
/// 같은 양이면 이른 시각(하루 시작 기준)이 먼저.
int? peakWasteHour(Iterable<BlockInfo> blocks, Span range, {int dayStartHour = 4}) {
  final perHour = List<int>.filled(24, 0);
  for (final b in blocks) {
    if (b.kind != BlockKind.actual || b.type != CategoryType.waste) continue;
    final v = b.span.intersect(range);
    if (v == null) continue;
    // 1시간 칸 단위로 나눠 더한다.
    var t = DateTime.fromMillisecondsSinceEpoch(v.start);
    final end = DateTime.fromMillisecondsSinceEpoch(v.end);
    while (t.isBefore(end)) {
      final nextHour = DateTime(t.year, t.month, t.day, t.hour + 1);
      final segEnd = nextHour.isBefore(end) ? nextHour : end;
      perHour[t.hour] += segEnd.difference(t).inMinutes;
      t = segEnd;
    }
  }
  if (perHour.every((m) => m == 0)) return null;
  int? best;
  var bestSum = -1;
  // 논리적 하루 안의 구간만 (하루 끝과 다음 하루 시작을 잇지 않음).
  for (var i = 0; i < 23; i++) {
    final h = (dayStartHour + i) % 24;
    final sum = perHour[h] + perHour[(h + 1) % 24];
    if (sum > bestSum) {
      bestSum = sum;
      best = h;
    }
  }
  return best;
}

/// "23~01시".
String formatHourWindow(int startHour) {
  String two(int h) => h.toString().padLeft(2, '0');
  return '${two(startHour)}~${two((startHour + 2) % 24)}시';
}

/// 가장 많이 나온 값(같으면 먼저 나온 값). 없으면 null.
T? mostCommon<T>(Iterable<T> values) {
  final counts = <T, int>{};
  for (final v in values) {
    counts[v] = (counts[v] ?? 0) + 1;
  }
  T? best;
  var max = 0;
  for (final e in counts.entries) {
    if (e.value > max) {
      max = e.value;
      best = e.key;
    }
  }
  return best;
}

/// 낭비 기록 중 가장 오래 쓴 카테고리 id. 없으면 null.
int? topWasteCategory(Iterable<BlockInfo> blocks, Span range) {
  final mins = <int, int>{};
  for (final b in blocks) {
    if (b.kind != BlockKind.actual || b.type != CategoryType.waste) continue;
    final v = b.span.intersect(range);
    if (v == null) continue;
    mins[b.categoryId] = (mins[b.categoryId] ?? 0) + v.length;
  }
  int? best;
  var max = 0;
  for (final e in mins.entries) {
    if (e.value > max) {
      max = e.value;
      best = e.key;
    }
  }
  return best;
}
