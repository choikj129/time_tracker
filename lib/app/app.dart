import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../features/onboarding/onboarding_page.dart';
import '../features/settings/sync_section.dart';
import 'app_lock.dart';
import 'shell.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

/// 화면 모드 + 기기 밝기 → 팔레트 (설계 12).
AppPalette paletteFor(String? mode, Brightness platform) => switch (mode) {
      'dark' => AppPalette.dark,
      'light' => AppPalette.light,
      _ => platform == Brightness.dark ? AppPalette.dark : AppPalette.light,
    };

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  AppPalette? _shown;

  /// 색이 상수가 아니므로 팔레트가 바뀌면 화면 전체를 다시 그린다(상태는 유지).
  void _rebuildAll() {
    void visit(Element e) {
      e.markNeedsBuild();
      e.visitChildren(visit);
    }

    if (mounted) (context as Element).visitChildren(visit);
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(settingsProvider.select((s) => s.value?.themeMode));
    final palette = paletteFor(mode, MediaQuery.platformBrightnessOf(context));
    AppColors.current = palette;
    if (_shown != null && _shown != palette) WidgetsBinding.instance.addPostFrameCallback((_) => _rebuildAll());
    _shown = palette;
    return MaterialApp(
      title: '하루칸',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.of(palette),
      locale: const Locale('ko', 'KR'),
      supportedLocales: const [Locale('ko', 'KR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // 타임테이블(04~03시) 앱이라 시각 선택은 항상 24시간제.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        // 설계 18: 앱 잠금 막은 navigator 위
        child: AppLockGate(child: SyncLifecycle(child: child!)),
      ),
      home: const RootGate(),
    );
  }
}

/// 첫 실행이면 S-00, 아니면 셸.
class RootGate extends ConsumerWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider).value;
    if (s == null) return Scaffold(backgroundColor: AppColors.paper);
    return s.onboarded ? const AppShell() : const OnboardingPage();
  }
}
