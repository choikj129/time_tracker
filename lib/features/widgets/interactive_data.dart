import 'package:drift/drift.dart' show OrderingTerm;

import '../../core/blocks/totals.dart';
import '../../core/format.dart';
import '../../core/month.dart';
import '../../core/time/day_boundary.dart';
import '../../core/time/period.dart';
import '../../core/time/week_of_month.dart';
import '../../data/db/app_database.dart';
import '../../data/repos/block_repo.dart';
import '../../data/repos/month_repo.dart' show maxChallenges;
import '../../data/repos/widget_repo.dart';
import '../diary/widgets/time_views.dart';

/// 인터랙티브 위젯(오늘·타이머·챌린지) 데이터 (설계 14). Kotlin이 문자열 키로 읽는다.
class InteractiveWidgetData {
  const InteractiveWidgetData({
    required this.dateKey,
    required this.todayTitle,
    required this.todayTotals,
    required this.blockLabel,
    required this.blockText,
    required this.blockId,
    required this.running,
    required this.timerLabel,
    required this.timerStart,
    required this.favorites,
    required this.challenges,
    this.challengeMore = 0,
  });

  /// 오늘 논리적 날짜 키.
  final int dateKey;

  /// "12/1 (화) 오늘".
  final String todayTitle;

  /// "집중 2h · 낭비 30m".
  final String todayTotals;

  /// "지금" / "다음" / "" (목표 없음).
  final String blockLabel;

  /// "13:00 – 15:00 📚 자소서" 또는 "오늘 남은 목표가 없어요".
  final String blockText;

  /// [✓ 했어요] 대상(지금 목표일 때만).
  final int? blockId;

  final bool running;

  /// "📚 공부".
  final String timerLabel;

  /// 실행 중 타이머 시작 시각(ms).
  final int? timerStart;

  /// 즐겨찾기 최대 4개: (id, "📚 공부").
  final List<(int, String)> favorites;

  /// 이번 달 챌린지 최대 3개: (id, 제목, 오늘 체크, 연속일).
  final List<(int, String, bool, int)> challenges;

  /// 위젯에 못 보여 준 이번 달 챌린지 수 — "외 n개" (설계 19).
  final int challengeMore;

  /// SharedPreferences 키 (Kotlin과 같은 이름).
  Map<String, String> toKeys() => {
        'iw_date': '$dateKey',
        'today_title': todayTitle,
        'today_totals': todayTotals,
        'today_block_label': blockLabel,
        'today_block_text': blockText,
        'today_block_id': blockId == null ? '' : '$blockId',
        'timer_running': running ? '1' : '0',
        'timer_label': timerLabel,
        'timer_start': timerStart == null ? '' : '$timerStart',
        'fav_count': '${favorites.length}',
        for (var i = 0; i < favorites.length; i++) ...{'fav_${i}_id': '${favorites[i].$1}', 'fav_${i}_label': favorites[i].$2},
        'ch_count': '${challenges.length}',
        'ch_more': '$challengeMore',
        for (var i = 0; i < challenges.length; i++) ...{
          'ch_${i}_id': '${challenges[i].$1}',
          'ch_${i}_title': challenges[i].$2,
          'ch_${i}_checked': challenges[i].$3 ? '1' : '0',
          'ch_${i}_streak': '${challenges[i].$4}',
        },
      };
}

String _catLabel(CategoryEntry? c) => c == null ? '' : '${c.icon == null || c.icon!.isEmpty ? '' : '${c.icon} '}${c.name}';

/// DB → 인터랙티브 위젯 데이터.
Future<InteractiveWidgetData> loadInteractiveData(AppDatabase db, DateTime now) async {
  final repo = WidgetRepo(db);
  final s = await repo.settings();
  final dsh = s.dayStartHour;
  final today = logicalDateOf(now, dayStartHour: dsh);
  final range = dayRange(today, dayStartHour: dsh);
  final nowMs = now.millisecondsSinceEpoch;
  final cats = await repo.categories();
  final rows = await BlockRepo(db).inRange(range);
  final running = await repo.running();
  final infos = viewBlocksOf(rows, cats, running: running, nowMs: nowMs).map((v) => v.info).toList();
  final t = totalsIn(infos, range);

  // 지금 진행 중인 확인 안 한 목표 → 없으면 오늘 다음 목표
  final plans = rows.where((b) => b.kind == 'plan').toList()..sort((a, b) => a.startAt.compareTo(b.startAt));
  final current = plans.where((b) => b.planStatus == 'pending' && b.startAt <= nowMs && nowMs < b.endAt).firstOrNull;
  final next = plans.where((b) => b.startAt > nowMs).firstOrNull;
  final shown = current ?? next;
  String blockText = '오늘 남은 목표가 없어요';
  if (shown != null) {
    final name = shown.title ?? cats[shown.categoryId]?.name ?? '';
    final icon = cats[shown.categoryId]?.icon;
    blockText = '${formatClockRange(DateTime.fromMillisecondsSinceEpoch(shown.startAt), DateTime.fromMillisecondsSinceEpoch(shown.endAt))} '
        '${icon == null || icon.isEmpty ? '' : '$icon '}$name';
  }

  // 즐겨찾기 (보관 제외, 순서대로 4개)
  final favs = cats.values.where((c) => c.isFavorite && !c.archived).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  // 이번 달(오늘이 속한 주의 달) 챌린지
  final wk = weekOfMonth(today, weekStart: s.weekStart);
  final mk = monthKeyOf(wk.year, wk.month);
  final allChs = await (db.select(db.challenges)
        ..where((c) => c.monthKey.equals(mk))
        ..orderBy([(c) => OrderingTerm.asc(c.sortOrder), (c) => OrderingTerm.asc(c.id)]))
      .get();
  final chMore = (allChs.length - 3).clamp(0, maxChallenges);
  final chs = allChs.take(3).toList();
  final checks = chs.isEmpty ? const <ChallengeCheck>[] : await (db.select(db.challengeChecks)..where((k) => k.challengeId.isIn(chs.map((c) => c.id)))).get();
  final anchor = streakAnchor(wk.year, wk.month, today) ?? today;
  final todayKey = dateKeyOf(today);

  return InteractiveWidgetData(
    dateKey: todayKey,
    todayTitle: '${formatDateShort(today)} 오늘',
    todayTotals: '집중 ${formatDurationShort(t.focus)} · 낭비 ${formatDurationShort(t.waste)}',
    blockLabel: current != null ? '지금' : (next != null ? '다음' : ''),
    blockText: blockText,
    blockId: current?.id,
    running: running != null,
    timerLabel: running == null ? '' : _catLabel(cats[running.categoryId]),
    timerStart: running?.startedAt,
    favorites: [for (final c in favs.take(4)) (c.id, _catLabel(c))],
    challenges: [
      for (final c in chs)
        () {
          final mine = checks.where((k) => k.challengeId == c.id).map((k) => k.dateKey).toSet();
          return (c.id, c.title, mine.contains(todayKey), challengeStreak(mine, anchor, dateKeyOf));
        }(),
    ],
    challengeMore: chMore,
  );
}
