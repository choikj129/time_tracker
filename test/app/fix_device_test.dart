import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/app/app.dart';
import 'package:time_tracker/app/theme/app_colors.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/providers.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/features/diary/widgets/time_views.dart';

/// 실기기 피드백 2026-12-02: 시트 아래 여백(TC-NF-17)·종류 점(TC-BS-21)·일반 기록 이름(TC-WK-11).
void main() {
  late AppDatabase db;
  final now = DateTime(2026, 12, 1, 13, 30);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));

  Future<void> pumpApp(WidgetTester tester, {double navBar = 0}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    // 3버튼 내비게이션 바 (48dp)
    tester.view.padding = FakeViewPadding(bottom: navBar * 2.5);
    tester.view.viewPadding = FakeViewPadding(bottom: navBar * 2.5);
    addTearDown(tester.view.reset);
    await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
    await db.update(db.appSettings).write(const AppSettingsCompanion(onboarded: Value(true), autoConfirmedThrough: Value(20261130)));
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

  Future<void> openSheet(WidgetTester tester) async {
    final timeline = find.byType(DayTimeline);
    await tester.ensureVisible(timeline);
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getTopLeft(timeline) + const Offset(DayTimeline.gutter + 60, 12 * DayTimeline.hourHeight + 10));
    await tester.pumpAndSettle();
    expect(find.text('무엇을 할까요?'), findsOneWidget);
  }

  testWidgets('시트 아래 여백: 버튼이 내비게이션 바 위 (TC-NF-17)', (tester) async {
    await pumpApp(tester, navBar: 48);
    await openSheet(tester);
    final screenH = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    final close = find.text('닫기');
    await tester.ensureVisible(close);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(close).dy, lessThanOrEqualTo(screenH - 48));
    await finish(tester);
  });

  testWidgets('카테고리 종류별 묶음 (TC-BS-21)', (tester) async {
    await pumpApp(tester);
    await openSheet(tester);
    for (final t in ['focus', 'waste', 'neutral']) {
      expect(find.byKey(ValueKey('cat-group-$t')), findsOneWidget, reason: t);
    }
    // 각 스티커가 자기 종류 묶음 아래(다음 묶음 머리 위)에 있다
    double y(Finder f) => tester.getTopLeft(f).dy;
    final waste = y(find.byKey(const ValueKey('cat-group-waste')));
    final neutral = y(find.byKey(const ValueKey('cat-group-neutral')));
    expect(y(find.text('공부')), lessThan(waste));
    expect(y(find.text('유튜브')), inExclusiveRange(waste, neutral));
    expect(y(find.text('수면')), greaterThan(neutral));
    await finish(tester);
  });

  testWidgets('Weekly: 일반 기록도 이름이 회색으로 (TC-WK-11)', (tester) async {
    final sleep = await () async {
      await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
      return (await (db.select(db.categories)..where((c) => c.name.equals('수면'))).getSingle()).id;
    }();
    await BlockRepo(db).insert(
      BlockDraft(kind: 'actual', categoryId: sleep, span: Span(DateTime(2026, 12, 1, 5).millisecondsSinceEpoch, DateTime(2026, 12, 1, 8).millisecondsSinceEpoch)),
      now: 0,
    );
    // pumpApp이 다시 씨앗을 넣지 않게: 이미 넣었으므로 설정만
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await db.update(db.appSettings).write(const AppSettingsCompanion(onboarded: Value(true), autoConfirmedThrough: Value(20261130)));
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), clockProvider.overrideWithValue(() => now)],
      child: const App(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    final label = find.descendant(of: find.byType(WeekGrid), matching: find.textContaining('수면'));
    expect(label, findsOneWidget);
    expect(tester.widget<Text>(label).style?.color, AppColors.sub);
    await finish(tester);
  });
}
