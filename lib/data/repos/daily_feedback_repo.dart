import 'package:drift/drift.dart';

import '../db/app_database.dart';

/// ⑤ Daily feedback (F-D01). 날짜(dateKey)당 한 행.
class DailyFeedbackRepo {
  DailyFeedbackRepo(this.db);

  final AppDatabase db;

  Stream<List<DailyFeedback>> watchRange(int fromKey, int toKey) =>
      (db.select(db.dailyFeedbacks)..where((d) => d.dateKey.isBetweenValues(fromKey, toKey))).watch();

  Future<void> update(int dateKey, DailyFeedbacksCompanion values) => db.into(db.dailyFeedbacks).insert(
        values.copyWith(dateKey: Value(dateKey)),
        onConflict: DoUpdate((_) => values, target: [db.dailyFeedbacks.dateKey]),
      );
}

/// 한 칸이라도 쓰면 작성한 날.
bool isDailyWritten(DailyFeedback? f) =>
    f != null && [f.observed, f.apply, f.gratitude].any((v) => v != null && v.trim().isNotEmpty);
