/// 예약 계획: 앱 데이터 스냅샷 → 앞으로 7일 안에 보낼 알림 목록 (순수 함수).
///
/// 설계: docs/design/06-m3-notifications.md 3·4절.
library;

import '../format.dart';
import '../time/day_boundary.dart';
import '../time/period.dart';
import '../time/week_of_month.dart';
import 'rules.dart';

/// 알림 버튼 (id는 액션 처리기와 공유).
enum NotifyAction { write, startTimer, skip, done, notDone, extend15, check, startFocus, keepGoing, stopTimer, switchTimer }

const actionLabels = {
  NotifyAction.write: '쓰기',
  NotifyAction.startTimer: '▶ 타이머 시작',
  NotifyAction.skip: '건너뛰기',
  NotifyAction.done: '✓ 했음',
  NotifyAction.notDone: '✕ 안 했음',
  NotifyAction.extend15: '15분 연장',
  NotifyAction.check: '✓ 체크',
  NotifyAction.startFocus: '▶ 시작',
  NotifyAction.keepGoing: '계속',
  NotifyAction.stopTimer: '지금 정지',
  NotifyAction.switchTimer: '전환',
};

/// 앱을 여는 버튼.
const actionsOpeningApp = {NotifyAction.write, NotifyAction.switchTimer};

class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.when,
    required this.title,
    required this.body,
    required this.payload,
    this.actions = const [],
    this.schedule = false,
  });

  final int id;
  final DateTime when;
  final String title;
  final String body;

  /// 탭 시 열 곳: `page:dateKey[:대상id]`.
  final String payload;
  final List<NotifyAction> actions;

  /// 일정 알림(블록·일정) — 방해 금지에서 미루지 않는다.
  final bool schedule;

  @override
  String toString() => 'Planned($id, $when, $title)';
}

// ── 입력 스냅샷 ──

class ReminderSpec {
  const ReminderSpec({required this.id, required this.type, required this.page, required this.rule, this.enabled = true, this.message, this.targetId});

  final int id;
  final String type;
  final String page;
  final Map<String, dynamic> rule;
  final bool enabled;
  final String? message;
  final int? targetId;
}

class PlanBlockSpec {
  const PlanBlockSpec({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.alarm,
    this.categoryId = 0,
    this.snoozeUntil,
  });

  /// [15분 연장]한 종료 알림 시각 (4.3절).
  final DateTime? snoozeUntil;

  final int id;
  final String title;
  final DateTime start;
  final DateTime end;
  final BlockAlarm alarm;
  final int categoryId;
}

class EventSpec {
  const EventSpec({required this.id, required this.title, required this.start, required this.before});

  final int id;
  final String title;
  final DateTime start;
  final int before;
}

class ChallengeSpec {
  const ChallengeSpec({required this.id, required this.title, required this.monthKey, required this.time, this.checked = const {}});

  final int id;
  final String title;
  final int monthKey;
  final int time; // 하루 중 분
  final Set<int> checked;
}

class TodoSpec {
  const TodoSpec({required this.id, required this.text, required this.at, required this.dateKey});

  final int id;
  final String text;
  final DateTime at;
  final int dateKey;
}

class NotifySnapshot {
  const NotifySnapshot({
    required this.now,
    this.dayStartHour = 4,
    this.weekStart = DateTime.sunday,
    this.enabled = true,
    this.dndStart,
    this.dndEnd,
    this.reminders = const [],
    this.plans = const [],
    this.events = const [],
    this.challenges = const [],
    this.todos = const [],
    this.dailyWritten = const {},
    this.weeklyDone = const {},
    this.monthlyDone = const {},
    this.monthsWithGoals = const {},
    this.timePlanStart = const {},
    this.focusGoalName = const {},
    this.timerStart,
    this.timerName,
    this.longTimerMinutes = 180,
    this.records = const [],
  });

  final DateTime now;
  final int dayStartHour;
  final int weekStart;
  final bool enabled;
  final int? dndStart;
  final int? dndEnd;
  final List<ReminderSpec> reminders;
  final List<PlanBlockSpec> plans;
  final List<EventSpec> events;
  final List<ChallengeSpec> challenges;
  final List<TodoSpec> todos;

  /// 작성 완료: Daily(dateKey) / Weekly(weekKey, Q1~Q3) / Monthly(monthKey, Q1~Q3) / 목표 있는 달(monthKey).
  final Set<int> dailyWritten;
  final Set<int> weeklyDone;
  final Set<int> monthlyDone;
  final Set<int> monthsWithGoals;

  /// monthKey → Step 5 시작 분, ★ 목표 이름.
  final Map<int, int> timePlanStart;
  final Map<int, String> focusGoalName;

  final DateTime? timerStart;
  final String? timerName;
  final int longTimerMinutes;

  /// 기록 구간(어제~지금, 실행 중 타이머 포함) — 기록 체크인 생략 판단 (설계 16).
  final List<Span> records;
}

/// 예약 범위(일).
const horizonDays = 7;

// ID 기준값 (06-m3 4.1절).
const timerNotificationId = 1;
const longTimerId = 2;
const _todoBase = 10000000;
const _eventBase = 20000000;
const _challengeBase = 30000000;
const _timePlanBase = 40000000;
const _checkinBase = 50000000;
const _reminderBase = 100000000;
const _blockBase = 1200000000;

int blockNotificationId(int blockId, int slot) => _blockBase + blockId * 4 + slot;

/// 기록 체크인 알림인가 (설계 23 4절).
bool isCheckinId(int id) => id >= _checkinBase && id < _checkinBase + (horizonDays + 1) * 100;

/// 체크인 알림보다 이만큼 먼저 깨워 다른 기기 기록을 받는다 (설계 23 4절).
const preSyncLead = Duration(minutes: 2);

/// 다음 "체크인 직전 동기화" 시각: 가장 이른 체크인의 [preSyncLead] 전. 그 시각이 이미 지났으면 다음 체크인. 없으면 null.
DateTime? nextPreSyncAt(List<PlannedNotification> plan, DateTime now) {
  DateTime? best;
  for (final p in plan) {
    if (!isCheckinId(p.id)) continue;
    final at = p.when.subtract(preSyncLead);
    if (!at.isAfter(now)) continue;
    if (best == null || at.isBefore(best)) best = at;
  }
  return best;
}

/// 7일 계획. 지난 시각·범위 밖은 빼고, 방해 금지에 걸린 일반 알림은 끝나는 시각으로 미룬다.
List<PlannedNotification> planNotifications(NotifySnapshot s) {
  final out = <PlannedNotification>[];
  final now = s.now;
  final limit = now.add(const Duration(days: horizonDays));
  final today = DateTime(now.year, now.month, now.day);
  final dates = [for (var i = 0; i <= horizonDays; i++) addDays(today, i)];

  void add(PlannedNotification p) {
    var n = p;
    if (!p.schedule && s.dndStart != null && s.dndEnd != null) {
      final m = p.when.hour * 60 + p.when.minute;
      if (inDnd(m, s.dndStart!, s.dndEnd!)) {
        final end = s.dndEnd!;
        var shifted = DateTime(p.when.year, p.when.month, p.when.day, end ~/ 60, end % 60);
        if (!shifted.isAfter(p.when)) shifted = addDays(shifted, 1).copyWith(hour: end ~/ 60, minute: end % 60);
        n = PlannedNotification(id: p.id, when: shifted, title: p.title, body: p.body, payload: p.payload, actions: p.actions);
      }
    }
    if (n.when.isAfter(now) && !n.when.isAfter(limit)) out.add(n);
  }

  if (s.enabled) {
    _repeating(s, dates, add);
    _blocks(s, add);
    for (final e in s.events) {
      final when = e.start.subtract(Duration(minutes: e.before));
      add(PlannedNotification(
        id: _eventBase + e.id,
        when: when,
        title: '③ 일정 · ${formatHm(e.start.hour * 60 + e.start.minute)}',
        body: e.title,
        payload: 'calendar:${dateKeyOf(e.start)}',
        schedule: true,
      ));
    }
    _challenges(s, dates, add);
    for (final t in s.todos) {
      add(PlannedNotification(id: _todoBase + t.id, when: t.at, title: '④ 할 일', body: t.text, payload: 'today:${t.dateKey}'));
    }
  }

  // 장시간 타이머 경고 (알림을 꺼도 타이머 관련은 유지하지 않는다 — 전체 OFF면 제외)
  if (s.enabled && s.timerStart != null) {
    final when = s.timerStart!.add(Duration(minutes: s.longTimerMinutes));
    add(PlannedNotification(
      id: longTimerId,
      when: when,
      title: s.timerName == null || s.timerName!.trim().isEmpty ? '아직 타이머가 켜져 있어요' : '아직 ${s.timerName} 중인가요?',
      body: '${formatDurationKo(s.longTimerMinutes)}이 지났어요',
      payload: 'today:${dateKeyOf(logicalDateOf(now, dayStartHour: s.dayStartHour))}',
      actions: const [NotifyAction.keepGoing, NotifyAction.stopTimer],
      schedule: true,
    ));
  }

  out.sort((a, b) => a.when.compareTo(b.when));
  return out;
}

void _repeating(NotifySnapshot s, List<DateTime> dates, void Function(PlannedNotification) add) {
  for (final r in s.reminders) {
    if (!r.enabled) continue;
    if (r.type == 'time_plan') {
      _timePlan(s, r, dates, add);
      continue;
    }
    if (r.type == 'checkin') {
      _checkin(s, r, dates, add);
      continue;
    }
    final minute = parseHm(r.rule['time']);
    if (minute == null) continue;
    for (var i = 0; i < dates.length; i++) {
      final d = dates[i];
      if (!_matches(s, r, d)) continue;
      final when = DateTime(d.year, d.month, d.day, minute ~/ 60, minute % 60);
      if (r.rule['skipIfDone'] == true && _done(s, r.type, when)) continue;
      final title = pageTitles[r.page] ?? '알림';
      final body = (r.message == null || r.message!.trim().isEmpty) ? (defaultMessages[r.type] ?? '') : r.message!;
      final logical = logicalDateOf(when, dayStartHour: s.dayStartHour);
      final payload = '${r.page}:${dateKeyOf(logical)}';
      final actions = writeTypes.contains(r.type) ? const [NotifyAction.write] : const <NotifyAction>[];
      add(PlannedNotification(id: _reminderBase + r.id * 100 + i * 10, when: when, title: title, body: body, payload: payload, actions: actions));
      final retry = r.rule['retry'];
      if (retry is int && retry > 0) {
        final again = when.add(Duration(minutes: retry));
        if (!(r.rule['skipIfDone'] == true && _done(s, r.type, again))) {
          add(PlannedNotification(id: _reminderBase + r.id * 100 + i * 10 + 1, when: again, title: title, body: body, payload: payload, actions: actions));
        }
      }
    }
  }
}

/// 반복 규칙이 그날에 해당하는지.
bool _matches(NotifySnapshot s, ReminderSpec r, DateTime d) {
  final rule = r.rule;
  switch (rule['weekDay']) {
    case 'start':
      return d.weekday == s.weekStart;
    case 'end':
      return d.weekday == ((s.weekStart + 5) % 7) + 1;
  }
  if (rule['monthEnd'] == true) return addDays(d, 1).month != d.month;
  final day = rule['day'];
  if (day is int) {
    final until = rule['untilDay'] is int ? rule['untilDay'] as int : day;
    return d.day >= day && d.day <= until;
  }
  final days = rule['days'];
  if (days is List && days.isNotEmpty) return days.contains(d.weekday);
  return true; // 매일
}

/// 작성 완료 여부 (06-m3 3.1절).
bool _done(NotifySnapshot s, String type, DateTime when) {
  final logical = logicalDateOf(when, dayStartHour: s.dayStartHour);
  switch (type) {
    case 'write_daily':
      return s.dailyWritten.contains(dateKeyOf(logical));
    case 'write_weekly':
      return s.weeklyDone.contains(dateKeyOf(weekStartOf(logical, weekStart: s.weekStart)));
    case 'feedback_month':
      return s.monthlyDone.contains(when.year * 100 + when.month);
    case 'goal_month':
      return s.monthsWithGoals.contains(when.year * 100 + when.month);
  }
  return false;
}

/// 기록 체크인 (F-N10, 설계 16): from + every·k ≤ to 시각마다, 직전 every분 구간에 기록이 없을 때만.
void _checkin(NotifySnapshot s, ReminderSpec r, List<DateTime> dates, void Function(PlannedNotification) add) {
  final from = parseHm(r.rule['from']) ?? 9 * 60;
  final to = parseHm(r.rule['to']) ?? 22 * 60;
  final every = r.rule['every'] is int && (r.rule['every'] as int) >= 30 ? r.rule['every'] as int : 120;
  final body0 = (r.message == null || r.message!.trim().isEmpty) ? null : r.message!;
  for (var i = 0; i < dates.length; i++) {
    final d = dates[i];
    var slot = 0;
    for (var m = from + every; m <= to; m += every, slot++) {
      final when = DateTime(d.year, d.month, d.day, m ~/ 60, m % 60);
      final window = Span(when.subtract(Duration(minutes: every)).millisecondsSinceEpoch, when.millisecondsSinceEpoch);
      if (s.records.any((x) => x.overlaps(window))) continue;
      final a = when.subtract(Duration(minutes: every));
      add(PlannedNotification(
        id: _checkinBase + i * 100 + slot,
        when: when,
        title: '④ 기록 체크인',
        body: body0 ?? '${formatHm(a.hour * 60 + a.minute)}–${formatHm(m)} 기록이 비어 있어요',
        payload: 'today:${dateKeyOf(logicalDateOf(when, dayStartHour: s.dayStartHour))}',
      ));
    }
  }
}

void _timePlan(NotifySnapshot s, ReminderSpec r, List<DateTime> dates, void Function(PlannedNotification) add) {
  for (var i = 0; i < dates.length; i++) {
    final d = dates[i];
    final mk = d.year * 100 + d.month;
    final minute = s.timePlanStart[mk];
    if (minute == null) continue;
    final when = DateTime(d.year, d.month, d.day, minute ~/ 60, minute % 60);
    final goal = s.focusGoalName[mk];
    add(PlannedNotification(
      id: _timePlanBase + i,
      when: when,
      title: '① 집중 목표 시간 · ${formatHm(minute)}',
      body: goal == null ? '집중 시간이에요' : '$goal — 집중 시간이에요',
      payload: 'today:${dateKeyOf(logicalDateOf(when, dayStartHour: s.dayStartHour))}',
      actions: const [NotifyAction.startFocus],
    ));
  }
}

void _blocks(NotifySnapshot s, void Function(PlannedNotification) add) {
  for (final b in s.plans) {
    final a = b.alarm;
    if (a.isEmpty && b.snoozeUntil == null) continue;
    final payload = 'today:${dateKeyOf(logicalDateOf(b.start, dayStartHour: s.dayStartHour))}:${b.id}';
    final startLabel = formatHm(b.start.hour * 60 + b.start.minute);
    if (a.before != null) {
      add(PlannedNotification(
        id: blockNotificationId(b.id, 1),
        when: b.start.subtract(Duration(minutes: a.before!)),
        title: '④ 목표 ${a.before}분 전 · $startLabel',
        body: '"${b.title}" 목표가 곧 시작돼요',
        payload: payload,
        schedule: true,
      ));
    }
    if (a.start) {
      add(PlannedNotification(
        id: blockNotificationId(b.id, 0),
        when: b.start,
        title: '④ 목표 시작 · $startLabel',
        body: '"${b.title}" 목표 시간이에요',
        payload: payload,
        actions: const [NotifyAction.startTimer, NotifyAction.skip],
        schedule: true,
      ));
    }
    if (a.end) {
      add(PlannedNotification(
        id: blockNotificationId(b.id, 2),
        when: b.end,
        title: '④ 목표 종료 · ${formatHm(b.end.hour * 60 + b.end.minute)}',
        body: '"${b.title}" 목표 시간이 끝났어요. 했나요?',
        payload: payload,
        actions: const [NotifyAction.done, NotifyAction.notDone, NotifyAction.extend15],
        schedule: true,
      ));
    }
    if (b.snoozeUntil != null && b.snoozeUntil!.isAfter(b.end)) {
      add(PlannedNotification(
        id: blockNotificationId(b.id, 2),
        when: b.snoozeUntil!,
        title: '④ 목표 종료 (15분 연장)',
        body: '"${b.title}" 했나요?',
        payload: payload,
        actions: const [NotifyAction.done, NotifyAction.notDone, NotifyAction.extend15],
        schedule: true,
      ));
    }
  }
}

void _challenges(NotifySnapshot s, List<DateTime> dates, void Function(PlannedNotification) add) {
  for (final c in s.challenges) {
    for (var i = 0; i < dates.length; i++) {
      final d = dates[i];
      if (d.year * 100 + d.month != c.monthKey) continue;
      if (c.checked.contains(dateKeyOf(d))) continue;
      add(PlannedNotification(
        id: _challengeBase + c.id * 10 + i,
        when: DateTime(d.year, d.month, d.day, c.time ~/ 60, c.time % 60),
        title: '③ 챌린지',
        body: '${c.title} 체크하세요',
        payload: 'challenges:${dateKeyOf(d)}:${c.id}',
        actions: const [NotifyAction.check],
      ));
    }
  }
}

/// 15분 연장 알림 (종료 알림 미루기).
PlannedNotification extendedEnd(PlannedNotification end, DateTime now) => PlannedNotification(
      id: end.id,
      when: now.add(const Duration(minutes: 15)),
      title: end.title,
      body: end.body,
      payload: end.payload,
      actions: end.actions,
      schedule: true,
    );

/// 날짜 범위 안 (테스트·화면 표시용).
bool withinHorizon(DateTime when, DateTime now) => when.isAfter(now) && !when.isAfter(now.add(const Duration(days: horizonDays)));

/// 하루 범위 재노출(다른 모듈 편의).
Span logicalDayRange(DateTime date, int dayStartHour) => dayRange(date, dayStartHour: dayStartHour);
