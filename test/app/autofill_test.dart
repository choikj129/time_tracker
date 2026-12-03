import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/app/app.dart';
import 'package:time_tracker/core/autofill.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/providers.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/data/repos/month_repo.dart';

/// 07-m4 4절 C4·C5. 시각 2026-12-01(화) 13:30 — 12월 1주차(11/29~12/5).
void main() {
  test('기본 목표 시간: 주 우선, 없으면 매일 × 7, 둘 다 없으면 없음', () {
    expect(defaultWeeklyTarget(weeklyMinutes: 720, dailyMinutes: 120), 720);
    expect(defaultWeeklyTarget(dailyMinutes: 120), 840);
    expect(defaultWeeklyTarget(), isNull);
  });

  late AppDatabase db;
  final now = DateTime(2026, 12, 1, 13, 30);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: now.millisecondsSinceEpoch);
    await db.update(db.appSettings).write(const AppSettingsCompanion(onboarded: Value(true), autoConfirmedThrough: Value(20261130)));
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), clockProvider.overrideWithValue(() => now)],
      child: const App(),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
    await db.close();
  }

  testWidgets('월간 주간 계획 → Weekly·오늘 보기·Weekly feedback 기본값, 시트 저장 후 그 주 값', (tester) async {
    await pumpApp(tester);
    await MonthRepo(db).setWeekPlan(202612, 1, 'A·B사 자소서');
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
    await tester.pumpAndSettle();
    expect(find.text('A·B사 자소서'), findsOneWidget); // 오늘 보기 "이번 주 집중"

    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    expect(find.text('월간 주간 계획에서 — 눌러서 이번 주 목표로 저장'), findsOneWidget);
    await tester.tap(find.text('A·B사 자소서'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'A·B사 자소서'), findsOneWidget); // 미리 채워짐
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    expect((await db.select(db.weeks).getSingle()).weeklyFocus, 'A·B사 자소서');
    expect(find.text('월간 주간 계획에서 — 눌러서 이번 주 목표로 저장'), findsNothing);

    await tester.tap(find.text('Feedback'));
    await tester.pumpAndSettle();
    expect(find.text('A·B사 자소서'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('Step 5 일주일 12시간 → Time tracker 목표 12시간(월간 계획)·달성률, 주 값으로 고치면 그 값', (tester) async {
    await pumpApp(tester);
    await MonthRepo(db).updateMonth(202612, const MonthsCompanion(weeklyMinutes: Value(720)));
    final c = (await db.select(db.categories).get()).firstWhere((x) => x.name == '공부').id;
    await BlockRepo(db).insert(
      BlockDraft(kind: 'actual', categoryId: c, span: Span(DateTime(2026, 12, 1, 9).millisecondsSinceEpoch, DateTime(2026, 12, 1, 12).millisecondsSinceEpoch)),
      now: 0,
    );
    await tester.tap(find.text('Tracker'));
    await tester.pumpAndSettle();
    expect(find.text('목표 시간 (월간 계획)'), findsOneWidget);
    expect(find.text('12시간'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget); // 3h / 12h

    await tester.tap(find.text('목표 시간 (월간 계획)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '10');
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.text('목표 시간'), findsOneWidget);
    expect(find.text('30%'), findsOneWidget); // 3h / 10h
    expect((await db.select(db.weeks).getSingle()).targetFocusMinutes, 600);
    await finish(tester);
  });
}
