import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/notify/plan.dart';
import '../data/db/app_database.dart';
import '../data/providers.dart';
import '../data/repos/reminder_repo.dart';
import 'notifier.dart';
import 'sync/background_sync.dart';
import 'sync/sync_engine.dart' show syncMeta;

/// 알림을 눌러 열어야 할 곳 (셸이 듣고 이동한 뒤 비운다).
final notifyRouteProvider = NotifierProvider<NotifyRoute, String?>(NotifyRoute.new);

class NotifyRoute extends Notifier<String?> {
  @override
  String? build() => null;

  void open(String? payload) => state = payload;

  void clear() => state = null;
}

final schedulerProvider = Provider<NotificationScheduler>((ref) {
  final s = NotificationScheduler(ref);
  ref.onDispose(s.dispose);
  return s;
});

/// 재예약 스케줄러 (06-m3 4절): DB가 바뀌면 1초 모아 한 번, 앞으로 7일분을 전부 다시 예약.
class NotificationScheduler {
  NotificationScheduler(this.ref);

  final Ref ref;
  StreamSubscription<Object?>? _sub;
  Timer? _debounce;
  bool _running = false;
  bool _again = false;
  bool _disposed = false;

  /// 마지막으로 예약한 계획 (화면 표시·테스트용).
  List<PlannedNotification> lastPlan = const [];

  void start() {
    if (_sub != null) return;
    final db = ref.read(databaseProvider);
    _sub = db.tableUpdates().listen((_) => schedule());
  }

  /// 1초 뒤 재예약 (여러 변경을 한 번으로).
  void schedule() {
    if (_disposed) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 1), reschedule);
  }

  /// 지금 바로 재예약 + 타이머 상시 알림 맞추기.
  Future<void> reschedule() async {
    if (_disposed) return;
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      lastPlan = await rescheduleAll(ref.read(databaseProvider), ref.read(notifierProvider), ref.read(clockProvider)(),
          preSync: ref.read(backgroundSyncProvider));
    } catch (e) {
      // 알림 오류가 다른 일(자동 확정 등)을 막지 않게 (4.3절)
      debugPrint('재예약 실패: $e');
    } finally {
      _running = false;
      if (_again && !_disposed) {
        _again = false;
        schedule();
      }
    }
  }

  /// 재예약을 멈춘다 (복원 직후).
  void stop() {
    _disposed = true;
    dispose();
  }

  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    _sub?.cancel();
  }
}

/// 스냅샷 → 계획 → 예약 + 타이머 상시 알림 맞추기 (Riverpod 없이도: 백그라운드 핸들러에서 사용, 4.3절).
/// [preSync]가 있으면 동기화 연결 시 체크인 직전 동기화 알람도 맞춘다 (설계 23 4절).
Future<List<PlannedNotification>> rescheduleAll(AppDatabase db, NotifierPort notifier, DateTime now, {BackgroundSyncPort? preSync}) async {
  final repo = ReminderRepo(db);
  await repo.pruneOrphans();
  final plan = planNotifications(await repo.snapshot(now));
  await notifier.replaceAll(plan);
  if (preSync != null) {
    final connected = await syncMeta(db, 'account') != null;
    await preSync.setPreSync(connected ? nextPreSyncAt(plan, now) : null);
  }
  final t = await db.select(db.runningTimers).getSingleOrNull();
  if (t == null) {
    await notifier.cancelTimer();
  } else {
    final cat = await (db.select(db.categories)..where((c) => c.id.equals(t.categoryId))).getSingleOrNull();
    await notifier.showTimer(title: '● ${cat?.name ?? '타이머'}', body: t.title, start: DateTime.fromMillisecondsSinceEpoch(t.startedAt));
  }
  return plan;
}
