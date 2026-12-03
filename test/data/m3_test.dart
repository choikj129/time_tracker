import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/notify/rules.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/data/repos/month_repo.dart';
import 'package:time_tracker/data/repos/reminder_repo.dart';
import 'package:time_tracker/data/repos/timer_repo.dart';
import 'package:time_tracker/services/backup.dart';

/// 06-m3 6절 C5.
void main() {
  late Directory dir;

  setUp(() async => dir = await Directory.systemTemp.createTemp('tt_m3'));
  tearDown(() async => dir.delete(recursive: true));

  test('v2 → v3: reminders 데이터 유지, 새 type(event·morning) 허용, 설정·카테고리 컬럼', () async {
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement("INSERT INTO categories (name, type, color, created_at) VALUES ('공부', 'focus', 0, 0)");
    // v2 모양으로 되돌리기: v3 컬럼 삭제 + reminders를 예전 CHECK로 다시 만들기
    for (final c in ['notifications_on', 'dnd_start_minute', 'dnd_end_minute', 'reminders_seeded']) {
      await db.customStatement('ALTER TABLE settings DROP COLUMN $c');
    }
    await db.customStatement('ALTER TABLE categories DROP COLUMN default_alarm');
    await db.customStatement('ALTER TABLE settings DROP COLUMN theme_mode');
    await db.customStatement('ALTER TABLE settings DROP COLUMN app_lock');
    await db.customStatement('DROP TABLE reminders');
    await db.customStatement('''CREATE TABLE reminders (id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      type TEXT NOT NULL CHECK (type IN ('write_daily','write_weekly','plan_week','goal_month','feedback_month','time_plan','checkin','block','challenge','todo','custom')),
      page TEXT NOT NULL, target_id INTEGER NULL, rule TEXT NOT NULL, enabled INTEGER NOT NULL DEFAULT 1 CHECK (enabled IN (0, 1)), message TEXT NULL)''');
    await db.customStatement("INSERT INTO reminders (type, page, rule) VALUES ('write_daily', 'daily_fb', '{\"time\":\"22:30\"}')");
    await db.customStatement('PRAGMA user_version = 2');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    final s = await db.select(db.appSettings).getSingle();
    expect((s.notificationsOn, s.remindersSeeded, s.dndStartMinute), (true, false, null));
    expect((await db.select(db.reminders).getSingle()).type, 'write_daily');
    await db.into(db.reminders).insert(RemindersCompanion.insert(type: 'event', page: 'calendar', rule: '{}'));
    await db.into(db.reminders).insert(RemindersCompanion.insert(type: 'morning', page: 'today', rule: '{}'));
    expect((await db.select(db.categories).getSingle()).defaultAlarm, isNull);
    expect((await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'), db.schemaVersion);
    await db.close();
  });

  group('알림 저장소', () {
    late AppDatabase db;
    late ReminderRepo repo;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = ReminderRepo(db);
    });
    tearDown(() => db.close());

    test('기본 알림은 한 번만, 첫 실행 선택 반영', () async {
      await repo.seedDefaults(enabledTypes: {'write_daily', 'goal_month'});
      await repo.seedDefaults();
      final all = await repo.all();
      expect(all, hasLength(defaultReminders.length));
      bool on(String t) => all.firstWhere((r) => r.type == t).enabled;
      expect((on('write_daily'), on('goal_month'), on('write_weekly'), on('morning'), on('time_plan')), (true, true, false, false, true));
    });

    test('이미 심은 설치에 새 기본 종류(checkin)만 한 번 추가 (TC-NT-21)', () async {
      await repo.seedDefaults();
      await (db.delete(db.reminders)..where((r) => r.type.equals('checkin'))).go(); // 예전 설치 흉내
      await repo.seedDefaults();
      await repo.seedDefaults();
      final c = (await repo.all()).where((r) => r.type == 'checkin').toList();
      expect(c, hasLength(1));
      expect((c.single.enabled, c.single.page), (false, 'weekly'));
      expect(await repo.all(), hasLength(defaultReminders.length));
    });

    test('대상별 알림 저장·삭제·고아 정리', () async {
      final now = DateTime(2026, 12, 1, 12).millisecondsSinceEpoch;
      final c = await CategoryRepo(db).create(name: '공부', type: 'focus', color: 0, now: now);
      final b = (await BlockRepo(db).insert(
              BlockDraft(kind: 'plan', categoryId: c, span: Span(DateTime(2026, 12, 1, 13).millisecondsSinceEpoch, DateTime(2026, 12, 1, 14).millisecondsSinceEpoch)),
              now: now))
          .single;
      await repo.setForTarget('block', 'tracker', b, const BlockAlarm(start: true).toRule());
      await repo.setForTarget('block', 'tracker', b, const BlockAlarm(end: true).toRule());
      expect(await repo.all(), hasLength(1));
      expect(BlockAlarm.fromRule(decodeRule((await repo.byTarget('block', b))!.rule)).end, isTrue);
      await BlockRepo(db).delete(b);
      await repo.pruneOrphans();
      expect(await repo.all(), isEmpty);
      await repo.setForTarget('block', 'tracker', 99, null);
    });

    test('스냅샷: 블록 알림(직접·카테고리 기본), 일정, 챌린지, 할 일, 작성 여부, 타이머', () async {
      final now = DateTime(2026, 12, 1, 12);
      final t = now.millisecondsSinceEpoch;
      final cats = CategoryRepo(db);
      final a = await cats.create(name: '공부', type: 'focus', color: 0, now: t);
      await (db.update(db.categories)..where((x) => x.id.equals(a))).write(CategoriesCompanion(defaultAlarm: Value(encodeRule(const BlockAlarm(start: true).toRule()))));
      final blocks = BlockRepo(db);
      int at(int d, int h) => DateTime(2026, 12, d, h).millisecondsSinceEpoch;
      final p1 = (await blocks.insert(BlockDraft(kind: 'plan', categoryId: a, span: Span(at(1, 13), at(1, 14)), title: '자소서'), now: t)).single;
      final p2 = (await blocks.insert(BlockDraft(kind: 'plan', categoryId: a, span: Span(at(2, 9), at(2, 10))), now: t)).single;
      await repo.setForTarget('block', 'tracker', p2, const BlockAlarm(end: true).toRule());
      final month = MonthRepo(db);
      final note = await month.addNote(20261204, 'event', '면접', time: Span(at(4, 14), at(4, 15)));
      await repo.setForTarget('event', 'calendar', note, {'before': 30});
      final ch = (await month.addChallenge(202612, '물'))!;
      await month.toggleCheck(ch, 20261201);
      await repo.setForTarget('challenge', 'challenges', ch, {'time': '21:00'});
      await db.into(db.todoItems).insert(TodoItemsCompanion.insert(dateKey: 20261202, body: '공고', remindAt: Value(at(2, 10))));
      await db.into(db.dailyFeedbacks).insert(DailyFeedbacksCompanion.insert(dateKey: const Value(20261201), observed: const Value('x')));
      await TimerRepo(db, blocks).start(categoryId: a, startAt: at(1, 11), now: at(1, 11));
      await repo.seedDefaults();

      final s = await repo.snapshot(now);
      expect(s.plans.map((p) => (p.id, p.alarm.start, p.alarm.end)), [(p1, true, false), (p2, false, true)]);
      expect(s.plans.first.title, '자소서');
      expect((s.events.single.title, s.events.single.before), ('면접', 30));
      expect(s.challenges.single.time, 21 * 60);
      expect(s.challenges.single.checked, {20261201});
      expect(s.todos.single.text, '공고');
      expect(s.dailyWritten, {20261201});
      expect((s.timerName, s.timerStart), ('공부', DateTime(2026, 12, 1, 11)));
      expect(s.reminders, hasLength(defaultReminders.length)); // 대상 알림은 따로

      // 작성 여부·시간 계획·★ 목표
      await db.into(db.feedbacks).insert(const FeedbacksCompanion(scope: Value('week'), periodKey: Value(20261129), q1Mark: Value('O'), q2Mark: Value('O'), q3Mark: Value('X')));
      await db.into(db.feedbacks).insert(const FeedbacksCompanion(scope: Value('month'), periodKey: Value(202611), q1Mark: Value('O')));
      final g = (await month.addGoal(202612, '자소서 10개'))!;
      await month.updateMonth(202612, const MonthsCompanion(planStartMinute: Value(360)));
      // 블록 직접 알림을 끄면 카테고리 기본으로 돌아가지 않음
      final own = (await repo.byTarget('block', p2))!;
      await repo.update(own.id, enabled: false);
      final s2 = await repo.snapshot(now);
      expect(s2.weeklyDone, {20261129});
      expect(s2.monthlyDone, isEmpty); // Q1만 → 미완료
      expect(s2.monthsWithGoals, {202612});
      expect(s2.timePlanStart, {202612: 360});
      expect(s2.focusGoalName[202612], '자소서 10개');
      expect(s2.plans.map((p) => p.id), [p1]);
      expect(g, isPositive);
    });
  });

  group('백업·복원·CSV', () {
    test('백업 파일 생성 → 검증 ok, 손상·버전 초과·다른 파일', () async {
      final db = AppDatabase(NativeDatabase.memory());
      await CategoryRepo(db).create(name: '공부', type: 'focus', color: 0, now: 0);
      final f = await writeBackup(db, '${dir.path}/${backupFileName(DateTime(2026, 12, 1, 9, 5))}');
      expect(f.path.endsWith('time_tracker_20261201_0905.ttbak'), isTrue);
      final v = db.schemaVersion;
      expect(verifyBackup(f.path, maxVersion: v), BackupCheck.ok);
      expect(verifyBackup(f.path, maxVersion: v - 1), BackupCheck.tooNew);
      await db.close();

      final junk = File('${dir.path}/junk.ttbak')..writeAsStringSync('not a database');
      expect(verifyBackup(junk.path, maxVersion: 99), BackupCheck.corrupt);

      final other = AppDatabase(NativeDatabase(File('${dir.path}/other.sqlite')));
      await other.customStatement('DROP TABLE time_blocks');
      await other.close();
      expect(verifyBackup('${dir.path}/other.sqlite', maxVersion: 99), BackupCheck.notOurs);
    });

    test('복원: 현재 DB를 안전 사본으로 남기고 파일 교체 → 다시 열면 백업 내용', () async {
      final src = AppDatabase(NativeDatabase.memory());
      await CategoryRepo(src).create(name: '백업 속 카테고리', type: 'focus', color: 0, now: 0);
      final backup = await writeBackup(src, '${dir.path}/b.ttbak');
      await src.close();

      final dbPath = '${dir.path}/live.sqlite';
      final live = AppDatabase(NativeDatabase(File(dbPath)));
      await CategoryRepo(live).create(name: '지금 카테고리', type: 'focus', color: 0, now: 0);
      await replaceDatabase(live, sourcePath: backup.path, dbPath: dbPath, safetyPath: '${dir.path}/before_restore.sqlite');

      final reopened = AppDatabase(NativeDatabase(File(dbPath)));
      expect((await reopened.select(reopened.categories).get()).map((c) => c.name), ['백업 속 카테고리']);
      await reopened.close();
      final safety = AppDatabase(NativeDatabase(File('${dir.path}/before_restore.sqlite')));
      expect((await safety.select(safety.categories).get()).map((c) => c.name), ['지금 카테고리']);
      await safety.close();
    });

    test('복원: 동기화 기기 ID 새로, 받은 파일 기록·마지막 동기화 지움, 계정·기록 유지 (TC-BK-05)', () async {
      final src = AppDatabase(NativeDatabase.memory());
      await CategoryRepo(src).create(name: '백업 속 카테고리', type: 'focus', color: 0, now: 0);
      Future<String?> meta(AppDatabase d, String k) async =>
          (await d.customSelect('SELECT v FROM sync_meta WHERE k = ?', variables: [Variable.withString(k)]).getSingleOrNull())?.read<String>('v');
      for (final (k, v) in [('account', 'me@example.com'), ('seen:f1', '123'), ('last_sync_at', '456')]) {
        await src.customStatement('INSERT OR REPLACE INTO sync_meta (k, v) VALUES (?, ?)', [k, v]);
      }
      final oldId = await meta(src, 'device_id');
      expect(oldId, isNotNull);
      final backup = await writeBackup(src, '${dir.path}/s.ttbak');
      await src.close();

      final dbPath = '${dir.path}/live2.sqlite';
      final live = AppDatabase(NativeDatabase(File(dbPath)));
      await live.select(live.categories).get();
      await replaceDatabase(live, sourcePath: backup.path, dbPath: dbPath, safetyPath: '${dir.path}/before_restore2.sqlite');

      final reopened = AppDatabase(NativeDatabase(File(dbPath)));
      final newId = await meta(reopened, 'device_id');
      expect(newId, isNotNull);
      expect(newId, isNot(oldId));
      expect(newId!.length, 32);
      expect(await meta(reopened, 'seen:f1'), isNull);
      expect(await meta(reopened, 'last_sync_at'), isNull);
      expect(await meta(reopened, 'account'), 'me@example.com');
      expect((await reopened.select(reopened.categories).get()).map((c) => c.name), ['백업 속 카테고리']);
      await reopened.close();
    });

    test('CSV: BOM, 머리줄, 논리적 날짜(새벽 02시는 전날), 태그', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final w = await CategoryRepo(db).create(name: 'SNS', type: 'waste', color: 0, now: 0);
      await BlockRepo(db).insert(
        BlockDraft(
          kind: 'actual',
          categoryId: w,
          span: Span(DateTime(2026, 12, 2, 1).millisecondsSinceEpoch, DateTime(2026, 12, 2, 2, 30).millisecondsSinceEpoch),
          tags: const ['env:침대'],
        ),
        now: 0,
      );
      final rows = await db.select(db.timeBlocks).get();
      final cats = {for (final c in await db.select(db.categories).get()) c.id: c};
      final out = buildCsv(rows, cats, dayStartHour: 4);
      expect(out.startsWith('﻿날짜,종류,카테고리'), isTrue);
      final line = out.split('\r\n')[1];
      expect(line, '2026-12-01,기록,SNS,낭비,2026-12-02 01:00,2026-12-02 02:30,90,,,,env:침대');
      await db.close();
    });
  });
}
