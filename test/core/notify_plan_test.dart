import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/notify/plan.dart';
import 'package:time_tracker/core/notify/rules.dart';
import 'package:time_tracker/core/time/period.dart';

/// 06-m3 6절 C4. 기준 시각: 2026-12-01(화) 12:00, 주 시작 일요일, 하루 시작 04시.
void main() {
  final now = DateTime(2026, 12, 1, 12);

  ReminderSpec rem(int id, String type, Map<String, dynamic> rule, {String page = 'daily_fb', bool enabled = true}) =>
      ReminderSpec(id: id, type: type, page: page, rule: rule, enabled: enabled);

  List<PlannedNotification> plan({
    List<ReminderSpec> reminders = const [],
    Set<int> daily = const {},
    Set<int> weekly = const {},
    Set<int> monthly = const {},
    Set<int> goals = const {},
    List<PlanBlockSpec> plans = const [],
    List<EventSpec> events = const [],
    List<ChallengeSpec> challenges = const [],
    List<TodoSpec> todos = const [],
    Map<int, int> timePlan = const {},
    int? dndStart,
    int? dndEnd,
    bool enabled = true,
    DateTime? timerStart,
    DateTime? at,
    List<Span> records = const [],
  }) =>
      planNotifications(NotifySnapshot(
        now: at ?? now,
        enabled: enabled,
        reminders: reminders,
        dailyWritten: daily,
        weeklyDone: weekly,
        monthlyDone: monthly,
        monthsWithGoals: goals,
        plans: plans,
        events: events,
        challenges: challenges,
        todos: todos,
        timePlanStart: timePlan,
        focusGoalName: const {202612: '자소서 10개'},
        dndStart: dndStart,
        dndEnd: dndEnd,
        timerStart: timerStart,
        timerName: '공부',
        records: records,
      ));

  group('반복 작성 알림', () {
    test('매일 22:30, 오늘부터 7일 안 (12/1 ~ 12/7)', () {
      final p = plan(reminders: [rem(1, 'write_daily', {'time': '22:30'})]);
      expect(p.map((x) => x.when.day), [1, 2, 3, 4, 5, 6, 7]);
      expect(p.first.when, DateTime(2026, 12, 1, 22, 30));
      expect(p.first.title, '⑤ Daily feedback');
      expect(p.first.body, '오늘 하루를 돌아볼 시간이에요');
      expect(p.first.payload, 'daily_fb:20261201');
    });

    test('작성 완료한 날은 생략, 다시 알림(30분)도 생략', () {
      final p = plan(reminders: [rem(1, 'write_daily', {'time': '22:30', 'skipIfDone': true, 'retry': 30})], daily: {20261201});
      expect(p.where((x) => x.when.day == 1), isEmpty);
      final d2 = p.where((x) => x.when.day == 2).toList();
      expect(d2.map((x) => x.when), [DateTime(2026, 12, 2, 22, 30), DateTime(2026, 12, 2, 23)]);
    });

    test('지난 시각은 제외 (오늘 09:00은 이미 지남)', () {
      final p = plan(reminders: [rem(1, 'morning', {'time': '09:00'}, page: 'today')]);
      expect(p.first.when, DateTime(2026, 12, 2, 9));
    });

    test('주 시작(일)·주 마지막날(토)', () {
      final p = plan(reminders: [
        rem(1, 'plan_week', {'time': '09:00', 'weekDay': 'start'}, page: 'weekly'),
        rem(2, 'write_weekly', {'time': '21:00', 'weekDay': 'end', 'skipIfDone': true}, page: 'weekly_fb'),
      ]);
      expect(p.map((x) => (x.when.weekday, x.when.day)), [(DateTime.saturday, 5), (DateTime.sunday, 6)]);
    });

    test('주간 피드백 완료한 주는 생략', () {
      final p = plan(reminders: [rem(2, 'write_weekly', {'time': '21:00', 'weekDay': 'end', 'skipIfDone': true})], weekly: {20261129});
      expect(p, isEmpty);
    });

    test('월간 목표 1일~3일 (목표 있으면 생략), 말일 피드백', () {
      final at = DateTime(2026, 12, 28, 12);
      final p = plan(at: at, reminders: [
        rem(1, 'goal_month', {'time': '09:00', 'day': 1, 'untilDay': 3, 'skipIfDone': true}, page: 'focus_board'),
        rem(2, 'feedback_month', {'time': '21:00', 'monthEnd': true, 'skipIfDone': true}, page: 'monthly_fb'),
      ]);
      expect(p.map((x) => x.when), [DateTime(2026, 12, 31, 21), DateTime(2027, 1, 1, 9), DateTime(2027, 1, 2, 9), DateTime(2027, 1, 3, 9)]);
      final withGoal = plan(at: at, goals: {202701}, monthly: {202612}, reminders: [
        rem(1, 'goal_month', {'time': '09:00', 'day': 1, 'untilDay': 3, 'skipIfDone': true}),
        rem(2, 'feedback_month', {'time': '21:00', 'monthEnd': true, 'skipIfDone': true}),
      ]);
      expect(withGoal, isEmpty);
    });

    test('사용자 정의: 요일(월·수), 매월 15일', () {
      final p = plan(reminders: [
        rem(1, 'custom', {'time': '20:00', 'days': [1, 3]}, page: 'today'),
        rem(2, 'custom', {'time': '20:00', 'day': 15}, page: 'today'),
      ]);
      expect(p.map((x) => x.when.day), [2, 7]);
    });

    test('꺼진 알림·전체 OFF는 없음', () {
      expect(plan(reminders: [rem(1, 'write_daily', {'time': '22:30'}, enabled: false)]), isEmpty);
      expect(plan(enabled: false, reminders: [rem(1, 'write_daily', {'time': '22:30'})]), isEmpty);
    });

    test('작성 알림에는 [쓰기] 버튼', () {
      expect(plan(reminders: [rem(1, 'write_daily', {'time': '22:30'})]).first.actions, [NotifyAction.write]);
    });
  });

  group('일정·챌린지·할 일·시간 계획', () {
    test('블록: 10분 전·시작·종료, 버튼', () {
      final p = plan(plans: [
        PlanBlockSpec(
          id: 7,
          title: '자소서',
          start: DateTime(2026, 12, 1, 13),
          end: DateTime(2026, 12, 1, 16),
          alarm: const BlockAlarm(start: true, before: 10, end: true),
        ),
      ]);
      expect(p.map((x) => x.when), [DateTime(2026, 12, 1, 12, 50), DateTime(2026, 12, 1, 13), DateTime(2026, 12, 1, 16)]);
      expect(p[1].title, '④ 목표 시작 · 13:00');
      expect(p[1].actions, [NotifyAction.startTimer, NotifyAction.skip]);
      expect(p[2].actions, [NotifyAction.done, NotifyAction.notDone, NotifyAction.extend15]);
      expect(p[2].payload, 'today:20261201:7');
      expect(p.every((x) => x.schedule), isTrue);
    });

    test('일정 30분 전', () {
      final p = plan(events: [EventSpec(id: 3, title: '면접', start: DateTime(2026, 12, 4, 14), before: 30)]);
      expect(p.single.when, DateTime(2026, 12, 4, 13, 30));
      expect(p.single.body, '면접');
    });

    test('챌린지: 그 달·체크 안 한 날만', () {
      final p = plan(challenges: [const ChallengeSpec(id: 2, title: '물 2L', monthKey: 202612, time: 21 * 60, checked: {20261201, 20261203})]);
      expect(p.map((x) => x.when.day), [2, 4, 5, 6, 7]);
      expect(p.first.actions, [NotifyAction.check]);
      expect(p.first.payload, 'challenges:20261202:2');
    });

    test('챌린지: 다른 달 날짜는 없음', () {
      final p = plan(at: DateTime(2026, 12, 30, 12), challenges: [const ChallengeSpec(id: 2, title: '물', monthKey: 202612, time: 21 * 60)]);
      expect(p.map((x) => x.when.day), [30, 31]);
    });

    test('할 일·시간 계획(Step 5)', () {
      final p = plan(
        todos: [TodoSpec(id: 4, text: '공고 확인', at: DateTime(2026, 12, 2, 10), dateKey: 20261202)],
        timePlan: {202612: 6 * 60},
        reminders: [rem(9, 'time_plan', {}, page: 'monthly_focus')],
      );
      expect(p.first.when, DateTime(2026, 12, 2, 6));
      expect(p.first.body, '자소서 10개 — 집중 시간이에요');
      expect(p.first.actions, [NotifyAction.startFocus]);
      expect(p.any((x) => x.body == '공고 확인'), isTrue);
    });

    test('장시간 타이머 경고 = 시작 + 3시간', () {
      final p = plan(timerStart: DateTime(2026, 12, 1, 10));
      expect(p.single.id, longTimerId);
      expect(p.single.when, DateTime(2026, 12, 1, 13));
      expect(p.single.title, '아직 공부 중인가요?');
    });
  });

  group('방해 금지', () {
    test('23:00~07:00이면 22:30은 그대로, 23:30 → 다음 날 07:00, 일정 알림은 안 미룸', () {
      final p = plan(
        dndStart: 23 * 60,
        dndEnd: 7 * 60,
        reminders: [rem(1, 'custom', {'time': '22:30'}), rem(2, 'custom', {'time': '23:30'})],
        events: [EventSpec(id: 1, title: '야간', start: DateTime(2026, 12, 1, 23, 30), before: 0)],
      );
      final day1 = p.where((x) => x.when.isBefore(DateTime(2026, 12, 2, 8))).toList();
      expect(day1.map((x) => x.when), [DateTime(2026, 12, 1, 22, 30), DateTime(2026, 12, 1, 23, 30), DateTime(2026, 12, 2, 7)]);
    });

    test('같은 날 안의 구간 (12:00~14:00)', () {
      expect(inDnd(13 * 60, 12 * 60, 14 * 60), isTrue);
      expect(inDnd(14 * 60, 12 * 60, 14 * 60), isFalse);
      expect(inDnd(1 * 60, 23 * 60, 7 * 60), isTrue);
      expect(inDnd(8 * 60, 8 * 60, 8 * 60), isFalse);
    });
  });

  test('ID는 겹치지 않는다', () {
    final p = plan(
      reminders: [
        rem(1, 'write_daily', {'time': '22:30', 'retry': 30}),
        rem(2, 'morning', {'time': '08:00'}),
        rem(3, 'time_plan', {}),
      ],
      timePlan: {202612: 360},
      plans: [PlanBlockSpec(id: 1, title: 'a', start: DateTime(2026, 12, 2, 9), end: DateTime(2026, 12, 2, 10), alarm: const BlockAlarm(start: true, before: 5, end: true))],
      events: [EventSpec(id: 1, title: 'e', start: DateTime(2026, 12, 3, 9), before: 0)],
      challenges: [const ChallengeSpec(id: 1, title: 'c', monthKey: 202612, time: 600)],
      todos: [TodoSpec(id: 1, text: 't', at: DateTime(2026, 12, 2, 11), dateKey: 20261202)],
      timerStart: DateTime(2026, 12, 1, 11),
    );
    expect(p.map((x) => x.id).toSet(), hasLength(p.length));
    expect(p.every((x) => x.id > 0 && x.id < 2147483647), isTrue);
  });

  test('규칙 도우미', () {
    expect(parseHm('22:30'), 1350);
    expect(parseHm('25:00'), isNull);
    expect(formatHm(1350), '22:30');
    expect(BlockAlarm.fromRule(decodeRule('{"start":true,"before":10}')).label, '시작 시 · 10분 전');
    expect(const BlockAlarm().label, '알림 없음');
    expect(decodeRule('잘못'), isEmpty);
  });

  group('1차 검증 보강 (4.3절)', () {
    test('15분 연장: snoozeUntil에 종료 알림(같은 ID), 종료 시각이 지나도 남음', () {
      final p = planNotifications(NotifySnapshot(now: DateTime(2026, 12, 1, 16, 5), plans: [
        PlanBlockSpec(
          id: 7,
          title: '자소서',
          start: DateTime(2026, 12, 1, 13),
          end: DateTime(2026, 12, 1, 16),
          alarm: const BlockAlarm(end: true),
          snoozeUntil: DateTime(2026, 12, 1, 16, 15),
        ),
      ]));
      expect(p.single.when, DateTime(2026, 12, 1, 16, 15));
      expect(p.single.id, blockNotificationId(7, 2));
      expect(p.single.title, '④ 목표 종료 (15분 연장)');
    });

    test('장시간 문구: 분 단위, 이름 없으면 일반 문구', () {
      final p = planNotifications(NotifySnapshot(now: now, timerStart: DateTime(2026, 12, 1, 11), longTimerMinutes: 90));
      expect(p.single.title, '아직 타이머가 켜져 있어요');
      expect(p.single.body, '1시간 30분이 지났어요');
    });

    test('방해 금지는 다시 알림에도 적용', () {
      final p = plan(dndStart: 23 * 60, dndEnd: 7 * 60, reminders: [rem(1, 'write_daily', {'time': '22:30', 'retry': 60})]);
      expect(p.where((x) => x.when.day == 1 || (x.when.day == 2 && x.when.hour < 8)).map((x) => x.when),
          [DateTime(2026, 12, 1, 22, 30), DateTime(2026, 12, 2, 7)]);
    });

    test('주 시작 월요일이면 주 마지막날은 일요일', () {
      final p = planNotifications(NotifySnapshot(now: now, weekStart: DateTime.monday, reminders: [rem(2, 'write_weekly', {'time': '21:00', 'weekDay': 'end'})]));
      expect(p.single.when, DateTime(2026, 12, 6, 21));
    });

    test('시각이 잘못된 규칙은 건너뜀, day만 있는 규칙은 그날만', () {
      expect(plan(reminders: [rem(1, 'custom', {'time': '25:99'})]), isEmpty);
      final p = plan(at: DateTime(2026, 12, 14, 12), reminders: [rem(1, 'custom', {'time': '09:00', 'day': 15})]);
      expect(p.single.when, DateTime(2026, 12, 15, 9));
    });
  });

  group('기록 체크인 (설계 16)', () {
    int ms(int d, int h, [int m = 0]) => DateTime(2026, 12, d, h, m).millisecondsSinceEpoch;
    final rule = {'from': '09:00', 'to': '22:00', 'every': 120};
    List<PlannedNotification> checkins(List<PlannedNotification> all, int day) =>
        all.where((p) => p.title == '④ 기록 체크인' && p.when.day == day).toList();

    test('기본 시각·직전 구간 기록이면 생략 (TC-NT-19)', () {
      final all = plan(at: DateTime(2026, 12, 1, 8), reminders: [rem(7, 'checkin', rule, page: 'weekly')], records: [Span(ms(1, 9, 30), ms(1, 10))]);
      final today = checkins(all, 1);
      expect(today.map((p) => p.when.hour), [13, 15, 17, 19, 21]);
      expect(today.first.body, '11:00–13:00 기록이 비어 있어요');
      expect(today.first.payload, 'today:20261201');
      expect(checkins(all, 2).map((p) => p.when.hour), [11, 13, 15, 17, 19, 21]);
      expect(all.map((p) => p.id).toSet(), hasLength(all.length)); // ID 안 겹침
    });

    test('실행 중 타이머·꺼짐·간격 변경·방해 금지 (TC-NT-20)', () {
      final at = DateTime(2026, 12, 1, 13, 10);
      var today = checkins(plan(at: at, reminders: [rem(7, 'checkin', rule, page: 'weekly')], records: [Span(ms(1, 12, 30), ms(1, 13, 10))]), 1);
      expect(today.map((p) => p.when.hour), [17, 19, 21]); // 13시 지남, 15시는 13:00–15:00에 타이머가 있음
      expect(checkins(plan(at: at, reminders: [rem(7, 'checkin', rule, page: 'weekly', enabled: false)]), 1), isEmpty);
      today = checkins(plan(at: DateTime(2026, 12, 1, 8), reminders: [rem(7, 'checkin', {'from': '10:00', 'to': '16:00', 'every': 180}, page: 'weekly')]), 1);
      expect(today.map((p) => p.when.hour), [13, 16]);
      final dnd = plan(at: DateTime(2026, 12, 1, 8), reminders: [rem(7, 'checkin', rule, page: 'weekly')], dndStart: 20 * 60, dndEnd: 21 * 60 + 30);
      expect(checkins(dnd, 1).last.when, DateTime(2026, 12, 1, 21, 30)); // 21:00 → 방해 금지 끝
    });

    test('체크인 직전 동기화 시각 (TC-SY-17, 설계 23 4절)', () {
      final all = plan(at: DateTime(2026, 12, 1, 14), reminders: [rem(7, 'checkin', rule, page: 'weekly')]);
      expect(all.where((p) => isCheckinId(p.id)).map((p) => p.when).take(2), [DateTime(2026, 12, 1, 15), DateTime(2026, 12, 1, 17)]);
      expect(nextPreSyncAt(all, DateTime(2026, 12, 1, 14)), DateTime(2026, 12, 1, 14, 58));
      // 2분 안에 닥친 체크인은 건너뜀 (알람이 바로 울려 되풀이되지 않게)
      expect(nextPreSyncAt(all, DateTime(2026, 12, 1, 14, 59)), DateTime(2026, 12, 1, 16, 58));
      // 체크인 아닌 알림만 있으면 없음
      final other = plan(at: DateTime(2026, 12, 1, 8), reminders: [rem(1, 'write_daily', {'time': '22:30'})]);
      expect(other, isNotEmpty);
      expect(other.any((p) => isCheckinId(p.id)), isFalse);
      expect(nextPreSyncAt(other, DateTime(2026, 12, 1, 8)), isNull);
    });
  });
}
