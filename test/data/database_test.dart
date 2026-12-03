import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/data/db/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  test('설계 02의 모든 테이블이 생성된다', () async {
    final rows = await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'table'").get();
    final names = rows.map((r) => r.read<String>('name')).toSet();
    const expected = {
      'settings',
      'categories',
      'recurrences',
      'time_blocks',
      'running_timer',
      'months',
      'focus_board_items',
      'monthly_goals',
      'action_items',
      'week_plan_texts',
      'challenges',
      'challenge_checks',
      'calendar_notes',
      'weeks',
      'time_tracker_reviews',
      'todo_items',
      'daily_feedbacks',
      'feedbacks',
      'reminders',
    };
    expect(names.containsAll(expected), isTrue, reason: '누락: ${expected.difference(names)}');
  });

  test('settings 기본 행이 하나 생성된다', () async {
    final settings = await db.select(db.appSettings).get();
    expect(settings, hasLength(1));
    final s = settings.single;
    expect(s.dayStartHour, 4);
    expect(s.weekStart, DateTime.sunday);
    expect(s.gridMinutes, 60);
    expect(s.autoConfirmPlan, isTrue);
    expect(s.lastEntryKind, 'plan');
    expect(s.background, 'plain');
    expect(s.longTimerMinutes, 180);
    expect(s.onboarded, isFalse);
  });

  test('카테고리 기본값은 없다', () async {
    expect(await db.select(db.categories).get(), isEmpty);
  });

  test('카테고리와 목표·기록 블록을 저장·조회한다', () async {
    final now = DateTime.utc(2026, 12, 1, 4).millisecondsSinceEpoch;
    final catId = await db.into(db.categories).insert(
          CategoriesCompanion.insert(name: '공부', type: 'focus', color: 0xFF1F3A5F, createdAt: now),
        );
    final start = DateTime.utc(2026, 12, 1, 4).millisecondsSinceEpoch;
    final end = DateTime.utc(2026, 12, 1, 7).millisecondsSinceEpoch;
    final planId = await db.into(db.timeBlocks).insert(TimeBlocksCompanion.insert(
          kind: 'plan',
          categoryId: catId,
          startAt: start,
          endAt: end,
          planStatus: const Value('pending'),
          createdAt: now,
          updatedAt: now,
        ));
    await db.into(db.timeBlocks).insert(TimeBlocksCompanion.insert(
          kind: 'actual',
          categoryId: catId,
          startAt: start,
          endAt: end,
          planBlockId: Value(planId),
          createdAt: now,
          updatedAt: now,
        ));
    final blocks = await db.select(db.timeBlocks).get();
    expect(blocks.map((b) => b.kind), containsAll(['plan', 'actual']));
    expect(blocks.firstWhere((b) => b.kind == 'actual').planBlockId, planId);
  });

  test('끝 시각이 시작 이전인 블록은 거부된다', () async {
    final now = DateTime.utc(2026, 12, 1).millisecondsSinceEpoch;
    final catId = await db.into(db.categories).insert(
          CategoriesCompanion.insert(name: '공부', type: 'focus', color: 0xFF1F3A5F, createdAt: now),
        );
    expect(
      () => db.into(db.timeBlocks).insert(TimeBlocksCompanion.insert(
            kind: 'actual',
            categoryId: catId,
            startAt: now,
            endAt: now,
            createdAt: now,
            updatedAt: now,
          )),
      throwsA(isA<SqliteException>()),
    );
  });

  test('없는 카테고리를 참조하면 거부된다 (외래 키)', () async {
    final now = DateTime.utc(2026, 12, 1).millisecondsSinceEpoch;
    expect(
      () => db.into(db.timeBlocks).insert(TimeBlocksCompanion.insert(
            kind: 'actual',
            categoryId: 999,
            startAt: now,
            endAt: now + 1000,
            createdAt: now,
            updatedAt: now,
          )),
      throwsA(isA<SqliteException>()),
    );
  });

  test('잘못된 카테고리 type 값은 거부된다', () async {
    final now = DateTime.utc(2026, 12, 1).millisecondsSinceEpoch;
    expect(
      () => db.into(db.categories).insert(
            CategoriesCompanion.insert(name: '공부', type: 'study', color: 0, createdAt: now),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('주간·월간 피드백은 (scope, period_key)당 하나', () async {
    await db.into(db.feedbacks).insert(FeedbacksCompanion.insert(scope: 'week', periodKey: 20261129));
    expect(
      () => db.into(db.feedbacks).insert(FeedbacksCompanion.insert(scope: 'week', periodKey: 20261129)),
      throwsA(isA<SqliteException>()),
    );
  });
}
