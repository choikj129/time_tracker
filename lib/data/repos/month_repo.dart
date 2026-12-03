import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/time/period.dart';
import '../db/app_database.dart';

/// 목표 5개 제한 (F-M03).
const maxMonthlyGoals = 5;

/// ③ 챌린지: 지면 칸 3개, 그 달 최대 5개 (설계 19, 구 Q-19).
const challengeSlots = 3;
const maxChallenges = 5;

/// 월간 데이터 (05-m2-monthly 3·4절).
class MonthRepo {
  MonthRepo(this.db);

  final AppDatabase db;

  // ── months ──

  Stream<Month?> watchMonth(int monthKey) =>
      (db.select(db.months)..where((m) => m.monthKey.equals(monthKey))).watchSingleOrNull();

  Future<Month?> month(int monthKey) => (db.select(db.months)..where((m) => m.monthKey.equals(monthKey))).getSingleOrNull();

  /// 행이 없으면 만든 뒤 [values]를 쓴다.
  Future<void> updateMonth(int monthKey, MonthsCompanion values) => db.transaction(() async {
        await db.into(db.months).insert(MonthsCompanion.insert(monthKey: Value(monthKey)), mode: InsertMode.insertOrIgnore);
        await (db.update(db.months)..where((m) => m.monthKey.equals(monthKey))).write(values);
      });

  static List<String> decodeSlots(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      return (jsonDecode(raw) as List).cast<String>();
    } catch (_) {
      return const [];
    }
  }

  /// 시간대 하나 켜기/끄기 — 저장된 현재 값을 읽어 바꾼다 (연타해도 덮어쓰지 않음).
  Future<void> toggleTimeSlot(int monthKey, String slot, bool on) => db.transaction(() async {
        final current = decodeSlots((await month(monthKey))?.timeSlots);
        final next = on ? {...current, slot}.toList() : current.where((s) => s != slot).toList();
        await setTimeSlots(monthKey, next);
      });

  Future<void> setTimeSlots(int monthKey, List<String> slots) =>
      updateMonth(monthKey, MonthsCompanion(timeSlots: Value(slots.isEmpty ? null : jsonEncode(slots))));

  // ── Focus board ──

  Stream<List<FocusBoardItem>> watchBoard(int monthKey) => (db.select(db.focusBoardItems)
        ..where((i) => i.monthKey.equals(monthKey))
        ..orderBy([(i) => OrderingTerm.asc(i.sortOrder), (i) => OrderingTerm.asc(i.id)]))
      .watch();

  Future<int> _nextOrder(TableInfo table, int monthKey) async {
    final row = await db.customSelect(
      'SELECT COALESCE(MAX(sort_order), -1) + 1 AS n FROM ${table.actualTableName} WHERE month_key = ?',
      variables: [Variable.withInt(monthKey)],
      readsFrom: {table},
    ).getSingle();
    return row.read<int>('n');
  }

  Future<int> addBoardItem(int monthKey, String text) async => db.into(db.focusBoardItems).insert(
        FocusBoardItemsCompanion.insert(monthKey: monthKey, body: text.trim(), sortOrder: Value(await _nextOrder(db.focusBoardItems, monthKey))),
      );

  Future<void> editBoardItem(int id, String text) =>
      (db.update(db.focusBoardItems)..where((i) => i.id.equals(id))).write(FocusBoardItemsCompanion(body: Value(text.trim())));

  /// 사분면 배치. null = 미배치.
  Future<void> setQuadrant(int id, String? quadrant) =>
      (db.update(db.focusBoardItems)..where((i) => i.id.equals(id))).write(FocusBoardItemsCompanion(quadrant: Value(quadrant)));

  /// 삭제. 반환 = 이 항목에서 고른 목표 id들 (되돌리기에서 연결 복원용).
  Future<List<int>> deleteBoardItem(int id) => db.transaction(() async {
        final linked = await (db.select(db.monthlyGoals)..where((g) => g.sourceItemId.equals(id))).get();
        await (db.delete(db.focusBoardItems)..where((i) => i.id.equals(id))).go();
        return linked.map((g) => g.id).toList();
      });

  /// 지운 항목 되살리기 (밀어서 삭제의 [되돌리기]) + 목표 연결 복원.
  Future<void> restoreBoardItem(FocusBoardItem item, {List<int> linkedGoalIds = const []}) => db.transaction(() async {
        await db.into(db.focusBoardItems).insert(item.toCompanion(true), mode: InsertMode.insertOrReplace);
        for (final g in linkedGoalIds) {
          await (db.update(db.monthlyGoals)..where((x) => x.id.equals(g))).write(MonthlyGoalsCompanion(sourceItemId: Value(item.id)));
        }
      });

  Future<void> reorderBoard(List<int> ids) => db.transaction(() async {
        for (var i = 0; i < ids.length; i++) {
          await (db.update(db.focusBoardItems)..where((x) => x.id.equals(ids[i]))).write(FocusBoardItemsCompanion(sortOrder: Value(i)));
        }
      });

  // ── 목표 5 / 집중 목표 ──

  Stream<List<MonthlyGoal>> watchGoals(int monthKey) => (db.select(db.monthlyGoals)
        ..where((g) => g.monthKey.equals(monthKey))
        ..orderBy([(g) => OrderingTerm.asc(g.rank)]))
      .watch();

  Future<List<MonthlyGoal>> goals(int monthKey) => (db.select(db.monthlyGoals)
        ..where((g) => g.monthKey.equals(monthKey))
        ..orderBy([(g) => OrderingTerm.asc(g.rank)]))
      .get();

  /// 목표 추가. 이미 5개면 null. 첫 목표는 자동으로 ★.
  Future<int?> addGoal(int monthKey, String text, {int? sourceItemId}) => db.transaction(() async {
        final list = await goals(monthKey);
        if (list.length >= maxMonthlyGoals) return null;
        return db.into(db.monthlyGoals).insert(MonthlyGoalsCompanion.insert(
              monthKey: monthKey,
              body: text.trim(),
              rank: list.length + 1,
              isFocus: Value(list.isEmpty),
              sourceItemId: Value(sourceItemId),
            ));
      });

  Future<void> editGoalText(int id, String text) =>
      (db.update(db.monthlyGoals)..where((g) => g.id.equals(id))).write(MonthlyGoalsCompanion(body: Value(text.trim())));

  /// 집중 목표 ★ (한 달에 하나).
  Future<void> setFocus(int monthKey, int id) => db.transaction(() async {
        await (db.update(db.monthlyGoals)..where((g) => g.monthKey.equals(monthKey))).write(const MonthlyGoalsCompanion(isFocus: Value(false)));
        await (db.update(db.monthlyGoals)..where((g) => g.id.equals(id))).write(const MonthlyGoalsCompanion(isFocus: Value(true)));
      });

  /// 순위 재지정 ([ids] 순서 = 1위부터).
  Future<void> reorderGoals(List<int> ids) => db.transaction(() async {
        // rank CHECK(1~5) 때문에 한 번에 바꾸지 않고 순서대로 덮어쓴다.
        for (var i = 0; i < ids.length; i++) {
          await (db.update(db.monthlyGoals)..where((g) => g.id.equals(ids[i]))).write(MonthlyGoalsCompanion(rank: Value(i + 1)));
        }
      });

  /// 삭제 후 순위를 당긴다. ★를 지우면 1위가 ★.
  Future<void> deleteGoal(int id) => db.transaction(() async {
        final g = await (db.select(db.monthlyGoals)..where((x) => x.id.equals(id))).getSingleOrNull();
        if (g == null) return;
        await (db.delete(db.monthlyGoals)..where((x) => x.id.equals(id))).go();
        final rest = await goals(g.monthKey);
        await reorderGoals(rest.map((r) => r.id).toList());
        if (g.isFocus && rest.isNotEmpty) await setFocus(g.monthKey, rest.first.id);
      });

  /// 수치 목표·기한·결과 (P-07). [targetValue]가 null이면 수치 없이.
  Future<void> setGoalNumbers(int id, {String? text, double? targetValue, String? unit, double? resultValue, int? deadlineDateKey}) =>
      (db.update(db.monthlyGoals)..where((g) => g.id.equals(id))).write(MonthlyGoalsCompanion(
        body: text == null ? const Value.absent() : Value(text.trim()),
        targetValue: Value(targetValue),
        unit: Value(targetValue == null || unit == null || unit.trim().isEmpty ? null : unit.trim()),
        resultValue: Value(targetValue == null ? null : resultValue),
        deadlineDateKey: Value(deadlineDateKey),
      ));

  // ── 실천 계획 (Step 6) ──

  Stream<List<ActionItem>> watchActions(int monthKey) => (db.select(db.actionItems)
        ..where((a) => a.monthKey.equals(monthKey))
        ..orderBy([(a) => OrderingTerm.asc(a.sortOrder), (a) => OrderingTerm.asc(a.id)]))
      .watch();

  Future<List<ActionItem>> actions(int monthKey) => (db.select(db.actionItems)..where((a) => a.monthKey.equals(monthKey))).get();

  Future<int> addAction(int monthKey, String kind, String text, {int? estMinutes}) async => db.into(db.actionItems).insert(
        ActionItemsCompanion.insert(
          monthKey: monthKey,
          kind: kind,
          body: text.trim(),
          estMinutes: Value(estMinutes),
          sortOrder: Value(await _nextOrder(db.actionItems, monthKey)),
        ),
      );

  Future<void> editAction(int id, String text, {int? estMinutes}) => (db.update(db.actionItems)..where((a) => a.id.equals(id)))
      .write(ActionItemsCompanion(body: Value(text.trim()), estMinutes: Value(estMinutes)));

  Future<void> deleteAction(int id) => (db.delete(db.actionItems)..where((a) => a.id.equals(id))).go();

  /// 이번 달 방해요소 문구 (낭비 원인 후보).
  Future<List<String>> obstacles(int monthKey) async =>
      [for (final a in await actions(monthKey)) if (a.kind == 'obstacle') a.body];

  // ── 주간 계획 ──

  Stream<List<WeekPlanText>> watchWeekPlans(int monthKey) =>
      (db.select(db.weekPlanTexts)..where((w) => w.monthKey.equals(monthKey))).watch();

  /// 빈 문구면 지운다.
  Future<void> setWeekPlan(int monthKey, int weekIndex, String? text) async {
    if (text == null || text.trim().isEmpty) {
      await (db.delete(db.weekPlanTexts)..where((w) => w.monthKey.equals(monthKey) & w.weekIndex.equals(weekIndex))).go();
      return;
    }
    await db.into(db.weekPlanTexts).insert(
          WeekPlanTextsCompanion.insert(monthKey: monthKey, weekIndex: weekIndex, body: text),
          mode: InsertMode.insertOrReplace,
        );
  }

  // ── 챌린지 ──

  Stream<List<Challenge>> watchChallenges(int monthKey) => (db.select(db.challenges)
        ..where((c) => c.monthKey.equals(monthKey))
        ..orderBy([(c) => OrderingTerm.asc(c.sortOrder), (c) => OrderingTerm.asc(c.id)]))
      .watch();

  /// 그 달 챌린지들의 체크 (challengeId → dateKey 집합).
  Stream<Map<int, Set<int>>> watchChecks(int monthKey) {
    final q = db.select(db.challengeChecks).join([innerJoin(db.challenges, db.challenges.id.equalsExp(db.challengeChecks.challengeId))])
      ..where(db.challenges.monthKey.equals(monthKey));
    return q.watch().map((rows) {
      final map = <int, Set<int>>{};
      for (final r in rows) {
        final c = r.readTable(db.challengeChecks);
        map.putIfAbsent(c.challengeId, () => <int>{}).add(c.dateKey);
      }
      return map;
    });
  }

  /// 그 달이 이미 [maxChallenges]개면 null (설계 19).
  Future<int?> addChallenge(int monthKey, String title) => db.transaction(() async {
        final n = await (db.select(db.challenges)..where((c) => c.monthKey.equals(monthKey))).get();
        if (n.length >= maxChallenges) return null;
        return db.into(db.challenges).insert(
              ChallengesCompanion.insert(monthKey: monthKey, title: title.trim(), sortOrder: Value(await _nextOrder(db.challenges, monthKey))),
            );
      });

  /// 지난달 챌린지 이월 (F-M13, 설계 10): [fromMk]의 제목 중 [toMk]에 없는 것을 빈 칸([slots] 기준) 수만큼. 체크는 가져오지 않는다.
  Future<int> carryChallenges(int fromMk, int toMk, {required int slots}) => db.transaction(() async {
        Future<List<Challenge>> of(int mk) => (db.select(db.challenges)
              ..where((c) => c.monthKey.equals(mk))
              ..orderBy([(c) => OrderingTerm.asc(c.sortOrder), (c) => OrderingTerm.asc(c.id)]))
            .get();
        final current = await of(toMk);
        final have = current.map((c) => c.title).toSet();
        final free = slots - current.length;
        if (free <= 0) return 0;
        final picks = (await of(fromMk)).where((c) => !have.contains(c.title)).take(free).toList();
        for (final c in picks) {
          await addChallenge(toMk, c.title);
        }
        return picks.length;
      });

  /// 이월할 수 있는 지난달 챌린지 수 (버튼 표시용).
  Future<int> carryableChallenges(int fromMk, int toMk, {required int slots}) async {
    final current = await (db.select(db.challenges)..where((c) => c.monthKey.equals(toMk))).get();
    final free = slots - current.length;
    if (free <= 0) return 0;
    final have = current.map((c) => c.title).toSet();
    final prev = await (db.select(db.challenges)..where((c) => c.monthKey.equals(fromMk))).get();
    return prev.where((c) => !have.contains(c.title)).length.clamp(0, free);
  }

  Future<void> renameChallenge(int id, String title) =>
      (db.update(db.challenges)..where((c) => c.id.equals(id))).write(ChallengesCompanion(title: Value(title.trim())));

  /// 삭제 (체크는 CASCADE로 함께).
  Future<void> deleteChallenge(int id) => (db.delete(db.challenges)..where((c) => c.id.equals(id))).go();

  /// 체크 토글. 반환 = 체크 후 상태.
  Future<bool> toggleCheck(int challengeId, int dateKey) => db.transaction(() async {
        final deleted = await (db.delete(db.challengeChecks)
              ..where((c) => c.challengeId.equals(challengeId) & c.dateKey.equals(dateKey)))
            .go();
        if (deleted > 0) return false;
        await db.into(db.challengeChecks).insert(ChallengeChecksCompanion.insert(challengeId: challengeId, dateKey: dateKey));
        return true;
      });

  // ── 캘린더 메모·일정 ──

  Stream<List<CalendarNote>> watchNotes(int fromKey, int toKey) => (db.select(db.calendarNotes)
        ..where((n) => n.dateKey.isBetweenValues(fromKey, toKey))
        ..orderBy([(n) => OrderingTerm.asc(n.dateKey), (n) => OrderingTerm.asc(n.startAt), (n) => OrderingTerm.asc(n.id)]))
      .watch();

  Future<int> addNote(int dateKey, String kind, String text, {Span? time}) => db.into(db.calendarNotes).insert(CalendarNotesCompanion.insert(
        dateKey: dateKey,
        kind: kind,
        body: text.trim(),
        startAt: Value(kind == 'event' ? time?.start : null),
        endAt: Value(kind == 'event' ? time?.end : null),
      ));

  Future<void> editNote(int id, String kind, String text, {Span? time}) =>
      (db.update(db.calendarNotes)..where((n) => n.id.equals(id))).write(CalendarNotesCompanion(
        kind: Value(kind),
        body: Value(text.trim()),
        startAt: Value(kind == 'event' ? time?.start : null),
        endAt: Value(kind == 'event' ? time?.end : null),
      ));

  Future<void> deleteNote(int id) => (db.delete(db.calendarNotes)..where((n) => n.id.equals(id))).go();
}
