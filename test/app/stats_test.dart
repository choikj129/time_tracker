import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/app/app.dart';
import 'package:time_tracker/app/widgets/common.dart';
import 'package:time_tracker/core/blocks/block_info.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/providers.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/data/repos/week_repo.dart';

/// 08-m5 5절 C5. 시각 2026-12-01(화) 13:30 (12월 1주차).
void main() {
  late AppDatabase db;
  final now = DateTime(2026, 12, 1, 13, 30);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
    await db.update(db.appSettings).write(const AppSettingsCompanion(onboarded: Value(true), autoConfirmedThrough: Value(20261130)));
    final cats = {for (final c in await db.select(db.categories).get()) c.name: c.id};
    final r = BlockRepo(db);
    Span s(int m, int d, int h1, int h2) => Span(DateTime(2026, m, d, h1).millisecondsSinceEpoch, DateTime(2026, m, d, h2).millisecondsSinceEpoch);
    await r.insert(BlockDraft(kind: 'actual', categoryId: cats['공부']!, span: s(12, 1, 9, 12)), now: 0); // 이번 주 집중 3h
    await r.insert(BlockDraft(kind: 'actual', categoryId: cats['유튜브']!, span: s(12, 1, 21, 22)), now: 0); // 낭비 1h
    await r.insert(BlockDraft(kind: 'actual', categoryId: cats['공부']!, span: s(11, 24, 9, 10)), now: 0); // 지난주 집중 1h
    await db.into(db.weeks).insert(WeeksCompanion.insert(weekKey: const Value(20261129), monthKey: 202612, weekIndex: 1, targetFocusMinutes: const Value(600)));
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), clockProvider.overrideWithValue(() => now)],
      child: const App(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('통계').last);
    await tester.pumpAndSettle();
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
    await db.close();
  }

  testWidgets('주 요약: 집중·낭비·증감·시간 달성률, 분포', (tester) async {
    await pumpApp(tester);
    expect(find.text('12월 1주차'), findsOneWidget);
    expect(find.text('3시간'), findsOneWidget);
    expect(find.text('▲2h'), findsOneWidget); // 3h − 지난주 1h
    expect(find.text('1시간'), findsOneWidget);
    expect(find.text('30%'), findsOneWidget); // 3h / 10h
    expect(find.text('카테고리 분포'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('기간 전환(월·일)·이동, 히트맵 전환', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('월').first);
    await tester.pumpAndSettle();
    expect(find.text('2026년 12월'), findsOneWidget);
    await tester.tap(find.byTooltip('이전 기간'));
    await tester.pumpAndSettle();
    expect(find.text('2026년 11월'), findsOneWidget);

    await tester.tap(find.text('일').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('요일'), findsWidgets);
    expect(find.text('시간대 히트맵'), findsNothing); // 일 기간은 숨김

    await tester.tap(find.text('주'));
    await tester.pumpAndSettle();
    // 보던 기간(11월)을 기준으로 바뀌므로 12월 1주차까지 이동
    for (var i = 0; i < 6 && find.text('12월 1주차').evaluate().isEmpty; i++) {
      await tester.tap(find.byTooltip('다음 기간'));
      await tester.pumpAndSettle();
    }
    await tester.scrollUntilVisible(find.text('시간대 히트맵'), 300, scrollable: find.byType(Scrollable).last);
    final wasteTab = find.descendant(of: find.byType(FilterTabs<CategoryType>), matching: find.text('낭비'));
    await tester.ensureVisible(wasteTab);
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(wasteTab);
    await tester.pumpAndSettle();
    expect(find.textContaining('가장 많은 때 20~22시'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('추세 막대 탭 → 다이어리 그 주 Weekly', (tester) async {
    await pumpApp(tester);
    await tester.scrollUntilVisible(find.byKey(const ValueKey('trend-11/4')), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.byKey(const ValueKey('trend-11/4')));
    await tester.pumpAndSettle();
    expect(find.text('11월 4주차'), findsOneWidget);
    expect(find.text('11월 22일 – 11월 28일'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('미래 기간에서 직접 선택을 열어도 안전, 월 기간은 그 달 챌린지만 (4.1절)', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('다음 기간'));
    await tester.pumpAndSettle();
    expect(find.text('12월 2주차'), findsOneWidget);
    await tester.tap(find.text('직접'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await db.into(db.challenges).insert(ChallengesCompanion.insert(monthKey: 202612, title: '12월 챌린지'));
      await db.into(db.challenges).insert(ChallengesCompanion.insert(monthKey: 202611, title: '11월 챌린지'));
    });
    await tester.tap(find.text('월').first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('습관'), 300, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    expect(find.textContaining('12월 챌린지'), findsOneWidget);
    expect(find.textContaining('11월 챌린지'), findsNothing);
    await finish(tester);
  });

  testWidgets('낭비 원인·회고 추세 (TC-SS-12~14)', (tester) async {
    await tester.runAsync(() async {
      await WeekRepo(db).updateFeedback(20261129, const FeedbacksCompanion(q1Mark: Value('O'), q3Mark: Value('X')));
    });
    await pumpApp(tester);
    await tester.scrollUntilVisible(find.text('회고 추세'), 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.text('원인을 고른 낭비 기록이 없어요'), findsOneWidget);
    expect(find.bySemanticsLabel('O'), findsWidgets);
    // 마지막 열(이번 주): Q1 O, Q2 없음, Q3 X
    Semantics last(int r) => tester.widget<Semantics>(find.descendant(of: find.byKey(ValueKey('review-12/1-$r')), matching: find.byType(Semantics)).first);
    expect([for (var r = 0; r < 3; r++) last(r).properties.label], ['O', '없음', 'X']);
    await tester.tap(find.byKey(const ValueKey('review-12/1-0')));
    await tester.pumpAndSettle();
    expect(find.text('작심 한달을 위해 한 주를 피드백하여 개선하세요.'), findsOneWidget);
    await finish(tester);
  });
}
