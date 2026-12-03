/// 논리적 하루·주의 시각 범위와 기록 단위 맞춤.
///
/// 설계: docs/design/04-m1-weekly.md 4.2절.
library;

import 'day_boundary.dart';

/// 반열린 구간 [start, end) — UTC epoch ms.
class Span {
  const Span(this.start, this.end) : assert(end >= start);

  final int start;
  final int end;

  int get length => end - start;
  bool get isEmpty => end <= start;

  bool overlaps(Span o) => start < o.end && o.start < end;

  Span? intersect(Span o) {
    final s = start > o.start ? start : o.start;
    final e = end < o.end ? end : o.end;
    return e > s ? Span(s, e) : null;
  }

  @override
  bool operator ==(Object other) => other is Span && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'Span($start, $end)';
}

/// 논리적 날짜 [date]의 하루 시작 시각(로컬).
DateTime dayStartOf(DateTime date, {int dayStartHour = defaultDayStartHour}) =>
    DateTime(date.year, date.month, date.day, dayStartHour);

/// 논리적 날짜 [date]의 범위 (하루 시작 ~ 다음 날 하루 시작).
Span dayRange(DateTime date, {int dayStartHour = defaultDayStartHour}) {
  final s = dayStartOf(date, dayStartHour: dayStartHour);
  final e = DateTime(date.year, date.month, date.day + 1, dayStartHour);
  return Span(s.millisecondsSinceEpoch, e.millisecondsSinceEpoch);
}

/// 주 시작일 [weekStartDate]부터 7일의 범위.
Span weekRange(DateTime weekStartDate, {int dayStartHour = defaultDayStartHour}) {
  final s = dayStartOf(weekStartDate, dayStartHour: dayStartHour);
  final e = DateTime(weekStartDate.year, weekStartDate.month, weekStartDate.day + 7, dayStartHour);
  return Span(s.millisecondsSinceEpoch, e.millisecondsSinceEpoch);
}

/// 주 시작일부터 7일의 날짜(자정).
List<DateTime> weekDates(DateTime weekStartDate) =>
    [for (var i = 0; i < 7; i++) DateTime(weekStartDate.year, weekStartDate.month, weekStartDate.day + i)];

/// [d]에 [n]일 더한 날짜(자정).
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// 기록 단위로 내림. [gridMinutes]는 60의 약수(10/30/60).
DateTime snapDown(DateTime t, int gridMinutes) {
  final m = (t.minute ~/ gridMinutes) * gridMinutes;
  return DateTime(t.year, t.month, t.day, t.hour, m);
}

/// 기록 단위로 올림 (이미 맞으면 그대로).
DateTime snapUp(DateTime t, int gridMinutes) {
  final down = snapDown(t, gridMinutes);
  final exact = down.minute == t.minute && t.second == 0 && t.millisecond == 0 && t.microsecond == 0;
  return exact ? down : DateTime(down.year, down.month, down.day, down.hour, down.minute + gridMinutes);
}

/// 하루 시작 기준 [minuteOfDay]분 뒤의 시각. 예: 하루 시작 04시, 90분 → 05:30.
DateTime timeAtMinute(DateTime date, int minuteOfDay, {int dayStartHour = defaultDayStartHour}) =>
    DateTime(date.year, date.month, date.day, dayStartHour, minuteOfDay);

/// 하루 시작 이후 지난 분. 하루 범위 밖이면 0..1440 밖의 값.
int minuteOfLogicalDay(DateTime t, DateTime date, {int dayStartHour = defaultDayStartHour}) =>
    t.toLocal().difference(dayStartOf(date, dayStartHour: dayStartHour)).inMinutes;
