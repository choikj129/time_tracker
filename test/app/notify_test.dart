import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/app/app.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/core/notify/plan.dart';
import 'package:time_tracker/core/notify/rules.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/providers.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/data/repos/month_repo.dart';
import 'package:time_tracker/data/repos/timer_repo.dart';
import 'package:time_tracker/features/diary/widgets/time_views.dart';
import 'package:time_tracker/services/notifier.dart';
import 'package:time_tracker/services/notify_actions.dart';
import 'package:time_tracker/services/scheduler.dart';

/// 06-m3 6절 C6. 시각 2026-12-01(화) 13:30 고정, 알림은 FakeNotifier.
void main() {
  late AppDatabase db;
  late FakeNotifier fake;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    fake = FakeNotifier();
    now = DateTime(2026, 12, 1, 13, 30);
  });

  Future<void> pumpApp(WidgetTester tester, {bool onboarded = true}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    if (onboarded) {
      await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: now.millisecondsSinceEpoch);
      await db.update(db.appSettings).write(const AppSettingsCompanion(onboarded: Value(true), autoConfirmedThrough: Value(20261130)));
    }
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        notifierProvider.overrideWithValue(fake),
      ],
      child: const App(),
    ));
    await tester.pumpAndSettle();
  }

  /// 재예약 debounce(1초) 지나기.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
    await db.close();
  }

  testWidgets('첫 실행 3단계: 고른 알림만 켜고 권한 요청 → 예약', (tester) async {
    await pumpApp(tester, onboarded: false);
    // 설계 20 3.7: 맨 앞 "이전 기록 불러오기" → 처음 시작하기
    expect(find.text('이미 하루칸을 쓰고 있나요?'), findsOneWidget);
    await tester.tap(find.text('처음 시작하기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('📚 공부'));
    await tester.pump();
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    expect(find.text('알림 받기'), findsOneWidget);
    await tester.tap(find.text('월간 목표 (1일)'));
    await tester.pump();
    await tester.tap(find.text('시작하기'));
    await tester.pumpAndSettle();
    await settle(tester);

    expect(fake.permissionRequests, 1);
    final rs = await db.select(db.reminders).get();
    bool on(String t) => rs.firstWhere((r) => r.type == t).enabled;
    expect((on('write_daily'), on('goal_month'), on('plan_week')), (true, false, true));
    // 오늘 22:30 일일 피드백 알림이 예약됨
    expect(fake.scheduled.any((p) => p.when == DateTime(2026, 12, 1, 22, 30) && p.title == '⑤ Daily feedback'), isTrue);
    await finish(tester);
  });

  testWidgets('Daily 탭 🔔 → P-05에서 시간 바꾸고 끄기 → 재예약', (tester) async {
    await pumpApp(tester);
    await settle(tester);
    expect(fake.scheduled.any((p) => p.title == '⑤ Daily feedback'), isTrue);
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pageBell')));
    await tester.pumpAndSettle();
    expect(find.text('⑤ Daily feedback 일일 피드백 작성'), findsOneWidget);
    await tester.tap(find.byKey(const Key('reminderOn')));
    await tester.pump();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    await settle(tester);
    expect((await db.select(db.reminders).get()).firstWhere((r) => r.type == 'write_daily').enabled, isFalse);
    expect(fake.scheduled.any((p) => p.title == '⑤ Daily feedback'), isFalse);
    await finish(tester);
  });

  testWidgets('Weekly 🔔 → 고르기 → 기록 체크인 켜기 → 예약 (TC-NT-21)', (tester) async {
    await pumpApp(tester);
    await settle(tester);
    expect(fake.scheduled.any((p) => p.title == '④ 기록 체크인'), isFalse); // 기본 꺼짐
    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pageBell')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('기록 체크인'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('checkinFrom')), findsOneWidget);
    expect(find.byKey(const Key('checkinEvery')), findsOneWidget);
    await tester.tap(find.byKey(const Key('reminderOn')));
    await tester.pump();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(fake.scheduled.any((p) => p.title == '④ 기록 체크인'), isTrue);
    await finish(tester);
  });

  testWidgets('알림 모아보기: 전체 끄기 → 예약 0', (tester) async {
    await pumpApp(tester);
    await settle(tester);
    expect(fake.scheduled, isNotEmpty);
    await tester.tap(find.text('설정'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('알림'));
    await tester.pumpAndSettle();
    expect(find.text('페이지 알림'), findsOneWidget);
    await tester.tap(find.byKey(const Key('notificationsOn')));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(fake.scheduled, isEmpty);
    await finish(tester);
  });

  testWidgets('입력 시트 ⏰: 목표에 시작 알림 → 블록 알림 저장·예약', (tester) async {
    await pumpApp(tester);
    final timeline = find.byType(DayTimeline);
    await tester.ensureVisible(timeline);
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getTopLeft(timeline) + const Offset(DayTimeline.gutter + 60, 12 * DayTimeline.hourHeight + 10));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(GridView), matching: find.text('공부')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('⏰ 시작·끝날 때 알림'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('시작 시'));
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.text('⏰ 시작 시'), findsOneWidget);
    await tester.tap(find.text('목표로 적기'));
    await tester.pumpAndSettle();
    await settle(tester);

    final block = (await db.select(db.timeBlocks).get()).single;
    final r = await (db.select(db.reminders)..where((x) => x.type.equals('block'))).getSingle();
    expect(r.targetId, block.id);
    expect(fake.scheduled.where((p) => p.when == DateTime(2026, 12, 1, 16)).single.actions, [NotifyAction.startTimer, NotifyAction.skip]);
    await finish(tester);
  });

  testWidgets('타이머 시작 → 상시 알림, 멈추기 → 취소', (tester) async {
    await pumpApp(tester);
    final chip = find.widgetWithText(ActionChip, '공부');
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    await settle(tester);
    expect(fake.timer?.title, '● 공부');
    expect(fake.timer?.start, now);
    expect(fake.scheduled.any((p) => p.id == longTimerId), isTrue);
    now = now.add(const Duration(minutes: 5));
    await tester.tap(find.text('멈추기'));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(fake.timer, isNull);
    expect(fake.scheduled.any((p) => p.id == longTimerId), isFalse);
    await finish(tester);
  });

  group('알림 버튼 처리 (handleNotifyAction)', () {
    late AppDatabase d;
    late int cat;
    final t = DateTime(2026, 12, 1, 16);

    setUp(() async {
      d = AppDatabase(NativeDatabase.memory());
      cat = await CategoryRepo(d).create(name: '공부', type: 'focus', color: 0, now: 0);
    });
    tearDown(() => d.close());

    Future<int> plan() async => (await BlockRepo(d).insert(
          BlockDraft(kind: 'plan', categoryId: cat, span: Span(DateTime(2026, 12, 1, 13).millisecondsSinceEpoch, t.millisecondsSinceEpoch), title: '자소서'),
          now: 0,
        ))
            .single;

    test('✓ 했음 → 기록 생성·done, ✕ 안 했음 → skipped', () async {
      final f = FakeNotifier();
      final p = await plan();
      expect(await handleNotifyAction(d, f, 'done', 'today:20261201:$p', t), isTrue);
      expect((await BlockRepo(d).byId(p))!.planStatus, 'done');
      final p2 = (await BlockRepo(d).insert(
              BlockDraft(kind: 'plan', categoryId: cat, span: Span(DateTime(2026, 12, 2, 9).millisecondsSinceEpoch, DateTime(2026, 12, 2, 10).millisecondsSinceEpoch)),
              now: 0))
          .single;
      await handleNotifyAction(d, f, 'notDone', 'today:20261202:$p2', t);
      expect((await BlockRepo(d).byId(p2))!.planStatus, 'skipped');
    });

    test('▶ 타이머 시작 → 목표와 연결, 지금 정지 → 기록 + 알림 취소', () async {
      final f = FakeNotifier()..timer = (title: 'x', body: null, start: t);
      final p = await plan();
      await handleNotifyAction(d, f, 'startTimer', 'today:20261201:$p', DateTime(2026, 12, 1, 13, 5));
      expect((await TimerRepo(d, BlockRepo(d)).current())!.planBlockId, p);
      await handleNotifyAction(d, f, 'stopTimer', 'today:timer', DateTime(2026, 12, 1, 14));
      expect(await TimerRepo(d, BlockRepo(d)).current(), isNull);
      expect(f.timer, isNull);
      expect(f.dismissed, [longTimerId]);
    });

    test('15분 연장 → 저장되어 재예약해도 남음 (4.3절)', () async {
      final f = FakeNotifier();
      final p = await plan();
      await handleNotifyAction(d, f, 'extend15', 'today:20261201:$p', t);
      expect(f.extra.single.when, t.add(const Duration(minutes: 15)));
      final planned = await rescheduleAll(d, f, t.add(const Duration(minutes: 1)));
      expect(planned.where((x) => x.id == blockNotificationId(p, 2)).single.when, t.add(const Duration(minutes: 15)));
    });

    test('이미 확정된 목표에 ✕ 안 했음 → 무시', () async {
      final f = FakeNotifier();
      final p = await plan();
      await BlockRepo(d).markDone(p, now: 0);
      await handleNotifyAction(d, f, 'notDone', 'today:20261201:$p', t);
      expect((await BlockRepo(d).byId(p))!.planStatus, 'done');
    });

    test('백그라운드 재예약: 버튼으로 타이머 시작 → 상시 알림·장시간 경고', () async {
      final f = FakeNotifier();
      final p = await plan();
      await handleNotifyAction(d, f, 'startTimer', 'today:20261201:$p', DateTime(2026, 12, 1, 13));
      final planned = await rescheduleAll(d, f, DateTime(2026, 12, 1, 13, 1));
      expect(f.timer?.title, '● 공부');
      expect(planned.any((x) => x.id == longTimerId), isTrue);
    });

    test('✓ 체크 → 오늘 칸 체크 (두 번 눌러도 체크 유지)', () async {
      final f = FakeNotifier();
      final c = await MonthRepo(d).addChallenge(202612, '물');
      await handleNotifyAction(d, f, 'check', 'challenges:20261201:$c', t);
      await handleNotifyAction(d, f, 'check', 'challenges:20261201:$c', t);
      expect((await d.select(d.challengeChecks).get()).map((x) => x.dateKey), [20261201]);
    });

    test('모르는 버튼은 처리하지 않음, payload 해석', () async {
      expect(await handleNotifyAction(d, FakeNotifier(), 'nope', null, t), isFalse);
      final r = routeOf('weekly_fb:20261129');
      expect((r!.page, r.date), ('weekly_fb', DateTime(2026, 11, 29)));
      expect(decodeRule('{"time":"21:00"}')['time'], '21:00');
    });
  });
}
