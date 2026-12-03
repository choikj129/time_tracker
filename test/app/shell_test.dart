import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/app/app.dart';
import 'package:time_tracker/app/widgets/auto_save_field.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/providers.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/features/diary/widgets/time_views.dart';

/// 위젯 테스트 (04-m1-weekly 7절 C6). 시각은 2026-12-01(화) 13:30 고정.
void main() {
  late AppDatabase db;
  late DateTime now;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 1, 13, 30);
  });

  Future<void> pumpApp(WidgetTester tester, {bool onboarded = true}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    if (onboarded) {
      await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: now.millisecondsSinceEpoch);
      await (db.update(db.appSettings)).write(const AppSettingsCompanion(onboarded: Value(true), autoConfirmedThrough: Value(20261130)));
    }
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
      ],
      child: const App(),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  Future<int> catId(String name) async => (await (db.select(db.categories)..where((c) => c.name.equals(name))).getSingle()).id;

  testWidgets('첫 실행: 카테고리 고르기 → 기본 설정 → 오늘 보기', (tester) async {
    await pumpApp(tester, onboarded: false);
    // 설계 20 3.7: 맨 앞 "이전 기록 불러오기" → 처음 시작하기
    expect(find.text('이미 하루칸을 쓰고 있나요?'), findsOneWidget);
    await tester.tap(find.text('처음 시작하기'));
    await tester.pumpAndSettle();
    expect(find.text('내 시간 분류 만들기'), findsOneWidget);
    await tester.tap(find.text('📚 공부'));
    await tester.tap(find.text('😴 수면'));
    await tester.pump();
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    expect(find.text('기본 설정'), findsOneWidget);
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();
    expect(find.text('알림 받기'), findsOneWidget);
    await tester.tap(find.text('시작하기'));
    await tester.pumpAndSettle();

    expect(find.text('12월 1일 화요일'), findsOneWidget);
    expect(find.text('12월 1주차'), findsOneWidget);
    expect(await db.select(db.categories).get(), hasLength(2));
    await finish(tester);
  });

  testWidgets('타임라인 빈칸 탭 → 시트에서 목표 적기 → 타임라인에 표시', (tester) async {
    await pumpApp(tester);
    final timeline = find.byType(DayTimeline);
    await tester.ensureVisible(timeline);
    await tester.pumpAndSettle();
    // 하루 시작 04시 → 16시 칸 = 12시간 * 30px
    final origin = tester.getTopLeft(timeline);
    await tester.tapAt(origin + const Offset(DayTimeline.gutter + 60, 12 * DayTimeline.hourHeight + 10));
    await tester.pumpAndSettle();

    expect(find.text('무엇을 할까요?'), findsOneWidget);
    expect(find.text('16:00 – 17:00'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(GridView), matching: find.text('공부')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('목표로 적기'));
    await tester.pumpAndSettle();

    final rows = await db.select(db.timeBlocks).get();
    expect(rows.single.kind, 'plan');
    expect(rows.single.startAt, DateTime(2026, 12, 1, 16).millisecondsSinceEpoch);
    expect(find.text('목표로 적었어요'), findsOneWidget);
    expect(find.descendant(of: timeline, matching: find.text('공부')), findsOneWidget);
    await finish(tester);
  });

  testWidgets('시트로 낭비 기록 추가: 목표/기록 선택 없음 + 원인 태그 저장', (tester) async {
    await pumpApp(tester);
    final timeline = find.byType(DayTimeline);
    await tester.ensureVisible(timeline);
    await tester.pumpAndSettle();
    final origin = tester.getTopLeft(timeline);
    // 21시 칸 = 17시간 * 30px
    await tester.tapAt(origin + const Offset(DayTimeline.gutter + 60, 17 * DayTimeline.hourHeight + 10));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(GridView), matching: find.text('SNS')).first);
    await tester.pumpAndSettle();
    expect(find.text('미리 계획해요'), findsNothing); // 낭비는 목표/기록 선택 숨김
    expect(find.text('원인'), findsOneWidget);

    // 환경 묶음에 "침대" 추가 (추가하면 바로 선택됨)
    await tester.tap(find.text('+').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '침대');
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('기록하기'));
    await tester.pumpAndSettle();

    final row = (await db.select(db.timeBlocks).get()).single;
    expect(row.kind, 'actual');
    expect(row.planStatus, isNull);
    expect(decodeTags(row.tags), ['env:침대']);
    expect(find.text('기록했어요'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('날짜가 바뀌면 오늘 보기가 새 오늘로 따라간다', (tester) async {
    await pumpApp(tester);
    expect(find.text('12월 1일 화요일'), findsOneWidget);
    now = DateTime(2026, 12, 2, 5);
    final container = ProviderScope.containerOf(tester.element(find.byType(App)));
    container.read(minuteTickProvider.notifier).refresh();
    await tester.pumpAndSettle();
    expect(find.text('12월 2일 수요일'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('지난 목표: 확인 띠에서 했어요 → 기록 생성', (tester) async {
    final repoNow = now.millisecondsSinceEpoch;
    await pumpApp(tester);
    final c = await catId('공부');
    await BlockRepo(db).insert(
      BlockDraft(kind: 'plan', categoryId: c, span: Span(DateTime(2026, 12, 1, 9).millisecondsSinceEpoch, DateTime(2026, 12, 1, 10).millisecondsSinceEpoch), title: '영어 단어'),
      now: repoNow,
    );
    await tester.pumpAndSettle();
    // 타임라인으로 자동 스크롤돼 있으니 맨 위로.
    await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
    await tester.pumpAndSettle();
    expect(find.text('확인 안 한 목표'), findsOneWidget);
    await tester.tap(find.text('했어요'));
    await tester.pumpAndSettle();
    final rows = await db.select(db.timeBlocks).get();
    expect(rows.where((r) => r.kind == 'actual'), hasLength(1));
    expect(find.text('확인 안 한 목표'), findsNothing);
    await finish(tester);
  });

  testWidgets('빠른 시작 → 타이머 바 → 멈추기 = 기록', (tester) async {
    await pumpApp(tester);
    final chip = find.widgetWithText(ActionChip, '공부');
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('timerBar')), findsOneWidget);
    expect(find.text('공부 하는 중'), findsOneWidget);

    now = now.add(const Duration(minutes: 30));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:30:00'), findsOneWidget);
    await tester.tap(find.text('멈추기'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('timerBar')), findsNothing);
    final rows = await db.select(db.timeBlocks).get();
    expect(rows.single.kind, 'actual');
    expect(rows.single.endAt - rows.single.startAt, 30 * 60 * 1000);
    await finish(tester);
  });

  testWidgets('Weekly 합계 행 + 주 이동 + 탭 이동', (tester) async {
    await pumpApp(tester);
    final c = await catId('공부');
    final w = await catId('SNS');
    final repo = BlockRepo(db);
    int at(int d, int h) => DateTime(2026, 12, d, h).millisecondsSinceEpoch;
    await repo.insert(BlockDraft(kind: 'actual', categoryId: c, span: Span(at(1, 9), at(1, 12))), now: at(1, 12));
    await repo.insert(BlockDraft(kind: 'actual', categoryId: w, span: Span(at(1, 20), at(1, 21))), now: at(1, 12));
    await repo.insert(BlockDraft(kind: 'plan', categoryId: c, span: Span(at(2, 9), at(2, 11))), now: at(1, 12));

    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    expect(find.text('11월 29일 – 12월 5일'), findsOneWidget);
    expect(find.text('3h'), findsOneWidget); // 화 집중
    expect(find.text('1h'), findsOneWidget); // 화 낭비
    expect(find.text('2h'), findsOneWidget); // 수 목표

    await tester.tap(find.byTooltip('다음 주'));
    await tester.pumpAndSettle();
    expect(find.text('12월 2주차'), findsOneWidget);
    expect(find.text('3h'), findsNothing);

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('주간 자유 메모'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('Daily · Tracker · Feedback 입력이 저장된다', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.widgetWithText(AutoSaveField, '보고 느낀 것'), matching: find.byType(TextField)), '늦게 일어남');
    await tester.pump(const Duration(milliseconds: 700));
    expect((await db.select(db.dailyFeedbacks).getSingle()).observed, '늦게 일어남');
    final sem = tester.ensureSemantics();
    expect(find.bySemanticsLabel(RegExp('작성 1/3')), findsOneWidget); // 작성 점 (설계 13)
    sem.dispose();

    await tester.tap(find.text('Tracker'));
    await tester.pumpAndSettle();
    expect(find.text('Focus hours'), findsOneWidget);
    await tester.enterText(find.descendant(of: find.widgetWithText(AutoSaveField, '사용한 시간에 대해 느낀 점'), matching: find.byType(TextField)), '오전 집중이 좋았다');
    await tester.pump(const Duration(milliseconds: 700));
    expect((await db.select(db.timeTrackerReviews).getSingle()).focusNote, '오전 집중이 좋았다');

    await tester.tap(find.text('Feedback'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('stamp-q1-O')));
    await tester.pumpAndSettle();
    expect((await db.select(db.feedbacks).getSingle()).q1Mark, 'O');
    await finish(tester);
  });

  testWidgets('Waste hours: 허용 시간을 넘으면 낭비율 ⚠ (TC-TT-03)', (tester) async {
    await pumpApp(tester);
    final w = await catId('SNS');
    int at(int h) => DateTime(2026, 12, 1, h).millisecondsSinceEpoch;
    await BlockRepo(db).insert(BlockDraft(kind: 'actual', categoryId: w, span: Span(at(9), at(12))), now: at(12));
    await db.into(db.weeks).insertOnConflictUpdate(WeeksCompanion.insert(weekKey: const Value(20261129), monthKey: 202612, weekIndex: 1, wasteLimitMinutes: const Value(120)));
    await tester.tap(find.text('Tracker'));
    await tester.pumpAndSettle();
    expect(find.text('150% ⚠'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('탭을 넘기면 입력 커서를 놓아 돌아와도 키보드가 뜨지 않는다 (TC-NV-11)', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.widgetWithText(AutoSaveField, '보고 느낀 것'), matching: find.byType(TextField)), '메모');
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    expect((await db.select(db.dailyFeedbacks).getSingle()).observed, '메모'); // 떠날 때 저장
    await finish(tester);
  });
}
