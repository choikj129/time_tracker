import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/app/app.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/providers.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/features/diary/widgets/time_views.dart';

/// 설계 15 (F-T08) 화면. 시각 2026-12-01(화) 13:30.
void main() {
  late AppDatabase db;
  final now = DateTime(2026, 12, 1, 13, 30);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));

  testWidgets('빗금 표시 (TC-TD-12)', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
      await db.update(db.appSettings).write(const AppSettingsCompanion(onboarded: Value(true), autoConfirmedThrough: Value(20261130)));
      final c = (await db.select(db.categories).get()).first.id;
      await BlockRepo(db).insert(
        BlockDraft(kind: 'actual', categoryId: c, span: Span(DateTime(2026, 12, 1, 9).millisecondsSinceEpoch, DateTime(2026, 12, 1, 11).millisecondsSinceEpoch)),
        now: 0,
      );
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), clockProvider.overrideWithValue(() => now)],
      child: const App(),
    ));
    await tester.pumpAndSettle();
    // 오늘 보기: 04–09, 11–13:30 두 구간
    final gaps = find.byWidgetPredicate((w) => w is CustomPaint && w.painter is HatchPainter);
    expect(gaps, findsNWidgets(2));
    await tester.dragUntilVisible(find.text('목표만'), find.byType(ListView).first, const Offset(0, 200));
    await tester.tap(find.text('목표만'));
    await tester.pumpAndSettle();
    expect(gaps, findsNothing);
    await tester.tap(find.text('전체').first);
    await tester.pumpAndSettle();
    // Weekly: 11/29·11/30 하루 전체 + 오늘 2구간
    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    expect(gaps, findsNWidgets(4));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await db.close();
  });
}
