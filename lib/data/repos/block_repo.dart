import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/blocks/auto_confirm.dart';
import '../../core/blocks/block_info.dart';
import '../../core/blocks/overlap.dart';
import '../../core/recurrence.dart';
import '../../core/time/day_boundary.dart';
import '../../core/time/period.dart';
import '../db/app_database.dart';

/// 같은 종류 블록과 겹칠 때 처리 (04-m1-weekly 5.4절).
enum OverlapMode { overwrite, fillGaps }

/// 저장할 블록 내용.
class BlockDraft {
  const BlockDraft({
    required this.kind,
    required this.categoryId,
    required this.span,
    this.title,
    this.note,
    this.tags = const [],
  });

  final String kind; // plan / actual
  final int categoryId;
  final Span span;
  final String? title;
  final String? note;
  final List<String> tags;

  BlockDraft copyWith({Span? span}) =>
      BlockDraft(kind: kind, categoryId: categoryId, span: span ?? this.span, title: title, note: note, tags: tags);
}

String? encodeTags(List<String> tags) => tags.isEmpty ? null : jsonEncode(tags);

List<String> decodeTags(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    return (jsonDecode(raw) as List).cast<String>();
  } catch (_) {
    return const [];
  }
}

Span spanOf(TimeBlock b) => Span(b.startAt, b.endAt);

/// DB 행 → core 계산용 값.
BlockInfo blockInfoOf(TimeBlock b, Map<int, CategoryEntry> categories) => BlockInfo(
      id: b.id,
      kind: blockKindOf(b.kind),
      type: categoryTypeOf(categories[b.categoryId]?.type ?? 'neutral'),
      span: spanOf(b),
      categoryId: b.categoryId,
      planStatus: b.planStatus,
      tags: decodeTags(b.tags),
    );

/// 목표·기록 블록 (F-T01·T03·T04·T05·T11·T12).
class BlockRepo {
  BlockRepo(this.db);

  final AppDatabase db;

  SimpleSelectStatement<$TimeBlocksTable, TimeBlock> _rangeQuery(Span r) => db.select(db.timeBlocks)
    ..where((b) => b.startAt.isSmallerThanValue(r.end) & b.endAt.isBiggerThanValue(r.start))
    ..orderBy([(b) => OrderingTerm.asc(b.startAt)]);

  Stream<List<TimeBlock>> watchRange(Span r) => _rangeQuery(r).watch();

  Future<List<TimeBlock>> inRange(Span r) => _rangeQuery(r).get();

  Future<TimeBlock?> byId(int id) => (db.select(db.timeBlocks)..where((b) => b.id.equals(id))).getSingleOrNull();

  /// [span]과 겹치는 같은 종류 블록.
  Future<List<TimeBlock>> conflicts(String kind, Span span, {int? excludeId}) async {
    final rows = await (db.select(db.timeBlocks)
          ..where((b) =>
              b.kind.equals(kind) & b.startAt.isSmallerThanValue(span.end) & b.endAt.isBiggerThanValue(span.start)))
        .get();
    return rows.where((r) => r.id != excludeId).toList();
  }

  TimeBlocksCompanion _companion(BlockDraft d, Span span, int now, {int? recurrenceId, int? planBlockId}) =>
      TimeBlocksCompanion.insert(
        kind: d.kind,
        categoryId: d.categoryId,
        title: Value(_blankToNull(d.title)),
        startAt: span.start,
        endAt: span.end,
        note: Value(_blankToNull(d.note)),
        tags: Value(encodeTags(d.tags)),
        planStatus: Value(d.kind == 'plan' ? 'pending' : null),
        planBlockId: Value(planBlockId),
        recurrenceId: Value(recurrenceId),
        createdAt: now,
        updatedAt: now,
      );

  static String? _blankToNull(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();

  /// 기존 같은 종류 블록에서 [span]과 겹친 부분을 잘라낸다.
  Future<void> _cutOut(String kind, Span span, int now, {int? excludeId}) async {
    final existing = await conflicts(kind, span, excludeId: excludeId);
    final changes = overwrite(span, {for (final e in existing) e.id: spanOf(e)});
    for (final c in changes) {
      final row = existing.firstWhere((e) => e.id == c.id);
      if (c.pieces.isEmpty) {
        await (db.delete(db.timeBlocks)..where((b) => b.id.equals(c.id))).go();
        continue;
      }
      await (db.update(db.timeBlocks)..where((b) => b.id.equals(c.id))).write(TimeBlocksCompanion(
        startAt: Value(c.pieces.first.start),
        endAt: Value(c.pieces.first.end),
        updatedAt: Value(now),
      ));
      for (final p in c.pieces.skip(1)) {
        await db.into(db.timeBlocks).insert(row.toCompanion(false).copyWith(
              id: const Value.absent(),
              startAt: Value(p.start),
              endAt: Value(p.end),
              updatedAt: Value(now),
            ));
      }
    }
  }

  /// 새 블록 저장. 반환 = 만든 행 id들 (빈 시간만 채우기면 여러 개, 남는 시간이 없으면 빈 목록).
  Future<List<int>> insert(BlockDraft d, {OverlapMode mode = OverlapMode.overwrite, required int now, int? planBlockId}) =>
      db.transaction(() async {
        var pieces = [d.span];
        if (mode == OverlapMode.overwrite) {
          await _cutOut(d.kind, d.span, now);
        } else {
          pieces = fillGaps(d.span, (await conflicts(d.kind, d.span)).map(spanOf));
        }
        return [
          for (final p in pieces) await db.into(db.timeBlocks).insert(_companion(d, p, now, planBlockId: planBlockId)),
        ];
      });

  /// 블록 수정. 빈 시간만 채우기에서 남는 시간이 없으면 바꾸지 않고 false.
  Future<bool> updateBlock(int id, BlockDraft d, {OverlapMode mode = OverlapMode.overwrite, required int now}) =>
      db.transaction(() async {
        final row = await byId(id);
        if (row == null) return false;
        var pieces = [d.span];
        if (mode == OverlapMode.overwrite) {
          await _cutOut(d.kind, d.span, now, excludeId: id);
        } else {
          pieces = fillGaps(d.span, (await conflicts(d.kind, d.span, excludeId: id)).map(spanOf));
          if (pieces.isEmpty) return false;
        }
        await (db.update(db.timeBlocks)..where((b) => b.id.equals(id))).write(TimeBlocksCompanion(
          kind: Value(d.kind),
          categoryId: Value(d.categoryId),
          title: Value(_blankToNull(d.title)),
          note: Value(_blankToNull(d.note)),
          tags: Value(encodeTags(d.tags)),
          startAt: Value(pieces.first.start),
          endAt: Value(pieces.first.end),
          planStatus: Value(d.kind == 'plan' ? (row.kind == 'plan' ? row.planStatus : 'pending') : null),
          recurrenceId: d.kind == 'plan' ? const Value.absent() : const Value(null),
          updatedAt: Value(now),
        ));
        for (final p in pieces.skip(1)) {
          await db.into(db.timeBlocks).insert(_companion(d, p, now, recurrenceId: d.kind == 'plan' ? row.recurrenceId : null));
        }
        return true;
      });

  Future<void> delete(int id) => (db.delete(db.timeBlocks)..where((b) => b.id.equals(id))).go();

  /// 반복 목표: 이 블록과 이후 `pending` 회차를 지우고, 반복 끝나는 날을 이 블록 전날로.
  Future<void> deleteRecurringFrom(int id, {int dayStartHour = defaultDayStartHour}) => db.transaction(() async {
        final row = await byId(id);
        if (row == null) return;
        final recId = row.recurrenceId;
        if (recId == null) {
          await delete(id);
          return;
        }
        await (db.delete(db.timeBlocks)
              ..where((b) =>
                  b.recurrenceId.equals(recId) &
                  b.startAt.isBiggerOrEqualValue(row.startAt) &
                  (b.id.equals(id) | b.planStatus.equals('pending'))))
            .go();
        final date = logicalDateOf(DateTime.fromMillisecondsSinceEpoch(row.startAt), dayStartHour: dayStartHour);
        final until = dateKeyOf(addDays(date, -1));
        await (db.update(db.recurrences)..where((r) => r.id.equals(recId)))
            .write(RecurrencesCompanion(untilDateKey: Value(until), generatedUntil: Value(until)));
      });

  /// [atMs]에서 둘로 나눈다. 범위 밖이면 false.
  Future<bool> split(int id, int atMs, {required int now}) => db.transaction(() async {
        final row = await byId(id);
        if (row == null || atMs <= row.startAt || atMs >= row.endAt) return false;
        // 확정된 목표는 나누지 않는다 (연결된 기록이 앞 조각에만 남음, 5.17절).
        if (row.kind == 'plan' && row.planStatus != 'pending') return false;
        await (db.update(db.timeBlocks)..where((b) => b.id.equals(id)))
            .write(TimeBlocksCompanion(endAt: Value(atMs), updatedAt: Value(now)));
        await db.into(db.timeBlocks).insert(row.toCompanion(false).copyWith(
              id: const Value.absent(),
              startAt: Value(atMs),
              createdAt: Value(now),
              updatedAt: Value(now),
            ));
        return true;
      });

  // ── 목표 확정 (5.5절) ──

  Future<void> _setStatus(int planId, String status, int now) =>
      (db.update(db.timeBlocks)..where((b) => b.id.equals(planId)))
          .write(TimeBlocksCompanion(planStatus: Value(status), updatedAt: Value(now)));

  /// 했어요: 같은 시간의 빈 구간에 기록을 만들고 `done`.
  /// [clipTo]가 있으면 기록을 그 시각까지만 만든다 (자동 확정, 5.17절).
  Future<void> markDone(int planId, {required int now, String status = 'done', int? clipTo}) => db.transaction(() async {
        final plan = await byId(planId);
        if (plan == null || plan.kind != 'plan') return;
        final end = clipTo != null && clipTo < plan.endAt ? clipTo : plan.endAt;
        final target = Span(plan.startAt, end > plan.startAt ? end : plan.startAt);
        final pieces = target.isEmpty ? const <Span>[] : fillGaps(target, (await conflicts('actual', target)).map(spanOf));
        final draft = BlockDraft(kind: 'actual', categoryId: plan.categoryId, span: spanOf(plan), title: plan.title, note: plan.note);
        for (final p in pieces) {
          await db.into(db.timeBlocks).insert(_companion(draft, p, now, planBlockId: planId));
        }
        await _setStatus(planId, status, now);
      });

  /// 못 했어요.
  Future<void> markSkipped(int planId, {required int now}) => _setStatus(planId, 'skipped', now);

  /// 되돌리기: 연결된 기록 삭제. 자동 확정을 되돌리면 `skipped`, 나머지는 `pending`.
  Future<void> undoConfirm(int planId, {required int now}) => db.transaction(() async {
        final plan = await byId(planId);
        if (plan == null || plan.kind != 'plan') return;
        await (db.delete(db.timeBlocks)..where((b) => b.planBlockId.equals(planId) & b.kind.equals('actual'))).go();
        await _setStatus(planId, plan.planStatus == 'auto' ? 'skipped' : 'pending', now);
      });

  /// 자동 확정 (F-T11). 처리한 목표 수를 돌려준다.
  Future<int> runAutoConfirm({required DateTime today, required int dayStartHour, required int now}) =>
      db.transaction(() async {
        final s = await db.select(db.appSettings).getSingle();
        final yesterdayKey = dateKeyOf(addDays(today, -1));
        final through = s.autoConfirmedThrough == null ? null : dateFromKey(s.autoConfirmedThrough!);
        var count = 0;
        if (s.autoConfirmPlan) {
          for (final day in daysToProcess(through, today)) {
            final range = dayRange(day, dayStartHour: dayStartHour);
            // 그날 시작한 pending 목표만 (하루를 넘는 목표가 두 번 처리되지 않게).
            final plans = await (db.select(db.timeBlocks)
                  ..where((b) =>
                      b.kind.equals('plan') &
                      b.planStatus.equals('pending') &
                      b.startAt.isBiggerOrEqualValue(range.start) &
                      b.startAt.isSmallerThanValue(range.end)))
                .get();
            if (plans.isEmpty) continue;
            final actuals = await (db.select(db.timeBlocks)
                  ..where((b) =>
                      b.kind.equals('actual') &
                      b.startAt.isSmallerThanValue(plans.map((p) => p.endAt).reduce((a, b) => a > b ? a : b)) &
                      b.endAt.isBiggerThanValue(range.start)))
                .get();
            final ids = plansToAutoConfirm(plans.map((p) => PlanCandidate(p.id, spanOf(p))), actuals.map(spanOf));
            for (final id in ids) {
              await markDone(id, now: now, status: 'auto', clipTo: now);
              count++;
            }
          }
        }
        if (s.autoConfirmedThrough == null || s.autoConfirmedThrough! < yesterdayKey) {
          await (db.update(db.appSettings)..where((t) => t.id.equals(1)))
              .write(AppSettingsCompanion(autoConfirmedThrough: Value(yesterdayKey)));
        }
        return count;
      });

  // ── 지난주 목표 복사 (F-W08, 설계 10) ──

  /// [weekStart] 주의 바로 앞 주에서 시작한 목표 중 복사 대상(반복 회차 아님, 보관되지 않은 카테고리).
  Future<List<TimeBlock>> _prevWeekPlans(DateTime weekStart, int dayStartHour) async {
    final prev = weekRange(addDays(weekStart, -7), dayStartHour: dayStartHour);
    final rows = await (db.select(db.timeBlocks)
          ..where((b) => b.kind.equals('plan') & b.recurrenceId.isNull() & b.startAt.isBiggerOrEqualValue(prev.start) & b.startAt.isSmallerThanValue(prev.end))
          ..orderBy([(b) => OrderingTerm.asc(b.startAt)]))
        .get();
    final archived = (await (db.select(db.categories)..where((c) => c.archived.equals(true))).get()).map((c) => c.id).toSet();
    return rows.where((r) => !archived.contains(r.categoryId)).toList();
  }

  /// 7일 뒤 같은 벽시계 시각.
  static int _plusWeek(int ms) {
    final t = DateTime.fromMillisecondsSinceEpoch(ms);
    return DateTime(t.year, t.month, t.day + 7, t.hour, t.minute, t.second).millisecondsSinceEpoch;
  }

  /// 복사할 수 있는 지난주 목표 수 (확인 창용).
  Future<int> prevWeekPlanCount(DateTime weekStart, {required int dayStartHour}) async => (await _prevWeekPlans(weekStart, dayStartHour)).length;

  /// 지난주 목표를 이번 주로 복사. 이미 목표가 있는 시간과 겹치면 건너뛴다. 반환 = (만든 수, 건너뛴 수).
  Future<({int created, int skipped})> copyPlansFromPrevWeek(DateTime weekStart, {required int dayStartHour, required int now}) =>
      db.transaction(() async {
        var created = 0, skipped = 0;
        for (final b in await _prevWeekPlans(weekStart, dayStartHour)) {
          final span = Span(_plusWeek(b.startAt), _plusWeek(b.endAt));
          if ((await conflicts('plan', span)).isNotEmpty) {
            skipped++;
            continue;
          }
          await db.into(db.timeBlocks).insert(_companion(
                BlockDraft(kind: 'plan', categoryId: b.categoryId, span: span, title: b.title, note: b.note),
                span,
                now,
              ));
          created++;
        }
        return (created: created, skipped: skipped);
      });

  // ── 반복 목표 (5.6절) ──

  /// 반복 목표 만들기: 규칙 저장 + 처음 8주(또는 끝나는 날까지) 생성.
  /// 겹치는 회차는 건너뛴다. 반환 = (만든 수, 건너뛴 수). 0개면 규칙도 지운다.
  Future<({int created, int skipped})> createRecurring(
    BlockDraft d, {
    required RepeatRule rule,
    int weekdayMask = 0,
    DateTime? until,
    required int dayStartHour,
    required int now,
  }) =>
      db.transaction(() async {
        final startLocal = DateTime.fromMillisecondsSinceEpoch(d.span.start);
        final startDate = logicalDateOf(startLocal, dayStartHour: dayStartHour);
        final startMinute = minuteOfLogicalDay(startLocal, startDate, dayStartHour: dayStartHour);
        final duration = d.span.length ~/ 60000;
        final recId = await db.into(db.recurrences).insert(RecurrencesCompanion.insert(
              rule: rule.name,
              weekdayMask: Value(weekdayMask),
              startMinute: startMinute,
              durationMinutes: duration,
              categoryId: d.categoryId,
              title: Value(_blankToNull(d.title)),
              untilDateKey: Value(until == null ? null : dateKeyOf(until)),
              startDateKey: Value(dateKeyOf(startDate)),
              note: Value(_blankToNull(d.note)),
            ));
        final r = await _generate(recId, upTo: initialHorizon(startDate, until), dayStartHour: dayStartHour, now: now);
        if (r.created == 0) await (db.delete(db.recurrences)..where((x) => x.id.equals(recId))).go();
        return r;
      });

  /// 반복 첫 회차가 기존 목표와 겹치는지 (저장 전 확인 창용).
  Future<bool> firstOccurrenceConflicts(BlockDraft d) async => (await conflicts('plan', d.span)).isNotEmpty;

  /// [upTo]까지 아직 만들지 않은 회차를 만든다 (앞으로만).
  Future<({int created, int skipped})> _generate(int recId, {required DateTime upTo, required int dayStartHour, required int now}) async {
    var created = 0, skipped = 0;
    final r = await (db.select(db.recurrences)..where((x) => x.id.equals(recId))).getSingle();
    final start = dateFromKey(r.startDateKey);
    final from = r.generatedUntil == null ? start : addDays(dateFromKey(r.generatedUntil!), 1);
    final until = r.untilDateKey == null ? null : dateFromKey(r.untilDateKey!);
    final dates = occurrences(
      rule: repeatRuleOf(r.rule),
      weekdayMask: r.weekdayMask,
      start: start,
      until: until,
      from: from,
      to: upTo,
    );
    for (final date in dates) {
      final s = timeAtMinute(date, r.startMinute, dayStartHour: dayStartHour);
      final e = s.add(Duration(minutes: r.durationMinutes));
      final span = Span(s.millisecondsSinceEpoch, e.millisecondsSinceEpoch);
      // 같은 시간에 이미 목표가 있으면 그 회차는 건너뛴다.
      if ((await conflicts('plan', span)).isNotEmpty) {
        skipped++;
        continue;
      }
      created++;
      await db.into(db.timeBlocks).insert(_companion(
            BlockDraft(kind: 'plan', categoryId: r.categoryId, span: span, title: r.title, note: r.note),
            span,
            now,
            recurrenceId: recId,
          ));
    }
    final last = until != null && until.isBefore(upTo) ? until : upTo;
    if (r.generatedUntil == null || dateKeyOf(last) > r.generatedUntil!) {
      await (db.update(db.recurrences)..where((x) => x.id.equals(recId)))
          .write(RecurrencesCompanion(generatedUntil: Value(dateKeyOf(last))));
    }
    return (created: created, skipped: skipped);
  }

  /// [through]까지 모든 반복의 회차를 채운다 (주를 열 때 호출).
  Future<void> ensureRecurrences(DateTime through, {required int dayStartHour, required int now}) =>
      db.transaction(() async {
        final key = dateKeyOf(through);
        final recs = await (db.select(db.recurrences)
              ..where((r) => r.generatedUntil.isSmallerThanValue(key) | r.generatedUntil.isNull()))
            .get();
        for (final r in recs) {
          if (r.untilDateKey != null && r.generatedUntil != null && r.generatedUntil! >= r.untilDateKey!) continue;
          await _generate(r.id, upTo: through, dayStartHour: dayStartHour, now: now);
        }
      });

  Future<Recurrence?> recurrenceById(int id) =>
      (db.select(db.recurrences)..where((r) => r.id.equals(id))).getSingleOrNull();

  /// 낭비 원인 칩 후보: 지금까지 쓴 태그 (최근 것 먼저, 중복 제거).
  Future<List<String>> usedTags() async {
    final rows = await (db.select(db.timeBlocks)
          ..where((b) => b.tags.isNotNull())
          ..orderBy([(b) => OrderingTerm.desc(b.updatedAt)]))
        .get();
    final seen = <String>{};
    for (final r in rows) {
      seen.addAll(decodeTags(r.tags));
    }
    return seen.toList();
  }
}
