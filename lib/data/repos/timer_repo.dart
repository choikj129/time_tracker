import 'package:drift/drift.dart';

import '../../core/time/period.dart';
import '../db/app_database.dart';
import 'block_repo.dart';

enum StopResult { saved, tooShort, none }

/// 타이머 (F-T02, P-03, P-04). 실행 중 타이머는 running_timer 한 행.
class TimerRepo {
  TimerRepo(this.db, this.blocks);

  final AppDatabase db;
  final BlockRepo blocks;

  /// 1분 미만은 기록하지 않는다.
  static const minDurationMs = 60 * 1000;

  Stream<RunningTimer?> watch() => db.select(db.runningTimers).watchSingleOrNull();

  Future<RunningTimer?> current() => db.select(db.runningTimers).getSingleOrNull();

  /// 시작. 실행 중이던 타이머는 [now]로 저장한다.
  /// [startAt] 시각에 같은 카테고리의 `pending` 목표가 진행 중이면 연결한다.
  Future<StopResult> start({required int categoryId, String? title, required int startAt, required int now}) =>
      db.transaction(() async {
        final prev = await stop(now: now);
        final plan = await (db.select(db.timeBlocks)
              ..where((b) =>
                  b.kind.equals('plan') &
                  b.planStatus.equals('pending') &
                  b.categoryId.equals(categoryId) &
                  b.startAt.isSmallerOrEqualValue(startAt) &
                  b.endAt.isBiggerThanValue(startAt))
              ..limit(1))
            .getSingleOrNull();
        await db.into(db.runningTimers).insert(RunningTimersCompanion.insert(
              categoryId: categoryId,
              title: Value((title == null || title.trim().isEmpty) ? null : title.trim()),
              startedAt: startAt,
              planBlockId: Value(plan?.id),
            ));
        return prev;
      });

  /// 정지: [시작, now] 기록 저장(기존 기록은 덮어씀). 연결된 목표는 `done`.
  Future<StopResult> stop({required int now}) => db.transaction(() async {
        final t = await current();
        if (t == null) return StopResult.none;
        await db.delete(db.runningTimers).go();
        if (now - t.startedAt < minDurationMs) return StopResult.tooShort;
        await blocks.insert(
          BlockDraft(kind: 'actual', categoryId: t.categoryId, span: Span(t.startedAt, now), title: t.title),
          mode: OverlapMode.overwrite,
          now: now,
          planBlockId: t.planBlockId,
        );
        if (t.planBlockId != null) {
          await (db.update(db.timeBlocks)..where((b) => b.id.equals(t.planBlockId!) & b.planStatus.equals('pending')))
              .write(TimeBlocksCompanion(planStatus: const Value('done'), updatedAt: Value(now)));
        }
        return StopResult.saved;
      });

  /// 기록하지 않고 끝낸다.
  Future<void> cancel() => db.delete(db.runningTimers).go();

  /// 시작 시각 고치기 (지금보다 늦을 수 없다).
  Future<void> setStart(int startAt, {required int now}) =>
      db.update(db.runningTimers).write(RunningTimersCompanion(startedAt: Value(startAt > now ? now : startAt)));
}
