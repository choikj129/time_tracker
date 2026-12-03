import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_shape.dart';
import '../../app/theme/app_text.dart';
import '../../app/widgets/common.dart';
import '../../core/blocks/block_info.dart';
import '../../core/category_icons.dart';
import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../categories/category_edit_sheet.dart';
import '../../services/notifier.dart';
import '../../services/sync/sync_service.dart';
import '../settings/settings_page.dart';
import '../settings/sync_section.dart';

/// S-00 첫 실행 설정 (04-m1-weekly 5.10절). M1은 2단계, M3에서 "알림 받기" 추가.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  /// -1 = 이전 기록 불러오기 (설계 20 3.7절, 동기화 준비된 빌드만), 0~2 = 설정 단계.
  late int _step = ref.read(syncProvider).configured ? -1 : 0;
  bool _importing = false;
  final _picked = <CategorySeed>{};
  final _custom = <CategorySeed>[];
  int _dayStart = 4;
  int _weekStart = DateTime.sunday;
  int _grid = 60;
  bool _autoConfirm = true;
  bool _saving = false;

  /// 3단계 "알림 받기" (06-m3 5절): 기본 모두 체크.
  final _alerts = <String>{'write_daily', 'write_weekly', 'goal_month', 'feedback_month'};
  static const _alertLabels = [
    ('write_daily', '매일 밤 일일 피드백', '22:30'),
    ('write_weekly', '주간 피드백 (주 마지막날)', '21:00'),
    ('goal_month', '월간 목표 (1일)', '09:00'),
    ('feedback_month', '월간 피드백 (말일)', '21:00'),
  ];

  List<CategorySeed> get _all => [...onboardingSeeds, ..._custom];

  Future<void> _addCustom(CategoryType type) async {
    final name = await askText(context, title: '${categoryTypeLabels[type]} 카테고리 이름', hint: '예: 토익', maxLength: 20);
    if (name == null || name.trim().isEmpty) return;
    final icons = suggestIcons(name, type);
    final seed = CategorySeed(name.trim(), type, icons.first);
    setState(() {
      _custom.add(seed);
      _picked.add(seed);
    });
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    final now = ref.read(clockProvider)().millisecondsSinceEpoch;
    final ordered = _all.where(_picked.contains).toList();
    await ref.read(categoryRepoProvider).createFromSeeds(ordered, now: now);
    await ref.read(settingsRepoProvider).update(AppSettingsCompanion(
          dayStartHour: Value(_dayStart),
          weekStart: Value(_weekStart),
          gridMinutes: Value(_grid),
          autoConfirmPlan: Value(_autoConfirm),
        ));
    await ref.read(reminderRepoProvider).seedDefaults(enabledTypes: {..._alerts, 'plan_week'});
    if (_alerts.isNotEmpty) {
      try {
        await ref.read(notifierProvider).requestPermission();
      } catch (_) {
        // 권한 요청이 실패해도 시작은 완료 (설정 → 알림에서 다시 허용)
      }
    }
    await ref.read(settingsRepoProvider).update(const AppSettingsCompanion(onboarded: Value(true)));
  }

  /// [구글 계정으로 불러오기] (설계 20 3.7절).
  Future<void> _import() async {
    if (_importing) return;
    setState(() => _importing = true);
    try {
      final out = await ref.read(syncProvider.notifier).connect();
      if (!mounted) return;
      if (!out.ok) {
        showToast(context, '불러오지 못했어요: 인터넷 연결과 구글 계정을 확인해 주세요');
        return;
      }
      final db = ref.read(databaseProvider);
      if ((await db.select(db.categories).get()).isEmpty) {
        if (mounted) showToast(context, '불러올 기록이 없어요. 처음부터 설정해요');
        if (mounted) setState(() => _step = 0);
        return;
      }
      if ((await (db.select(db.reminders)..where((r) => r.enabled.equals(true))).get()).isNotEmpty) {
        try {
          await ref.read(notifierProvider).requestPermission();
        } catch (_) {
          // 권한은 설정 → 알림에서 다시 허용할 수 있다
        }
      }
      // 기본 알림은 불러온 것으로 충분 — 다시 심으면 두 벌이 된다
      await ref.read(settingsRepoProvider).update(const AppSettingsCompanion(onboarded: Value(true), remindersSeeded: Value(true)));
      if (mounted) showToast(context, '불러왔어요');
    } catch (e) {
      if (mounted) await showConnectError(context, e);
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  Widget _importStep() => Padding(
        key: const ValueKey('onboarding-import'),
        padding: const EdgeInsets.fromLTRB(20, 40, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('이미 하루칸을 쓰고 있나요?', style: AppText.pageTitle),
            const SizedBox(height: 10),
            Text('구글 계정으로 연결하면 다른 기기에서 쓰던 카테고리·기록·설정을 그대로 가져와요.\n처음이라면 바로 시작해요.', style: AppText.body.copyWith(color: AppColors.sub)),
            const Spacer(),
            PillButton(
              key: const ValueKey('import-sync'),
              label: _importing ? '불러오는 중…' : '구글 계정으로 불러오기',
              filled: true,
              onPressed: _importing ? null : _import,
            ),
            const SizedBox(height: 10),
            PillButton(
              key: const ValueKey('import-skip'),
              label: '처음 시작하기',
              onPressed: _importing ? null : () => setState(() => _step = 0),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (_step < 0) return Scaffold(body: SafeArea(child: _importStep()));
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Text('${_step + 1} / 3', style: AppText.label),
            ),
            Expanded(child: switch (_step) { 0 => _categoriesStep(), 1 => _settingsStep(), _ => _alertsStep() }),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: _step == 0
                  ? Row(
                      children: [
                        if (ref.read(syncProvider).configured) ...[
                          Expanded(child: PillButton(label: '이전', onPressed: () => setState(() => _step = -1))),
                          const SizedBox(width: 10),
                        ],
                        Expanded(flex: 2, child: PillButton(label: '다음', filled: true, onPressed: _picked.isEmpty ? null : () => setState(() => _step = 1))),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(child: PillButton(label: '이전', onPressed: () => setState(() => _step -= 1))),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: _step == 1
                              ? PillButton(label: '다음', filled: true, onPressed: () => setState(() => _step = 2))
                              : PillButton(label: '시작하기', filled: true, onPressed: _saving ? null : _finish),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoriesStep() => ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          Text('내 시간 분류 만들기', style: AppText.pageTitle),
          const SizedBox(height: 6),
          Text('쓸 것만 골라요. 나중에 언제든 고칠 수 있어요.\n목표는 집중 카테고리에서만 세울 수 있어요.', style: AppText.label),
          for (final t in CategoryType.values) ...[
            FieldLabel(categoryTypeLabels[t]!, trailing: t == CategoryType.focus ? '목표·기록' : '기록만'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in _all.where((s) => s.type == t))
                  FilterChip(
                    label: Text('${s.icon} ${s.name}'),
                    selected: _picked.contains(s),
                    showCheckmark: false,
                    selectedColor: t == CategoryType.focus
                        ? AppColors.tintBlue
                        : t == CategoryType.waste
                            ? AppColors.tintPink
                            : AppColors.recNeutral,
                    side: BorderSide(color: _picked.contains(s) ? AppColors.ink : AppColors.rule),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                    onSelected: (on) => setState(() => on ? _picked.add(s) : _picked.remove(s)),
                  ),
                ActionChip(
                  label: const Text('+ 직접'),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                  side: BorderSide(color: AppColors.rule),
                  onPressed: () => _addCustom(t),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
        ],
      );

  Widget _alertsStep() => ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          Text('알림 받기', style: AppText.pageTitle),
          const SizedBox(height: 6),
          Text('다이어리를 쓸 때가 되면 알려 드려요. 시간·문구는 각 페이지 🔔에서 바꿀 수 있어요.', style: AppText.label),
          const SizedBox(height: 8),
          for (final a in _alertLabels)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _alerts.contains(a.$1),
              title: Text(a.$2, style: AppText.body),
              secondary: Text(a.$3, style: AppText.value),
              onChanged: (v) => setState(() => v == true ? _alerts.add(a.$1) : _alerts.remove(a.$1)),
            ),
          const SizedBox(height: 8),
          Text('시작하기를 누르면 알림 권한을 물어봐요.', style: AppText.label),
        ],
      );

  Widget _settingsStep() => ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          Text('기본 설정', style: AppText.pageTitle),
          const SizedBox(height: 6),
          Text('종이 다이어리와 같은 값이 기본이에요. 나중에 설정에서 바꿀 수 있어요.', style: AppText.label),
          const SizedBox(height: 8),
          SettingTile(
            title: '하루 시작 시각',
            value: '${_dayStart.toString().padLeft(2, '0')}:00',
            onTap: () async {
              final v = await pickDayStartHour(context, _dayStart);
              if (v != null) setState(() => _dayStart = v);
            },
          ),
          SettingTile(
            title: '주 시작 요일',
            value: weekdayLabel(_weekStart),
            onTap: () async {
              final v = await pickWeekStart(context, _weekStart);
              if (v != null) setState(() => _weekStart = v);
            },
          ),
          SettingTile(
            title: '기록 단위',
            value: gridLabel(_grid),
            onTap: () async {
              final v = await pickGrid(context, _grid);
              if (v != null) setState(() => _grid = v);
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('목표 자동 확정', style: AppText.body),
            subtitle: Text('확인 안 한 목표는 다음 날 기록으로 옮겨요', style: AppText.label),
            value: _autoConfirm,
            onChanged: (v) => setState(() => _autoConfirm = v),
          ),
        ],
      );
}
