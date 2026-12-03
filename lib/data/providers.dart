import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/time/day_boundary.dart';
import '../core/time/week_of_month.dart';
import 'db/app_database.dart';
import 'repos/block_repo.dart';
import 'repos/category_repo.dart';
import 'repos/daily_feedback_repo.dart';
import 'repos/month_repo.dart';
import 'repos/reminder_repo.dart';
import 'repos/settings_repo.dart';
import 'repos/stats_repo.dart';
import 'repos/timer_repo.dart';
import 'repos/todo_repo.dart';
import 'repos/week_repo.dart';

/// 앱 전체에서 하나의 DB 인스턴스. 테스트에서는 overrideWithValue로 교체.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// 현재 시각. 테스트에서 고정 시각으로 교체한다.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// 1분마다 갱신되는 현재 시각 (날짜 경계·현재 시각 선용).
final minuteTickProvider = NotifierProvider<MinuteTick, DateTime>(MinuteTick.new);

class MinuteTick extends Notifier<DateTime> {
  Timer? _timer;

  @override
  DateTime build() {
    final clock = ref.watch(clockProvider);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => state = clock());
    ref.onDispose(() => _timer?.cancel());
    return clock();
  }

  /// 앱 복귀 등에서 즉시 갱신.
  void refresh() => state = ref.read(clockProvider)();
}

// ── 리포지토리 ──
final settingsRepoProvider = Provider((ref) => SettingsRepo(ref.watch(databaseProvider)));
final categoryRepoProvider = Provider((ref) => CategoryRepo(ref.watch(databaseProvider)));
final blockRepoProvider = Provider((ref) => BlockRepo(ref.watch(databaseProvider)));
final timerRepoProvider = Provider((ref) => TimerRepo(ref.watch(databaseProvider), ref.watch(blockRepoProvider)));
final todoRepoProvider = Provider((ref) => TodoRepo(ref.watch(databaseProvider)));
final weekRepoProvider = Provider((ref) => WeekRepo(ref.watch(databaseProvider)));
final monthRepoProvider = Provider((ref) => MonthRepo(ref.watch(databaseProvider)));
final reminderRepoProvider = Provider((ref) => ReminderRepo(ref.watch(databaseProvider)));
final statsRepoProvider = Provider((ref) => StatsRepo(ref.watch(databaseProvider)));

/// DB가 바뀔 때마다 늘어나는 번호 (한 번 읽는 화면을 다시 계산하게).
final dbVersionProvider = StreamProvider<int>((ref) {
  var n = 0;
  return ref.watch(databaseProvider).tableUpdates().map((_) => ++n);
});
final dailyFeedbackRepoProvider = Provider((ref) => DailyFeedbackRepo(ref.watch(databaseProvider)));

// ── 공통 상태 ──
final settingsProvider = StreamProvider<AppSetting>((ref) => ref.watch(settingsRepoProvider).watch());

/// 설정값 (로딩 전에는 기본값).
class DiaryPrefs {
  const DiaryPrefs({this.dayStartHour = 4, this.weekStart = DateTime.sunday, this.gridMinutes = 60});

  final int dayStartHour;
  final int weekStart;
  final int gridMinutes;
}

final prefsProvider = Provider<DiaryPrefs>((ref) {
  final s = ref.watch(settingsProvider).value;
  if (s == null) return const DiaryPrefs();
  return DiaryPrefs(dayStartHour: s.dayStartHour, weekStart: s.weekStart, gridMinutes: s.gridMinutes);
});

/// 오늘의 논리적 날짜.
final todayProvider = Provider<DateTime>((ref) {
  final now = ref.watch(minuteTickProvider);
  final prefs = ref.watch(prefsProvider);
  return logicalDateOf(now, dayStartHour: prefs.dayStartHour);
});

/// 이번 주 시작일.
final thisWeekStartProvider = Provider<DateTime>((ref) {
  final today = ref.watch(todayProvider);
  return weekStartOf(today, weekStart: ref.watch(prefsProvider).weekStart);
});

/// 카테고리 (보관 제외) — id → 행.
final categoriesProvider = StreamProvider<List<CategoryEntry>>((ref) => ref.watch(categoryRepoProvider).watchActive());

final allCategoriesProvider = StreamProvider<List<CategoryEntry>>((ref) => ref.watch(categoryRepoProvider).watchAll());

final categoryMapProvider = Provider<Map<int, CategoryEntry>>((ref) {
  final all = ref.watch(allCategoriesProvider).value ?? const [];
  return {for (final c in all) c.id: c};
});

final runningTimerProvider = StreamProvider<RunningTimer?>((ref) => ref.watch(timerRepoProvider).watch());
