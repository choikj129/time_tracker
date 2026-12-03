import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:time_tracker/app/app.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/providers.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/data/repos/reminder_repo.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/services/sync/google_auth.dart';
import 'package:time_tracker/services/sync/remote.dart';
import 'package:time_tracker/services/sync/sync_service.dart';

/// 설계 20 3.6절 설정 > 데이터 > 기기 간 동기화. 시각 2026-12-01(화) 13:30.
void main() {
  late AppDatabase db;
  late FakeSyncAuth auth;
  late MemoryRemote remote;
  final now = DateTime(2026, 12, 1, 13, 30);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    auth = FakeSyncAuth();
    remote = MemoryRemote();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
      await db.update(db.appSettings).write(const AppSettingsCompanion(onboarded: Value(true), autoConfirmedThrough: Value(20261130)));
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        syncAuthProvider.overrideWithValue(auth),
        syncRemoteFactoryProvider.overrideWithValue((_) => remote),
      ],
      child: const App(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('설정').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.textContaining('기기 간 동기화'), 300, scrollable: find.byType(Scrollable).first);
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await db.close();
  }

  test('자동 동기화: 30초 지나면 받아옴, 30초 안은 건너뜀, 인증 실패면 한 번 더 (TC-SY-16)', () async {
    var t = DateTime(2026, 12, 3, 9);
    ProviderContainer device(AppDatabase d, FakeSyncAuth a) => ProviderContainer(overrides: [
          databaseProvider.overrideWithValue(d),
          clockProvider.overrideWithValue(() => t),
          syncAuthProvider.overrideWithValue(a),
          syncRemoteFactoryProvider.overrideWithValue((_) => remote),
        ]);
    final dbB = AppDatabase(NativeDatabase.memory());
    final authB = FakeSyncAuth();
    final a = device(db, auth), b = device(dbB, authB);
    addTearDown(() async {
      a.dispose();
      b.dispose();
      await dbB.close();
      await db.close();
    });
    await a.read(syncProvider.notifier).connect();
    await b.read(syncProvider.notifier).connect();
    Future<List<String>> namesA() async => (await db.select(db.categories).get()).map((c) => c.name).toList();

    // B에서 카테고리 추가 → 백그라운드로(올림)
    t = t.add(const Duration(seconds: 5));
    await CategoryRepo(dbB).create(name: '토익', type: 'focus', color: 0, now: t.millisecondsSinceEpoch);
    await b.read(syncProvider.notifier).syncIfChanged();

    // A 복귀 10초 뒤: 30초 안이라 건너뜀
    t = t.add(const Duration(seconds: 5));
    await a.read(syncProvider.notifier).autoSync(retryAfter: Duration.zero);
    expect(await namesA(), isNot(contains('토익')));

    // 1분 뒤 복귀: 받아옴 (예전 5분 규칙이면 건너뛰던 경우)
    t = t.add(const Duration(minutes: 1));
    await a.read(syncProvider.notifier).autoSync(retryAfter: Duration.zero);
    expect(await namesA(), contains('토익'));

    // 앱을 막 켠 순간 인증 실패 → 한 번 더 시도해 받아옴
    t = t.add(const Duration(minutes: 1));
    await CategoryRepo(dbB).create(name: '러닝', type: 'focus', color: 0, now: t.millisecondsSinceEpoch);
    await b.read(syncProvider.notifier).syncIfChanged();
    t = t.add(const Duration(minutes: 1));
    auth.silentFailures = 1;
    await a.read(syncProvider.notifier).autoSync(retryAfter: Duration.zero);
    expect(auth.silentFailures, 0);
    expect(await namesA(), contains('러닝'));
  });

  testWidgets('연결 실패: 오류 코드 창, 연결 안 된 상태 유지 (TC-SY-15)', (tester) async {
    auth.error = const GoogleSignInException(code: GoogleSignInExceptionCode.clientConfigurationError, description: '[10] developer error');
    await pumpApp(tester);
    await tester.tap(find.text('구글 계정 연결'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sync-error')), findsOneWidget);
    expect(find.text('구글 계정을 연결하지 못했어요'), findsOneWidget);
    expect(find.textContaining('SHA-1'), findsOneWidget);
    expect(tester.widget<SelectableText>(find.byKey(const ValueKey('sync-error-code'))).data, 'clientConfigurationError: [10] developer error');
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sync-error')), findsNothing);
    expect(find.byKey(const ValueKey('sync-connect')), findsOneWidget);
    await finish(tester);
  });

  test('연결 실패 안내: 코드별 문구, 일반 예외는 앞 200자 (TC-SY-15)', () {
    final c = describeConnectError(const GoogleSignInException(code: GoogleSignInExceptionCode.canceled));
    expect(c.code, 'canceled');
    expect(c.hint, contains('SHA-1'));
    final o = describeConnectError(Exception('x' * 500));
    expect(o.code.length, 200);
    expect(o.hint, contains('인터넷'));
  });

  testWidgets('연결 전 → 연결 → 지금 동기화 (TC-SY-12)', (tester) async {
    await pumpApp(tester);
    expect(find.byKey(const ValueKey('sync-connect')), findsOneWidget);
    expect(find.text('구글 계정 연결'), findsOneWidget);
    await tester.tap(find.text('구글 계정 연결'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sync-connected')), findsOneWidget);
    expect(find.text('기기 간 동기화 · me@example.com'), findsOneWidget);
    expect(find.text('마지막 동기화 12/1 13:30'), findsOneWidget);
    expect(remote.files, hasLength(1));
    expect(find.text('동기화했어요'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('sync-now')));
    await tester.pumpAndSettle();
    expect(remote.files, hasLength(1)); // 같은 파일을 바꿔 올림

    remote.failing = true;
    await tester.tap(find.byKey(const ValueKey('sync-now')));
    await tester.pumpAndSettle();
    expect(find.textContaining('동기화하지 못했어요'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('설정이 안 됐으면 안내만', (tester) async {
    auth.configured = false;
    await pumpApp(tester);
    expect(find.byKey(const ValueKey('sync-unconfigured')), findsOneWidget);
    await finish(tester);
  });

  group('첫 실행 불러오기', () {
    Future<void> pumpFresh(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => now),
          syncAuthProvider.overrideWithValue(auth),
          syncRemoteFactoryProvider.overrideWithValue((_) => remote),
        ],
        child: const App(),
      ));
      await tester.pumpAndSettle();
      expect(find.text('이미 하루칸을 쓰고 있나요?'), findsOneWidget);
    }

    testWidgets('다른 기기 데이터를 불러와 첫 설정 건너뜀 (TC-SY-13)', (tester) async {
      late int remindersA;
      await tester.runAsync(() async {
        final a = AppDatabase(NativeDatabase.memory());
        await CategoryRepo(a).createFromSeeds(onboardingSeeds, now: 0);
        await a.update(a.appSettings).write(const AppSettingsCompanion(weekStart: Value(1), onboarded: Value(true)));
        await ReminderRepo(a).seedDefaults();
        remindersA = (await a.select(a.reminders).get()).length;
        final c = (await a.select(a.categories).get()).first.id;
        await BlockRepo(a).insert(
            BlockDraft(kind: 'actual', categoryId: c, span: Span(DateTime(2026, 12, 1, 9).millisecondsSinceEpoch, DateTime(2026, 12, 1, 10).millisecondsSinceEpoch)),
            now: 0);
        expect((await syncOnce(a, remote, now: 1)).ok, isTrue);
        await a.close();
      });
      await pumpFresh(tester);
      await tester.tap(find.byKey(const ValueKey('import-sync')));
      await tester.pumpAndSettle();
      expect(find.text('이미 하루칸을 쓰고 있나요?'), findsNothing);
      expect(find.text('내 시간 분류 만들기'), findsNothing);
      final s = await db.select(db.appSettings).getSingle();
      expect((s.onboarded, s.weekStart, s.remindersSeeded), (true, 1, true));
      expect(await db.select(db.categories).get(), hasLength(onboardingSeeds.length));
      expect(await db.select(db.timeBlocks).get(), hasLength(1));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(await db.select(db.reminders).get(), hasLength(remindersA)); // 두 벌 아님
      await finish(tester);
    });

    testWidgets('원격이 비면 1단계로, 처음 시작하기도 1단계 (TC-SY-14)', (tester) async {
      await pumpFresh(tester);
      await tester.tap(find.byKey(const ValueKey('import-sync')));
      await tester.pumpAndSettle();
      expect(find.text('내 시간 분류 만들기'), findsOneWidget);
      expect(find.text('불러올 기록이 없어요. 처음부터 설정해요'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3)); // 안내가 사라진 뒤
      await tester.pumpAndSettle();
      await tester.tap(find.text('이전'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('import-skip')));
      await tester.pumpAndSettle();
      expect(find.text('내 시간 분류 만들기'), findsOneWidget);
      await finish(tester);
    });
  });
}
