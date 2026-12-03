import 'dart:async';
import 'dart:isolate';
import 'dart:ui' show IsolateNameServer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/time/period.dart';
import '../data/providers.dart';
import '../features/diary/diary_page.dart';
import '../features/diary/diary_state.dart';
import '../features/settings/settings_page.dart';
import '../features/stats/stats_page.dart' show StatsPage, statsJumpProvider;
import '../features/timer/timer_widgets.dart';
import '../services/log.dart';
import '../services/notify_actions.dart';
import '../services/home_widgets.dart';
import '../services/scheduler.dart';
import 'widgets/common.dart';

/// 하단 메뉴 셸: 다이어리 / 통계 / 설정 + 타이머 바 (05-screens-ia 1절, 04-m1-weekly 5.1절).
/// 앱 시작·복귀·날짜가 바뀔 때 목표 자동 확정과 "어제 할 일 가져오기"를 처리한다.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> with WidgetsBindingObserver {
  int _index = 0;
  bool _asking = false;
  ReceivePort? _port;
  StreamSubscription<Object?>? _portSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 알림 버튼(백그라운드 isolate)이 DB를 바꾸면 화면 스트림을 다시 읽고 재예약 (06-m3 2절).
    _port = registerDbChangedPort();
    _portSub = _port!.listen((_) {
      if (!mounted) return;
      final db = ref.read(databaseProvider);
      db.markTablesUpdated(db.allTables);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(schedulerProvider).start();
      ref.read(widgetUpdaterProvider)
        ..start()
        ..refresh();
      _dailyChores();
      _openRoute(ref.read(notifyRouteProvider));
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _portSub?.cancel();
    _port?.close();
    IsolateNameServer.removePortNameMapping(dbChangedPortName);
    super.dispose();
  }

  /// 알림을 눌러 온 경우 그 페이지로 (06-m3 4.2절).
  void _openRoute(String? payload) {
    if (payload == null || !mounted) return;
    ref.read(notifyRouteProvider.notifier).clear();
    Navigator.of(context).popUntil((r) => r.isFirst);
    setState(() => _index = 0);
    final nav = ref.read(diaryNavProvider.notifier);
    if (payload == 'timer-switch') {
      showTimerStartSheet(context);
      return;
    }
    final r = routeOf(payload);
    if (r == null) return;
    final DateTime date = r.date ?? ref.read(todayProvider);
    switch (r.page) {
      case 'weekly':
        nav.selectDay(date, tab: DiaryTab.weekly);
      case 'daily_fb':
        nav.selectDay(date, tab: DiaryTab.daily);
      case 'tracker':
        nav.selectDay(date, tab: DiaryTab.tracker);
      case 'weekly_fb':
        nav.selectDay(date, tab: DiaryTab.feedback);
      case 'focus_board':
        nav.openMonth(date, tab: MonthTab.board);
      case 'monthly_focus':
        nav.openMonth(date, tab: MonthTab.focus);
      case 'calendar':
        nav.openMonth(date, tab: MonthTab.calendar);
      case 'challenges':
        nav.openMonth(date, tab: MonthTab.challenges);
      case 'monthly_fb':
        nav.openMonth(date, tab: MonthTab.feedback);
      default:
        if (r.date == null) {
          nav.goToday();
        } else {
          nav.selectDay(date, tab: DiaryTab.today);
        }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(minuteTickProvider.notifier).refresh();
      _dailyChores();
      ref.read(widgetUpdaterProvider).schedule();
    }
  }

  Future<void> _dailyChores() async {
    // 앱 복귀와 날짜 변경이 겹쳐도 한 번만 (5.17절).
    if (!mounted || _asking) return;
    _asking = true;
    try {
      await _runChores();
    } finally {
      _asking = false;
    }
  }

  Future<void> _runChores() async {
    final today = ref.read(todayProvider);
    final prefs = ref.read(prefsProvider);
    await ref.read(blockRepoProvider).runAutoConfirm(
          today: today,
          dayStartHour: prefs.dayStartHour,
          now: ref.read(clockProvider)().millisecondsSinceEpoch,
        );
    if (!mounted) return;
    await _refreshNotifications();
    if (!mounted) return;
    final todos = ref.read(todoRepoProvider);
    final items = await todos.promptCandidates(today);
    if (items.isEmpty || !mounted) return;
    final yes = await confirm(context, title: '어제 못 한 할 일 ${items.length}개를 오늘로 가져올까요?', ok: '가져오기', cancel: '괜찮아요');
    if (yes) await todos.carryAllFrom(addDays(today, -1));
    await todos.markPrompted(today);
  }

  /// 기본 알림(한 번) + 재예약.
  Future<void> _refreshNotifications() async {
    try {
      await ref.read(reminderRepoProvider).seedDefaults();
      await ref.read(schedulerProvider).reschedule();
    } catch (e) {
      logFailure('알림 준비 실패', e);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(todayProvider, (prev, next) {
      if (prev != null && prev != next) {
        _dailyChores();
        ref.read(widgetUpdaterProvider).schedule();
      }
    });
    ref.listen(notifyRouteProvider, (_, payload) => _openRoute(payload));
    // 통계에서 카드·막대를 누르면 다이어리로 (08-m5 4절)
    ref.listen(statsJumpProvider, (_, _) => setState(() => _index = 0));
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [DiaryPage(), StatsPage(), SettingsPage()],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const TimerBar(),
          NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) {
              // 다이어리를 다시 누르면 오늘 보기로.
              if (i == 0 && _index == 0) ref.read(diaryNavProvider.notifier).goToday();
              setState(() => _index = i);
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: '다이어리'),
              NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: '통계'),
              NavigationDestination(icon: Icon(Icons.settings_outlined), label: '설정'),
            ],
          ),
        ],
      ),
    );
  }
}
