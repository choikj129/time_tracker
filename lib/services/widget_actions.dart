import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/time/day_boundary.dart';
import '../data/db/app_database.dart';
import '../data/repos/block_repo.dart';
import '../data/repos/month_repo.dart';
import '../data/repos/timer_repo.dart';
import '../features/widgets/interactive_data.dart';
import 'home_widgets.dart';
import 'notifier.dart';
import 'notify_actions.dart' show dbChangedPortName;
import 'scheduler.dart' show rescheduleAll;
import 'sync/background_sync.dart' show AndroidBackgroundSync;

/// 인터랙티브 위젯 버튼 처리 (설계 14 2절). `timetracker://widget/<동작>?…`. 처리했으면 true.
Future<bool> handleWidgetUri(AppDatabase db, Uri? uri, DateTime now) async {
  if (uri == null || uri.scheme != 'timetracker' || uri.host != 'widget' || uri.pathSegments.isEmpty) return false;
  final q = uri.queryParameters;
  int? n(String k) => int.tryParse(q[k] ?? '');
  final nowMs = now.millisecondsSinceEpoch;
  final blocks = BlockRepo(db);
  final timer = TimerRepo(db, blocks);
  switch (uri.pathSegments.first) {
    case 'done':
      final id = n('id');
      final b = id == null ? null : await blocks.byId(id);
      // 이미 확정된 목표·기록은 건드리지 않는다 (알림 버튼과 같은 규칙)
      if (b == null || b.kind != 'plan' || b.planStatus != 'pending') return false;
      await blocks.markDone(b.id, now: nowMs);
      return true;
    case 'start':
      final id = n('cat');
      final c = id == null ? null : await (db.select(db.categories)..where((x) => x.id.equals(id))).getSingleOrNull();
      if (c == null || c.archived) return false;
      await timer.start(categoryId: c.id, startAt: nowMs, now: nowMs);
      return true;
    case 'stop':
      if (await timer.current() == null) return false;
      await timer.stop(now: nowMs);
      return true;
    case 'check':
      final ch = n('ch'), date = n('date');
      final s = await db.select(db.appSettings).getSingle();
      // 오늘(논리적 날짜)만 — 위젯이 어제 그려진 채로 남아 있어도 지난 날을 바꾸지 않게
      if (ch == null || date != dateKeyOf(logicalDateOf(now, dayStartHour: s.dayStartHour))) return false;
      final exists = await (db.select(db.challenges)..where((x) => x.id.equals(ch))).getSingleOrNull();
      if (exists == null) return false;
      await MonthRepo(db).toggleCheck(ch, date!);
      return true;
  }
  return false;
}

/// 인터랙티브 위젯 데이터 저장 + 세 위젯 갱신 (앱·배경 공통).
Future<void> publishInteractive(AppDatabase db, DateTime now) async {
  await HomeWidgetPort().publishInteractive(await loadInteractiveData(db, now));
}

/// 위젯 버튼 — `home_widget` 배경 isolate에서 실행 (설계 14). 앱이 꺼져 있어도 동작.
@pragma('vm:entry-point')
Future<void> widgetBackgroundCallback(Uri? uri) async {
  DartPluginRegistrant.ensureInitialized();
  final db = AppDatabase();
  try {
    final now = DateTime.now();
    var handled = false;
    for (var attempt = 0; attempt < 2 && !handled; attempt++) {
      try {
        handled = await handleWidgetUri(db, uri, now);
        break;
      } catch (e) {
        debugPrint('위젯 버튼 처리 실패($attempt): $e');
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }
    if (handled) {
      try {
        // 타이머 상시 알림·목표 알림을 새 상태에 맞춘다
        await rescheduleAll(db, LocalNotifier(FlutterLocalNotificationsPlugin()), DateTime.now(), preSync: const AndroidBackgroundSync());
      } catch (e) {
        debugPrint('위젯 버튼 뒤 재예약 실패: $e');
      }
    }
    await publishInteractive(db, DateTime.now());
  } finally {
    await db.close();
  }
  IsolateNameServer.lookupPortByName(dbChangedPortName)?.send('widget');
}
