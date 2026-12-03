import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text.dart';
import '../../app/widgets/common.dart';
import '../../services/sync/google_auth.dart';
import '../../services/sync/sync_service.dart';

String _when(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  String two(int v) => v.toString().padLeft(2, '0');
  return '${d.month}/${d.day} ${two(d.hour)}:${two(d.minute)}';
}

void _report(BuildContext context, SyncOutcome out) {
  if (!context.mounted) return;
  if (out.ok) {
    showToast(context, out.received == 0 ? '동기화했어요' : '동기화했어요 (받은 변경 ${out.received}개)');
  } else if (out.error != null) {
    showToast(context, '동기화하지 못했어요: 인터넷 연결과 구글 계정을 확인해 주세요');
  }
}

/// 설정 > 데이터 > 기기 간 동기화 (설계 20 3.6절, F-S05).
class SyncSection extends ConsumerWidget {
  const SyncSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(syncProvider);
    final c = ref.read(syncProvider.notifier);
    if (!s.configured) {
      return ListTile(
        key: const ValueKey('sync-unconfigured'),
        contentPadding: EdgeInsets.zero,
        title: Text('기기 간 동기화', style: AppText.body),
        subtitle: Text('동기화 준비 안 됨 — 구글 로그인 설정(개발)이 필요해요', style: AppText.label),
      );
    }
    if (!s.connected) {
      return ListTile(
        key: const ValueKey('sync-connect'),
        contentPadding: EdgeInsets.zero,
        title: Text('기기 간 동기화', style: AppText.body),
        subtitle: Text('구글 드라이브의 앱 전용 폴더에 저장해요. 다른 사람·앱은 볼 수 없어요', style: AppText.label),
        trailing: Text('구글 계정 연결', style: AppText.body.copyWith(color: AppColors.pen, fontWeight: FontWeight.w600)),
        onTap: () async {
          try {
            final out = await c.connect();
            if (context.mounted) _report(context, out);
          } catch (e) {
            if (context.mounted) await showConnectError(context, e);
          }
        },
      );
    }
    return Column(
      key: const ValueKey('sync-connected'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('기기 간 동기화 · ${s.email}', style: AppText.body),
          subtitle: Text(
            s.running ? '동기화하는 중…' : (s.lastSyncAt == null ? '아직 동기화하지 않았어요' : '마지막 동기화 ${_when(s.lastSyncAt!)}'),
            style: AppText.label,
          ),
          trailing: TextButton(
            key: const ValueKey('sync-now'),
            onPressed: s.running
                ? null
                : () async {
                    final out = await c.syncNow();
                    if (context.mounted) _report(context, out);
                  },
            child: const Text('지금 동기화'),
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              key: const ValueKey('sync-disconnect'),
              onPressed: () async {
                final ok = await confirm(context, title: '연결을 끊을까요?', message: '드라이브의 데이터와 이 기기 데이터는 그대로 남아요.', ok: '끊기');
                if (ok) await c.disconnect();
              },
              child: const Text('연결 끊기'),
            ),
            TextButton(
              key: const ValueKey('sync-clear'),
              onPressed: () async {
                final ok = await confirm(context,
                    title: '드라이브 데이터를 지울까요?', message: '드라이브에 올린 동기화 파일을 모두 지워요. 이 기기 데이터는 그대로예요.', ok: '지우기');
                if (!ok) return;
                final done = await c.clearRemote();
                if (context.mounted) showToast(context, done ? '드라이브 데이터를 지웠어요' : '지우지 못했어요');
              },
              child: Text('드라이브 데이터 지우기', style: TextStyle(color: AppColors.red)),
            ),
          ],
        ),
      ],
    );
  }
}

/// 앱 시작·복귀 때 자동 동기화, 백그라운드로 갈 때 바뀐 것 올리기 (설계 20 1절).
class SyncLifecycle extends ConsumerStatefulWidget {
  const SyncLifecycle({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SyncLifecycle> createState() => _SyncLifecycleState();
}

class _SyncLifecycleState extends ConsumerState<SyncLifecycle> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(syncProvider.notifier).autoSync());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = ref.read(syncProvider.notifier);
    if (state == AppLifecycleState.resumed) c.autoSync();
    if (state == AppLifecycleState.paused) c.syncIfChanged();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// 연결 실패 창: 원인 안내 + 오류 코드(길게 눌러 복사) (설계 20 3.6절, TC-SY-15).
Future<void> showConnectError(BuildContext context, Object error) {
  final d = describeConnectError(error);
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const ValueKey('sync-error'),
      title: const Text('구글 계정을 연결하지 못했어요'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(d.hint, style: AppText.body),
          const SizedBox(height: 12),
          Text('오류 코드', style: AppText.label),
          const SizedBox(height: 2),
          SelectableText(d.code, key: const ValueKey('sync-error-code'), style: AppText.label.copyWith(color: AppColors.ink)),
        ],
      ),
      actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('확인'))],
    ),
  );
}
