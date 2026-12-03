import 'dart:ui';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:workmanager/workmanager.dart';

import '../../data/db/app_database.dart';
import '../../features/widgets/interactive_data.dart';
import '../../features/widgets/widget_data.dart';
import '../home_widgets.dart';
import '../notifier.dart';
import '../notify_actions.dart' show dbChangedPortName;
import '../scheduler.dart' show rescheduleAll;
import 'google_auth.dart';
import 'remote.dart';
import 'sync_engine.dart';
import 'sync_service.dart';

/// 앱이 꺼져 있을 때 동기화 (설계 23): 체크인 직전 알람 + 30분 주기 작업을 켜고 끈다.
abstract class BackgroundSyncPort {
  /// 체크인 직전 동기화 알람을 [at]에 건다(같은 알람을 바꿈). null이면 취소.
  Future<void> setPreSync(DateTime? at);

  /// 30분 주기 동기화 작업 켜기/끄기.
  Future<void> setPeriodic(bool on);
}

/// 테스트·플러그인 없는 환경용. 마지막 값만 기록한다.
class FakeBackgroundSync implements BackgroundSyncPort {
  DateTime? preSyncAt;
  int preSyncCalls = 0;
  bool periodic = false;

  @override
  Future<void> setPreSync(DateTime? at) async {
    preSyncCalls++;
    preSyncAt = at;
  }

  @override
  Future<void> setPeriodic(bool on) async => periodic = on;
}

/// 배경 로그용 오류 요약: 종류 + 앞 200자 (예외 문구에 요청 URL·계정 정보가 섞여도 길게 남지 않게, workflow 7절 보안 검토).
String briefError(Object e) {
  final t = '$e';
  return '${e.runtimeType}: ${t.length > 200 ? t.substring(0, 200) : t}';
}

/// 체크인 직전 알람 id (같은 id로 다시 걸면 바뀐다).
const preSyncAlarmId = 23001;

/// 주기 작업 이름.
const periodicSyncName = 'harukan-sync';

/// 주기 (안드로이드 최소 15분, 배터리 고려 30분 — 설계 23 5절).
const periodicSyncEvery = Duration(minutes: 30);

class AndroidBackgroundSync implements BackgroundSyncPort {
  const AndroidBackgroundSync();

  @override
  Future<void> setPreSync(DateTime? at) async {
    try {
      if (at == null) {
        await AndroidAlarmManager.cancel(preSyncAlarmId);
        return;
      }
      // 정확한 알람 권한이 없으면 대략 시각으로 (설계 23 4절). 플러그인은 권한이 없으면 예외 없이 건너뛰므로 먼저 확인한다.
      final exact = await FlutterLocalNotificationsPlugin()
              .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
              ?.canScheduleExactNotifications() ??
          false;
      await AndroidAlarmManager.oneShotAt(at, preSyncAlarmId, preSyncAlarmCallback,
          exact: exact, wakeup: true, allowWhileIdle: true);
    } catch (e) {
      debugPrint('체크인 직전 동기화 알람 실패: ${briefError(e)}');
    }
  }

  @override
  Future<void> setPeriodic(bool on) async {
    try {
      if (on) {
        await Workmanager().registerPeriodicTask(
          periodicSyncName,
          periodicSyncName,
          frequency: periodicSyncEvery,
          constraints: Constraints(networkType: NetworkType.connected),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        );
      } else {
        await Workmanager().cancelByUniqueName(periodicSyncName);
      }
    } catch (e) {
      debugPrint('주기 동기화 설정 실패: ${briefError(e)}');
    }
  }
}

/// 기본값은 Fake (테스트). `main()`에서 [AndroidBackgroundSync]로 바꾼다.
final backgroundSyncProvider = Provider<BackgroundSyncPort>((ref) => FakeBackgroundSync());

/// 백그라운드 동기화 한 번 (설계 23 3절): 연결돼 있고 30초 안에 동기화하지 않았으면 받고 올린 뒤, 항상 재예약.
Future<SyncOutcome> backgroundSyncOnce(
  AppDatabase db, {
  required SyncAuth auth,
  required SyncRemote Function(http.Client) remote,
  required NotifierPort notifier,
  BackgroundSyncPort? preSync,
  required DateTime Function() clock,
}) async {
  var out = const SyncOutcome.skipped();
  try {
    final email = await syncMeta(db, 'account');
    final last = int.tryParse(await syncMeta(db, 'last_sync_at') ?? '');
    final now = clock().millisecondsSinceEpoch;
    if (email != null && (last == null || now - last >= autoSyncEvery.inMilliseconds)) {
      final client = await auth.backgroundClient(email);
      out = client == null ? const SyncOutcome.failed('배경 인증 실패') : await syncOnce(db, remote(client), now: now);
    }
  } catch (e) {
    debugPrint('백그라운드 동기화 실패: ${briefError(e)}');
    out = SyncOutcome.failed(briefError(e));
  }
  try {
    // 받은 기록으로 체크인이 빠지고, 다음 직전 알람이 다시 걸린다 (실패해도 이미 예약된 알림은 그대로 = 대비책)
    await rescheduleAll(db, notifier, clock(), preSync: preSync);
  } catch (e) {
    debugPrint('백그라운드 재예약 실패: ${briefError(e)}');
  }
  return out;
}

/// 배경 isolate 공통: DB를 열어 한 번 동기화 → 받았으면 위젯 갱신 → 앱에 알림.
Future<void> _runInBackground(String reason) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final db = AppDatabase();
  try {
    final out = await backgroundSyncOnce(
      db,
      auth: GoogleSyncAuth(),
      remote: DriveRemote.new,
      notifier: LocalNotifier(FlutterLocalNotificationsPlugin()),
      preSync: const AndroidBackgroundSync(),
      clock: DateTime.now,
    );
    debugPrint('백그라운드 동기화($reason): 받음 ${out.received}, 오류 ${out.error == null ? '-' : (out.error!.length > 200 ? out.error!.substring(0, 200) : out.error)}');
    if (out.received > 0) {
      final ports = HomeWidgetPort();
      try {
        await ports.publishInteractive(await loadInteractiveData(db, DateTime.now()));
      } catch (e) {
        debugPrint('배경 위젯(데이터) 갱신 실패: ${briefError(e)}');
      }
      try {
        // 그림 위젯은 배경 엔진에서 안 될 수 있다 — 그러면 다음 앱 실행 때 (설계 23 3절)
        final (w, m) = await loadWidgetData(db, DateTime.now());
        await ports.publish(w, m).timeout(const Duration(seconds: 20));
      } catch (e) {
        debugPrint('배경 위젯(그림) 갱신 실패: ${briefError(e)}');
      }
    }
  } finally {
    await db.close();
  }
  IsolateNameServer.lookupPortByName(dbChangedPortName)?.send('sync');
}

/// 체크인 직전 알람 (android_alarm_manager_plus 배경 isolate).
@pragma('vm:entry-point')
Future<void> preSyncAlarmCallback() => _runInBackground('체크인 직전');

/// 주기 작업 (workmanager 배경 isolate).
@pragma('vm:entry-point')
void workmanagerDispatcher() {
  Workmanager().executeTask((task, input) async {
    try {
      await _runInBackground('주기');
    } catch (e) {
      debugPrint('주기 동기화 오류: ${briefError(e)}');
    }
    return true;
  });
}
