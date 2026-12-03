import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_lock.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text.dart';
import '../../app/widgets/common.dart';
import '../../core/format.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../../services/data_actions.dart';
import '../categories/categories_page.dart';
import '../notifications/notifications_page.dart';
import 'privacy_page.dart';
import 'sync_section.dart';

String weekdayLabel(int weekday) => '${weekdayNames[weekday - 1]}요일';

String gridLabel(int minutes) => minutes == 60 ? '1시간' : '$minutes분';

Future<int?> _pickFrom(BuildContext context, String title, List<(String, int)> options, int current) =>
    showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(title, style: AppText.sheetTitle.copyWith(fontSize: 18)),
        children: [
          SizedBox(
            height: options.length > 8 ? 360 : null,
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final o in options)
                  ListTile(
                    title: Text(o.$1, style: AppText.body),
                    trailing: o.$2 == current ? Icon(Icons.check, color: AppColors.pen) : null,
                    onTap: () => Navigator.of(ctx).pop(o.$2),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

Future<int?> pickDayStartHour(BuildContext context, int current) =>
    _pickFrom(context, '하루 시작 시각', [for (var h = 0; h < 24; h++) ('${h.toString().padLeft(2, '0')}:00', h)], current);

Future<int?> pickWeekStart(BuildContext context, int current) =>
    _pickFrom(context, '주 시작 요일', [for (var d = 1; d <= 7; d++) (weekdayLabel(d), d)], current);

Future<int?> pickGrid(BuildContext context, int current) =>
    _pickFrom(context, '기록 단위', [for (final m in const [60, 30, 10]) (gridLabel(m), m)], current);

/// 설정 한 줄: 제목 + 현재 값.
class SettingTile extends StatelessWidget {
  const SettingTile({super.key, required this.title, this.value, this.onTap});

  final String title;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(title, style: AppText.body),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (value != null) Text(value!, style: AppText.body.copyWith(color: AppColors.sub)),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, color: AppColors.sub),
          ],
        ),
        onTap: onTap,
      );
}

/// S-13 설정 (M1 부분, 04-m1-weekly 5.11절).
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider).value;
    final repo = ref.read(settingsRepoProvider);
    if (s == null) return const SizedBox.shrink();

    Future<void> changeBoundary(AppSettingsCompanion values) async {
      final ok = await confirm(context, title: '바꿀까요?', message: '기존 기록의 날짜 묶음이 바뀌어요.', ok: '바꾸기');
      if (ok) await repo.update(values);
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          Text('설정', style: AppText.pageTitle),
          // 설계 12: 화면 모드
          const FieldLabel('화면'),
          ThemeModePicker(value: s.themeMode, onChanged: repo.setThemeMode),
          // 설계 18: 앱 잠금
          SwitchListTile(
            key: const ValueKey('app-lock'),
            contentPadding: EdgeInsets.zero,
            title: Text('앱 잠금', style: AppText.body),
            subtitle: Text('앱을 열 때 지문·얼굴이나 기기 잠금으로 확인해요', style: AppText.label),
            value: s.appLock,
            onChanged: (v) => toggleAppLock(context, ref, v),
          ),
          const FieldLabel('관리'),
          SettingTile(
            title: '카테고리 관리',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CategoriesPage())),
          ),
          SettingTile(
            title: '알림',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsPage())),
          ),
          const FieldLabel('다이어리'),
          SettingTile(
            title: '하루 시작 시각',
            value: '${s.dayStartHour.toString().padLeft(2, '0')}:00',
            onTap: () async {
              final v = await pickDayStartHour(context, s.dayStartHour);
              if (v != null && v != s.dayStartHour && context.mounted) await changeBoundary(AppSettingsCompanion(dayStartHour: Value(v)));
            },
          ),
          SettingTile(
            title: '주 시작 요일',
            value: weekdayLabel(s.weekStart),
            onTap: () async {
              final v = await pickWeekStart(context, s.weekStart);
              if (v != null && v != s.weekStart && context.mounted) await changeBoundary(AppSettingsCompanion(weekStart: Value(v)));
            },
          ),
          SettingTile(
            title: '기록 단위',
            value: gridLabel(s.gridMinutes),
            onTap: () async {
              final v = await pickGrid(context, s.gridMinutes);
              if (v != null) await repo.update(AppSettingsCompanion(gridMinutes: Value(v)));
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('목표 자동 확정', style: AppText.body),
            subtitle: Text('확인 안 한 목표는 다음 날 ${s.dayStartHour.toString().padLeft(2, '0')}:00에 기록으로 옮겨요', style: AppText.label),
            value: s.autoConfirmPlan,
            onChanged: (v) => repo.update(AppSettingsCompanion(autoConfirmPlan: Value(v))),
          ),
          SettingTile(
            title: '타이머 장시간 경고',
            value: formatDurationKo(s.longTimerMinutes),
            onTap: () async {
              final v = await _pickFrom(context, '타이머 장시간 경고', [for (final h in const [1, 2, 3, 4, 6, 8]) ('$h시간', h * 60)], s.longTimerMinutes);
              if (v != null) await repo.update(AppSettingsCompanion(longTimerMinutes: Value(v)));
            },
          ),
          const FieldLabel('데이터'),
          // 설계 20: 기기 간 동기화 (F-S05)
          const SyncSection(),
          SettingTile(title: '백업 파일 만들기', onTap: () => exportBackup(context, ref)),
          SettingTile(title: '백업에서 복원', onTap: () => restoreBackup(context, ref)),
          SettingTile(title: 'CSV 내보내기', onTap: () => exportCsv(context, ref)),
          const FieldLabel('앱 정보'),
          SettingTile(
            key: const ValueKey('privacy-policy'),
            title: '개인정보처리방침',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacyPage())),
          ),
          SettingTile(title: '오픈소스 라이선스', onTap: () => showLicensePage(context: context, applicationName: '하루칸 - 타임트래커 다이어리')),
        ],
      ),
    );
  }
}

/// [시스템 따라 / 밝게 / 어둡게] (설계 12, 시안 v3.3 "설정 > 화면").
class ThemeModePicker extends StatelessWidget {
  const ThemeModePicker({super.key, required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  static const options = [('system', '시스템 따라'), ('light', '밝게'), ('dark', '어둡게')];

  @override
  Widget build(BuildContext context) => Row(
        children: [
          for (final (key, label) in options) ...[
            if (key != 'system') const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                selected: value == key,
                button: true,
                child: GestureDetector(
                  key: ValueKey('theme-$key'),
                  onTap: () => onChanged(key),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(0, 10, 0, 8),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: value == key ? AppColors.pen : AppColors.rule, width: value == key ? 2 : 1),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 44,
                          height: 30,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.rule),
                            color: key == 'dark' ? AppPalette.dark.paper : AppPalette.light.paper,
                            gradient: key == 'system'
                                ? LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    stops: const [.5, .5],
                                    colors: [AppPalette.light.paper, AppPalette.dark.paper],
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(label, style: AppText.body.copyWith(fontSize: 13, fontWeight: value == key ? FontWeight.w600 : FontWeight.w400)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      );
}
