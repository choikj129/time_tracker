import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/app/app.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/providers.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/features/settings/privacy_policy_text.dart';

/// 설계 21 4-1절: 앱 안 개인정보처리방침 (TC-ST-10).
void main() {
  test('앱 본문·웹 공개본이 원본(privacy-policy.md)과 같다', () {
    final md = File('docs/store/privacy-policy.md').readAsLinesSync();
    final titles = md.where((l) => l.startsWith('## ')).map((l) => l.substring(3).trim()).toList();
    final items = md.where((l) => l.startsWith('- ')).map((l) => l.substring(2).trim()).toList();
    expect(privacySections.map((s) => s.$1).toList(), titles, reason: 'tool/gen_privacy.py 를 다시 실행');
    expect(privacySections.expand((s) => s.$2).toList(), items);
    expect(privacyDate, md[1].trim());
    final html = File('docs/store/privacy-policy.html').readAsStringSync();
    for (final t in titles) {
      expect(html, contains('<h2>$t</h2>'));
    }
    expect(html, contains(privacyDate));
    expect(titles, hasLength(12));
  });

  testWidgets('설정 > 앱 정보 > 개인정보처리방침 (TC-ST-10)', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
    await db.update(db.appSettings).write(const AppSettingsCompanion(onboarded: Value(true), autoConfirmedThrough: Value(20261130)));
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), clockProvider.overrideWithValue(() => DateTime(2026, 12, 1, 13))],
      child: const App(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('설정'));
    await tester.pumpAndSettle();
    final tile = find.byKey(const ValueKey('privacy-policy'));
    await tester.scrollUntilVisible(tile, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('privacy-page')), findsOneWidget);
    expect(find.text(privacyTitle), findsOneWidget);
    expect(find.text(privacyDate), findsOneWidget);
    final list = find.byKey(const ValueKey('privacy-page'));
    for (final (title, _) in privacySections) {
      await tester.scrollUntilVisible(find.text(title), 300, scrollable: find.descendant(of: list, matching: find.byType(Scrollable)).first);
      expect(find.text(title), findsOneWidget);
    }
    // 문의처가 본문에 있다
    expect(find.textContaining('문의:'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  });
}
