import 'package:drift/drift.dart';

import '../db/app_database.dart';

/// settings 한 행 (id = 1).
class SettingsRepo {
  SettingsRepo(this.db);

  final AppDatabase db;

  Stream<AppSetting> watch() => db.select(db.appSettings).watchSingle();

  Future<AppSetting> get() => db.select(db.appSettings).getSingle();

  Future<void> update(AppSettingsCompanion values) =>
      (db.update(db.appSettings)..where((t) => t.id.equals(1))).write(values);

  /// 화면 모드 `system|light|dark` (설계 12).
  Future<void> setThemeMode(String mode) => update(AppSettingsCompanion(themeMode: Value(mode)));

  Future<void> setAppLock(bool on) => update(AppSettingsCompanion(appLock: Value(on)));

  Future<void> setLastEntryKind(String kind) => update(AppSettingsCompanion(lastEntryKind: Value(kind)));
}
