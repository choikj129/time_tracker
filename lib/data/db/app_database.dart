import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'sync_schema.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// 기기 DB 파일 경로 (백업·복원이 같은 경로를 쓰도록 한 곳에서 정한다, 06-m3 2절).
Future<String> appDatabasePath() async => '${(await getApplicationDocumentsDirectory()).path}/time_tracker.sqlite';

/// 앱 로컬 DB. 스키마: docs/design/02-data-model.md
@DriftDatabase(tables: [
  AppSettings,
  Categories,
  Recurrences,
  TimeBlocks,
  RunningTimers,
  Months,
  FocusBoardItems,
  MonthlyGoals,
  ActionItems,
  WeekPlanTexts,
  Challenges,
  ChallengeChecks,
  CalendarNotes,
  Weeks,
  TimeTrackerReviews,
  TodoItems,
  DailyFeedbacks,
  Feedbacks,
  Reminders,
])
class AppDatabase extends _$AppDatabase {
  /// [executor]를 주지 않으면 기기 저장소의 `time_tracker` DB를 연다.
  /// 테스트에서는 `NativeDatabase.memory()`를 넘긴다.
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'time_tracker', native: const DriftNativeOptions(databasePath: appDatabasePath)));

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          // 설정 기본 행. 카테고리는 넣지 않는다(첫 실행 설정에서 사용자가 고름).
          await into(appSettings).insert(AppSettingsCompanion.insert());
          // 설계 20: 동기화 추적
          await installSync(this);
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // 04-m1-weekly 3절
            await m.addColumn(appSettings, appSettings.autoConfirmedThrough);
            await m.addColumn(appSettings, appSettings.todoPromptedDate);
            await m.addColumn(recurrences, recurrences.startDateKey);
            await m.addColumn(recurrences, recurrences.generatedUntil);
            await m.addColumn(recurrences, recurrences.note);
          }
          if (from < 3) {
            // 06-m3 3절: 설정·카테고리 컬럼 + reminders.type 허용값 확장(테이블 재작성)
            await m.addColumn(appSettings, appSettings.notificationsOn);
            await m.addColumn(appSettings, appSettings.dndStartMinute);
            await m.addColumn(appSettings, appSettings.dndEndMinute);
            await m.addColumn(appSettings, appSettings.remindersSeeded);
            await m.addColumn(categories, categories.defaultAlarm);
            await m.alterTable(TableMigration(reminders));
          }
          if (from < 4) {
            // 설계 12: 화면 모드
            await m.addColumn(appSettings, appSettings.themeMode);
          }
          if (from < 5) {
            // 설계 18: 앱 잠금
            await m.addColumn(appSettings, appSettings.appLock);
          }
          if (from < 6) {
            // 설계 20: 동기화 추적 표·트리거 + 기존 행 채우기
            await installSync(this);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          // 알림 버튼(다른 isolate)과 동시에 쓸 때 잠깐 기다린다 (06-m3 4.3절)
          await customStatement('PRAGMA busy_timeout = 5000');
        },
      );
}
