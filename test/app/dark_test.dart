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
import 'package:time_tracker/features/widgets/widget_data.dart';
import 'package:time_tracker/features/widgets/widget_images.dart';

/// 설계 12 (M7-3 다크 모드). 시각 2026-12-01(화) 13:30.
void main() {
  late AppDatabase db;
  final now = DateTime(2026, 12, 1, 13, 30);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => AppColors.current = AppPalette.light);

  Future<void> pumpApp(WidgetTester tester, {String mode = 'dark'}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
      await db.update(db.appSettings).write(AppSettingsCompanion(onboarded: const Value(true), autoConfirmedThrough: const Value(20261130), themeMode: Value(mode)));
      final cats = {for (final c in await db.select(db.categories).get()) c.name: c.id};
      Span s(int h1, int h2) => Span(DateTime(2026, 12, 1, h1).millisecondsSinceEpoch, DateTime(2026, 12, 1, h2).millisecondsSinceEpoch);
      final r = BlockRepo(db);
      await r.insert(BlockDraft(kind: 'actual', categoryId: cats['공부']!, span: s(9, 11)), now: 0);
      await r.insert(BlockDraft(kind: 'actual', categoryId: cats['유튜브']!, span: s(11, 12), tags: const ['env:집']), now: 0);
      await r.insert(BlockDraft(kind: 'plan', categoryId: cats['공부']!, span: s(15, 17)), now: 0);
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), clockProvider.overrideWithValue(() => now)],
      child: const App(),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await db.close();
  }

  testWidgets('어두운 팔레트 (TC-NF-10)', (tester) async {
    await pumpApp(tester);
    expect(AppColors.paper, const Color(0xFF1C1D1B));
    expect(AppColors.pen, const Color(0xFF8FB3E0));
    expect(AppColors.onInk, AppColors.paper);
    final ctx = tester.element(find.text('오늘').first);
    expect(Theme.of(ctx).brightness, Brightness.dark);
    expect(Theme.of(ctx).scaffoldBackgroundColor, const Color(0xFF1C1D1B));
    await finish(tester);
  });

  testWidgets('화면 모드 전환·저장 (TC-ST-04)', (tester) async {
    await pumpApp(tester, mode: 'system');
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpAndSettle();
    expect(AppColors.current, AppPalette.light);
    await tester.tap(find.text('설정').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('theme-dark')));
    await tester.pumpAndSettle();
    expect(AppColors.current, AppPalette.dark);
    expect((await tester.runAsync(() => db.select(db.appSettings).getSingle()))!.themeMode, 'dark');
    // 상태 유지: 여전히 설정 탭
    expect(find.byKey(const ValueKey('theme-light')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('theme-light')));
    await tester.pumpAndSettle();
    expect(AppColors.current, AppPalette.light);
    // 시스템 따라: 기기가 어두우면 어둡게
    await tester.tap(find.byKey(const ValueKey('theme-system')));
    await tester.pumpAndSettle();
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(AppColors.current, AppPalette.dark);
    expect((await tester.runAsync(() => db.select(db.appSettings).getSingle()))!.themeMode, 'system');
    await finish(tester);
  });

  testWidgets('위젯은 밝게 (TC-NF-12)', (tester) async {
    AppColors.current = AppPalette.dark;
    late WeeklyWidgetData w;
    await tester.runAsync(() async {
      await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
      (w, _) = await loadWidgetData(db, now);
      await db.close();
    });
    await tester.pumpWidget(Center(child: WeeklyWidgetImage(data: w)));
    final box = tester.widgetList<Container>(find.descendant(of: find.byType(WeeklyWidgetImage), matching: find.byType(Container))).first;
    expect((box.decoration as BoxDecoration).color, const Color(0xFFFFFFFF));
  });

  testWidgets('어둡게 주요 화면 렌더 (TC-NF-13)', (tester) async {
    await pumpApp(tester);
    for (final tab in ['Weekly', 'Daily', 'Tracker', 'Feedback', '오늘']) {
      await tester.tap(find.text(tab).first);
      await tester.pumpAndSettle();
    }
    // 입력 시트
    await tester.tap(find.byType(GestureDetector).at(0), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('월간'));
    await tester.pumpAndSettle();
    for (final tab in ['Monthly focus', 'Calendar', 'Challenges', 'Monthly FB', 'Focus board']) {
      await tester.tap(find.text(tab).first);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('통계').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('설정').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('알림'));
    await tester.pumpAndSettle();
    expect(find.text('알림 받기'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await finish(tester);
  });
}
