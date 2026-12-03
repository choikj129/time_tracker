import 'package:drift/drift.dart';

import '../../core/notify/plan.dart';
import '../../core/notify/rules.dart';
import '../../core/time/day_boundary.dart';
import '../../core/time/period.dart';
import '../db/app_database.dart';
import 'daily_feedback_repo.dart';

/// 알림 규칙 저장소 + 예약 계획용 스냅샷 (06-m3 3·4절).
class ReminderRepo {
  ReminderRepo(this.db);

  final AppDatabase db;

  Stream<List<Reminder>> watchAll() => (db.select(db.reminders)..orderBy([(r) => OrderingTerm.asc(r.id)])).watch();

  Future<List<Reminder>> all() => db.select(db.reminders).get();

  Future<Reminder?> byTarget(String type, int targetId) =>
      (db.select(db.reminders)..where((r) => r.type.equals(type) & r.targetId.equals(targetId))).getSingleOrNull();

  /// 기본 반복 알림을 한 번만 만든다. [enabledTypes]가 있으면 그 종류만 켜고 나머지 기본값은 끔(첫 실행 3단계).
  Future<void> seedDefaults({Set<String>? enabledTypes}) => db.transaction(() async {
        final s = await db.select(db.appSettings).getSingle();
        if (s.remindersSeeded) {
          // 나중에 추가된 기본 종류(예: checkin, 설계 16)만 한 번 더 심는다
          final have = (await (db.select(db.reminders)..where((r) => r.targetId.isNull())).get()).map((r) => r.type).toSet();
          for (final (type, page, rule, on) in defaultReminders) {
            if (have.contains(type)) continue;
            await db.into(db.reminders).insert(RemindersCompanion.insert(type: type, page: page, rule: encodeRule(rule), enabled: Value(on)));
          }
          return;
        }
        for (final (type, page, rule, on) in defaultReminders) {
          await db.into(db.reminders).insert(RemindersCompanion.insert(
                type: type,
                page: page,
                rule: encodeRule(rule),
                enabled: Value(enabledTypes == null ? on : (enabledTypes.contains(type) || (type == 'time_plan' && on))),
              ));
        }
        await (db.update(db.appSettings)..where((t) => t.id.equals(1))).write(const AppSettingsCompanion(remindersSeeded: Value(true)));
      });

  Future<int> add({required String type, required String page, required Map<String, dynamic> rule, int? targetId, String? message, bool enabled = true}) =>
      db.into(db.reminders).insert(RemindersCompanion.insert(
            type: type,
            page: page,
            rule: encodeRule(rule),
            targetId: Value(targetId),
            message: Value(message),
            enabled: Value(enabled),
          ));

  Future<void> update(int id, {Map<String, dynamic>? rule, String? message, bool? enabled, bool clearMessage = false}) =>
      (db.update(db.reminders)..where((r) => r.id.equals(id))).write(RemindersCompanion(
        rule: rule == null ? const Value.absent() : Value(encodeRule(rule)),
        message: clearMessage ? const Value(null) : (message == null ? const Value.absent() : Value(message)),
        enabled: enabled == null ? const Value.absent() : Value(enabled),
      ));

  Future<void> delete(int id) => (db.delete(db.reminders)..where((r) => r.id.equals(id))).go();

  /// 대상(블록·일정·챌린지)별 알림 하나를 저장/삭제. [rule]이 null이면 삭제.
  Future<void> setForTarget(String type, String page, int targetId, Map<String, dynamic>? rule) => db.transaction(() async {
        final existing = await byTarget(type, targetId);
        if (rule == null) {
          if (existing != null) await delete(existing.id);
          return;
        }
        if (existing == null) {
          await add(type: type, page: page, rule: rule, targetId: targetId);
        } else {
          await update(existing.id, rule: rule, enabled: true);
        }
      });

  /// [15분 연장]: 그 블록 알림 규칙에 snoozeUntil을 저장한다. 블록 알림이 없으면 카테고리 기본을 복사해 만든다 (4.3절).
  Future<void> snoozeBlock(int blockId, DateTime until) => db.transaction(() async {
        final existing = await byTarget('block', blockId);
        Map<String, dynamic> rule;
        if (existing != null) {
          rule = decodeRule(existing.rule);
        } else {
          final b = await (db.select(db.timeBlocks)..where((x) => x.id.equals(blockId))).getSingleOrNull();
          final c = b == null ? null : await (db.select(db.categories)..where((x) => x.id.equals(b.categoryId))).getSingleOrNull();
          rule = decodeRule(c?.defaultAlarm);
        }
        rule['snoozeUntil'] = until.millisecondsSinceEpoch;
        await setForTarget('block', 'tracker', blockId, rule);
      });

  /// 대상이 사라진 알림 정리 (블록·일정·챌린지 삭제 후).
  Future<void> pruneOrphans() async {
    await db.customStatement(
        "DELETE FROM reminders WHERE type = 'block' AND target_id NOT IN (SELECT id FROM time_blocks)");
    await db.customStatement(
        "DELETE FROM reminders WHERE type = 'event' AND target_id NOT IN (SELECT id FROM calendar_notes)");
    await db.customStatement(
        "DELETE FROM reminders WHERE type = 'challenge' AND target_id NOT IN (SELECT id FROM challenges)");
  }

  /// 예약 계획 입력 모으기: [now]부터 7일 (+ 작성 여부 판단에 필요한 앞뒤 기간).
  Future<NotifySnapshot> snapshot(DateTime now) async {
    final s = await db.select(db.appSettings).getSingle();
    final cats = {for (final c in await db.select(db.categories).get()) c.id: c};
    final reminders = await all();
    final horizon = now.add(const Duration(days: horizonDays + 1));
    final from = now.subtract(const Duration(days: 1));
    final fromKey = dateKeyOf(addDays(now, -8));
    final toKey = dateKeyOf(addDays(now, horizonDays + 1));

    // 목표 블록 (pending) + 알림 규칙: 블록별 알림이 있으면 그것, 없으면 카테고리 기본 알림
    final blockAlarms = {for (final r in reminders.where((r) => r.type == 'block' && r.targetId != null)) r.targetId!: r};
    final planRows = await (db.select(db.timeBlocks)
          ..where((b) =>
              b.kind.equals('plan') &
              b.planStatus.equals('pending') &
              b.endAt.isBiggerThanValue(from.millisecondsSinceEpoch) &
              b.startAt.isSmallerThanValue(horizon.millisecondsSinceEpoch)))
        .get();
    final plans = <PlanBlockSpec>[];
    for (final p in planRows) {
      final own = blockAlarms[p.id];
      final rule = own != null ? (own.enabled ? decodeRule(own.rule) : <String, dynamic>{}) : decodeRule(cats[p.categoryId]?.defaultAlarm);
      final alarm = BlockAlarm.fromRule(rule);
      final snooze = own != null && own.enabled ? decodeRule(own.rule)['snoozeUntil'] : null;
      if (alarm.isEmpty && snooze is! int) continue;
      plans.add(PlanBlockSpec(
        id: p.id,
        title: p.title ?? cats[p.categoryId]?.name ?? '목표',
        start: DateTime.fromMillisecondsSinceEpoch(p.startAt),
        end: DateTime.fromMillisecondsSinceEpoch(p.endAt),
        alarm: alarm,
        categoryId: p.categoryId,
        snoozeUntil: snooze is int ? DateTime.fromMillisecondsSinceEpoch(snooze) : null,
      ));
    }

    // 캘린더 일정
    final eventAlarms = {for (final r in reminders.where((r) => r.type == 'event' && r.enabled && r.targetId != null)) r.targetId!: r};
    final events = <EventSpec>[];
    if (eventAlarms.isNotEmpty) {
      final notes = await (db.select(db.calendarNotes)..where((n) => n.id.isIn(eventAlarms.keys) & n.startAt.isNotNull())).get();
      for (final n in notes) {
        final before = decodeRule(eventAlarms[n.id]!.rule)['before'];
        events.add(EventSpec(id: n.id, title: n.body, start: DateTime.fromMillisecondsSinceEpoch(n.startAt!), before: before is int ? before : 0));
      }
    }

    // 챌린지
    final challengeAlarms = {for (final r in reminders.where((r) => r.type == 'challenge' && r.enabled && r.targetId != null)) r.targetId!: r};
    final challenges = <ChallengeSpec>[];
    if (challengeAlarms.isNotEmpty) {
      final rows = await (db.select(db.challenges)..where((c) => c.id.isIn(challengeAlarms.keys))).get();
      for (final c in rows) {
        final t = parseHm(decodeRule(challengeAlarms[c.id]!.rule)['time']);
        if (t == null) continue;
        final checks = await (db.select(db.challengeChecks)..where((x) => x.challengeId.equals(c.id))).get();
        challenges.add(ChallengeSpec(id: c.id, title: c.title, monthKey: c.monthKey, time: t, checked: checks.map((x) => x.dateKey).toSet()));
      }
    }

    // 할 일
    final todoRows = await (db.select(db.todoItems)
          ..where((t) => t.remindAt.isNotNull() & t.done.equals(false) & t.remindAt.isBiggerThanValue(now.millisecondsSinceEpoch)))
        .get();
    final todos = [
      for (final t in todoRows) TodoSpec(id: t.id, text: t.body, at: DateTime.fromMillisecondsSinceEpoch(t.remindAt!), dateKey: t.dateKey),
    ];

    // 작성 여부
    final dailies = await (db.select(db.dailyFeedbacks)..where((d) => d.dateKey.isBetweenValues(fromKey, toKey))).get();
    final feedbacks = await db.select(db.feedbacks).get();
    bool done(FeedbackEntry f) => f.q1Mark != null && f.q2Mark != null && f.q3Mark != null;
    final goals = await db.select(db.monthlyGoals).get();
    final months = await db.select(db.months).get();

    final running = await db.select(db.runningTimers).getSingleOrNull();
    // 기록 구간 (기록 체크인, 설계 16)
    final recordRows = await (db.select(db.timeBlocks)
          ..where((b) => b.kind.equals('actual') & b.endAt.isBiggerThanValue(from.millisecondsSinceEpoch) & b.startAt.isSmallerThanValue(now.millisecondsSinceEpoch)))
        .get();
    final records = [
      for (final b in recordRows) Span(b.startAt, b.endAt),
      if (running != null && running.startedAt < now.millisecondsSinceEpoch) Span(running.startedAt, now.millisecondsSinceEpoch),
    ];

    return NotifySnapshot(
      now: now,
      dayStartHour: s.dayStartHour,
      weekStart: s.weekStart,
      enabled: s.notificationsOn,
      dndStart: s.dndStartMinute,
      dndEnd: s.dndEndMinute,
      reminders: [
        for (final r in reminders)
          if (r.targetId == null) ReminderSpec(id: r.id, type: r.type, page: r.page, rule: decodeRule(r.rule), enabled: r.enabled, message: r.message),
      ],
      plans: plans,
      events: events,
      challenges: challenges,
      todos: todos,
      dailyWritten: {for (final d in dailies) if (isDailyWritten(d)) d.dateKey},
      weeklyDone: {for (final f in feedbacks) if (f.scope == 'week' && done(f)) f.periodKey},
      monthlyDone: {for (final f in feedbacks) if (f.scope == 'month' && done(f)) f.periodKey},
      monthsWithGoals: goals.map((g) => g.monthKey).toSet(),
      timePlanStart: {for (final m in months) if (m.planStartMinute != null) m.monthKey: m.planStartMinute!},
      focusGoalName: {for (final g in goals) if (g.isFocus) g.monthKey: g.body},
      timerStart: running == null ? null : DateTime.fromMillisecondsSinceEpoch(running.startedAt),
      timerName: running == null ? null : (running.title ?? cats[running.categoryId]?.name),
      longTimerMinutes: s.longTimerMinutes,
      records: records,
    );
  }
}
