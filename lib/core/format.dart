/// 화면 표시용 시간·날짜 문구. 설계: docs/design/04-m1-weekly.md 5절.
library;

const weekdayNames = ['월', '화', '수', '목', '금', '토', '일'];

/// "3시간 10분", "30분", "0분".
String formatDurationKo(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '$m분';
  if (m == 0) return '$h시간';
  return '$h시간 $m분';
}

/// Weekly 합계 칸: "3h", "3h10", "30m", 0이면 "–".
String formatDurationShort(int minutes) {
  if (minutes <= 0) return '–';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}h';
  return '${h}h${m.toString().padLeft(2, '0')}';
}

/// "13:00", 자정 넘김은 그대로 시계 표기.
String formatClock(DateTime t) {
  final l = t.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
}

/// "13:00 – 16:00".
String formatClockRange(DateTime a, DateTime b) => '${formatClock(a)} – ${formatClock(b)}';

/// "12월 1일 화요일".
String formatDateLong(DateTime d) => '${d.month}월 ${d.day}일 ${weekdayNames[d.weekday - 1]}요일';

/// "12/1 (화)".
String formatDateShort(DateTime d) => '${d.month}/${d.day} (${weekdayNames[d.weekday - 1]})';

/// "01:24:10".
String formatElapsed(Duration d) {
  final s = d.inSeconds < 0 ? 0 : d.inSeconds;
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(s ~/ 3600)}:${two((s % 3600) ~/ 60)}:${two(s % 60)}';
}

/// 비율(%) — 분모가 없으면 null. 소수 버림.
int? percent(num value, num? target) {
  if (target == null || target <= 0) return null;
  return (value * 100 / target).floor();
}
