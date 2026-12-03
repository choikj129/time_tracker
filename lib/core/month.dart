/// 월 단위 계산: 그 달의 주, 달력 격자, 챌린지, SMART 가용 시간, 집중시간 단계.
///
/// 설계: docs/design/05-m2-monthly.md 4절.
library;

import 'time/period.dart';
import 'time/week_of_month.dart';

/// 그 달(목요일 규칙)에 속한 주들의 시작일 (4~5개).
List<DateTime> weeksOfMonth(int year, int month, {int weekStart = DateTime.sunday}) {
  var ws = weekStartOf(DateTime(year, month, 1), weekStart: weekStart);
  final result = <DateTime>[];
  for (var i = 0; i < 7; i++) {
    final w = weekOfMonth(ws, weekStart: weekStart);
    if (w.year == year && w.month == month) result.add(ws);
    ws = addDays(ws, 7);
  }
  return result;
}

/// 달력 격자: 그 달 날짜가 하나라도 있는 주들(주 시작 설정 기준), 각 7일.
List<List<DateTime>> monthGrid(int year, int month, {int weekStart = DateTime.sunday}) {
  final first = DateTime(year, month, 1);
  final last = DateTime(year, month + 1, 0);
  var ws = weekStartOf(first, weekStart: weekStart);
  final rows = <List<DateTime>>[];
  while (!ws.isAfter(last)) {
    rows.add(weekDates(ws));
    ws = addDays(ws, 7);
  }
  return rows;
}

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// 그 달의 지난 날 수(오늘 포함). 지난 달이면 그 달 일수, 미래 달이면 0.
int elapsedDays(int year, int month, DateTime today) {
  final first = DateTime(year, month, 1);
  final last = DateTime(year, month + 1, 0);
  if (today.isBefore(first)) return 0;
  if (today.isAfter(last)) return last.day;
  return today.day;
}

/// 챌린지 연속일: 오늘부터 거꾸로 이어진 체크 수. 오늘 체크 전이면 어제부터.
/// [checked] = 체크한 날짜 dateKey 집합, [dateKeyOf]는 호출 쪽 함수.
int challengeStreak(Set<int> checked, DateTime today, int Function(DateTime) dateKeyOf) {
  var d = checked.contains(dateKeyOf(today)) ? today : addDays(today, -1);
  var n = 0;
  while (checked.contains(dateKeyOf(d))) {
    n++;
    d = addDays(d, -1);
  }
  return n;
}

/// SMART A(달성 가능성) 근거: 가용 시간(분). 일주일 N시간 × 주 수, 없으면 매일 N시간 × 일수, 둘 다 없으면 null.
int? availableMinutes({int? weeklyMinutes, int? dailyMinutes, required int weekCount, required int dayCount}) {
  if (weeklyMinutes != null) return weeklyMinutes * weekCount;
  if (dailyMinutes != null) return dailyMinutes * dayCount;
  return null;
}

/// 캘린더 집중시간 색 단계 0~4 (0 / ~1h / ~3h / ~5h / 5h+).
int focusLevel(int minutes) {
  if (minutes <= 0) return 0;
  if (minutes <= 60) return 1;
  if (minutes <= 180) return 2;
  if (minutes <= 300) return 3;
  return 4;
}

/// 단계별 남색 투명도.
const focusLevelOpacity = [0.0, 0.12, 0.24, 0.38, 0.55];

/// Step 5 시간대 (저장값, 화면 문구).
const timeSlots = [
  ('early', '이른 아침'),
  ('morning', '오전'),
  ('afternoon', '오후'),
  ('evening', '저녁'),
  ('before_work', '출근 전'),
  ('after_work', '퇴근 후'),
  ('other', '기타'),
];

/// monthKey ↔ 연·월.
({int year, int month}) monthOfKey(int monthKey) => (year: monthKey ~/ 100, month: monthKey % 100);

/// 지난달 키: 202601 → 202512 (설계 10).
int prevMonthKey(int monthKey) {
  final m = monthOfKey(monthKey);
  return m.month == 1 ? (m.year - 1) * 100 + 12 : monthKey - 1;
}

/// 연속일을 셀 기준 날: 이번 달이면 오늘, 지난 달이면 말일, 미래 달이면 null (05-m2-monthly 4.8절).
DateTime? streakAnchor(int year, int month, DateTime today) {
  final first = DateTime(year, month, 1);
  final last = DateTime(year, month + 1, 0);
  if (today.isBefore(first)) return null;
  return today.isAfter(last) ? last : today;
}

/// 30분 단위 반올림.
int roundTo30(int minutes) => ((minutes + 15) ~/ 30) * 30;

/// SMART 판단 근거 한 줄 (문구, 경고 여부). 문구가 null이면 근거 없음.
typedef SmartNote = ({String? text, bool warn});

/// S/M/A/R/T 순서의 판단 근거 (05-m2-monthly 4.3·4.8절).
List<SmartNote> smartEvidence({
  required bool hasTarget,
  required bool hasDeadline,
  required String? deadlineLabel,
  required int estMinutes,
  required int? availableMinutes,
  required String? parentGoal,
  required String Function(int) formatMinutes,
}) {
  SmartNote a;
  if (availableMinutes == null) {
    a = (text: estMinutes > 0 ? '예상 소요 ${formatMinutes(estMinutes)} · 가용 시간을 Step 5에 적어요' : null, warn: false);
  } else {
    final over = estMinutes > availableMinutes;
    a = (text: '예상 소요 ${formatMinutes(estMinutes)} / 가용 시간 ${formatMinutes(availableMinutes)}${over ? ' ⚠' : ''}', warn: over);
  }
  final parent = parentGoal?.trim() ?? '';
  return [
    (text: null, warn: false),
    (text: hasTarget ? '✓ 수치 목표 입력됨' : '수치 목표가 아직 없어요', warn: false),
    a,
    (text: parent.isEmpty ? '상위 목표를 적으면 판단에 도움이 돼요' : '상위 목표: $parent', warn: false),
    (text: hasDeadline ? '✓ 기한 ${deadlineLabel ?? ''}' : '기한이 아직 없어요', warn: false),
  ];
}

/// 월 시간 달성률·낭비율용 합: 값이 있는 주만 분자·분모에 넣는다 (4.8절).
/// [weeks] = (그 주 집중 분, 그 주 낭비 분, 목표 집중 분?, 허용 낭비 분?).
({int focusForRate, int target, int wasteForRate, int limit, bool hasTarget, bool hasLimit}) monthRateSums(
    Iterable<(int, int, int?, int?)> weeks) {
  var f = 0, t = 0, w = 0, l = 0;
  var ht = false, hl = false;
  for (final (focus, waste, target, limit) in weeks) {
    if (target != null) {
      f += focus;
      t += target;
      ht = true;
    }
    if (limit != null) {
      w += waste;
      l += limit;
      hl = true;
    }
  }
  return (focusForRate: f, target: t, wasteForRate: w, limit: l, hasTarget: ht, hasLimit: hl);
}
