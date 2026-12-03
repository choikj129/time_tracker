/// 페이지 간 자동 입력 규칙 (설계 07-m4 2절).
library;

/// 주간 목표 집중 시간 기본값(분): 월 "일주일 N시간", 없으면 "매일 N시간 × 7", 둘 다 없으면 null.
int? defaultWeeklyTarget({int? weeklyMinutes, int? dailyMinutes}) => weeklyMinutes ?? (dailyMinutes == null ? null : dailyMinutes * 7);
