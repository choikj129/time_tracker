import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/data/db/app_database.dart';

/// 제약 조건·삭제 동작. 기준: docs/design/02-data-model.md 7·8절, 03-m0-setup.md 6절.
void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  int ts() => DateTime.utc(2026, 12, 1).millisecondsSinceEpoch;

  Future<int> addCategory() => db.into(db.categories).insert(
        CategoriesCompanion.insert(name: '공부', type: 'focus', color: 0xFF1F3A5F, createdAt: ts()),
      );

  Future<int> addBlock(
    int catId, {
    String kind = 'plan',
    String? status,
    int? planBlockId,
    int? recurrenceId,
  }) =>
      db.into(db.timeBlocks).insert(TimeBlocksCompanion.insert(
            kind: kind,
            categoryId: catId,
            startAt: ts(),
            endAt: ts() + 3600000,
            planStatus: Value(status),
            planBlockId: Value(planBlockId),
            recurrenceId: Value(recurrenceId),
            createdAt: ts(),
            updatedAt: ts(),
          ));

  group('제약 조건', () {
    test('settings는 한 행만 (id = 1)', () {
      expect(() => db.customStatement('INSERT INTO settings (id) VALUES (2)'), throwsA(isA<SqliteException>()));
    });

    test('settings 범위 CHECK: grid_minutes 15, day_start_hour 24 거부', () {
      expect(() => db.customStatement('UPDATE settings SET grid_minutes = 15'), throwsA(isA<SqliteException>()));
      expect(() => db.customStatement('UPDATE settings SET day_start_hour = 24'), throwsA(isA<SqliteException>()));
    });

    test('running_timer는 한 행만 (id = 1)', () async {
      final catId = await addCategory();
      await db.into(db.runningTimers).insert(RunningTimersCompanion.insert(categoryId: catId, startedAt: ts()));
      expect(
        () => db.into(db.runningTimers).insert(
              RunningTimersCompanion.insert(id: const Value(2), categoryId: catId, startedAt: ts()),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('기록(actual)에는 plan_status를 둘 수 없다', () async {
      final catId = await addCategory();
      expect(() => addBlock(catId, kind: 'actual', status: 'done'), throwsA(isA<SqliteException>()));
      await addBlock(catId, kind: 'actual');
      await addBlock(catId, kind: 'plan', status: 'pending');
      expect(await db.select(db.timeBlocks).get(), hasLength(2));
    });

    test('카테고리 이름 길이는 SQL에서도 1~20자', () {
      final long = '가' * 21;
      expect(
        () => db.customStatement(
          "INSERT INTO categories (name, type, color, created_at) VALUES ('$long', 'focus', 0, 0)",
        ),
        throwsA(isA<SqliteException>()),
      );
      expect(
        () => db.customStatement("INSERT INTO categories (name, type, color, created_at) VALUES ('', 'focus', 0, 0)"),
        throwsA(isA<SqliteException>()),
      );
    });

    test('챌린지 제목 길이는 SQL에서도 1~40자', () {
      final long = 'a' * 41;
      expect(
        () => db.customStatement("INSERT INTO challenges (month_key, title) VALUES (202612, '$long')"),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('삭제 동작 (02-data-model 7절)', () {
    test('목표를 지우면 기록·타이머의 plan_block_id가 null', () async {
      final catId = await addCategory();
      final planId = await addBlock(catId, status: 'pending');
      final actualId = await addBlock(catId, kind: 'actual', planBlockId: planId);
      await db.into(db.runningTimers).insert(
            RunningTimersCompanion.insert(categoryId: catId, startedAt: ts(), planBlockId: Value(planId)),
          );

      await (db.delete(db.timeBlocks)..where((t) => t.id.equals(planId))).go();

      final actual = await (db.select(db.timeBlocks)..where((t) => t.id.equals(actualId))).getSingle();
      expect(actual.planBlockId, isNull);
      expect((await db.select(db.runningTimers).getSingle()).planBlockId, isNull);
    });

    test('반복 규칙을 지우면 블록의 recurrence_id가 null', () async {
      final catId = await addCategory();
      final recId = await db.into(db.recurrences).insert(RecurrencesCompanion.insert(
            rule: 'daily',
            startMinute: 0,
            durationMinutes: 60,
            categoryId: catId,
          ));
      final blockId = await addBlock(catId, status: 'pending', recurrenceId: recId);

      await (db.delete(db.recurrences)..where((t) => t.id.equals(recId))).go();

      final block = await (db.select(db.timeBlocks)..where((t) => t.id.equals(blockId))).getSingle();
      expect(block.recurrenceId, isNull);
    });

    test('Focus board 항목을 지우면 월 목표의 source_item_id가 null', () async {
      final itemId = await db.into(db.focusBoardItems).insert(
            FocusBoardItemsCompanion.insert(monthKey: 202612, body: '운동'),
          );
      final goalId = await db.into(db.monthlyGoals).insert(MonthlyGoalsCompanion.insert(
            monthKey: 202612,
            body: '운동 20회',
            rank: 1,
            sourceItemId: Value(itemId),
          ));

      await (db.delete(db.focusBoardItems)..where((t) => t.id.equals(itemId))).go();

      final goal = await (db.select(db.monthlyGoals)..where((t) => t.id.equals(goalId))).getSingle();
      expect(goal.sourceItemId, isNull);
    });

    test('원래 할 일을 지우면 이월된 할 일의 carried_from_id가 null', () async {
      final fromId = await db.into(db.todoItems).insert(TodoItemsCompanion.insert(dateKey: 20261201, body: '장보기'));
      final toId = await db.into(db.todoItems).insert(
            TodoItemsCompanion.insert(dateKey: 20261202, body: '장보기', carriedFromId: Value(fromId)),
          );

      await (db.delete(db.todoItems)..where((t) => t.id.equals(fromId))).go();

      final todo = await (db.select(db.todoItems)..where((t) => t.id.equals(toId))).getSingle();
      expect(todo.carriedFromId, isNull);
    });

    test('챌린지를 지우면 체크도 함께 지워진다', () async {
      final chId = await db.into(db.challenges).insert(ChallengesCompanion.insert(monthKey: 202612, title: '물 2L'));
      await db.into(db.challengeChecks).insert(ChallengeChecksCompanion.insert(challengeId: chId, dateKey: 20261201));

      await (db.delete(db.challenges)..where((t) => t.id.equals(chId))).go();

      expect(await db.select(db.challengeChecks).get(), isEmpty);
    });

    test('기록이 있는 카테고리는 지울 수 없다 (보관만)', () async {
      final catId = await addCategory();
      await addBlock(catId, kind: 'actual');
      expect(
        () => (db.delete(db.categories)..where((t) => t.id.equals(catId))).go(),
        throwsA(isA<SqliteException>()),
      );
    });

    test('weeks 행 없이도 Time tracker 회고를 저장한다', () async {
      await db.into(db.timeTrackerReviews).insert(
            TimeTrackerReviewsCompanion.insert(weekKey: const Value(20261129), focusNote: const Value('오전 집중')),
          );
      expect(await db.select(db.timeTrackerReviews).get(), hasLength(1));
    });
  });
}
