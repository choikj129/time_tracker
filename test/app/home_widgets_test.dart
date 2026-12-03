import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/app/app.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/core/blocks/block_info.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/providers.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/data/repos/month_repo.dart';
import 'package:time_tracker/features/widgets/widget_data.dart';
import 'package:time_tracker/features/widgets/widget_images.dart';
import 'package:time_tracker/services/home_widgets.dart';

/// 09-m6 4절 C4. 시각 2026-12-01(화) 13:30 (12월 1주차).
void main() {
  final now = DateTime(2026, 12, 1, 13, 30);

  Future<AppDatabase> seeded() async {
    final db = AppDatabase(NativeDatabase.memory());
    await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
    await db.update(db.appSettings).write(const AppSettingsCompanion(onboarded: Value(true), autoConfirmedThrough: Value(20261130)));
    final cats = {for (final c in await db.select(db.categories).get()) c.name: c.id};
    final r = BlockRepo(db);
    Span s(int d, int h1, int h2) => Span(DateTime(2026, 12, d, h1).millisecondsSinceEpoch, DateTime(2026, 12, d, h2).millisecondsSinceEpoch);
    await r.insert(BlockDraft(kind: 'actual', categoryId: cats['공부']!, span: s(1, 9, 12)), now: 0);
    await r.insert(BlockDraft(kind: 'actual', categoryId: cats['유튜브']!, span: s(1, 21, 22)), now: 0);
    await r.insert(BlockDraft(kind: 'plan', categoryId: cats['공부']!, span: s(2, 9, 11)), now: 0);
    final m = MonthRepo(db);
    final g = (await m.addGoal(202612, '자소서 10개'))!;
    await m.setGoalNumbers(g, targetValue: 10, unit: '개', resultValue: 4);
    await m.updateMonth(202612, const MonthsCompanion(weeklyMinutes: Value(600)));
    await m.setWeekPlan(202612, 1, 'A·B사 자소서');
    await m.addNote(20261204, 'event', '면접 준비', time: s(4, 14, 15));
    await m.addNote(20261201, 'memo', '팀플');
    return db;
  }

  test('위젯 데이터: 주 합계·달성률·Weekly focus 기본값, 월 ★ 목표·칸 날짜 42개', () async {
    final db = await seeded();
    final (w, mo) = await loadWidgetData(db, now);
    expect(w.title, '12월 1주차');
    expect(w.focus, 'A·B사 자소서');
    expect(w.rate, 30); // 3h / 10h
    expect(w.dates.first, DateTime(2026, 11, 29));
    expect((w.focusMinutes[2], w.wasteMinutes[2]), (180, 60));
    expect(w.todayIndex, 2);
    expect(w.nowFraction, closeTo((13.5 - 4) / 24, 0.001));
    expect(w.blocks.where((b) => b.plan).single.day, 3);
    expect(mo.goal, '★ 자소서 10개 4/10');
    expect(mo.grid.expand((r) => r), hasLength(42));
    expect(mo.grid[5].every((d) => d == null), isTrue); // 12월은 5줄
    expect(mo.memo, {20261201});
    expect(mo.events[20261204], '면접 준');
    expect(encodeDates(w.dates), '20261129,20261130,20261201,20261202,20261203,20261204,20261205');
    expect(encodeDates([null, DateTime(2026, 12, 1)]), ',20261201');
    await db.close();
  });

  test('위젯 주소 → 앱 이동', () {
    expect(widgetUriToPayload(Uri.parse('timetracker://today/20261201')), 'today:20261201');
    expect(widgetUriToPayload(Uri.parse('timetracker://calendar')), 'calendar');
    expect(widgetUriToPayload(Uri.parse('timetracker://weekly/20261129')), 'weekly:20261129');
    expect(widgetUriToPayload(Uri.parse('https://x/today')), isNull);
    expect(widgetUriToPayload(Uri.parse('timetracker://hack/1')), isNull);
    expect(widgetUriToPayload(null), isNull);
  });

  testWidgets('위젯 그림: 머리·요일 합계·달력 칸', (tester) async {
    late WeeklyWidgetData w;
    late MonthlyWidgetData m;
    await tester.runAsync(() async {
      final db = await seeded();
      (w, m) = await loadWidgetData(db, now);
      await db.close();
    });
    await tester.pumpWidget(Center(child: WeeklyWidgetImage(data: w)));
    expect(find.text('12월 1주차'), findsOneWidget);
    expect(find.text('시간 달성률 30%'), findsOneWidget);
    expect(find.text('3h'), findsOneWidget);
    expect(find.text('화 1'), findsOneWidget);
    await tester.pumpWidget(Center(child: MonthlyWidgetImage(data: m)));
    expect(find.text('12월'), findsOneWidget);
    expect(find.text('★ 자소서 10개 4/10'), findsOneWidget);
    expect(find.text('시간 달성률 6%'), findsOneWidget); // 3h / (10h × 5주)
    expect(find.text('31'), findsOneWidget);
    expect(find.text('면접 준'), findsOneWidget);
  });

  test('위젯 칸 비율 → 그림 크기 (TC-HW-07)', () {
    expect(widgetSizeFor(null), const Size(320, 320));
    expect(widgetSizeFor(1.28), const Size(320, 410));
    expect(widgetSizeFor(5), const Size(320, 576)); // 1.8 제한
    expect(widgetSizeFor(0.1), const Size(320, 192)); // 0.6 제한
    expect(widgetSizeFor(double.nan), const Size(320, 320));
  });

  testWidgets('세로로 긴 위젯: 그림이 그 크기로 그려지고 세로 위치가 비례 (TC-HW-07)', (tester) async {
    late WeeklyWidgetData w;
    late MonthlyWidgetData m;
    await tester.runAsync(() async {
      final db = await seeded();
      (w, m) = await loadWidgetData(db, now);
      await db.close();
    });
    const size = Size(320, 410);
    await tester.pumpWidget(Center(child: WeeklyWidgetImage(data: w, size: size)));
    expect(tester.getSize(find.byType(WeeklyWidgetImage)), size);
    // 요일 머리는 56 × (410/320) 위치
    final dayTop = tester.getTopLeft(find.text('화 1')).dy - tester.getTopLeft(find.byType(WeeklyWidgetImage)).dy;
    expect(dayTop, greaterThan(56 * 410 / 320 - 1));
    await tester.pumpWidget(Center(child: MonthlyWidgetImage(data: m, size: size)));
    expect(tester.getSize(find.byType(MonthlyWidgetImage)), size);
    final origin = tester.getTopLeft(find.byType(MonthlyWidgetImage)).dy;
    // 마지막 줄(27~31일)은 74 + 40×4 를 비율만큼 내린 위치 안
    expect(tester.getTopLeft(find.text('31')).dy - origin, greaterThan((74 + 40 * 4) * 410 / 320));
  });

  testWidgets('주간 요약 그림 (TC-HW-15)', (tester) async {
    late WeeklyWidgetData w;
    await tester.runAsync(() async {
      final db = await seeded();
      (w, _) = await loadWidgetData(db, now);
      await db.close();
    });
    await tester.pumpWidget(Center(child: WeeklySummaryImage(data: w)));
    expect(find.text('12월 1주차'), findsOneWidget);
    expect(find.text('시간 달성률 30%'), findsOneWidget);
    expect(find.text('집중 3h · 낭비 1h'), findsOneWidget);
    for (final d in ['일', '월', '화', '수', '목', '금', '토']) {
      expect(find.text(d), findsOneWidget);
    }
    double h(String k) => tester.getSize(find.byKey(ValueKey(k))).height;
    expect(h('sum-focus-2'), greaterThan(h('sum-waste-2'))); // 화: 집중 3h > 낭비 1h
    expect(h('sum-focus-0'), 0); // 일: 기록 없음
    expect(summarySizeFor(null), const Size(320, 160));
    expect(summarySizeFor(.2), const Size(320, 112));
    expect(summarySizeFor(2), const Size(320, 320));
  });

  testWidgets('갱신기: 앱 시작 시 한 번, DB가 바뀌면 다시 (Fake)', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    late AppDatabase db;
    await tester.runAsync(() async => db = await seeded());
    final fake = FakeWidgetPort();
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), clockProvider.overrideWithValue(() => now), widgetPortProvider.overrideWithValue(fake)],
      child: const App(),
    ));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    final first = fake.publishCount;
    expect(first, greaterThanOrEqualTo(1));
    expect(fake.lastWeekly?.title, '12월 1주차');

    final c = (await db.select(db.categories).get()).first.id;
    await BlockRepo(db).insert(
      BlockDraft(kind: 'actual', categoryId: c, span: Span(DateTime(2026, 12, 1, 13).millisecondsSinceEpoch, DateTime(2026, 12, 1, 13, 20).millisecondsSinceEpoch)),
      now: 0,
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(fake.publishCount, greaterThan(first));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await db.close();
  });

  // ── 설계 22: 오늘 타임라인(F-WG07)·주간 위젯 이름 ──
  double f(int h, [int m = 0]) => (h - 4 + m / 60) / 24; // 하루 시작 04시 기준 위치
  WidgetBlock blk(int day, double from, double to, String label, {bool plan = false, CategoryType type = CategoryType.focus}) =>
      WidgetBlock(day: day, from: from, to: to, color: 0xFF4A7BB7, plan: plan, type: type, label: label);
  WeeklyWidgetData week(List<WidgetBlock> blocks) => WeeklyWidgetData(
        title: '12월 1주차',
        focus: null,
        rate: null,
        dates: [for (var i = 0; i < 7; i++) DateTime(2026, 11, 29 + i)],
        blocks: blocks,
        focusMinutes: List.filled(7, 0),
        wasteMinutes: List.filled(7, 0),
        todayIndex: 2,
        nowFraction: f(13, 30),
        dayStartHour: 4,
      );

  testWidgets('오늘 타임라인 데이터·그림: 제목·합계·이름·눈금 (TC-HW-18)', (tester) async {
    late WeeklyWidgetData w;
    await tester.runAsync(() async {
      final db = await seeded();
      (w, _) = await loadWidgetData(db, now);
      await db.close();
    });
    final t = TodayTimelineData.fromWeekly(w)!;
    expect(t.title, '12월 1일 (화)');
    expect(t.date, DateTime(2026, 12, 1));
    expect((t.focusMinutes, t.wasteMinutes), (180, 60));
    expect(t.blocks, hasLength(2)); // 오늘 것만 (수요일 목표 제외)
    expect(t.blocks.every((b) => b.day == 0), isTrue);
    await tester.pumpWidget(Center(child: TodayTimelineImage(data: t)));
    expect(find.text('12월 1일 (화)'), findsOneWidget);
    expect(find.text('집중 3h'), findsOneWidget);
    expect(find.text('낭비 1h'), findsOneWidget);
    expect(find.text('공부'), findsOneWidget);
    expect(find.text('유튜브'), findsOneWidget);
    for (final h in ['04', '14', '16', '02']) {
      expect(find.text(h), findsOneWidget); // 두 줄 눈금: 왼쪽 04~14, 오른쪽 16~02
    }
    expect(find.byKey(const ValueKey('timeline-now')), findsOneWidget);
    expect(tester.getSize(find.byType(TodayTimelineImage)), const Size(320, 320));
    // 오늘이 이번 주에 없으면 null
    expect(TodayTimelineData.fromWeekly(week(const []).copyToday(null)), isNull);
  });

  testWidgets('오늘 타임라인: 줄 경계 나눔·겹친 목표 이름 생략·지금 선 위치·크기 (TC-HW-18)', (tester) async {
    final t = TodayTimelineData.fromWeekly(week([
      blk(2, f(15), f(17), '회의'), // 16시 경계에 걸침
      blk(2, f(9), f(10), '보고서'),
      blk(2, f(9), f(11), '계획', plan: true), // 기록과 겹침 → 이름 없음
      blk(2, f(20), f(21), '운동', plan: true), // 겹침 없음 → 이름
      blk(2, f(7), f(7, 30), '산책', type: CategoryType.neutral), // 30분 = 11px → 1줄
      blk(3, f(9), f(10), '내일'),
    ]))!;
    expect(t.blocks.map((b) => b.label), isNot(contains('내일')));
    await tester.pumpWidget(Center(child: TodayTimelineImage(data: t)));
    expect(find.text('회의'), findsNWidgets(2));
    expect(find.text('보고서'), findsOneWidget);
    expect(find.text('계획'), findsNothing);
    expect(find.text('운동'), findsOneWidget);
    expect(find.text('산책'), findsOneWidget);
    // 지금 13:30 → 왼쪽 줄, 본문 48 + 9.5h × 22
    final nowTop = tester.getTopLeft(find.byKey(const ValueKey('timeline-now'))).dy - tester.getTopLeft(find.byType(TodayTimelineImage)).dy;
    expect(nowTop, closeTo(48 + 9.5 * 22, 0.5));
    // 세로로 긴 칸: 크기·위치 비례
    final size = widgetSizeFor(1.5);
    await tester.pumpWidget(Center(child: TodayTimelineImage(data: t, size: size)));
    expect(tester.getSize(find.byType(TodayTimelineImage)), const Size(320, 480));
    final top2 = tester.getTopLeft(find.byKey(const ValueKey('timeline-now'))).dy - tester.getTopLeft(find.byType(TodayTimelineImage)).dy;
    expect(top2, closeTo((48 + 9.5 * 22) * 1.5, 0.5));
  });

  testWidgets('주간 위젯 블록 이름: 1시간 이상만, 겹친 목표 생략 (TC-HW-20)', (tester) async {
    await tester.pumpWidget(Center(
      child: WeeklyWidgetImage(
        data: week([
          blk(1, f(9), f(11), '보고서'),
          blk(1, f(9), f(10), '목표', plan: true), // 기록과 겹침
          blk(4, f(9), f(11), '독서', plan: true), // 겹침 없는 2h 목표
          blk(2, f(14), f(14, 30), '짧은'), // 30분
        ]),
      ),
    ));
    expect(find.text('보고서'), findsOneWidget);
    expect(find.text('독서'), findsOneWidget);
    expect(find.text('목표'), findsNothing);
    expect(find.text('짧은'), findsNothing);
  });
}

extension on WeeklyWidgetData {
  WeeklyWidgetData copyToday(int? i) => WeeklyWidgetData(
        title: title,
        focus: focus,
        rate: rate,
        dates: dates,
        blocks: blocks,
        focusMinutes: focusMinutes,
        wasteMinutes: wasteMinutes,
        todayIndex: i,
        nowFraction: null,
        dayStartHour: dayStartHour,
      );
}
