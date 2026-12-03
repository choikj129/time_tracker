import 'package:drift/drift.dart';

import '../db/app_database.dart';

/// 홈 화면 위젯용 한 번 읽기 (설계 09-m6 3절). 스트림이 아닌 get만 쓴다.
class WidgetRepo {
  WidgetRepo(this.db);

  final AppDatabase db;

  Future<AppSetting> settings() => db.select(db.appSettings).getSingle();

  Future<Map<int, CategoryEntry>> categories() async => {for (final c in await db.select(db.categories).get()) c.id: c};

  Future<RunningTimer?> running() => db.select(db.runningTimers).getSingleOrNull();

  Future<Week?> week(int weekKey) => (db.select(db.weeks)..where((w) => w.weekKey.equals(weekKey))).getSingleOrNull();

  Future<Map<int, Week>> weeks(List<int> keys) async =>
      {for (final w in await (db.select(db.weeks)..where((w) => w.weekKey.isIn(keys))).get()) w.weekKey: w};

  Future<String?> weekPlan(int monthKey, int weekIndex) async =>
      (await (db.select(db.weekPlanTexts)..where((p) => p.monthKey.equals(monthKey) & p.weekIndex.equals(weekIndex))).getSingleOrNull())?.body;

  Future<Month?> month(int monthKey) => (db.select(db.months)..where((m) => m.monthKey.equals(monthKey))).getSingleOrNull();

  Future<MonthlyGoal?> focusGoal(int monthKey) =>
      (db.select(db.monthlyGoals)..where((g) => g.monthKey.equals(monthKey) & g.isFocus.equals(true))).getSingleOrNull();

  Future<List<CalendarNote>> notes(int fromKey, int toKey) =>
      (db.select(db.calendarNotes)..where((n) => n.dateKey.isBetweenValues(fromKey, toKey))).get();
}
