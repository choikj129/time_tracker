/// 주 시작일과 월 주차 계산.
///
/// 규칙(결정 Q-03): 월을 걸친 주는 그 주의 **목요일이 속한 달**에 소속된다.
/// 주차 = ((목요일.day - 1) ~/ 7) + 1.
/// 설계: docs/design/01-architecture.md 4절, docs/design/03-m0-setup.md 3절.
library;

/// 기본 주 시작 요일 (다이어리 기준 일요일).
const int defaultWeekStart = DateTime.sunday;

/// [date]가 속한 주의 시작일(자정)을 돌려준다.
///
/// [weekStart]는 `DateTime.monday`(1) ~ `DateTime.sunday`(7). UTC면 로컬 날짜 기준.
DateTime weekStartOf(DateTime date, {int weekStart = defaultWeekStart}) {
  assert(weekStart >= DateTime.monday && weekStart <= DateTime.sunday, 'weekStart must be 1..7');
  final local = date.toLocal();
  final day = DateTime(local.year, local.month, local.day);
  final offset = (day.weekday - weekStart + 7) % 7;
  return DateTime(day.year, day.month, day.day - offset);
}

/// [date]가 속한 주의 목요일(자정).
DateTime thursdayOfWeek(DateTime date, {int weekStart = defaultWeekStart}) {
  final start = weekStartOf(date, weekStart: weekStart);
  final offset = (DateTime.thursday - weekStart + 7) % 7;
  return DateTime(start.year, start.month, start.day + offset);
}

/// [date]가 속한 주의 소속 연·월과 주차(1~5).
({int year, int month, int index}) weekOfMonth(DateTime date, {int weekStart = defaultWeekStart}) {
  final thursday = thursdayOfWeek(date, weekStart: weekStart);
  return (
    year: thursday.year,
    month: thursday.month,
    index: ((thursday.day - 1) ~/ 7) + 1,
  );
}
