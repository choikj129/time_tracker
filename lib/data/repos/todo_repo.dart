import 'package:drift/drift.dart';

import '../../core/time/day_boundary.dart';
import '../../core/time/period.dart';
import '../db/app_database.dart';

/// 할 일 + 넘김 여부.
class TodoView {
  const TodoView(this.item, {this.carried = false});

  final TodoItem item;

  /// 다음 날로 넘긴 항목 ("→ 넘김").
  final bool carried;
}

/// 요일별 체크리스트 (F-W03, P-06).
class TodoRepo {
  TodoRepo(this.db);

  final AppDatabase db;

  /// [fromKey]~[toKey] 날짜의 할 일 (넘김 표시 포함).
  Stream<List<TodoView>> watchRange(int fromKey, int toKey) {
    final q = db.select(db.todoItems)
      ..where((t) => t.dateKey.isBetweenValues(fromKey, toKey))
      ..orderBy([(t) => OrderingTerm.asc(t.dateKey), (t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.asc(t.id)]);
    return q.watch().asyncMap((items) async {
      final carriedIds = await _carriedIds(items.map((i) => i.id));
      return [for (final i in items) TodoView(i, carried: carriedIds.contains(i.id))];
    });
  }

  /// [fromKey]~[toKey] 할 일 (스트림이 아닌 한 번 읽기 — 통계용).
  Future<List<TodoView>> range(int fromKey, int toKey) async {
    final items = await (db.select(db.todoItems)..where((t) => t.dateKey.isBetweenValues(fromKey, toKey))).get();
    final carriedIds = await _carriedIds(items.map((i) => i.id));
    return [for (final i in items) TodoView(i, carried: carriedIds.contains(i.id))];
  }

  Future<Set<int>> _carriedIds(Iterable<int> ids) async {
    if (ids.isEmpty) return {};
    final rows = await (db.select(db.todoItems)..where((t) => t.carriedFromId.isIn(ids))).get();
    return rows.map((r) => r.carriedFromId!).toSet();
  }

  Future<int> add(int dateKey, String text, {int? carriedFromId}) async {
    final last = await (db.select(db.todoItems)
          ..where((t) => t.dateKey.equals(dateKey))
          ..orderBy([(t) => OrderingTerm.desc(t.sortOrder)])
          ..limit(1))
        .getSingleOrNull();
    return db.into(db.todoItems).insert(TodoItemsCompanion.insert(
          dateKey: dateKey,
          body: text.trim(),
          sortOrder: Value((last?.sortOrder ?? -1) + 1),
          carriedFromId: Value(carriedFromId),
        ));
  }

  /// "적용할 것"을 할 일로 (F-D03, 설계 10): 줄마다 하나, 빈 줄과 [dateKey]에 이미 있는 같은 글자는 건너뛴다.
  Future<({int added, int skipped})> addLines(int dateKey, String text) => db.transaction(() async {
        final existing = (await (db.select(db.todoItems)..where((t) => t.dateKey.equals(dateKey))).get()).map((t) => t.body.trim()).toSet();
        var added = 0, skipped = 0;
        for (final line in text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty)) {
          if (existing.contains(line)) {
            skipped++;
            continue;
          }
          await add(dateKey, line);
          existing.add(line);
          added++;
        }
        return (added: added, skipped: skipped);
      });

  Future<void> setDone(int id, bool done) =>
      (db.update(db.todoItems)..where((t) => t.id.equals(id))).write(TodoItemsCompanion(done: Value(done)));

  Future<void> edit(int id, {required String text, required int dateKey}) =>
      (db.update(db.todoItems)..where((t) => t.id.equals(id)))
          .write(TodoItemsCompanion(body: Value(text.trim()), dateKey: Value(dateKey)));

  /// 할 일 알림 시각 (null = 없음, 06-m3 3.1절).
  Future<void> setRemindAt(int id, int? at) =>
      (db.update(db.todoItems)..where((t) => t.id.equals(id))).write(TodoItemsCompanion(remindAt: Value(at)));

  Future<void> delete(int id) => (db.delete(db.todoItems)..where((t) => t.id.equals(id))).go();

  /// 다음 날로 넘기기: 다음 날에 같은 문구로 새 항목. 이미 넘겼으면 아무것도 안 함.
  Future<void> carryToNextDay(int id) => db.transaction(() async {
        final item = await (db.select(db.todoItems)..where((t) => t.id.equals(id))).getSingleOrNull();
        if (item == null || item.done) return;
        if ((await _carriedIds([id])).isNotEmpty) return;
        final next = dateKeyOf(addDays(dateFromKey(item.dateKey), 1));
        await add(next, item.body, carriedFromId: id);
      });

  /// 어제의 미완료·안 넘긴 항목.
  Future<List<TodoItem>> unfinishedOn(int dateKey) async {
    final items = await (db.select(db.todoItems)..where((t) => t.dateKey.equals(dateKey) & t.done.equals(false))).get();
    final carried = await _carriedIds(items.map((i) => i.id));
    return items.where((i) => !carried.contains(i.id)).toList();
  }

  /// 어제 미완료를 오늘로 가져오기 확인이 필요하면 그 항목들. 하루 한 번만 묻는다.
  Future<List<TodoItem>> promptCandidates(DateTime today) async {
    final s = await db.select(db.appSettings).getSingle();
    final todayKey = dateKeyOf(today);
    if (s.todoPromptedDate == todayKey) return const [];
    return unfinishedOn(dateKeyOf(addDays(today, -1)));
  }

  Future<void> markPrompted(DateTime today) => (db.update(db.appSettings)..where((t) => t.id.equals(1)))
      .write(AppSettingsCompanion(todoPromptedDate: Value(dateKeyOf(today))));

  /// 어제 미완료를 모두 오늘로 넘긴다.
  Future<void> carryAllFrom(DateTime yesterday) => db.transaction(() async {
        for (final i in await unfinishedOn(dateKeyOf(yesterday))) {
          await carryToNextDay(i.id);
        }
      });
}
