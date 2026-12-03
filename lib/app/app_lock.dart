import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../services/app_auth.dart';
import 'theme/app_colors.dart';
import 'theme/app_text.dart';
import 'widgets/common.dart';

/// 이만큼 이상 나가 있다 돌아오면 다시 잠근다 (설계 18 2절).
const appLockAfter = Duration(seconds: 60);

/// 앱 잠금 막 (설계 18): navigator 위에서 다이어리 전체(페이지·시트·창)를 덮는다.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> with WidgetsBindingObserver {
  /// null = 설정을 아직 못 읽음.
  bool? _locked;
  DateTime? _hiddenAt;
  bool _prompting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final now = ref.read(clockProvider)();
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        // 우리 인증 창(기기 PIN 화면)으로 나간 것은 세지 않는다
        if (!appAuthInProgress) _hiddenAt ??= now;
      case AppLifecycleState.resumed:
        final at = _hiddenAt;
        _hiddenAt = null;
        final on = ref.read(settingsProvider).value?.appLock ?? false;
        if (on && _locked == false && at != null && now.difference(at) >= appLockAfter) _lock();
      default:
        break;
    }
  }

  void _lock() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _locked = true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    if (_prompting || _locked != true) return;
    _prompting = true;
    try {
      final auth = ref.read(authenticatorProvider);
      if (!await auth.isSupported()) {
        // 기기 잠금을 없앤 경우: 영영 못 들어가지 않게 앱 잠금을 끈다
        await ref.read(settingsRepoProvider).setAppLock(false);
        if (!mounted) return;
        setState(() => _locked = false);
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
          content: Text('기기 잠금이 없어 앱 잠금을 껐어요'),
          behavior: SnackBarBehavior.floating,
        ));
        return;
      }
      final ok = await guardedAuth(auth, '하루칸을 열려면 확인해 주세요');
      if (ok && mounted) setState(() => _locked = false);
    } finally {
      _prompting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider).value;
    if (s != null) {
      if (_locked == null) {
        // 앱 시작: 켜져 있으면 잠그고 인증 창을 한 번 자동으로
        _locked = s.appLock;
        if (s.appLock) WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
      } else if (!s.appLock && _locked == true) {
        _locked = false;
      }
    }
    final locked = _locked ?? false;
    return Stack(
      children: [
        ExcludeSemantics(excluding: locked, child: TickerMode(enabled: !locked, child: widget.child)),
        if (locked) Positioned.fill(child: LockScreen(onUnlock: _unlock)),
      ],
    );
  }
}

/// 잠금 화면 (설계 18 3절, 종이 잉크).
class LockScreen extends StatelessWidget {
  const LockScreen({super.key, required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) => Scaffold(
        key: const ValueKey('lock-screen'),
        backgroundColor: AppColors.paper,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline, size: 48, color: AppColors.ink),
                const SizedBox(height: 16),
                Text('하루칸', style: AppText.pageTitle),
                const SizedBox(height: 6),
                Text('잠겨 있어요', style: AppText.label),
                const SizedBox(height: 28),
                PillButton(key: const ValueKey('unlock'), label: '잠금 해제', filled: true, onPressed: onUnlock),
              ],
            ),
          ),
        ),
      );
}

/// 설정 > 화면 > 앱 잠금 켜기·끄기 — 둘 다 인증 후 (설계 18 2절).
Future<void> toggleAppLock(BuildContext context, WidgetRef ref, bool on) async {
  final auth = ref.read(authenticatorProvider);
  final repo = ref.read(settingsRepoProvider);
  if (!await auth.isSupported()) {
    if (on) {
      if (context.mounted) showToast(context, '기기에 화면 잠금(지문·PIN 등)을 먼저 설정해 주세요');
    } else {
      await repo.setAppLock(false);
    }
    return;
  }
  if (await guardedAuth(auth, on ? '앱 잠금을 켜려면 확인해 주세요' : '앱 잠금을 끄려면 확인해 주세요')) await repo.setAppLock(on);
}
