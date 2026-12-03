import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text.dart';
import '../../app/widgets/common.dart';
import '../../core/blocks/block_info.dart';
import '../../core/blocks/totals.dart';
import '../../core/format.dart';
import '../../core/stats.dart';
import '../../data/providers.dart';
import '../diary/diary_state.dart';
import 'charts.dart';
import 'stats_state.dart';

/// 통계에서 다이어리로 이동 (셸이 다이어리 탭으로 바꾼다).
final statsJumpProvider = NotifierProvider<_StatsJump, int>(_StatsJump.new);

class _StatsJump extends Notifier<int> {
  @override
  int build() => 0;

  void jump() => state++;
}

/// S-11 통계 (08-m5 4절).
class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(statsPeriodProvider);
    final prefs = ref.watch(prefsProvider);
    final view = ref.watch(statsViewProvider);
    final notifier = ref.read(statsPeriodProvider.notifier);
    final nav = ref.read(diaryNavProvider.notifier);

    void go(void Function() f) {
      f();
      ref.read(statsJumpProvider.notifier).jump();
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          Text('통계', style: AppText.pageTitle),
          const SizedBox(height: 8),
          FilterTabs<PeriodKind>(
            values: PeriodKind.values,
            labels: const ['일', '주', '월', '직접'],
            selected: period.kind,
            onChanged: (k) async {
              if (k != PeriodKind.custom) {
                notifier.setKind(k);
                return;
              }
              final today = ref.read(todayProvider);
              final r = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: today,
                // 미래 기간에서 눌러도 시작·끝을 오늘 이전으로 (4.1절)
                initialDateRange: DateTimeRange(start: period.start.isAfter(today) ? today : period.start, end: period.end.isAfter(today) ? today : period.end),
                helpText: '기간 고르기',
              );
              if (r != null) notifier.setCustom(r.start, r.end);
            },
          ),
          Row(
            children: [
              IconButton(tooltip: '이전 기간', onPressed: () => notifier.shift(-1), icon: const Icon(Icons.chevron_left)),
              Expanded(child: Text(periodLabel(period, prefs.weekStart), textAlign: TextAlign.center, style: AppText.body.copyWith(fontWeight: FontWeight.w700))),
              IconButton(tooltip: '다음 기간', onPressed: () => notifier.shift(1), icon: const Icon(Icons.chevron_right)),
            ],
          ),
          // 다시 계산하는 동안에는 이전 값을 그대로 (첫 로딩만 스피너, 4.1절)
          if (view.value != null)
            _Body(view: view.value!, go: go, nav: nav, weekStart: prefs.weekStart, dayStartHour: prefs.dayStartHour)
          else if (view.hasError)
            Text('통계를 불러오지 못했어요: ${view.error}', style: AppText.label)
          else
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator())),
        ],
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.view, required this.go, required this.nav, required this.weekStart, required this.dayStartHour});

  final StatsView view;
  final void Function(void Function()) go;
  final DiaryNav nav;
  final int weekStart;
  final int dayStartHour;

  String _pct(int? v) => v == null ? '–' : '$v%';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = view.summary;
    final p = view.period;
    final monthly = p.kind == PeriodKind.month;
    final heatType = ref.watch(heatTypeProvider);
    final today = ref.watch(todayProvider);
    final peak = heatType == CategoryType.focus ? view.peakHour : view.wastePeak;
    final empty = s.focus + s.waste + s.neutral == 0 && view.goalStatus.values.every((v) => v == 0);

    void toTracker() => go(() => nav.selectDay(p.start, tab: DiaryTab.tracker));
    void toWeekly() => go(() => monthly ? nav.openMonth(addDays3(p.start), tab: MonthTab.focus) : nav.selectDay(p.start, tab: DiaryTab.weekly));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          mainAxisExtent: 84,
          children: [
            _Card(label: '집중', value: formatDurationKo(s.focus), delta: formatDelta(s.focusDelta), color: AppColors.pen, onTap: toTracker),
            _Card(label: '낭비', value: formatDurationKo(s.waste), delta: formatDelta(s.wasteDelta), color: AppColors.red, onTap: toTracker),
            _Card(label: '시간 달성률', value: _pct(s.timeRate), color: AppColors.pen, onTap: toTracker),
            _Card(label: '낭비율', value: _pct(s.wasteRate), color: (s.wasteRate ?? 0) > 100 ? AppColors.red : AppColors.ink, onTap: toTracker),
            _Card(label: '목표 달성률', value: _pct(s.goalRate), color: AppColors.pen, onTap: toWeekly),
            _Card(
              label: '목표 수행률',
              value: _pct(s.execRate),
              delta: s.autoShare == null ? null : '자동 ${s.autoShare}%',
              color: AppColors.ink,
              onTap: () => go(() => nav.selectDay(!today.isBefore(p.start) && !today.isAfter(p.end) ? today : p.start, tab: DiaryTab.today)),
            ),
            _Card(label: '할 일 완료', value: _pct(s.todoRate), color: AppColors.ink, onTap: () => go(() => nav.selectDay(p.start, tab: DiaryTab.weekly))),
          ],
        ),
        const SizedBox(height: 8),
        Text('일반 ${formatDurationKo(s.neutral)} · 미기록 ${formatDurationKo(s.unrecorded)}', style: AppText.label),
        if (empty) Padding(padding: const EdgeInsets.only(top: 16), child: Center(child: Text('이 기간에 기록이 없어요', style: AppText.label))),
        if (p.kind != PeriodKind.custom) ...[
          FieldLabel('추세', trailing: monthly ? '최근 12개월' : '최근 12주 · 막대를 누르면 그 주로'),
          TrendChart(
            points: view.trend,
            onTap: (t) => go(() => monthly ? nav.openMonth(t.anchor, tab: MonthTab.calendar) : nav.selectDay(t.anchor, tab: DiaryTab.weekly)),
          ),
        ],
        const FieldLabel('카테고리 분포'),
        if (view.distribution.isEmpty) Text('기록이 없어요', style: AppText.label),
        for (final t in CategoryType.values) ...[
          if (view.distribution.any((x) => x.type == t))
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 2),
              child: Text(switch (t) {
                CategoryType.focus => '집중',
                CategoryType.waste => '낭비',
                CategoryType.neutral => '일반',
              }, style: AppText.label),
            ),
          for (final d in view.distribution.where((x) => x.type == t))
            HBar(
              label: view.categories[d.categoryId]?.name ?? '',
              minutes: d.minutes,
              max: view.distribution.first.minutes,
              color: switch (t) {
                CategoryType.focus => AppColors.pen,
                CategoryType.waste => AppColors.red,
                CategoryType.neutral => AppColors.soft,
              },
              leading: view.categories[d.categoryId] == null
                  ? null
                  : CategoryIcon(name: view.categories[d.categoryId]!.name, color: view.categories[d.categoryId]!.color, icon: view.categories[d.categoryId]!.icon, size: 16),
            ),
        ],
        if (p.kind != PeriodKind.day) ...[
          Row(
            children: [
              Expanded(child: FieldLabel('시간대 히트맵', trailing: peak == null ? null : '가장 많은 때 ${formatHourWindow(peak)}')),
            ],
          ),
          FilterTabs<CategoryType>(
            values: const [CategoryType.focus, CategoryType.waste],
            labels: const ['집중', '낭비'],
            selected: heatType,
            onChanged: (t) => ref.read(heatTypeProvider.notifier).set(t),
          ),
          const SizedBox(height: 6),
          HeatmapGrid(grid: heatType == CategoryType.focus ? view.heat : view.wasteHeat, color: heatType == CategoryType.focus ? AppColors.pen : AppColors.red, dayStartHour: dayStartHour, weekStart: weekStart),
        ],
        const FieldLabel('목표 vs 기록'),
        Text('끝난 목표 기준', style: AppText.label),
        const SizedBox(height: 4),
        RatioBar(parts: [
          ('했음', view.goalStatus['done'] ?? 0, AppColors.pen),
          ('자동', view.goalStatus['auto'] ?? 0, AppColors.recFocus),
          ('안 했음', view.goalStatus['skipped'] ?? 0, AppColors.red),
          ('미확인', view.goalStatus['pending'] ?? 0, AppColors.rule),
        ]),
        const SizedBox(height: 8),
        for (final g in view.goals.take(3))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Expanded(child: Text(view.categories[g.categoryId]?.name ?? '', style: AppText.body)),
                Text('목표 ${formatDurationShort(g.plan)} · 기록 ${formatDurationShort(g.actual)}', style: AppText.timeTick.copyWith(color: AppColors.ink)),
                const SizedBox(width: 8),
                SizedBox(
                  width: 52,
                  child: Text(g.diff == 0 ? '±0' : '${g.diff > 0 ? '+' : '−'}${formatDurationShort(g.diff.abs())}',
                      textAlign: TextAlign.right, style: AppText.timeTick.copyWith(color: g.diff < 0 ? AppColors.red : AppColors.pen)),
                ),
              ],
            ),
          ),
        const FieldLabel('습관'),
        Text('할 일 완료율 ${_pct(s.todoRate)}', style: AppText.body),
        for (final c in view.challenges)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('${c.month == null ? '' : '${c.month} '}${c.title} · 달성 ${_pct(c.rate)} · 연속 ${c.current}일 (최장 ${c.longest}일)', style: AppText.body),
          ),
        if (view.challenges.isEmpty) Text('이 기간의 챌린지가 없어요', style: AppText.label),
        // F-A07 낭비 원인 (설계 11)
        const FieldLabel('낭비 원인', trailing: '많이 고른 원인 태그'),
        if (view.causes.isEmpty) Text('원인을 고른 낭비 기록이 없어요', style: AppText.label),
        for (final c in view.causes)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(width: 56, child: Text(causeGroupLabel(c.group), style: AppText.label)),
                Expanded(child: Text(c.value, style: AppText.body)),
                Text('${c.count}회 · ${formatDurationKo(c.minutes)}', style: AppText.timeTick.copyWith(color: AppColors.red)),
              ],
            ),
          ),
        // F-A08 회고 추세 (설계 11)
        if (view.reviews.isNotEmpty) ...[
          FieldLabel('회고 추세', trailing: monthly ? '누르면 그 달 피드백으로' : '누르면 그 주 피드백으로'),
          ReviewDots(
            columns: view.reviews,
            onTap: (c) => go(() => c.monthly ? nav.openMonth(c.anchor, tab: MonthTab.feedback) : nav.selectDay(c.anchor, tab: DiaryTab.feedback)),
          ),
        ],
      ],
    );
  }
}

/// 월 기간 시작(앞 달 날짜일 수 있음) → 그 달 안 날짜.
DateTime addDays3(DateTime d) => DateTime(d.year, d.month, d.day + 3);

class _Card extends StatelessWidget {
  const _Card({required this.label, required this.value, required this.color, this.delta, this.onTap});

  final String label;
  final String value;
  final String? delta;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => PaperCard(
        padding: const EdgeInsets.fromLTRB(14, 8, 12, 8),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: AppText.label),
            Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.value.copyWith(color: color)),
            if (delta != null) Text(delta!, style: AppText.label.copyWith(fontSize: 11)),
          ],
        ),
      );
}

/// 원인 묶음 이름 (block_sheet causeGroups와 같은 말).
String causeGroupLabel(String g) => switch (g) {
      'env' => '환경',
      'person' => '사람',
      'medium' => '매개체',
      'emotion' => '감정',
      _ => '기타',
    };
