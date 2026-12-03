import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/repos/month_repo.dart';
import 'package:time_tracker/data/repos/week_repo.dart';

/// 05-m2-monthly 6절 C5.
void main() {
  late AppDatabase db;
  late MonthRepo repo;
  const mk = 202612;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = MonthRepo(db);
  });
  tearDown(() => db.close());

  test('months 자동 생성 + 시간 계획 저장', () async {
    await repo.updateMonth(mk, const MonthsCompanion(place: Value('도서관'), weeklyMinutes: Value(720)));
    await repo.setTimeSlots(mk, ['early', 'other']);
    await repo.updateMonth(mk, const MonthsCompanion(timeSlotCustom: Value('점심')));
    final m = (await repo.month(mk))!;
    expect((m.place, m.weeklyMinutes, m.timeSlotCustom), ('도서관', 720, '점심'));
    expect(MonthRepo.decodeSlots(m.timeSlots), ['early', 'other']);
  });

  test('Focus board: 추가·순서·사분면·삭제·되살리기', () async {
    final a = await repo.addBoardItem(mk, 'A사 자소서');
    final b = await repo.addBoardItem(mk, '토익 접수');
    await repo.reorderBoard([b, a]);
    await repo.setQuadrant(a, 'ui');
    var list = await repo.watchBoard(mk).first;
    expect(list.map((i) => i.body), ['토익 접수', 'A사 자소서']);
    expect(list.last.quadrant, 'ui');
    final removed = list.first;
    await repo.deleteBoardItem(b);
    expect(await repo.watchBoard(mk).first, hasLength(1));
    await repo.restoreBoardItem(removed);
    list = await repo.watchBoard(mk).first;
    expect(list.map((i) => i.body), ['토익 접수', 'A사 자소서']);
  });

  test('목표 5개 제한, 첫 목표 ★, ★는 하나, 순위·삭제 후 당기기', () async {
    final ids = <int>[];
    for (var i = 1; i <= 5; i++) {
      ids.add((await repo.addGoal(mk, '목표 $i'))!);
    }
    expect(await repo.addGoal(mk, '여섯'), isNull);
    var g = await repo.goals(mk);
    expect(g.where((x) => x.isFocus).single.id, ids[0]);

    await repo.setFocus(mk, ids[2]);
    g = await repo.goals(mk);
    expect(g.where((x) => x.isFocus).single.id, ids[2]);

    await repo.reorderGoals([ids[4], ids[3], ids[2], ids[1], ids[0]]);
    expect((await repo.goals(mk)).map((x) => x.body), ['목표 5', '목표 4', '목표 3', '목표 2', '목표 1']);

    await repo.deleteGoal(ids[2]); // ★ 삭제 → 1위가 ★
    g = await repo.goals(mk);
    expect(g.map((x) => x.rank), [1, 2, 3, 4]);
    expect(g.where((x) => x.isFocus).single.body, '목표 5');
  });

  test('집중 목표 수치·기한·결과, 수치 없이 쓰기', () async {
    final id = (await repo.addGoal(mk, '자소서'))!;
    await repo.setGoalNumbers(id, targetValue: 10, unit: '개', resultValue: 4, deadlineDateKey: 20261231);
    var g = (await repo.goals(mk)).single;
    expect((g.targetValue, g.unit, g.resultValue, g.deadlineDateKey), (10.0, '개', 4.0, 20261231));
    await repo.setGoalNumbers(id, targetValue: null, unit: '개', resultValue: 4, deadlineDateKey: 20261231);
    g = (await repo.goals(mk)).single;
    expect((g.targetValue, g.unit, g.resultValue), (null, null, null));
  });

  test('실천 계획 + 방해요소 목록', () async {
    await repo.addAction(mk, 'todo', '기업분석', estMinutes: 180);
    final o = await repo.addAction(mk, 'obstacle', '늦잠');
    await repo.addAction(mk, 'obstacle', '유튜브');
    expect(await repo.obstacles(mk), ['늦잠', '유튜브']);
    await repo.editAction(o, '늦게 잠');
    await repo.deleteAction(o);
    expect(await repo.obstacles(mk), ['유튜브']);
    final todo = (await repo.actions(mk)).firstWhere((a) => a.kind == 'todo');
    expect(todo.estMinutes, 180);
  });

  test('주간 계획: 저장·덮어쓰기·빈 값은 삭제', () async {
    await repo.setWeekPlan(mk, 1, 'A·B사 자소서');
    await repo.setWeekPlan(mk, 1, 'A사만');
    await repo.setWeekPlan(mk, 2, 'C사');
    await repo.setWeekPlan(mk, 2, '  ');
    final plans = await repo.watchWeekPlans(mk).first;
    expect(plans.single.body, 'A사만');
  });

  test('챌린지: 체크 토글, 삭제 시 체크도 삭제', () async {
    final c = (await repo.addChallenge(mk, '물 2L'))!;
    expect(await repo.toggleCheck(c, 20261201), isTrue);
    expect(await repo.toggleCheck(c, 20261202), isTrue);
    expect(await repo.toggleCheck(c, 20261201), isFalse);
    expect((await repo.watchChecks(mk).first)[c], {20261202});
    await repo.renameChallenge(c, '물 2리터');
    expect((await repo.watchChallenges(mk).first).single.title, '물 2리터');
    await repo.deleteChallenge(c);
    expect(await db.select(db.challengeChecks).get(), isEmpty);
  });

  test('캘린더 메모·일정 저장·수정·삭제', () async {
    final s = DateTime(2026, 12, 4, 14).millisecondsSinceEpoch;
    final e = DateTime(2026, 12, 4, 15).millisecondsSinceEpoch;
    await repo.addNote(20261201, 'memo', '팀플 회의');
    final ev = await repo.addNote(20261204, 'event', '면접', time: Span(s, e));
    var notes = await repo.watchNotes(20261201, 20261231).first;
    expect(notes.map((n) => (n.kind, n.body, n.startAt)), [('memo', '팀플 회의', null), ('event', '면접', s)]);
    await repo.editNote(ev, 'memo', '면접 준비');
    notes = await repo.watchNotes(20261204, 20261204).first;
    expect((notes.single.kind, notes.single.startAt), ('memo', null));
    await repo.deleteNote(ev);
    expect(await repo.watchNotes(20261204, 20261204).first, isEmpty);
  });

  test('월 피드백은 scope month로 따로 저장', () async {
    final weeks = WeekRepo(db);
    await weeks.updateFeedback(mk, const FeedbacksCompanion(freeNote: Value('한 달 정리')), scope: 'month');
    await weeks.updateFeedback(20261129, const FeedbacksCompanion(q1Mark: Value('O')));
    expect((await weeks.feedback(mk, scope: 'month'))!.freeNote, '한 달 정리');
    expect(await weeks.feedback(mk), isNull);
    expect(await db.select(db.feedbacks).get(), hasLength(2));
  });

  test('시간대 토글은 저장된 값을 읽어 바꾼다', () async {
    await repo.toggleTimeSlot(mk, 'early', true);
    await repo.toggleTimeSlot(mk, 'evening', true);
    await repo.toggleTimeSlot(mk, 'early', true);
    expect(MonthRepo.decodeSlots((await repo.month(mk))!.timeSlots), ['early', 'evening']);
    await repo.toggleTimeSlot(mk, 'early', false);
    expect(MonthRepo.decodeSlots((await repo.month(mk))!.timeSlots), ['evening']);
  });

  test('Focus board 되돌리기는 목표 연결도 복원', () async {
    final item = await repo.addBoardItem(mk, 'A사 자소서');
    final g = (await repo.addGoal(mk, 'A사 자소서', sourceItemId: item))!;
    final row = (await repo.watchBoard(mk).first).single;
    final linked = await repo.deleteBoardItem(item);
    expect(linked, [g]);
    expect((await repo.goals(mk)).single.sourceItemId, isNull);
    await repo.restoreBoardItem(row, linkedGoalIds: linked);
    expect((await repo.goals(mk)).single.sourceItemId, item);
  });
}
