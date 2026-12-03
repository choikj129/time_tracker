import 'package:drift/drift.dart';

import '../../core/blocks/block_info.dart';
import '../../core/category_icons.dart';
import '../db/app_database.dart';

/// 즐겨찾기 최대 개수 (오늘 보기 빠른 시작, F-T06).
const maxFavorites = 4;

/// 종류를 집중에서 바꿀 때 남은 `pending` 목표 처리.
enum PendingPlanAction { toActual, delete }

/// 카테고리 (F-T06). 삭제 대신 보관.
class CategoryRepo {
  CategoryRepo(this.db);

  final AppDatabase db;

  static int _typeOrder(String t) => switch (t) {
        'focus' => 0,
        'waste' => 1,
        _ => 2,
      };

  static List<CategoryEntry> _sorted(List<CategoryEntry> list) => list
    ..sort((a, b) {
      final t = _typeOrder(a.type).compareTo(_typeOrder(b.type));
      if (t != 0) return t;
      final s = a.sortOrder.compareTo(b.sortOrder);
      return s != 0 ? s : a.id.compareTo(b.id);
    });

  Stream<List<CategoryEntry>> watchActive() =>
      (db.select(db.categories)..where((c) => c.archived.equals(false))).watch().map(_sorted);

  Stream<List<CategoryEntry>> watchAll() => db.select(db.categories).watch().map(_sorted);

  Future<List<CategoryEntry>> active() async =>
      _sorted(await (db.select(db.categories)..where((c) => c.archived.equals(false))).get());

  Future<int> _nextSortOrder(String type) async {
    final rows = await (db.select(db.categories)..where((c) => c.type.equals(type))).get();
    return rows.isEmpty ? 0 : rows.map((r) => r.sortOrder).reduce((a, b) => a > b ? a : b) + 1;
  }

  Future<int> create({
    required String name,
    required String type,
    required int color,
    String? icon,
    bool favorite = false,
    required int now,
  }) async {
    return db.into(db.categories).insert(CategoriesCompanion.insert(
          name: name.trim(),
          type: type,
          color: color,
          icon: Value(icon),
          isFavorite: Value(favorite),
          sortOrder: Value(await _nextSortOrder(type)),
          createdAt: now,
        ));
  }

  /// 이름·색·아이콘 수정 (종류 변경은 [changeType]).
  Future<void> updateBasics(int id, {required String name, required int color, String? icon}) =>
      (db.update(db.categories)..where((c) => c.id.equals(id))).write(CategoriesCompanion(
        name: Value(name.trim()),
        color: Value(color),
        icon: Value(icon),
      ));

  /// 카테고리 기본 일정 알림 JSON (06-m3 3절). null = 없음.
  Future<void> setDefaultAlarm(int id, String? rule) =>
      (db.update(db.categories)..where((c) => c.id.equals(id))).write(CategoriesCompanion(defaultAlarm: Value(rule)));

  /// 즐겨찾기 켜기/끄기. 최대 개수를 넘으면 false.
  Future<bool> setFavorite(int id, bool on) async {
    if (on) {
      final count = await (db.select(db.categories)
            ..where((c) => c.isFavorite.equals(true) & c.archived.equals(false) & c.id.equals(id).not()))
          .get();
      if (count.length >= maxFavorites) return false;
    }
    await (db.update(db.categories)..where((c) => c.id.equals(id))).write(CategoriesCompanion(isFavorite: Value(on)));
    return true;
  }

  Future<void> setArchived(int id, bool archived) =>
      (db.update(db.categories)..where((c) => c.id.equals(id))).write(CategoriesCompanion(
        archived: Value(archived),
        isFavorite: archived ? const Value(false) : const Value.absent(),
      ));

  /// 같은 종류 안의 순서를 [orderedIds] 순으로.
  Future<void> reorder(List<int> orderedIds) => db.transaction(() async {
        for (var i = 0; i < orderedIds.length; i++) {
          await (db.update(db.categories)..where((c) => c.id.equals(orderedIds[i])))
              .write(CategoriesCompanion(sortOrder: Value(i)));
        }
      });

  /// 이 카테고리의 `pending` 목표 개수.
  Future<int> pendingPlanCount(int id) async {
    final rows = await (db.select(db.timeBlocks)
          ..where((b) => b.categoryId.equals(id) & b.kind.equals('plan') & b.planStatus.equals('pending')))
        .get();
    return rows.length;
  }

  /// 종류 변경. 집중이 아닌 종류로 바꾸면 `pending` 목표를 [action]대로 처리한다
  /// (목표는 집중 카테고리만 가질 수 있다). 겹치는 기록이 있으면 기록으로 바꾸지 않고 지운다.
  Future<void> changeType(int id, String type, {PendingPlanAction action = PendingPlanAction.toActual, required int now}) =>
      db.transaction(() async {
        if (type != 'focus') {
          final plans = await (db.select(db.timeBlocks)
                ..where((b) => b.categoryId.equals(id) & b.kind.equals('plan') & b.planStatus.equals('pending')))
              .get();
          for (final p in plans) {
            final overlapping = await (db.select(db.timeBlocks)
                  ..where((b) => b.kind.equals('actual') & b.startAt.isSmallerThanValue(p.endAt) & b.endAt.isBiggerThanValue(p.startAt)))
                .get();
            if (action == PendingPlanAction.toActual && overlapping.isEmpty) {
              await (db.update(db.timeBlocks)..where((b) => b.id.equals(p.id))).write(TimeBlocksCompanion(
                kind: const Value('actual'),
                planStatus: const Value(null),
                recurrenceId: const Value(null),
                updatedAt: Value(now),
              ));
            } else {
              await (db.delete(db.timeBlocks)..where((b) => b.id.equals(p.id))).go();
            }
          }
          // 이미 확정된 목표는 목표 표시만 지운다 (연결된 기록은 남음, 5.17절).
          await (db.delete(db.timeBlocks)
                ..where((b) => b.categoryId.equals(id) & b.kind.equals('plan') & b.planStatus.equals('pending').not()))
              .go();
          // 이 카테고리의 반복 규칙도 더 이상 목표를 만들지 않게 지운다.
          await (db.delete(db.recurrences)..where((r) => r.categoryId.equals(id))).go();
        }
        await (db.update(db.categories)..where((c) => c.id.equals(id))).write(CategoriesCompanion(
          type: Value(type),
          sortOrder: Value(await _nextSortOrder(type)),
        ));
      });

  /// 첫 실행 추천 목록에서 고른 카테고리를 만든다. 종류별 첫 색, 집중 앞 2개·낭비/일반 앞 1개 즐겨찾기.
  Future<void> createFromSeeds(List<CategorySeed> seeds, {required int now}) => db.transaction(() async {
        final favCount = <CategoryType, int>{};
        var favTotal = 0;
        for (final s in seeds) {
          final limit = s.type == CategoryType.focus ? 2 : 1;
          final n = favCount[s.type] ?? 0;
          final fav = n < limit && favTotal < maxFavorites;
          if (fav) {
            favCount[s.type] = n + 1;
            favTotal++;
          }
          await create(
            name: s.name,
            type: s.type.name,
            color: categoryPalettes[s.type]!.first,
            icon: s.icon,
            favorite: fav,
            now: now,
          );
        }
      });

  /// 카테고리별 마지막 사용 시각(블록 updated_at 최대값).
  Future<Map<int, int>> lastUsed() async {
    final rows = await db.customSelect(
      'SELECT category_id AS c, MAX(updated_at) AS t FROM time_blocks GROUP BY category_id',
      readsFrom: {db.timeBlocks},
    ).get();
    return {for (final r in rows) r.read<int>('c'): r.read<int>('t')};
  }
}
