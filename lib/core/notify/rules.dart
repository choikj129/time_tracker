/// 알림 규칙: reminders.rule JSON 해석, 기본 알림 목록, 페이지 이름.
///
/// 설계: docs/design/06-m3-notifications.md 3.1·4.2절.
library;

import 'dart:convert';

/// 알림이 붙는 페이지 → 알림 제목 머리.
const pageTitles = <String, String>{
  'today': '④ 오늘',
  'weekly': '④ Weekly',
  'daily_fb': '⑤ Daily feedback',
  'tracker': '⑥ Time tracker',
  'weekly_fb': '⑥ Weekly feedback',
  'focus_board': '① Focus board',
  'monthly_focus': '① Monthly focus',
  'calendar': '③ Calendar',
  'challenges': '③ Challenges',
  'monthly_fb': '② Monthly feedback',
};

/// 반복 알림 종류의 기본 이름·문구 (P-05 제목, 알림 본문).
const reminderNames = <String, String>{
  'goal_month': '월간 목표 작성',
  'feedback_month': '월간 피드백 작성',
  'plan_week': '주간 계획',
  'morning': '아침 계획 확인',
  'checkin': '기록 체크인',
  'write_daily': '일일 피드백 작성',
  'write_weekly': '주간 피드백 작성',
  'time_plan': '집중 목표 시간',
  'custom': '사용자 정의 알림',
};

const defaultMessages = <String, String>{
  'goal_month': '이번 달 목표를 세울 시간이에요',
  'feedback_month': '이번 달을 돌아볼 시간이에요',
  'plan_week': '이번 주 계획을 세워 볼까요?',
  'morning': '오늘 할 일과 목표를 확인해요',
  'checkin': '지난 시간을 기록해 볼까요?',
  'write_daily': '오늘 하루를 돌아볼 시간이에요',
  'write_weekly': '이번 주를 돌아볼 시간이에요',
  'custom': '다이어리를 확인할 시간이에요',
};

/// 반복 작성 알림 종류 (작성 완료 시 생략·다시 알림이 있는 것).
const writeTypes = {'goal_month', 'feedback_month', 'write_daily', 'write_weekly'};

/// 기본 반복 알림 (06-notifications-widgets 1-1). (type, page, rule, 켜짐)
const defaultReminders = <(String, String, Map<String, Object>, bool)>[
  ('write_daily', 'daily_fb', {'time': '22:30', 'skipIfDone': true, 'retry': 0}, true),
  ('write_weekly', 'weekly_fb', {'time': '21:00', 'weekDay': 'end', 'skipIfDone': true, 'retry': 0}, true),
  ('goal_month', 'focus_board', {'time': '09:00', 'day': 1, 'untilDay': 3, 'skipIfDone': true}, true),
  ('feedback_month', 'monthly_fb', {'time': '21:00', 'monthEnd': true, 'skipIfDone': true, 'retry': 0}, true),
  ('plan_week', 'weekly', {'time': '09:00', 'weekDay': 'start'}, true),
  ('morning', 'today', {'time': '08:00'}, false),
  // F-N10 기록 체크인 (설계 16): from~to 사이 every분마다, 직전 구간 미기록일 때만. 기본 꺼짐
  ('checkin', 'weekly', {'from': '09:00', 'to': '22:00', 'every': 120}, false),
  ('time_plan', 'monthly_focus', <String, Object>{}, true),
];

/// 페이지 🔔에 대응하는 반복 알림 종류 (06-m3 5절).
const pageReminderTypes = <String, List<String>>{
  'today': ['morning'],
  'weekly': ['plan_week', 'checkin'],
  'daily_fb': ['write_daily'],
  'tracker': ['write_weekly'],
  'weekly_fb': ['write_weekly'],
  'focus_board': ['goal_month'],
  'monthly_focus': ['time_plan'],
  'monthly_fb': ['feedback_month'],
};

Map<String, dynamic> decodeRule(String? raw) {
  if (raw == null || raw.isEmpty) return {};
  try {
    return (jsonDecode(raw) as Map).cast<String, dynamic>();
  } catch (_) {
    return {};
  }
}

String encodeRule(Map<String, dynamic> rule) => jsonEncode(rule);

/// "22:30" → 1350 (분). 잘못되면 null.
int? parseHm(Object? v) {
  if (v is! String) return null;
  final parts = v.split(':');
  if (parts.length != 2) return null;
  final h = int.tryParse(parts[0]), m = int.tryParse(parts[1]);
  if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) return null;
  return h * 60 + m;
}

String formatHm(int minute) => '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';

/// 블록 알림 규칙 (시작 시 / N분 전 / 종료 시).
class BlockAlarm {
  const BlockAlarm({this.start = false, this.before, this.end = false});

  final bool start;
  final int? before;
  final bool end;

  bool get isEmpty => !start && before == null && !end;

  factory BlockAlarm.fromRule(Map<String, dynamic> r) => BlockAlarm(
        start: r['start'] == true,
        before: r['before'] is int && (r['before'] as int) > 0 ? r['before'] as int : null,
        end: r['end'] == true,
      );

  Map<String, dynamic> toRule() => {'start': start, if (before != null) 'before': before, 'end': end};

  String get label => isEmpty
      ? '알림 없음'
      : [if (start) '시작 시', if (before != null) '$before분 전', if (end) '종료 시'].join(' · ');
}

/// 방해 금지: [minute](하루 중 분)이 [start, end) 안인지. 자정을 넘는 구간 지원.
bool inDnd(int minute, int start, int end) {
  if (start == end) return false;
  return start < end ? (minute >= start && minute < end) : (minute >= start || minute < end);
}
