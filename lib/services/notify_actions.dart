import 'dart:isolate';
import 'dart:ui';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/notify/plan.dart';
import '../core/time/day_boundary.dart';
import '../data/db/app_database.dart';
import '../data/repos/block_repo.dart';
import '../data/repos/month_repo.dart';
import '../data/repos/reminder_repo.dart';
import '../data/repos/timer_repo.dart';

import 'log.dart';
import 'notifier.dart';
import 'scheduler.dart' show rescheduleAll;
import 'sync/background_sync.dart' show AndroidBackgroundSync;

/// 알림 payload: `page:dateKey[:targetId]`.
class NotifyPayload {
  const NotifyPayload(this.page, this.dateKey, this.targetId);

  final String page;
  final int? dateKey;
  final int? targetId;

  static NotifyPayload? parse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final p = raw.split(':');
    // 실제 날짜가 아니면 날짜 없이 (설계 24 2.4절)
    final key = p.length > 1 && p[1].length == 8 ? int.tryParse(p[1]) : null;
    return NotifyPayload(p[0], key != null && isValidDateKey(key) ? key : null, p.length > 2 ? int.tryParse(p[2]) : null);
  }
}

/// 앱이 떠 있을 때 온 알림 응답 → 열 곳 (06-m3 4.2절). 탭·[쓰기]·[전환]만 이동하고 그 밖은 무시(null).
/// 앱을 열지 않는 버튼은 알림 라이브러리가 외부 호출 불가 수신기로 배경 isolate에 보내므로,
/// 앱 isolate로 온 것은 다른 앱이 화면(MainActivity)에 보낸 위조 신호일 수 있다 (설계 24 2.3절).
({String? target})? appIsolateRoute(String? actionId, String? payload) {
  if (actionId == NotifyAction.switchTimer.name) return (target: 'timer-switch');
  if (actionId == null || actionId == NotifyAction.write.name) return (target: payload);
  return null;
}

/// 백그라운드 isolate → 앱 isolate "DB가 바뀌었다" 알림 포트 이름.
const dbChangedPortName = 'time_tracker_db_changed';

/// 앱을 열지 않는 버튼 처리 (06-m3 4.2절). 처리하면 true.
Future<bool> handleNotifyAction(AppDatabase db, NotifierPort notifier, String actionId, String? rawPayload, DateTime now) async {
  final action = NotifyAction.values.where((a) => a.name == actionId).firstOrNull;
  if (action == null) return false;
  final payload = NotifyPayload.parse(rawPayload);
  final blocks = BlockRepo(db);
  final timer = TimerRepo(db, blocks);
  final nowMs = now.millisecondsSinceEpoch;
  switch (action) {
    case NotifyAction.startTimer:
      final b = payload?.targetId == null ? null : await blocks.byId(payload!.targetId!);
      if (b == null) return false;
      await timer.start(categoryId: b.categoryId, title: b.title, startAt: nowMs, now: nowMs);
    case NotifyAction.done:
    case NotifyAction.notDone:
      // 이미 확정된 목표(앱에서 ✓, 자동 확정)는 건드리지 않는다 (4.3절)
      final b = payload?.targetId == null ? null : await blocks.byId(payload!.targetId!);
      if (b == null || b.kind != 'plan' || b.planStatus != 'pending') return true;
      if (action == NotifyAction.done) {
        await blocks.markDone(b.id, now: nowMs);
      } else {
        await blocks.markSkipped(b.id, now: nowMs);
      }
    case NotifyAction.extend15:
      final b = payload?.targetId == null ? null : await blocks.byId(payload!.targetId!);
      if (b == null || b.planStatus != 'pending') return false;
      final until = now.add(const Duration(minutes: 15));
      await ReminderRepo(db).snoozeBlock(b.id, until);
      await notifier.scheduleOne(PlannedNotification(
        id: blockNotificationId(b.id, 2),
        when: until,
        title: '④ 목표 종료 (15분 연장)',
        body: '"${b.title ?? '목표'}" 했나요?',
        payload: rawPayload ?? '',
        actions: const [NotifyAction.done, NotifyAction.notDone, NotifyAction.extend15],
        schedule: true,
      ));
    case NotifyAction.check:
      if (payload?.targetId == null || payload?.dateKey == null) return false;
      // 챌린지가 있을 때만 (위젯 버튼과 같은 규칙, 설계 24 2.3절)
      final ch = await (db.select(db.challenges)..where((c) => c.id.equals(payload!.targetId!))).getSingleOrNull();
      if (ch == null) return false;
      final checks = await (db.select(db.challengeChecks)
            ..where((c) => c.challengeId.equals(payload!.targetId!) & c.dateKey.equals(payload.dateKey!)))
          .get();
      if (checks.isEmpty) await MonthRepo(db).toggleCheck(payload!.targetId!, payload.dateKey!);
    case NotifyAction.startFocus:
      final fav = await (db.select(db.categories)
            ..where((c) => c.type.equals('focus') & c.archived.equals(false))
            ..orderBy([(c) => OrderingTerm.desc(c.isFavorite), (c) => OrderingTerm.asc(c.sortOrder)])
            ..limit(1))
          .getSingleOrNull();
      if (fav == null) return false;
      await timer.start(categoryId: fav.id, startAt: nowMs, now: nowMs);
    case NotifyAction.stopTimer:
      await timer.stop(now: nowMs);
      await notifier.cancelTimer();
      await notifier.dismiss(longTimerId);
    case NotifyAction.skip:
    case NotifyAction.keepGoing:
    case NotifyAction.write:
    case NotifyAction.switchTimer:
      return true;
  }
  return true;
}

/// 앱을 열지 않는 버튼 — 별도 isolate에서 실행 (06-m3 2절, 실기기 확인 필요).
/// DB를 잠깐 열어 쓰고 닫은 뒤, 앱이 떠 있으면 포트로 화면 갱신을 알린다.
@pragma('vm:entry-point')
Future<void> notificationBackgroundHandler(NotificationResponse response) async {
  DartPluginRegistrant.ensureInitialized();
  final actionId = response.actionId;
  if (actionId == null) return;
  final db = AppDatabase();
  try {
    final notifier = LocalNotifier(FlutterLocalNotificationsPlugin());
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        await handleNotifyAction(db, notifier, actionId, response.payload, DateTime.now());
        break;
      } catch (e) {
        // DB가 잠깐 잠겨 있으면 한 번 더 (4.3절)
        logFailure('알림 버튼 처리 실패($attempt)', e);
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }
    // 앱이 꺼져 있어도 타이머 상시 알림·장시간 경고·다음 알림이 맞도록 재예약
    try {
      await rescheduleAll(db, notifier, DateTime.now(), preSync: const AndroidBackgroundSync());
    } catch (e) {
      logFailure('백그라운드 재예약 실패', e);
    }
  } finally {
    await db.close();
  }
  IsolateNameServer.lookupPortByName(dbChangedPortName)?.send(actionId);
}

/// 탭·앱 여는 버튼의 이동 대상: (page, 날짜).
({String page, DateTime? date})? routeOf(String? rawPayload) {
  final p = NotifyPayload.parse(rawPayload);
  if (p == null) return null;
  return (page: p.page, date: p.dateKey == null ? null : dateFromKey(p.dateKey!));
}

/// 앱 isolate에서 받을 포트 등록 (이미 있으면 교체).
ReceivePort registerDbChangedPort() {
  IsolateNameServer.removePortNameMapping(dbChangedPortName);
  final port = ReceivePort();
  IsolateNameServer.registerPortWithName(port.sendPort, dbChangedPortName);
  return port;
}
