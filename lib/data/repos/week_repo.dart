import 'package:drift/drift.dart';

import '../../core/time/day_boundary.dart';
import '../../core/time/period.dart';
import '../../core/time/week_of_month.dart';
import '../db/app_database.dart';

/// 주 단위 데이터: weeks(Weekly focus·Memo·목표 시간), Time tracker 회고, 주간 피드백.
class WeekRepo {
  WeekRepo(this.db);

  final AppDatabase db;

  // ── weeks ──

  Stream<Week?> watchWeek(int weekKey) =>
      (db.select(db.weeks)..where((w) => w.weekKey.equals(weekKey))).watchSingleOrNull();

  Future<Week?> week(int weekKey) => (db.select(db.weeks)..where((w) => w.weekKey.equals(weekKey))).getSingleOrNull();

  /// 행이 없으면 소속 월·주차(목요일 규칙)를 계산해 만든 뒤 [values]를 쓴다.
  Future<void> updateWeek(int weekKey, WeeksCompanion values, {required int weekStart}) => db.transaction(() async {
        if (await week(weekKey) == null) {
          final w = weekOfMonth(dateFromKey(weekKey), weekStart: weekStart);
          await db.into(db.weeks).insert(WeeksCompanion.insert(
                weekKey: Value(weekKey),
                monthKey: monthKeyOf(w.year, w.month),
                weekIndex: w.index,
              ));
        }
        await (db.update(db.weeks)..where((w) => w.weekKey.equals(weekKey))).write(values);
      });

  /// 주 시작일(weekKey) 목록의 행 — 주 시작 설정이 바뀌어도 날짜로 찾는다.
  Stream<List<Week>> watchWeeks(List<int> weekKeys) => (db.select(db.weeks)..where((w) => w.weekKey.isIn(weekKeys))).watch();

  /// 그 달(목요일 규칙)에 속한 주들의 행.
  Stream<List<Week>> watchWeeksOfMonth(int monthKey) => (db.select(db.weeks)..where((w) => w.monthKey.equals(monthKey))).watch();

  /// 다음 주 Memo 끝에 한 줄 추가 (Time tracker "다음 주 Memo로").
  Future<void> appendToNextWeekMemo(int weekKey, String text, {required int weekStart}) => db.transaction(() async {
        final nextKey = dateKeyOf(addDays(dateFromKey(weekKey), 7));
        final memo = (await week(nextKey))?.memo;
        final line = text.trim();
        final merged = (memo == null || memo.trim().isEmpty) ? line : '$memo\n$line';
        await updateWeek(nextKey, WeeksCompanion(memo: Value(merged)), weekStart: weekStart);
      });

  // ── Time tracker 회고 ──

  Stream<TimeTrackerReview?> watchReview(int weekKey) =>
      (db.select(db.timeTrackerReviews)..where((r) => r.weekKey.equals(weekKey))).watchSingleOrNull();

  Future<void> updateReview(int weekKey, TimeTrackerReviewsCompanion values) =>
      db.into(db.timeTrackerReviews).insert(
            values.copyWith(weekKey: Value(weekKey)),
            onConflict: DoUpdate((_) => values, target: [db.timeTrackerReviews.weekKey]),
          );

  // ── 주간 피드백 (feedbacks, scope = week) ──

  // scope = 'week'(weekKey) 또는 'month'(monthKey). 월간 피드백도 같은 메서드를 쓴다 (05-m2-monthly 5절).

  Stream<FeedbackEntry?> watchFeedback(int periodKey, {String scope = 'week'}) => (db.select(db.feedbacks)
        ..where((f) => f.scope.equals(scope) & f.periodKey.equals(periodKey)))
      .watchSingleOrNull();

  Future<FeedbackEntry?> feedback(int periodKey, {String scope = 'week'}) => (db.select(db.feedbacks)
        ..where((f) => f.scope.equals(scope) & f.periodKey.equals(periodKey)))
      .getSingleOrNull();

  /// 주간 피드백을 마친 주(Q1~Q3 모두 표시)의 weekKey.
  Future<Set<int>> doneWeekKeys() async {
    final rows = await (db.select(db.feedbacks)..where((f) => f.scope.equals('week'))).get();
    return {for (final r in rows) if (r.q1Mark != null && r.q2Mark != null && r.q3Mark != null) r.periodKey};
  }

  Future<void> updateFeedback(int periodKey, FeedbacksCompanion values, {String scope = 'week'}) => db.transaction(() async {
        final existing = await feedback(periodKey, scope: scope);
        if (existing == null) {
          await db.into(db.feedbacks).insert(values.copyWith(scope: Value(scope), periodKey: Value(periodKey)));
        } else {
          await (db.update(db.feedbacks)..where((f) => f.id.equals(existing.id))).write(values);
        }
      });
}
