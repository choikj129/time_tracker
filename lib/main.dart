import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/notify/plan.dart';
import 'data/providers.dart';
import 'services/notifier.dart';
import 'services/notify_actions.dart';
import 'services/home_widgets.dart';
import 'services/widget_actions.dart';
import 'services/scheduler.dart';
import 'package:home_widget/home_widget.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:workmanager/workmanager.dart';

import 'services/sync/background_sync.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();

  late final ProviderContainer container;

  /// 앱이 떠 있을 때의 탭·앱 여는 버튼 (06-m3 4.2절).
  void onResponse(NotificationResponse r) {
    final action = r.actionId;
    if (action == NotifyAction.switchTimer.name) {
      container.read(notifyRouteProvider.notifier).open('timer-switch');
      return;
    }
    if (action == null || action == NotifyAction.write.name) {
      container.read(notifyRouteProvider.notifier).open(r.payload);
      return;
    }
    // 앱을 열지 않는 버튼이 앱 isolate로 온 경우: 여기서 처리
    final db = container.read(databaseProvider);
    handleNotifyAction(db, container.read(notifierProvider), action, r.payload, DateTime.now())
        .then((_) => container.read(schedulerProvider).schedule());
  }

  NotifierPort notifier;
  String? launchPayload;
  try {
    final local = await LocalNotifier.create(onResponse: onResponse, onBackground: notificationBackgroundHandler);
    final launch = await local.launchResponse();
    launchPayload = launch?.actionId == NotifyAction.switchTimer.name ? 'timer-switch' : launch?.payload;
    notifier = local;
  } catch (e) {
    // 플러그인을 쓸 수 없는 환경(데스크톱 등)에서는 알림 없이 실행
    debugPrint('알림 초기화 실패: $e');
    notifier = FakeNotifier();
  }

  // 홈 화면 위젯으로 실행됐으면 그 페이지 (09-m6 2절)
  final WidgetPort widgets = HomeWidgetPort();
  try {
    launchPayload ??= widgetUriToPayload(await HomeWidget.initiallyLaunchedFromHomeWidget());
    // 인터랙티브 위젯 버튼 (설계 14)
    await HomeWidget.registerInteractivityCallback(widgetBackgroundCallback);
  } catch (e) {
    debugPrint('홈 위젯 초기화 실패: $e');
  }

  // 앱이 꺼져 있을 때 동기화 (설계 23): 체크인 직전 알람 + 주기 작업
  BackgroundSyncPort background = FakeBackgroundSync();
  if (defaultTargetPlatform == TargetPlatform.android) {
    try {
      await AndroidAlarmManager.initialize();
      await Workmanager().initialize(workmanagerDispatcher);
      background = const AndroidBackgroundSync();
    } catch (e) {
      debugPrint('백그라운드 동기화 초기화 실패: $e');
    }
  }

  container = ProviderContainer(overrides: [
    notifierProvider.overrideWithValue(notifier),
    widgetPortProvider.overrideWithValue(widgets),
    backgroundSyncProvider.overrideWithValue(background),
  ]);
  if (launchPayload != null) container.read(notifyRouteProvider.notifier).open(launchPayload);
  // 앱이 떠 있을 때 위젯을 누른 경우
  HomeWidget.widgetClicked.listen((uri) {
    final p = widgetUriToPayload(uri);
    if (p != null) container.read(notifyRouteProvider.notifier).open(p);
  }, onError: (Object _) {});
  runApp(UncontrolledProviderScope(container: container, child: const App()));
}

/// 앱에 포함한 글꼴의 라이선스(OFL)를 오픈소스 라이선스 목록에 등록한다.
/// 설계: docs/design/03-m0-setup.md 7절.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/pretendard/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Pretendard'], text);
  });
}
