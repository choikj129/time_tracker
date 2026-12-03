import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/blocks/layout.dart';
import '../../core/time/day_boundary.dart';
import '../../core/time/period.dart';
import '../../core/time/week_of_month.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../data/repos/todo_repo.dart';

/// 주간 페이지 탭 순서 (04-m1-weekly 5.1절).
enum DiaryTab { today, weekly, daily, tracker, feedback }

const diaryTabLabels = ['오늘', 'Weekly', 'Daily', 'Tracker', 'Feedback'];

/// 월간 페이지 탭 순서 (05-m2-monthly 2.1절).
enum MonthTab { board, focus, calendar, challenges, feedback }

const monthTabLabels = ['Focus board', 'Monthly focus', 'Calendar', 'Challenges', 'Monthly FB'];

enum DiaryMode { weekly, monthly }

/// 다이어리에서 보고 있는 날짜와 탭. 주는 날짜에서 계산한다(주 시작 설정이 바뀌어도 맞게).
/// 월간 모드에서는 [month](그 달 1일)와 [monthTab]을 쓴다.
class DiaryNavState {
  const DiaryNavState({
    required this.day,
    this.tab = DiaryTab.today,
    this.mode = DiaryMode.weekly,
    this.month,
    this.monthTab = MonthTab.board,
  });

  final DateTime day;
  final DiaryTab tab;
  final DiaryMode mode;
  /// 보고 있는 달 1일 (월간 모드를 연 적이 없으면 null).
  final DateTime? month;
  final MonthTab monthTab;

  DiaryNavState copyWith({DateTime? day, DiaryTab? tab, DiaryMode? mode, DateTime? month, MonthTab? monthTab}) => DiaryNavState(
        day: day ?? this.day,
        tab: tab ?? this.tab,
        mode: mode ?? this.mode,
        month: month ?? this.month,
        monthTab: monthTab ?? this.monthTab,
      );
}

final diaryNavProvider = NotifierProvider<DiaryNav, DiaryNavState>(DiaryNav.new);

class DiaryNav extends Notifier<DiaryNavState> {
  @override
  DiaryNavState build() {
    // 날짜가 바뀌면, 보던 날이 이전 오늘이었을 때 새 오늘로 따라간다 (5.17절).
    ref.listen(todayProvider, (prev, next) {
      if (prev != null && prev != next && state.day == prev) state = state.copyWith(day: next);
    });
    return DiaryNavState(day: ref.read(todayProvider));
  }

  void goToday() => state = DiaryNavState(day: ref.read(todayProvider));

  void setTab(DiaryTab tab) => state = state.copyWith(tab: tab, mode: DiaryMode.weekly);

  void selectDay(DateTime day, {DiaryTab? tab}) => state = state.copyWith(day: day, tab: tab, mode: DiaryMode.weekly);

  /// 주간 ↔ 월간. 월간으로 가면 보던 주가 속한 달(목요일 규칙).
  void setMode(DiaryMode mode) {
    if (mode == DiaryMode.weekly) {
      state = state.copyWith(mode: mode);
      return;
    }
    final w = weekOfMonth(state.day, weekStart: ref.read(prefsProvider).weekStart);
    state = state.copyWith(mode: mode, month: DateTime(w.year, w.month));
  }

  /// 월간 페이지 열기 ([month] = 그 달 아무 날).
  void openMonth(DateTime month, {MonthTab? tab}) =>
      state = state.copyWith(mode: DiaryMode.monthly, month: DateTime(month.year, month.month), monthTab: tab);

  void setMonthTab(MonthTab tab) => state = state.copyWith(monthTab: tab, mode: DiaryMode.monthly);

  void shiftMonth(int n) {
    final m = state.month ?? DateTime(state.day.year, state.day.month);
    state = state.copyWith(month: DateTime(m.year, m.month + n));
  }

  void shiftWeek(int weeks) => state = state.copyWith(day: addDays(state.day, 7 * weeks));

  void shiftDay(int days) => state = state.copyWith(day: addDays(state.day, days));
}

/// 보고 있는 주의 시작일.
final viewWeekStartProvider = Provider<DateTime>((ref) {
  final day = ref.watch(diaryNavProvider.select((s) => s.day));
  return weekStartOf(day, weekStart: ref.watch(prefsProvider).weekStart);
});

final viewWeekKeyProvider = Provider<int>((ref) => dateKeyOf(ref.watch(viewWeekStartProvider)));

/// 주의 블록 (반복 목표는 그 주 끝까지 채운 뒤 구독).
final weekBlocksProvider = StreamProvider.autoDispose.family<List<TimeBlock>, int>((ref, weekKey) {
  final prefs = ref.watch(prefsProvider);
  final start = dateFromKey(weekKey);
  final repo = ref.watch(blockRepoProvider);
  // 반복 회차 채우기: 오늘 + 1년까지만 (5.17절).
  final weekEnd = addDays(start, 6);
  final cap = addDays(ref.read(todayProvider), 365);
  repo
      .ensureRecurrences(weekEnd.isAfter(cap) ? cap : weekEnd, dayStartHour: prefs.dayStartHour, now: ref.read(clockProvider)().millisecondsSinceEpoch)
      .catchError((Object _) {});
  return repo.watchRange(weekRange(start, dayStartHour: prefs.dayStartHour));
});

final weekTodosProvider = StreamProvider.autoDispose.family<List<TodoView>, int>((ref, weekKey) {
  final start = dateFromKey(weekKey);
  return ref.watch(todoRepoProvider).watchRange(weekKey, dateKeyOf(addDays(start, 6)));
});

final weekRowProvider = StreamProvider.autoDispose.family<Week?, int>((ref, weekKey) => ref.watch(weekRepoProvider).watchWeek(weekKey));

final weekReviewProvider =
    StreamProvider.autoDispose.family<TimeTrackerReview?, int>((ref, weekKey) => ref.watch(weekRepoProvider).watchReview(weekKey));

final weekFeedbackProvider =
    StreamProvider.autoDispose.family<FeedbackEntry?, int>((ref, weekKey) => ref.watch(weekRepoProvider).watchFeedback(weekKey));

final weekDailyFeedbacksProvider = StreamProvider.autoDispose.family<List<DailyFeedback>, int>((ref, weekKey) {
  final start = dateFromKey(weekKey);
  return ref.watch(dailyFeedbackRepoProvider).watchRange(weekKey, dateKeyOf(addDays(start, 6)));
});

/// 오늘 보기·Weekly 보기 필터 (화면마다 따로).
final todayFilterProvider = NotifierProvider<FilterNotifier, ViewFilter>(FilterNotifier.new);
final weeklyFilterProvider = NotifierProvider<FilterNotifier, ViewFilter>(FilterNotifier.new);

class FilterNotifier extends Notifier<ViewFilter> {
  @override
  ViewFilter build() => ViewFilter.all;

  void set(ViewFilter f) => state = f;
}

/// "12월 1주차".
String weekTitle(DateTime weekStart, int weekStartDay) {
  final w = weekOfMonth(weekStart, weekStart: weekStartDay);
  return '${w.month}월 ${w.index}주차';
}

/// "11월 29일 – 12월 5일".
String weekRangeLabel(DateTime weekStart) {
  final end = addDays(weekStart, 6);
  return '${weekStart.month}월 ${weekStart.day}일 – ${end.month}월 ${end.day}일';
}
