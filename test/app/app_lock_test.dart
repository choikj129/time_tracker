import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/app/app.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/providers.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/services/app_auth.dart';

/// 설계 18 (M7-8 앱 잠금). 시각 2026-12-01(화) 13:30.
void main() {
  late AppDatabase db;
  late FakeAuthenticator auth;
  late DateTime t;
  final lockScreen = find.byKey(const ValueKey('lock-screen'));

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    auth = FakeAuthenticator();
    t = DateTime(2026, 12, 1, 13, 30);
  });

  Future<void> pumpApp(WidgetTester tester, {bool lock = false}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
      await db.update(db.appSettings).write(AppSettingsCompanion(onboarded: const Value(true), autoConfirmedThrough: const Value(20261130), appLock: Value(lock)));
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), clockProvider.overrideWithValue(() => t), authenticatorProvider.overrideWithValue(auth)],
      child: const App(),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await db.close();
  }

  Future<bool> appLockSaved(WidgetTester tester) async =>
      (await tester.runAsync(() async => (await db.select(db.appSettings).getSingle()).appLock))!;

  Future<void> tapSwitch(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('app-lock')));
    await tester.pumpAndSettle();
  }

  /// 홈으로 나갔다가 [away] 뒤 돌아오기.
  Future<void> leaveAndReturn(WidgetTester tester, Duration away) async {
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    t = t.add(away);
    for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('켜기·끄기: 인증 성공해야 바뀜, 미지원 기기는 안내 (TC-ST-05·06)', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('설정').last);
    await tester.pumpAndSettle();
    expect(find.text('앱 잠금'), findsOneWidget);

    auth.result = false;
    await tapSwitch(tester);
    expect(await appLockSaved(tester), isFalse); // 취소 → 꺼진 채
    auth.result = true;
    await tapSwitch(tester);
    expect(await appLockSaved(tester), isTrue);
    expect(auth.calls, 2);
    expect(lockScreen, findsNothing); // 켠 직후엔 잠그지 않는다(방금 인증함)

    auth.result = false;
    await tapSwitch(tester);
    expect(await appLockSaved(tester), isTrue); // 끄기도 인증 필요
    auth.result = true;
    await tapSwitch(tester);
    expect(await appLockSaved(tester), isFalse);

    auth.supported = false;
    await tapSwitch(tester);
    expect(await appLockSaved(tester), isFalse);
    expect(find.text('기기에 화면 잠금(지문·PIN 등)을 먼저 설정해 주세요'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('시작 잠금·해제 (TC-ST-07)', (tester) async {
    auth.result = false;
    await pumpApp(tester, lock: true);
    expect(lockScreen, findsOneWidget);
    expect(find.text('잠겨 있어요'), findsOneWidget);
    expect(auth.calls, 1); // 인증 창 자동 1회
    expect(find.text('오늘', skipOffstage: false).hitTestable(), findsNothing); // 다이어리는 가려짐

    await tester.tap(find.byKey(const ValueKey('unlock')));
    await tester.pumpAndSettle();
    expect(lockScreen, findsOneWidget);
    auth.result = true;
    await tester.tap(find.byKey(const ValueKey('unlock')));
    await tester.pumpAndSettle();
    expect(lockScreen, findsNothing);
    expect(auth.calls, 3);
    await finish(tester);
  });

  testWidgets('복귀 잠금 60초 (TC-ST-08)', (tester) async {
    await pumpApp(tester, lock: true); // 자동 인증 성공 → 열림
    expect(lockScreen, findsNothing);
    auth.result = false;

    await leaveAndReturn(tester, const Duration(seconds: 30));
    expect(lockScreen, findsNothing);
    expect(auth.calls, 1);

    await leaveAndReturn(tester, const Duration(seconds: 60));
    expect(lockScreen, findsOneWidget);
    expect(auth.calls, 2);
    await finish(tester);
  });

  testWidgets('잠금 꺼져 있으면 오래 나갔다 와도 그대로', (tester) async {
    await pumpApp(tester);
    await leaveAndReturn(tester, const Duration(hours: 1));
    expect(lockScreen, findsNothing);
    expect(auth.calls, 0);
    await finish(tester);
  });

  testWidgets('기기 잠금이 없어지면 막을 풀고 앱 잠금을 끔', (tester) async {
    auth.supported = false;
    await pumpApp(tester, lock: true);
    expect(lockScreen, findsNothing);
    expect(await appLockSaved(tester), isFalse);
    expect(find.text('기기 잠금이 없어 앱 잠금을 껐어요'), findsOneWidget);
    await finish(tester);
  });

  test('인증 확인이 예외면 "지원됨"으로 보고 잠금 유지 (TC-SC-07, 설계 24 2.5절)', () async {
    final a = LocalAuthenticator(deviceSupported: () async => throw PlatformException(code: 'NotAvailable'));
    expect(await a.isSupported(), isTrue);
    expect(await LocalAuthenticator(deviceSupported: () async => false).isSupported(), isFalse);
  });
}
