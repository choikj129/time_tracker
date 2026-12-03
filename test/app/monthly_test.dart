import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/app/app.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/features/diary/monthly/challenges_page.dart';
import 'package:time_tracker/data/providers.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/data/repos/month_repo.dart';

/// 위젯 테스트 (05-m2-monthly 6절 C6). 시각은 2026-12-01(화) 13:30 고정.
void main() {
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
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  Future<void> openMonthly(WidgetTester tester, [String? tab]) async {
    await tester.tap(find.text('월간'));
    await tester.pumpAndSettle();
    if (tab != null) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('주간 ↔ 월간 전환, 월 이동', (tester) async {
    await pumpApp(tester);
    await openMonthly(tester);
    expect(find.text('2026년 12월'), findsOneWidget);
    expect(find.text('Focus board'), findsOneWidget);
    await tester.tap(find.byTooltip('다음 달'));
    await tester.pumpAndSettle();
    expect(find.text('2027년 1월'), findsOneWidget);
    await tester.tap(find.text('주간'));
    await tester.pumpAndSettle();
    expect(find.text('12월 1일 화요일'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('Focus board: 연속 추가 → 미배치 트레이 → 사분면 고르기(P-08)', (tester) async {
    await pumpApp(tester);
    await openMonthly(tester);
    await tester.tap(find.text('+ 추가'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'A사 자소서');
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    // 연속 입력: 창이 다시 열림 → 취소로 끝
    expect(find.text('이번 달 해야 할 일'), findsOneWidget);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(find.text('미배치'), findsWidgets);

    await tester.tap(find.text('A사 자소서').last);
    await tester.pumpAndSettle();
    expect(find.text('"A사 자소서" 어디에 둘까요?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '중요·긴급').hitTestable().evaluate().isEmpty
        ? find.widgetWithText(OutlinedButton, '중요·긴급')
        : find.widgetWithText(FilledButton, '중요·긴급'));
    await tester.pumpAndSettle();
    expect((await db.select(db.focusBoardItems).getSingle()).quadrant, 'ui');
    await finish(tester);
  });

  testWidgets('목표 고르기 → 첫 목표 ★ → 오늘 보기에 집중 목표 줄', (tester) async {
    await pumpApp(tester);
    final repo = MonthRepo(db);
    await repo.addBoardItem(202612, '자소서 10개');
    await openMonthly(tester, 'Monthly focus');
    await tester.tap(find.text('Focus board에서 고르기'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, '자소서 10개'));
    await tester.pump();
    await tester.tap(find.text('고르기'));
    await tester.pumpAndSettle();
    final goal = (await db.select(db.monthlyGoals).get()).single;
    expect(goal.isFocus, isTrue);
    expect(find.text('★ 자소서 10개'), findsOneWidget);
    await repo.setGoalNumbers(goal.id, targetValue: 10, unit: '개', resultValue: 4);

    await tester.tap(find.text('주간'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
    await tester.pumpAndSettle();
    expect(find.text('이번 달 집중 목표'), findsOneWidget);
    expect(find.text('4/10'), findsOneWidget);
    expect(find.text('이번 달 목표 세우기'), findsNothing);
    await finish(tester);
  });

  testWidgets('목표가 없으면 오늘 보기에 "이번 달 목표 세우기" → 월간 Focus board', (tester) async {
    await pumpApp(tester);
    await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('이번 달 목표 세우기'));
    await tester.pumpAndSettle();
    expect(find.text('2026년 12월'), findsOneWidget);
    expect(find.text('Step 1 이번 달 해야 할 일'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('Calendar: 메모 추가 → 상세·칸에 표시', (tester) async {
    await pumpApp(tester);
    await openMonthly(tester, 'Calendar');
    await tester.tap(find.text('+ 메모/일정'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('noteText')), '팀플 회의');
    await tester.pump();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    final note = (await db.select(db.calendarNotes).get()).single;
    expect((note.dateKey, note.kind, note.body), (20261201, 'memo', '팀플 회의'));
    expect(find.text('팀플 회의'), findsOneWidget);
    expect(find.text('•'), findsWidgets);
    await finish(tester);
  });

  testWidgets('Calendar: 01:00~02:00 일정 + 목표 블록 → 다음 달력 날짜(논리적 하루 같은 날)에 블록', (tester) async {
    await pumpApp(tester);
    await openMonthly(tester, 'Calendar');
    await tester.tap(find.text('+ 메모/일정'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('일정'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('noteText')), '야간 공부');
    await tester.pump();
    // 시간 선택: 01:00 ~ 02:00 (24시간 입력 모드)
    await tester.tap(find.text('시간'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    var fields = find.byType(TextField);
    await tester.enterText(fields.at(fields.evaluate().length - 2), '1');
    await tester.enterText(fields.last, '00');
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    fields = find.byType(TextField);
    await tester.enterText(fields.at(fields.evaluate().length - 2), '2');
    await tester.enterText(fields.last, '00');
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '공부'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    final note = (await db.select(db.calendarNotes).get()).single;
    expect(note.startAt, DateTime(2026, 12, 2, 1).millisecondsSinceEpoch);
    final block = (await db.select(db.timeBlocks).get()).single;
    expect((block.kind, block.title, block.startAt, block.endAt),
        ('plan', '야간 공부', DateTime(2026, 12, 2, 1).millisecondsSinceEpoch, DateTime(2026, 12, 2, 2).millisecondsSinceEpoch));
    await finish(tester);
  });

  testWidgets('Calendar: 주 번호 길게 누르기 → 그 주 Weekly, 주 번호는 목요일 규칙', (tester) async {
    await pumpApp(tester);
    await openMonthly(tester, 'Calendar');
    await tester.longPress(find.byKey(const ValueKey('weekRow-1')));
    await tester.pumpAndSettle();
    expect(find.text('12월 2주차'), findsOneWidget);
    expect(find.text('12월 6일 – 12월 12일'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('Challenges: 만들기 → 오늘 체크 → 연속일', (tester) async {
    await pumpApp(tester);
    await openMonthly(tester, 'Challenges');
    await tester.tap(find.text('챌린지를 적어요').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('challengeTitle')), '물 2L');
    await tester.pump();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    final c = (await db.select(db.challenges).get()).single;
    expect(find.text('연속 0일 · 달성 0/1'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('ch-${c.id}-1')));
    await tester.pumpAndSettle();
    expect(find.text('연속 1일 · 달성 1/1'), findsOneWidget);
    // 미래 칸은 눌러도 체크되지 않는다
    await tester.tap(find.byKey(ValueKey('ch-${c.id}-5')));
    await tester.pumpAndSettle();
    expect(await db.select(db.challengeChecks).get(), hasLength(1));
    await finish(tester);
  });

  testWidgets('챌린지 추가: 지면 3칸 뒤 4·5번째, 5개면 버튼 숨김 (TC-CH-06)', (tester) async {
    await pumpApp(tester);
    await openMonthly(tester, 'Challenges');
    expect(find.byKey(const ValueKey('add-challenge')), findsNothing); // 0개: 빈 칸 3개만
    Future<void> write(String t) async {
      await tester.enterText(find.byKey(const Key('challengeTitle')), t);
      await tester.pump();
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();
    }

    final scroll = find.descendant(of: find.byType(ChallengesPage), matching: find.byType(Scrollable)).first;
    for (final t in ['달리기', '독서', '물']) {
      final empty = find.text('챌린지를 적어요').first;
      await tester.scrollUntilVisible(empty, 300, scrollable: scroll);
      await tester.tap(empty);
      await tester.pumpAndSettle();
      await write(t);
    }
    for (final t in ['스트레칭', '일기']) {
      final add = find.byKey(const ValueKey('add-challenge'));
      await tester.scrollUntilVisible(add, 300, scrollable: scroll);
      await tester.tap(add);
      await tester.pumpAndSettle();
      await write(t);
    }
    final rows = await db.select(db.challenges).get();
    expect(rows.map((c) => c.title), ['달리기', '독서', '물', '스트레칭', '일기']);
    await tester.scrollUntilVisible(find.text('일기'), 300, scrollable: scroll);
    expect(find.byKey(const ValueKey('add-challenge')), findsNothing);
    // 4번째도 체크된다
    await tester.tap(find.byKey(ValueKey('ch-${rows[3].id}-1')));
    await tester.pumpAndSettle();
    expect(await db.select(db.challengeChecks).get(), hasLength(1));
    await finish(tester);
  });

  testWidgets('Monthly FB: Q1 표시·자유 노트 저장 (scope month)', (tester) async {
    await pumpApp(tester);
    await openMonthly(tester, 'Monthly FB');
    expect(find.text('챌린지'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('stamp-q1-O')));
    await tester.pumpAndSettle();
    final f = await (db.select(db.feedbacks)..where((x) => x.scope.equals('month'))).getSingle();
    expect((f.periodKey, f.q1Mark), (202612, 'O'));
    await tester.scrollUntilVisible(find.text('자유 노트'), 300, scrollable: find.ancestor(of: find.text('챌린지'), matching: find.byType(Scrollable)).first);
    await tester.enterText(find.byType(TextField).last, '한 달 정리');
    await tester.pump(const Duration(milliseconds: 700));
    expect((await db.select(db.feedbacks).getSingle()).freeNote, '한 달 정리');
    await finish(tester);
  });
}
