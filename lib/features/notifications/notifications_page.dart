import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text.dart';
import '../../app/widgets/common.dart';
import '../../core/notify/rules.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../services/notifier.dart';
import '../../services/scheduler.dart';
import 'reminder_sheet.dart';

/// S-12 알림 모아보기 (F-N08, F-N06, 06-m3 5절).
class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> with WidgetsBindingObserver {
  bool? _allowed;
  bool? _exact;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
    ref.read(reminderRepoProvider).seedDefaults();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// 권한 화면에서 돌아오면 다시 확인 (4.3절).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _check();
      ref.read(schedulerProvider).schedule();
    }
  }

  Future<void> _check() async {
    final n = ref.read(notifierProvider);
    final a = await n.notificationsAllowed();
    final e = await n.canScheduleExact();
    if (!mounted) return;
    setState(() {
      _allowed = a;
      _exact = e;
    });
  }

  Future<void> _setDnd(AppSetting s) async {
    final choice = await askChoice<String>(context, title: '방해 금지', message: '이 시간에는 일정 알림만 보내고 나머지는 끝나는 시각으로 미뤄요.', choices: [('끄기', 'off'), ('시간 정하기', 'set')]);
    if (choice == null || !mounted) return;
    final repo = ref.read(settingsRepoProvider);
    if (choice == 'off') {
      await repo.update(const AppSettingsCompanion(dndStartMinute: Value(null), dndEndMinute: Value(null)));
    } else {
      final st = await showTimePicker(context: context, initialTime: TimeOfDay(hour: (s.dndStartMinute ?? 1380) ~/ 60, minute: (s.dndStartMinute ?? 1380) % 60), helpText: '시작');
      if (st == null || !mounted) return;
      final en = await showTimePicker(context: context, initialTime: TimeOfDay(hour: (s.dndEndMinute ?? 420) ~/ 60, minute: (s.dndEndMinute ?? 420) % 60), helpText: '끝');
      if (en == null) return;
      await repo.update(AppSettingsCompanion(dndStartMinute: Value(st.hour * 60 + st.minute), dndEndMinute: Value(en.hour * 60 + en.minute)));
    }
    ref.read(schedulerProvider).schedule();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider).value;
    final all = ref.watch(remindersProvider).value ?? const <Reminder>[];
    final repeating = all.where((r) => r.targetId == null).toList();
    final targets = all.where((r) => r.targetId != null).toList();
    int count(String t) => targets.where((r) => r.type == t && r.enabled).length;
    final repo = ref.read(reminderRepoProvider);

    return Scaffold(
      appBar: AppBar(title: Text('알림', style: AppText.pageTitle), backgroundColor: AppColors.paper, surfaceTintColor: Colors.transparent),
      body: s == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
              children: [
                SwitchListTile(
                  key: const Key('notificationsOn'),
                  contentPadding: EdgeInsets.zero,
                  title: Text('알림 받기', style: AppText.body),
                  subtitle: Text('끄면 타이머 상시 알림 외에는 보내지 않아요', style: AppText.label),
                  value: s.notificationsOn,
                  onChanged: (v) async {
                    await ref.read(settingsRepoProvider).update(AppSettingsCompanion(notificationsOn: Value(v)));
                    ref.read(schedulerProvider).schedule();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('방해 금지', style: AppText.body),
                  trailing: Text(
                    s.dndStartMinute == null || s.dndEndMinute == null ? '끔' : '${formatHm(s.dndStartMinute!)} ~ ${formatHm(s.dndEndMinute!)}',
                    style: AppText.body.copyWith(color: AppColors.sub),
                  ),
                  onTap: () => _setDnd(s),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text('알림 권한', style: AppText.body),
                  trailing: Text(_allowed == null ? '확인 중' : (_allowed! ? '허용됨' : '꺼짐'), style: AppText.body.copyWith(color: _allowed == false ? AppColors.red : AppColors.sub)),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text('정확한 시각 알림', style: AppText.body),
                  trailing: Text(_exact == null ? '확인 중' : (_exact! ? '허용됨' : '꺼짐'), style: AppText.body.copyWith(color: _exact == false ? AppColors.red : AppColors.sub)),
                ),
                if (_allowed == false)
                  _Warn(text: '알림 권한이 꺼져 있어요', action: '허용하기', onTap: () async {
                    await ref.read(notifierProvider).requestPermission();
                    _check();
                  }),
                if (_exact == false)
                  _Warn(text: '정확한 시각 알림이 꺼져 있어 알림이 몇 분~1시간 늦을 수 있어요', action: '허용하러 가기', onTap: () => ref.read(notifierProvider).requestExact()),
                const FieldLabel('페이지 알림'),
                for (final r in repeating)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(reminderTitle(r), style: AppText.body.copyWith(color: r.enabled ? AppColors.ink : reminderOffColor)),
                    subtitle: Text(describeRule(r.type, decodeRule(r.rule)), style: AppText.label),
                    trailing: Switch(
                      value: r.enabled,
                      onChanged: (v) async {
                        await repo.update(r.id, enabled: v);
                        ref.read(schedulerProvider).schedule();
                      },
                    ),
                    onTap: () => showReminderSheet(context, r),
                  ),
                TextButton(onPressed: () => showReminderSheet(context, null, newPage: 'today'), child: const Text('+ 사용자 정의 알림')),
                const FieldLabel('항목별 알림'),
                Text('목표 블록 ${count('block')}개 · 일정 ${count('event')}개 · 챌린지 ${count('challenge')}개', style: AppText.body),
                const SizedBox(height: 4),
                Text('목표 블록은 입력 시트의 ⏰, 일정은 Calendar, 챌린지는 제목을 눌러 정해요. 카테고리 기본 알림은 카테고리 편집에서.', style: AppText.label),
              ],
            ),
    );
  }
}

class _Warn extends StatelessWidget {
  const _Warn({required this.text, required this.action, required this.onTap});

  final String text;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: PaperCard(
          color: AppColors.note,
          child: Row(
            children: [
              Expanded(child: Text(text, style: AppText.body)),
              TextButton(onPressed: onTap, child: Text(action)),
            ],
          ),
        ),
      );
}
