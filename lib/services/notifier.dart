import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/notify/plan.dart';

/// 알림 플러그인 어댑터 (06-m3 4절). 화면·스케줄러는 이 인터페이스만 쓴다.
abstract class NotifierPort {
  /// 알림 권한 요청 (Android 13+). 허용되면 true.
  Future<bool> requestPermission();

  Future<bool> notificationsAllowed();

  /// 정확한 알람 가능 여부 / 권한 화면 열기.
  Future<bool> canScheduleExact();
  Future<void> requestExact();

  /// 예약된 알림(타이머 상시 알림 제외)을 모두 지우고 [plan]으로 다시 예약.
  Future<void> replaceAll(List<PlannedNotification> plan);

  /// 하나만 예약 (15분 연장 등).
  Future<void> scheduleOne(PlannedNotification p);

  /// 타이머 상시 알림 표시/취소.
  Future<void> showTimer({required String title, String? body, required DateTime start});
  Future<void> cancelTimer();

  /// 표시 중인 알림 하나 닫기.
  Future<void> dismiss(int id);
}

/// 테스트·플러그인 없는 환경용. 호출만 기록한다.
class FakeNotifier implements NotifierPort {
  List<PlannedNotification> scheduled = [];
  final extra = <PlannedNotification>[];
  ({String title, String? body, DateTime start})? timer;
  bool permission = true;
  bool exact = true;
  int permissionRequests = 0;
  int replaceCalls = 0;
  final dismissed = <int>[];

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permission;
  }

  @override
  Future<bool> notificationsAllowed() async => permission;

  @override
  Future<bool> canScheduleExact() async => exact;

  @override
  Future<void> requestExact() async => exact = true;

  @override
  Future<void> replaceAll(List<PlannedNotification> plan) async {
    replaceCalls++;
    scheduled = List.of(plan);
  }

  @override
  Future<void> scheduleOne(PlannedNotification p) async => extra.add(p);

  @override
  Future<void> showTimer({required String title, String? body, required DateTime start}) async =>
      timer = (title: title, body: body, start: start);

  @override
  Future<void> cancelTimer() async => timer = null;

  @override
  Future<void> dismiss(int id) async => dismissed.add(id);
}

/// 기본값은 Fake (테스트). `main()`에서 [LocalNotifier]로 바꾼다.
final notifierProvider = Provider<NotifierPort>((ref) => FakeNotifier());

// ── 실제 구현 ──

const _reminderChannel = AndroidNotificationDetails(
  'reminders',
  '작성·반복 알림',
  channelDescription: '다이어리 페이지 작성 알림, 챌린지, 할 일',
  importance: Importance.high,
  priority: Priority.high,
);
const _scheduleChannelId = 'schedule';
const _timerChannelId = 'timer';

/// 알림 응답 콜백 (탭·버튼).
typedef ResponseHandler = void Function(NotificationResponse response);

class LocalNotifier implements NotifierPort {
  LocalNotifier(this.plugin);

  final FlutterLocalNotificationsPlugin plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// 시간대·플러그인 초기화. [onResponse]는 앱이 떠 있을 때의 탭·앱 여는 버튼, [onBackground]는 앱을 열지 않는 버튼.
  static Future<LocalNotifier> create({required ResponseHandler onResponse, required ResponseHandler onBackground}) async {
    await ensureTimeZone();
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@drawable/ic_stat_harukan')),
      onDidReceiveNotificationResponse: onResponse,
      onDidReceiveBackgroundNotificationResponse: onBackground,
    );
    return LocalNotifier(plugin);
  }

  static bool _tzReady = false;

  /// 시간대 DB·기기 시간대 설정 (isolate마다 한 번). 백그라운드 버튼 isolate에서도 예약 전에 필요하다
  /// — 없으면 `tz.local`이 초기화되지 않아 재예약이 모두 실패한다 (06-m3 4.3절, 에뮬레이터 검증 2026-12-01).
  static Future<void> ensureTimeZone() async {
    if (_tzReady) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      debugPrint('시간대 확인 실패, Asia/Seoul로 설정: $e');
      tz.setLocalLocation(tz.getLocation('Asia/Seoul'));
    }
    _tzReady = true;
  }

  /// 앱이 알림으로 실행됐으면 그 응답.
  Future<NotificationResponse?> launchResponse() async {
    final d = await plugin.getNotificationAppLaunchDetails();
    return d?.didNotificationLaunchApp == true ? d!.notificationResponse : null;
  }

  @override
  Future<bool> requestPermission() async => await _android?.requestNotificationsPermission() ?? true;

  @override
  Future<bool> notificationsAllowed() async => await _android?.areNotificationsEnabled() ?? true;

  @override
  Future<bool> canScheduleExact() async => await _android?.canScheduleExactNotifications() ?? false;

  @override
  Future<void> requestExact() async => _android?.requestExactAlarmsPermission();

  NotificationDetails _details(PlannedNotification p) {
    final actions = [
      for (final a in p.actions)
        AndroidNotificationAction(a.name, actionLabels[a]!, showsUserInterface: actionsOpeningApp.contains(a), cancelNotification: true),
    ];
    if (p.schedule) {
      return NotificationDetails(
        android: AndroidNotificationDetails(_scheduleChannelId, '일정 알림',
            channelDescription: '목표 블록 시작·종료, 캘린더 일정, 장시간 타이머',
            importance: Importance.high,
            priority: Priority.high,
            actions: actions),
      );
    }
    return NotificationDetails(
      android: AndroidNotificationDetails(_reminderChannel.channelId, _reminderChannel.channelName,
          channelDescription: _reminderChannel.channelDescription,
          importance: _reminderChannel.importance,
          priority: _reminderChannel.priority,
          actions: actions),
    );
  }

  @override
  Future<void> replaceAll(List<PlannedNotification> plan) async {
    // 시간대가 준비되기 전에 지우면 기존 예약만 사라진다 — 먼저 준비
    await ensureTimeZone();
    await plugin.cancelAllPendingNotifications();
    final exact = await canScheduleExact();
    for (final p in plan) {
      try {
        await _schedule(p, exact);
      } catch (e) {
        // 정확한 알람 권한이 막 회수된 경우 등: 대략 시각으로 한 번 더, 그래도 안 되면 이 알림만 건너뜀 (4.3절)
        try {
          await _schedule(p, false);
        } catch (e2) {
          debugPrint('알림 예약 실패 ${p.id}: $e2');
        }
      }
    }
  }

  Future<void> _schedule(PlannedNotification p, bool exact) => plugin.zonedSchedule(
        id: p.id,
        scheduledDate: tz.TZDateTime.from(p.when, tz.local),
        notificationDetails: _details(p),
        androidScheduleMode: exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
        title: p.title,
        body: p.body,
        payload: p.payload,
      );

  @override
  Future<void> scheduleOne(PlannedNotification p) async {
    await ensureTimeZone();
    await _schedule(p, await canScheduleExact());
  }

  @override
  Future<void> showTimer({required String title, String? body, required DateTime start}) => plugin.show(
        id: timerNotificationId,
        title: title,
        body: body,
        payload: 'today:timer',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _timerChannelId,
            '타이머',
            channelDescription: '실행 중인 타이머',
            importance: Importance.low,
            priority: Priority.low,
            ongoing: true,
            autoCancel: false,
            onlyAlertOnce: true,
            playSound: false,
            enableVibration: false,
            showWhen: true,
            when: start.millisecondsSinceEpoch,
            usesChronometer: true,
            actions: [
              AndroidNotificationAction(NotifyAction.stopTimer.name, '정지'),
              AndroidNotificationAction(NotifyAction.switchTimer.name, actionLabels[NotifyAction.switchTimer]!, showsUserInterface: true),
            ],
          ),
        ),
      );

  @override
  Future<void> cancelTimer() => plugin.cancel(id: timerNotificationId);

  @override
  Future<void> dismiss(int id) => plugin.cancel(id: id);
}
