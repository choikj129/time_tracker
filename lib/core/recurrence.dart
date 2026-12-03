/// 반복 목표 규칙 → 날짜 목록 (F-T12).
///
/// 설계: docs/design/04-m1-weekly.md 5.6절.
library;

import 'time/period.dart';

enum RepeatRule { daily, weekdays, weekly }

RepeatRule repeatRuleOf(String s) => switch (s) {
      'daily' => RepeatRule.daily,
      'weekdays' => RepeatRule.weekdays,
      _ => RepeatRule.weekly,
    };

/// 요일 비트: 월 = 1 … 일 = 64.
int weekdayBit(int weekday) => 1 << (weekday - 1);

bool matchesRule(DateTime date, RepeatRule rule, int weekdayMask) => switch (rule) {
      RepeatRule.daily => true,
      RepeatRule.weekdays => date.weekday <= DateTime.friday,
      RepeatRule.weekly => weekdayMask & weekdayBit(date.weekday) != 0,
    };

/// [from]~[to](둘 다 포함) 중 규칙에 맞는 날짜. [start] 이전·[until] 이후는 제외.
List<DateTime> occurrences({
  required RepeatRule rule,
  int weekdayMask = 0,
  required DateTime start,
  DateTime? until,
  required DateTime from,
  required DateTime to,
}) {
  final result = <DateTime>[];
  var d = from.isBefore(start) ? start : from;
  d = DateTime(d.year, d.month, d.day);
  final last = until != null && until.isBefore(to) ? until : to;
  while (!d.isAfter(last)) {
    if (matchesRule(d, rule, weekdayMask)) result.add(d);
    d = addDays(d, 1);
  }
  return result;
}

/// 처음 만들 때 생성할 마지막 날짜: min(끝나는 날, 시작일 + 8주 - 1일).
DateTime initialHorizon(DateTime start, DateTime? until) {
  final h = addDays(start, 7 * 8 - 1);
  return until != null && until.isBefore(h) ? until : h;
}
