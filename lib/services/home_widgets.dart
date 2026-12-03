import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../core/time/day_boundary.dart';
import '../data/providers.dart';
import '../features/widgets/interactive_data.dart';
import '../features/widgets/widget_data.dart';
import '../features/widgets/widget_images.dart';
import 'log.dart';

/// 홈 화면 위젯 갱신 (설계 09-m6 2절).

const weeklyProviderName = 'app.timetracker.time_tracker.WeeklyWidgetProvider';
const monthlyProviderName = 'app.timetracker.time_tracker.MonthlyWidgetProvider';
const summaryProviderName = 'app.timetracker.time_tracker.WeeklySummaryWidgetProvider';
const timelineProviderName = 'app.timetracker.time_tracker.TodayTimelineWidgetProvider';

/// 인터랙티브 위젯 (설계 14).
const interactiveProviderNames = [
  'app.timetracker.time_tracker.TodayWidgetProvider',
  'app.timetracker.time_tracker.TimerWidgetProvider',
  'app.timetracker.time_tracker.ChallengeWidgetProvider',
];

abstract class WidgetPort {
  /// 두 위젯 그림·칸 날짜를 저장하고 위젯을 다시 그리게 한다.
  Future<void> publish(WeeklyWidgetData weekly, MonthlyWidgetData monthly);

  /// 인터랙티브 위젯(오늘·타이머·챌린지) 키 저장 + 갱신 (설계 14).
  Future<void> publishInteractive(InteractiveWidgetData data);
}

/// 테스트·플러그인 없는 환경용.
class FakeWidgetPort implements WidgetPort {
  int publishCount = 0;
  WeeklyWidgetData? lastWeekly;
  MonthlyWidgetData? lastMonthly;
  InteractiveWidgetData? lastInteractive;

  @override
  Future<void> publishInteractive(InteractiveWidgetData data) async => lastInteractive = data;

  @override
  Future<void> publish(WeeklyWidgetData weekly, MonthlyWidgetData monthly) async {
    publishCount++;
    lastWeekly = weekly;
    lastMonthly = monthly;
  }
}

class HomeWidgetPort implements WidgetPort {
  @override
  Future<void> publish(WeeklyWidgetData weekly, MonthlyWidgetData monthly) async {
    // 4×4 칸은 보통 320dp보다 작아 배율 2면 충분 (비트맵 메모리 한도, 09-m6 리뷰 반영)
    final ratio = math.min(ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 2, 2.0);
    // 위젯 칸 비율로 그려 fitXY로 늘어나지 않게 (Kotlin이 저장, 09-m6 2절 "위젯 비율")
    final wSize = widgetSizeFor(await _aspect('weekly_aspect'));
    final mSize = widgetSizeFor(await _aspect('monthly_aspect'));
    await HomeWidget.renderFlutterWidget(WeeklyWidgetImage(data: weekly, size: wSize), key: 'weekly_image', logicalSize: wSize, pixelRatio: ratio);
    await HomeWidget.renderFlutterWidget(MonthlyWidgetImage(data: monthly, size: mSize), key: 'monthly_image', logicalSize: mSize, pixelRatio: ratio);
    // F-WG06 주간 요약 (설계 17)
    final sSize = summarySizeFor(await _aspect('summary_aspect'));
    await HomeWidget.renderFlutterWidget(WeeklySummaryImage(data: weekly, size: sSize), key: 'summary_image', logicalSize: sSize, pixelRatio: ratio);
    // F-WG07 오늘 타임라인 (설계 22 3절). 이번 주에 오늘이 없으면(드묾) 그림을 갱신하지 않는다.
    final timeline = TodayTimelineData.fromWeekly(weekly);
    if (timeline != null) {
      final tSize = widgetSizeFor(await _aspect('timeline_aspect'));
      await HomeWidget.renderFlutterWidget(TodayTimelineImage(data: timeline, size: tSize), key: 'timeline_image', logicalSize: tSize, pixelRatio: ratio);
      await HomeWidget.saveWidgetData<String>('timeline_date', encodeDates([timeline.date]));
    }
    await HomeWidget.saveWidgetData<String>('weekly_dates', encodeDates(weekly.dates));
    await HomeWidget.saveWidgetData<String>('monthly_dates', encodeDates(monthly.grid.expand((r) => r)));
    // 머리·빈 칸이 여는 달 = 위젯이 보여 주는 달(목요일 규칙)의 1일
    await HomeWidget.saveWidgetData<String>('monthly_month', encodeDates([DateTime(monthly.year, monthly.month, 1)]));
    await HomeWidget.updateWidget(qualifiedAndroidName: weeklyProviderName);
    await HomeWidget.updateWidget(qualifiedAndroidName: monthlyProviderName);
    await HomeWidget.updateWidget(qualifiedAndroidName: summaryProviderName);
    await HomeWidget.updateWidget(qualifiedAndroidName: timelineProviderName);
  }

  @override
  Future<void> publishInteractive(InteractiveWidgetData data) async {
    for (final e in data.toKeys().entries) {
      await HomeWidget.saveWidgetData<String>(e.key, e.value);
    }
    for (final name in interactiveProviderNames) {
      await HomeWidget.updateWidget(qualifiedAndroidName: name);
    }
  }

  Future<double?> _aspect(String key) async {
    try {
      final v = await HomeWidget.getWidgetData<Object>(key);
      return v == null ? null : double.tryParse(v.toString());
    } catch (_) {
      return null;
    }
  }
}

/// 기본값은 Fake. `main()`에서 실제로 바꾼다.
final widgetPortProvider = Provider<WidgetPort>((ref) => FakeWidgetPort());

final widgetUpdaterProvider = Provider<WidgetUpdater>((ref) {
  final u = WidgetUpdater(ref);
  ref.onDispose(u.dispose);
  return u;
});

/// DB가 바뀌면 2초 모아 위젯을 다시 그린다.
class WidgetUpdater {
  WidgetUpdater(this.ref);

  final Ref ref;
  StreamSubscription<Object?>? _sub;
  Timer? _debounce;
  bool _disposed = false;
  bool _running = false;
  bool _again = false;

  void start() {
    if (_sub != null) return;
    _sub = ref.read(databaseProvider).tableUpdates().listen((_) => schedule());
  }

  void schedule() {
    if (_disposed) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 2), refresh);
  }

  /// 한 번에 하나만 (같은 그림 파일을 동시에 쓰지 않게).
  Future<void> refresh() async {
    if (_disposed) return;
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      final (w, m) = await loadWidgetData(ref.read(databaseProvider), ref.read(clockProvider)());
      if (!_disposed) await ref.read(widgetPortProvider).publish(w, m);
      final i = await loadInteractiveData(ref.read(databaseProvider), ref.read(clockProvider)());
      if (!_disposed) await ref.read(widgetPortProvider).publishInteractive(i);
    } catch (e) {
      logFailure('위젯 갱신 실패', e);
    } finally {
      _running = false;
      if (_again && !_disposed) {
        _again = false;
        schedule();
      }
    }
  }

  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    _sub?.cancel();
  }
}

/// 위젯 주소 → 앱 이동 payload (`page:dateKey`). `timetracker://today/20261201` → `today:20261201`.
String? widgetUriToPayload(Uri? uri) {
  if (uri == null || uri.scheme != 'timetracker') return null;
  final page = uri.host;
  final date = uri.pathSegments.isEmpty ? '' : uri.pathSegments.first;
  if (!const {'today', 'weekly', 'calendar', 'challenges'}.contains(page)) return null;
  // 실제 날짜(yyyymmdd)만, 아니면 날짜 없이 (설계 24 2.4절)
  final key = RegExp(r'^\d{8}$').hasMatch(date) ? int.parse(date) : null;
  return key == null || !isValidDateKey(key) ? page : '$page:$date';
}
