import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/app/app.dart';
import 'package:time_tracker/app/widgets/auto_save_field.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/providers.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/data/repos/month_repo.dart';
import 'package:time_tracker/data/repos/week_repo.dart';

/// 설계 10 (M7-1 입력 편의) — 화면. 시각 2026-12-08(화) 13:30 (12월 2주차).
void main() {
  late AppDatabase db;
  final now = DateTime(2026, 12, 8, 13, 30);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));

  Future<void> pumpApp(WidgetTester tester, {Future<void> Function()? seed}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
      await db.update(db.appSettings).write(const AppSettingsCompanion(onboarded: Value(true), autoConfirmedThrough: Value(20261207)));
      if (seed != null) await seed();
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), clockProvider.overrideWithValue(() => now)],
      child: const App(),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  Future<int> catId(String name) async => (await (db.select(db.categories)..where((c) => c.name.equals(name))).getSingle()).id;

  testWidgets('Daily [내일 할 일로] (TC-DF-06)', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.widgetWithText(AutoSaveField, '적용할 것'), matching: find.byType(TextField)), '일찍 자기\n물 2L');
    await tester.pump();
    await tester.tap(find.text('내일 할 일로'));
    await tester.pumpAndSettle();
    expect(find.text('내일 할 일에 2개 넣었어요'), findsOneWidget);
    final rows = await tester.runAsync(() => (db.select(db.todoItems)..where((t) => t.dateKey.equals(20261209))).get());
    expect(rows!.map((t) => t.body), ['일찍 자기', '물 2L']);
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.text('내일 할 일로'));
    await tester.pumpAndSettle();
    expect(find.text('이미 내일 할 일에 있어요'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await finish(tester);
  });

  testWidgets('Weekly 지난주 목표 복사 (TC-WK-10)', (tester) async {
    await pumpApp(tester, seed: () async {
      final c = await catId('공부');
      int at(int d, int h) => DateTime(2026, 12, d, h).millisecondsSinceEpoch;
      await BlockRepo(db).insert(BlockDraft(kind: 'plan', categoryId: c, span: Span(at(2, 9), at(2, 11))), now: 0);
    });
    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('지난주 목표 복사'));
    await tester.pumpAndSettle();
    expect(find.text('지난주 목표 1개를 이번 주로 복사할까요?'), findsOneWidget);
    await tester.tap(find.text('복사'));
    await tester.pumpAndSettle();
    expect(find.text('목표 1개를 복사했어요'), findsOneWidget);
    final copied = await tester.runAsync(() => (db.select(db.timeBlocks)..where((b) => b.startAt.equals(DateTime(2026, 12, 9, 9).millisecondsSinceEpoch))).get());
    expect(copied, hasLength(1));
    expect(find.text('2h'), findsWidgets); // 수 목표 합계
    await tester.pump(const Duration(seconds: 3));
    await finish(tester);
  });

  testWidgets('Weekly 지난주 목표가 없으면 안내 (TC-WK-10)', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('지난주 목표 복사'));
    await tester.pumpAndSettle();
    expect(find.text('지난주에 복사할 목표가 없어요'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await finish(tester);
  });

  testWidgets('Monthly focus 지난달 피드백 (TC-MF-09·10)', (tester) async {
    await pumpApp(tester, seed: () async {
      await WeekRepo(db).updateFeedback(202611, const FeedbacksCompanion(q1Next: Value('아침 2시간'), fixAction: Value('알람 6시')), scope: 'month');
    });
    await tester.tap(find.text('월간'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Monthly focus'));
    await tester.pumpAndSettle();
    expect(find.text('지난달 피드백 — 다음 달은?'), findsOneWidget);
    expect(find.textContaining('아침 2시간', findRichText: true), findsOneWidget);
    expect(find.textContaining('알람 6시', findRichText: true), findsOneWidget);
    expect(find.textContaining('다음 달 환경', findRichText: true), findsNothing);
    // 다음 달(1월)은 12월 피드백이 없으니 카드 없음
    await tester.tap(find.byTooltip('다음 달'));
    await tester.pumpAndSettle();
    expect(find.text('지난달 피드백 — 다음 달은?'), findsNothing);
    await finish(tester);
  });

  testWidgets('Challenges 지난달 챌린지 가져오기 (TC-CH-05)', (tester) async {
    await pumpApp(tester, seed: () async {
      final m = MonthRepo(db);
      await m.addChallenge(202611, '달리기');
      await m.addChallenge(202611, '독서');
    });
    await tester.tap(find.text('월간'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Challenges'));
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.text('지난달 챌린지 가져오기 (2개)'), findsOneWidget);
    await tester.tap(find.text('지난달 챌린지 가져오기 (2개)'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.text('챌린지 2개를 가져왔어요'), findsOneWidget);
    expect(find.text('달리기'), findsOneWidget);
    expect(find.text('독서'), findsOneWidget);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.textContaining('지난달 챌린지 가져오기'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    await finish(tester);
  });
}
