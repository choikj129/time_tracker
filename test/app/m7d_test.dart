import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/app/app.dart';
import 'package:time_tracker/app/theme/app_colors.dart';
import 'package:time_tracker/app/widgets/auto_save_field.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/providers.dart';
import 'package:time_tracker/data/repos/category_repo.dart';

/// 설계 13 (피드백·입력칸 v3.4). 시각 2026-12-01(화) 13:30.
void main() {
  late AppDatabase db;
  final now = DateTime(2026, 12, 1, 13, 30);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));

  Future<void> pumpApp(WidgetTester tester, {Future<void> Function()? seed}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
      await db.update(db.appSettings).write(const AppSettingsCompanion(onboarded: Value(true), autoConfirmedThrough: Value(20261130), themeMode: Value('light')));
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
    await tester.pump(const Duration(seconds: 3));
    await db.close();
  }

  BorderSide underline(WidgetTester tester, Finder field) {
    final box = tester.widget<Container>(find.descendant(of: field, matching: find.byKey(const ValueKey('auto-save-area'))));
    return ((box.decoration as BoxDecoration).border as Border).bottom;
  }

  testWidgets('줄 노트 입력칸 (TC-NF-14)', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Tracker'));
    await tester.pumpAndSettle();
    final field = find.widgetWithText(AutoSaveField, '사용한 시간에 대해 느낀 점');
    // 질문 글자는 입력칸 바깥(위)
    expect(find.descendant(of: find.descendant(of: field, matching: find.byType(TextField)), matching: find.text('사용한 시간에 대해 느낀 점')), findsNothing);
    expect(underline(tester, field).color, AppColors.rule);
    await tester.tap(find.descendant(of: field, matching: find.byType(TextField)));
    await tester.pump();
    expect(underline(tester, field).width, 2); // 쓰는 중
    final area = tester.widget<Container>(find.descendant(of: field, matching: find.byKey(const ValueKey('auto-save-area'))));
    expect((area.decoration as BoxDecoration).color, AppColors.tintBlue);
    await tester.enterText(find.descendant(of: field, matching: find.byType(TextField)), '좋았다');
    await tester.pump(const Duration(milliseconds: 700));
    expect((await tester.runAsync(() => db.select(db.timeTrackerReviews).getSingle()))!.focusNote, '좋았다');
    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tracker'));
    await tester.pumpAndSettle();
    final again = find.widgetWithText(AutoSaveField, '사용한 시간에 대해 느낀 점');
    expect(underline(tester, again).color, AppColors.pen); // 쓴 칸
    expect(underline(tester, again).width, 1.5);
    await finish(tester);
  });

  testWidgets('피드백 카드·도장 (TC-NF-15)', (tester) async {
    await pumpApp(tester, seed: () async {
      await db.into(db.weeks).insert(WeeksCompanion.insert(weekKey: const Value(20261129), monthKey: 202612, weekIndex: 1, weeklyFocus: const Value('자소서'), targetValue: const Value(2), unit: const Value('건'), resultValue: const Value(1)));
    });
    await tester.tap(find.text('Feedback'));
    await tester.pumpAndSettle();
    expect(find.text('목표 달성률 50%'), findsOneWidget);
    expect(tester.widget<LinearProgressIndicator>(find.byKey(const ValueKey('fb-goal-bar'))).value, .5);
    expect(find.text('왜 못 했나요?'), findsOneWidget); // 미달성 자동 선택 → 분기 질문
    await tester.tap(find.byKey(const ValueKey('stamp-q1-O')));
    await tester.pumpAndSettle();
    expect((await tester.runAsync(() => db.select(db.feedbacks).getSingle()))!.q1Mark, 'O');
    final stamp = tester.widget<Container>(find.descendant(of: find.byKey(const ValueKey('stamp-q1-O')), matching: find.byType(Container)).first);
    expect((stamp.decoration as BoxDecoration).color, AppColors.pen);
    await finish(tester);
  });

  testWidgets('Daily 작성 점·아이콘 (TC-NF-16)', (tester) async {
    await pumpApp(tester, seed: () async {
      await db.into(db.dailyFeedbacks).insert(DailyFeedbacksCompanion.insert(dateKey: const Value(20261201), observed: const Value('늦잠')));
    });
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    final dots = find.byKey(const ValueKey('dots-20261201'));
    final circles = tester.widgetList<Container>(find.descendant(of: dots, matching: find.byType(Container))).toList();
    expect(circles.map((c) => (c.decoration as BoxDecoration).color), [AppColors.pen, null, null]);
    expect(find.text('👀'), findsOneWidget);
    expect(find.text('✅'), findsOneWidget);
    expect(find.text('🙏'), findsOneWidget);
    expect(find.text('오늘'), findsWidgets);
    await finish(tester);
  });
}
