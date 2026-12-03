/// 논리적 날짜 계산. 하루는 [dayStartHour](기본 04시)에 시작한다.
///
/// 설계: docs/design/01-architecture.md 4절, docs/design/03-m0-setup.md 3절.
library;

/// 기본 하루 시작 시각 (다이어리 타임테이블 04~03시).
const int defaultDayStartHour = 4;

/// 시각 [time]이 속한 논리적 날짜(로컬 자정, 시각 정보 없음)를 돌려준다.
///
/// [time]이 UTC면 로컬 시각으로 바꿔 계산한다.
/// 시각이 [dayStartHour] 이전이면 전날이 된다.
/// 예: dayStartHour = 4일 때 12/2 03:59 → 12/1, 12/2 04:00 → 12/2.
DateTime logicalDateOf(DateTime time, {int dayStartHour = defaultDayStartHour}) {
  assert(dayStartHour >= 0 && dayStartHour <= 23, 'dayStartHour must be 0..23');
  final local = time.toLocal();
  final date = DateTime(local.year, local.month, local.day);
  if (local.hour < dayStartHour) {
    // DateTime(y, m, d - 1)은 월·연 경계와 서머타임에 안전하다.
    return DateTime(date.year, date.month, date.day - 1);
  }
  return date;
}

/// 날짜를 `yyyymmdd` 정수 키로 바꾼다. 예: 2026-12-01 → 20261201.
/// UTC면 로컬 날짜 기준.
int dateKeyOf(DateTime date) {
  final local = date.toLocal();
  return local.year * 10000 + local.month * 100 + local.day;
}

/// [dateKeyOf]의 역변환. 결과는 로컬 자정.
DateTime dateFromKey(int key) {
  final year = key ~/ 10000;
  final month = (key ~/ 100) % 100;
  final day = key % 100;
  return DateTime(year, month, day);
}

/// 밖에서 온 날짜 키(알림·위젯)가 실제 날짜인가: 8자리, 2000~2100년, 있는 날 (설계 24 2.4절).
bool isValidDateKey(int key) {
  if (key < 20000101 || key > 21001231) return false;
  final d = dateFromKey(key);
  return d.year == key ~/ 10000 && d.month == (key ~/ 100) % 100 && d.day == key % 100;
}

/// 날짜를 `yyyymm` 정수 키로 바꾼다. 예: 2026-12 → 202612.
int monthKeyOf(int year, int month) => year * 100 + month;
