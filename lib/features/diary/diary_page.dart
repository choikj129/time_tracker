import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text.dart';
import '../../app/widgets/common.dart';
import '../../core/format.dart';
import '../../core/month.dart';
import '../../core/time/day_boundary.dart';
import '../../core/time/period.dart';
import '../../core/time/week_of_month.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../data/repos/daily_feedback_repo.dart';
import 'daily_feedback/daily_feedback_page.dart';
import '../../core/notify/rules.dart';
import '../notifications/reminder_sheet.dart';
import 'diary_state.dart';
import 'monthly/calendar_page.dart';
import 'monthly/challenges_page.dart';
import 'monthly/focus_board_page.dart';
import 'monthly/month_state.dart';
import 'monthly/monthly_feedback_page.dart';
import 'monthly/monthly_focus_page.dart';
import 'today/today_page.dart';
import 'tracker/tracker_page.dart';
import 'weekly/weekly_page.dart';
import 'weekly_feedback/weekly_feedback_page.dart';
import 'widgets/feedback_form.dart' show isFeedbackDone;

/// 다이어리 셸: [주간|월간] + 기간 헤더 + 페이지 탭 + 좌우 스와이프 (04-m1-weekly 5.1절, 05-m2-monthly 2.1절).
class DiaryPage extends ConsumerStatefulWidget {
  const DiaryPage({super.key});

  @override
  ConsumerState<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends ConsumerState<DiaryPage> {
  late final PageController _pages;
  late final PageController _monthPages;
  bool _wasMonthly = false;

  @override
  void initState() {
    super.initState();
    final nav = ref.read(diaryNavProvider);
    _pages = PageController(initialPage: nav.tab.index);
    _monthPages = PageController(initialPage: nav.monthTab.index);
  }

  @override
  void dispose() {
    _pages.dispose();
    _monthPages.dispose();
    super.dispose();
  }

  void _follow(PageController c, int index) {
    // 페이지를 넘기면 입력 커서를 놓는다 — 돌아왔을 때 키보드가 저절로 뜨지 않게(04-m1 5.18절). 자동 저장 칸은 이때 저장된다.
    FocusManager.instance.primaryFocus?.unfocus();
    if (c.hasClients && c.page?.round() != index) {
      c.animateToPage(index, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(diaryNavProvider.select((s) => s.tab), (_, tab) => _follow(_pages, tab.index));
    ref.listen(diaryNavProvider.select((s) => s.monthTab), (_, tab) => _follow(_monthPages, tab.index));
    final nav = ref.watch(diaryNavProvider);
    final monthly = nav.mode == DiaryMode.monthly;
    final notifier = ref.read(diaryNavProvider.notifier);
    final mk = ref.watch(viewMonthKeyProvider);
    final weekStart = ref.watch(viewWeekStartProvider);
    final weekKey = ref.watch(viewWeekKeyProvider);
    final prefs = ref.watch(prefsProvider);
    final title = monthly
        ? monthTitle(mk)
        : (nav.tab == DiaryTab.today ? formatDateLong(nav.day) : weekTitle(weekStart, prefs.weekStart));
    final sub = monthly
        ? '${weeksOfMonth(mk ~/ 100, mk % 100, weekStart: prefs.weekStart).length}주 · 월간 페이지'
        : (nav.tab == DiaryTab.today ? weekTitle(weekStart, prefs.weekStart) : weekRangeLabel(weekStart));
    final done = monthly ? const <DiaryTab>{} : _doneTabs(weekKey, weekStart);
    final monthDone = monthly && isFeedbackDone(ref.watch(monthFeedbackProvider(mk)).value);
    final labels = monthly ? monthTabLabels : diaryTabLabels;
    WidgetsBinding.instance.addPostFrameCallback((_) => _wasMonthly = monthly);
    if (monthly && !_wasMonthly) {
      // 월간 PageView는 전환할 때마다 새로 붙으므로, 처음 들어올 때만 보던 월간 탭으로 맞춘다.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final i = ref.read(diaryNavProvider).monthTab.index;
        if (_monthPages.hasClients && _monthPages.page?.round() != i) _monthPages.jumpToPage(i);
      });
    }
    final selectedIndex = monthly ? nav.monthTab.index : nav.tab.index;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Row(
              children: [
                for (final mode in DiaryMode.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => notifier.setMode(mode),
                      child: Highlighted(
                        on: nav.mode == mode,
                        child: Text(
                          mode == DiaryMode.weekly ? '주간' : '월간',
                          style: AppText.label.copyWith(
                            fontSize: 13,
                            color: nav.mode == mode ? AppColors.ink : AppColors.sub,
                            fontWeight: nav.mode == mode ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                const Spacer(),
                // 페이지 🔔 (F-N07, 06-m3 5절): 켜진 알림이 있으면 점
                Builder(builder: (context) {
                  final page = monthly ? monthPageKeys[nav.monthTab.index] : weekPageKeys[nav.tab.index];
                  final types = pageReminderTypes[page] ?? const <String>[];
                  final on = (ref.watch(remindersProvider).value ?? const []).any((r) => r.targetId == null && r.enabled && types.contains(r.type));
                  return IconButton(
                    key: const Key('pageBell'),
                    tooltip: '이 페이지 알림',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => showPageReminders(context, ref, page),
                    icon: Badge(isLabelVisible: on, smallSize: 6, backgroundColor: AppColors.red, child: Icon(Icons.notifications_none_rounded, color: AppColors.ink)),
                  );
                }),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 2, 8, 0),
            child: Row(
              children: [
                IconButton(
                  tooltip: monthly ? '이전 달' : '이전 주',
                  onPressed: () => monthly ? notifier.shiftMonth(-1) : notifier.shiftWeek(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: GestureDetector(
                    key: const Key('periodHeader'),
                    onTap: () => showCalendarSheet(context),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(title, style: AppText.pageTitle, overflow: TextOverflow.ellipsis),
                            ),
                            Icon(Icons.arrow_drop_down, color: AppColors.sub),
                          ],
                        ),
                        Text(sub, style: AppText.label),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: monthly ? '다음 달' : '다음 주',
                  onPressed: () => monthly ? notifier.shiftMonth(1) : notifier.shiftWeek(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                for (var t = 0; t < labels.length; t++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => monthly ? notifier.setMonthTab(MonthTab.values[t]) : notifier.setTab(DiaryTab.values[t]),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Highlighted(
                              on: selectedIndex == t,
                              child: Text(
                                labels[t] +
                                    ((!monthly && done.contains(DiaryTab.values[t])) || (monthly && monthDone && t == MonthTab.feedback.index) ? ' ✓' : ''),
                                style: AppText.body.copyWith(
                                  // 월간 탭 이름은 길어서 한 크기로 줄인다 (탭마다 다르게 줄지 않게).
                                  fontSize: monthly ? 12 : null,
                                  fontWeight: selectedIndex == t ? FontWeight.w700 : FontWeight.w400,
                                  color: selectedIndex == t ? AppColors.ink : AppColors.sub,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.rule),
          Expanded(
            child: IndexedStack(
              index: monthly ? 1 : 0,
              children: [
                PageView(
                  controller: _pages,
                  onPageChanged: (i) {
                    if (ref.read(diaryNavProvider).tab.index != i) notifier.setTab(DiaryTab.values[i]);
                  },
                  children: const [TodayPage(), WeeklyPage(), DailyFeedbackPage(), TrackerPage(), WeeklyFeedbackPage()],
                ),
                if (monthly)
                  PageView(
                    controller: _monthPages,
                    onPageChanged: (i) {
                      if (ref.read(diaryNavProvider).monthTab.index != i) notifier.setMonthTab(MonthTab.values[i]);
                    },
                    children: const [FocusBoardPage(), MonthlyFocusPage(), CalendarPage(), ChallengesPage(), MonthlyFeedbackPage()],
                  )
                else
                  const SizedBox.shrink(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 작성 완료 탭 (5.1절): Daily = 오늘까지 모든 날, Tracker = 느낀 점·다음 주 적용, Feedback = Q1~Q3.
  Set<DiaryTab> _doneTabs(int weekKey, DateTime weekStart) {
    final today = ref.watch(todayProvider);
    final dailies = ref.watch(weekDailyFeedbacksProvider(weekKey)).value ?? const <DailyFeedback>[];
    final review = ref.watch(weekReviewProvider(weekKey)).value;
    final fb = ref.watch(weekFeedbackProvider(weekKey)).value;
    final written = {
      for (final d in dailies)
        if (isDailyWritten(d)) d.dateKey,
    };
    final pastDays = weekDates(weekStart).where((d) => !d.isAfter(today)).toList();
    return {
      if (pastDays.isNotEmpty && pastDays.every((d) => written.contains(dateKeyOf(d)))) DiaryTab.daily,
      if ((review?.focusNote ?? '').trim().isNotEmpty && (review?.nextWeekApply ?? '').trim().isNotEmpty) DiaryTab.tracker,
      if (isWeeklyFeedbackDone(fb)) DiaryTab.feedback,
    };
  }
}

/// 탭 → 알림 페이지 이름 (06-m3 5절).
const weekPageKeys = ['today', 'weekly', 'daily_fb', 'tracker', 'weekly_fb'];
const monthPageKeys = ['focus_board', 'monthly_focus', 'calendar', 'challenges', 'monthly_fb'];

/// P-01 월/주 이동 캘린더.
Future<void> showCalendarSheet(BuildContext context) => showAppSheet<void>(context, (_) => const _CalendarSheet());

class _CalendarSheet extends ConsumerStatefulWidget {
  const _CalendarSheet();

  @override
  ConsumerState<_CalendarSheet> createState() => _CalendarSheetState();
}

class _CalendarSheetState extends ConsumerState<_CalendarSheet> {
  late DateTime _month = () {
    final nav = ref.read(diaryNavProvider);
    if (nav.mode == DiaryMode.monthly && nav.month != null) return nav.month!;
    final d = nav.day;
    final w = weekOfMonth(d, weekStart: ref.read(prefsProvider).weekStart);
    return DateTime(w.year, w.month);
  }();
  Set<int> _doneWeeks = const {};

  @override
  void initState() {
    super.initState();
    _loadDone();
  }

  Future<void> _loadDone() async {
    final keys = await ref.read(weekRepoProvider).doneWeekKeys();
    if (mounted) setState(() => _doneWeeks = keys);
  }

  /// 이 달에 속한 주(목요일 규칙)의 시작일들.
  List<DateTime> _weeks(int weekStartDay) => weeksOfMonth(_month.year, _month.month, weekStart: weekStartDay);

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(prefsProvider);
    final today = ref.watch(todayProvider);
    final nav = Navigator.of(context);
    final notifier = ref.read(diaryNavProvider.notifier);
    final weeks = _weeks(prefs.weekStart);
    final headerDays = weekDates(weeks.first);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text('${_month.year}년 ${_month.month}월', textAlign: TextAlign.center, style: AppText.sheetTitle),
            ),
            IconButton(
              onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const SizedBox(width: 48),
            for (final d in headerDays)
              Expanded(
                child: Text(weekdayNames[d.weekday - 1], textAlign: TextAlign.center, style: AppText.label),
              ),
          ],
        ),
        for (var i = 0; i < weeks.length; i++)
          Row(
            children: [
              SizedBox(
                width: 48,
                child: TextButton(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 40)),
                  onPressed: () {
                    notifier.selectDay(weeks[i], tab: DiaryTab.weekly);
                    nav.pop();
                  },
                  child: Text(
                    '${i + 1}주${_doneWeeks.contains(dateKeyOf(weeks[i])) ? '✓' : ''}',
                    style: AppText.label.copyWith(color: AppColors.pen, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              for (final d in weekDates(weeks[i]))
                Expanded(
                  child: InkWell(
                    onTap: () {
                      notifier.selectDay(d, tab: DiaryTab.today);
                      nav.pop();
                    },
                    child: Container(
                      height: 40,
                      alignment: Alignment.center,
                      decoration: d == today ? BoxDecoration(color: AppColors.pen, shape: BoxShape.circle) : null,
                      child: Text(
                        '${d.day}',
                        style: AppText.body.copyWith(
                          color: d == today ? AppColors.onPen : (d.month == _month.month ? AppColors.ink : AppColors.sub),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        const SizedBox(height: 8),
        Text('주차는 목요일이 속한 달 기준이에요.', style: AppText.label),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () {
              notifier.openMonth(_month);
              nav.pop();
            },
            child: Text('${_month.month}월 월간 페이지 열기'),
          ),
        ),
        SheetActions(
          primary: '오늘로',
          onPrimary: () {
            notifier.goToday();
            nav.pop();
          },
        ),
      ],
    );
  }
}
