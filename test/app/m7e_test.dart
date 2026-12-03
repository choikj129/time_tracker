import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/data/repos/month_repo.dart';
import 'package:time_tracker/data/repos/timer_repo.dart';
import 'package:time_tracker/features/widgets/interactive_data.dart';
import 'package:time_tracker/services/widget_actions.dart';

/// 설계 14 (M7-4 인터랙티브 위젯). 시각 2026-12-01(화) 13:30.
void main() {
  late AppDatabase db;
  late Map<String, int> cats;
  final now = DateTime(2026, 12, 1, 13, 30);
  int at(int d, int h, [int m = 0]) => DateTime(2026, 12, d, h, m).millisecondsSinceEpoch;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
    cats = {for (final c in await db.select(db.categories).get()) c.name: c.id};
  });
  tearDown(() => db.close());

  Uri u(String s) => Uri.parse('timetracker://widget/$s');

  group('위젯 데이터', () {
    test('오늘 위젯 데이터 (TC-HW-08)', () async {
      final r = BlockRepo(db);
      final p13 = (await r.insert(BlockDraft(kind: 'plan', categoryId: cats['공부']!, span: Span(at(1, 13), at(1, 15)), title: '자소서'), now: 0)).single;
      await r.insert(BlockDraft(kind: 'plan', categoryId: cats['공부']!, span: Span(at(1, 16), at(1, 17))), now: 0);
      await r.insert(BlockDraft(kind: 'actual', categoryId: cats['공부']!, span: Span(at(1, 9), at(1, 11))), now: 0);
      await r.insert(BlockDraft(kind: 'actual', categoryId: cats['유튜브']!, span: Span(at(1, 12), at(1, 12, 30))), now: 0);
      var d = await loadInteractiveData(db, now);
      expect(d.todayTitle, '12/1 (화) 오늘');
      expect(d.todayTotals, '집중 2h · 낭비 30m');
      expect((d.blockLabel, d.blockId), ('지금', p13));
      expect(d.blockText, contains('13:00 – 15:00'));
      expect(d.blockText, endsWith('자소서'));
      await r.markDone(p13, now: 0);
      d = await loadInteractiveData(db, now);
      expect((d.blockLabel, d.blockId), ('다음', null));
      expect(d.blockText, startsWith('16:00 – 17:00'));
      expect(d.toKeys()['today_block_id'], '');
    });

    test('목표가 없으면 빈 줄', () async {
      final d = await loadInteractiveData(db, now);
      expect((d.blockLabel, d.blockText, d.blockId), ('', '오늘 남은 목표가 없어요', null));
    });

    test('타이머 위젯 데이터 (TC-HW-09)', () async {
      var d = await loadInteractiveData(db, now);
      expect(d.running, isFalse);
      final favs = (await db.select(db.categories).get()).where((c) => c.isFavorite && !c.archived).length;
      expect(d.favorites, hasLength(favs.clamp(0, 4)));
      expect(d.favorites.first.$2, contains('공부'));
      await TimerRepo(db, BlockRepo(db)).start(categoryId: cats['공부']!, startAt: at(1, 13), now: at(1, 13));
      d = await loadInteractiveData(db, now);
      expect((d.running, d.timerStart), (true, at(1, 13)));
      expect(d.timerLabel, contains('공부'));
      expect(d.toKeys()['timer_running'], '1');
    });

    test('챌린지 위젯 데이터 (TC-HW-10)', () async {
      final m = MonthRepo(db);
      final ids = [for (final t in ['달리기', '독서', '물', '스트레칭']) (await m.addChallenge(202612, t))!];
      await m.toggleCheck(ids[0], 20261201);
      await m.toggleCheck(ids[0], 20261130); // 11/30은 12월 1주 — 연속은 달을 넘어 이어짐
      final d = await loadInteractiveData(db, now);
      expect(d.challenges.map((c) => c.$2), ['달리기', '독서', '물']);
      expect(d.challenges.first.$3, isTrue);
      expect(d.challenges.first.$4, 2);
      expect(d.challenges[1].$3, isFalse);
      final keys = d.toKeys();
      expect((keys['ch_count'], keys['ch_more'], keys['ch_0_checked'], keys['ch_0_streak'], keys['iw_date']), ('3', '1', '1', '2', '20261201'));
      expect(d.challengeMore, 1); // 4개 중 3개 + 외 1개 (TC-HW-17)
    });
  });

  group('버튼 처리', () {
    test('했어요 (TC-HW-11)', () async {
      final r = BlockRepo(db);
      final p = (await r.insert(BlockDraft(kind: 'plan', categoryId: cats['공부']!, span: Span(at(1, 13), at(1, 15))), now: 0)).single;
      expect(await handleWidgetUri(db, u('done?id=$p'), now), isTrue);
      expect((await r.byId(p))!.planStatus, 'done');
      expect((await (db.select(db.timeBlocks)..where((b) => b.planBlockId.equals(p))).get()), isNotEmpty);
      expect(await handleWidgetUri(db, u('done?id=$p'), now), isFalse); // 이미 확정
      expect(await handleWidgetUri(db, u('done?id=999'), now), isFalse);
    });

    test('시작·전환·멈추기 (TC-HW-12)', () async {
      final t = TimerRepo(db, BlockRepo(db));
      expect(await handleWidgetUri(db, u('start?cat=${cats['공부']}'), now), isTrue);
      expect((await t.current())!.categoryId, cats['공부']);
      final later = now.add(const Duration(minutes: 30));
      expect(await handleWidgetUri(db, u('start?cat=${cats['유튜브']}'), later), isTrue);
      expect((await t.current())!.categoryId, cats['유튜브']);
      expect(await (db.select(db.timeBlocks)..where((b) => b.categoryId.equals(cats['공부']!))).get(), hasLength(1)); // 전환 시 저장
      expect(await handleWidgetUri(db, u('stop'), later.add(const Duration(minutes: 10))), isTrue);
      expect(await t.current(), isNull);
      expect(await handleWidgetUri(db, u('stop'), later), isFalse);
      await (db.update(db.categories)..where((c) => c.id.equals(cats['공부']!))).write(const CategoriesCompanion(archived: Value(true)));
      expect(await handleWidgetUri(db, u('start?cat=${cats['공부']}'), now), isFalse);
      expect(await handleWidgetUri(db, u('start?cat=999'), now), isFalse);
    });

    test('챌린지 체크 토글, 오늘만 (TC-HW-13)', () async {
      final ch = await MonthRepo(db).addChallenge(202612, '달리기');
      Future<int> count() async => (await db.select(db.challengeChecks).get()).length;
      expect(await handleWidgetUri(db, u('check?ch=$ch&date=20261201'), now), isTrue);
      expect(await count(), 1);
      expect(await handleWidgetUri(db, u('check?ch=$ch&date=20261201'), now), isTrue);
      expect(await count(), 0);
      expect(await handleWidgetUri(db, u('check?ch=$ch&date=20261130'), now), isFalse);
      // 새벽 2시는 아직 12/1 (하루 시작 04시)
      expect(await handleWidgetUri(db, u('check?ch=$ch&date=20261201'), DateTime(2026, 12, 2, 2)), isTrue);
      expect(await handleWidgetUri(db, u('check?ch=999&date=20261201'), now), isFalse);
    });

    test('모르는 주소는 무시', () async {
      expect(await handleWidgetUri(db, null, now), isFalse);
      expect(await handleWidgetUri(db, Uri.parse('timetracker://today/20261201'), now), isFalse);
      expect(await handleWidgetUri(db, u('hack'), now), isFalse);
    });
  });
}
