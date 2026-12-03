import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/data/db/app_database.dart';

/// v1 → v2 마이그레이션 (02-data-model 9절, 04-m1-weekly 3절).
void main() {
  test('v1 DB를 열면 v2~v5 컬럼이 추가되고 데이터는 유지된다', () async {
    final dir = await Directory.systemTemp.createTemp('tt_migration');
    final file = File('${dir.path}/db.sqlite');
    try {
      // v2로 만든 뒤 v2 컬럼을 지우고 user_version = 1 → v1 DB 재현.
      var db = AppDatabase(NativeDatabase(file));
      await db.customStatement("INSERT INTO categories (name, type, color, created_at) VALUES ('공부', 'focus', 0, 0)");
      await db.customStatement('ALTER TABLE settings DROP COLUMN auto_confirmed_through');
      await db.customStatement('ALTER TABLE settings DROP COLUMN todo_prompted_date');
      await db.customStatement('ALTER TABLE recurrences DROP COLUMN start_date_key');
      await db.customStatement('ALTER TABLE recurrences DROP COLUMN generated_until');
      await db.customStatement('ALTER TABLE recurrences DROP COLUMN note');
      for (final c in ['notifications_on', 'dnd_start_minute', 'dnd_end_minute', 'reminders_seeded']) {
        await db.customStatement('ALTER TABLE settings DROP COLUMN $c');
      }
      await db.customStatement('ALTER TABLE categories DROP COLUMN default_alarm');
      await db.customStatement('ALTER TABLE settings DROP COLUMN theme_mode');
      await db.customStatement('ALTER TABLE settings DROP COLUMN app_lock');
      await db.customStatement('PRAGMA user_version = 1');
      await db.close();

      db = AppDatabase(NativeDatabase(file));
      final s = await db.select(db.appSettings).getSingle();
      expect(s.autoConfirmedThrough, isNull);
      expect(s.todoPromptedDate, isNull);
      final cols = await db.customSelect('PRAGMA table_info(recurrences)').get();
      expect(cols.map((c) => c.read<String>('name')), containsAll(['start_date_key', 'generated_until', 'note']));
      expect(await db.select(db.categories).get(), hasLength(1));
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), 6);
      expect(s.appLock, isFalse);
      expect(s.themeMode, 'system');
      await db.close();
    } finally {
      await dir.delete(recursive: true);
    }
  });

  test('v3 → v4: theme_mode 추가(기본 system), 데이터 유지 (TC-NF-11)', () async {
    final dir = await Directory.systemTemp.createTemp('tt_v4');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement("INSERT INTO categories (name, type, color, created_at) VALUES ('공부', 'focus', 0, 0)");
    await db.customStatement('UPDATE settings SET day_start_hour = 5');
    await db.customStatement('ALTER TABLE settings DROP COLUMN theme_mode');
    await db.customStatement('ALTER TABLE settings DROP COLUMN app_lock');
    await db.customStatement('PRAGMA user_version = 3');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    final s = await db.select(db.appSettings).getSingle();
    expect((s.themeMode, s.dayStartHour), ('system', 5));
    expect((await db.select(db.categories).getSingle()).name, '공부');
    expect((await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'), 6);
    await expectLater(db.customStatement("UPDATE settings SET theme_mode = 'blue'"), throwsA(anything));
    await db.close();
  });

  test('v4 → v5: app_lock 추가(기본 꺼짐), 데이터 유지 (설계 18)', () async {
    final dir = await Directory.systemTemp.createTemp('tt_v5');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement("UPDATE settings SET theme_mode = 'dark'");
    await db.customStatement('ALTER TABLE settings DROP COLUMN app_lock');
    await db.customStatement('PRAGMA user_version = 4');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    final s = await db.select(db.appSettings).getSingle();
    expect((s.appLock, s.themeMode), (false, 'dark'));
    expect((await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'), 6);
    await db.close();
  });

  test('v5 → v6: 동기화 추적 표·기존 행 채움 (TC-SY-03)', () async {
    final dir = await Directory.systemTemp.createTemp('tt_v6');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement('DROP TABLE sync_rows');
    await db.customStatement('DROP TABLE sync_meta');
    for (final r in await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'trigger'").get()) {
      await db.customStatement('DROP TRIGGER ${r.read<String>('name')}');
    }
    await db.customStatement("INSERT INTO categories (name, type, color, created_at) VALUES ('공부', 'focus', 0, 0)");
    await db.customStatement("INSERT INTO time_blocks (kind, category_id, start_at, end_at, created_at, updated_at) VALUES ('actual', 1, 0, 3600000, 0, 0)");
    await db.customStatement("INSERT INTO daily_feedbacks (date_key, observed) VALUES (20261201, '좋음')");
    await db.customStatement('PRAGMA user_version = 5');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    final rows = await db.customSelect('SELECT tbl, uid FROM sync_rows ORDER BY tbl').get();
    final m = {for (final r in rows) '${r.read<String>('tbl')}:${r.read<String>('uid')}'};
    expect(m, containsAll(['categories:cat:공부', 'daily_feedbacks:dfb:20261201', 'settings:settings']));
    expect(rows.where((r) => r.read<String>('tbl') == 'time_blocks'), hasLength(1));
    expect((await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'), 6);
    await db.close();
  });
}
