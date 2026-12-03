import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/core/notify/plan.dart';
import 'package:time_tracker/core/notify/rules.dart';
import 'package:time_tracker/core/time/period.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/providers.dart';
import 'package:time_tracker/data/repos/block_repo.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/services/notifier.dart';
import 'package:time_tracker/services/scheduler.dart';
import 'package:time_tracker/services/sync/background_sync.dart';
import 'package:time_tracker/services/sync/google_auth.dart';
import 'package:time_tracker/services/sync/remote.dart';
import 'package:time_tracker/services/sync/sync_engine.dart';
import 'package:time_tracker/services/sync/sync_service.dart';

/// 설계 23: 앱이 꺼져 있을 때 동기화 (TC-SY-18~20).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  int at(int h, [int m = 0]) => DateTime(2026, 12, 1, h, m).millisecondsSinceEpoch;
  final checkinRule = {'from': '09:00', 'to': '22:00', 'every': 120};

  Future<AppDatabase> device({bool checkin = true}) async {
    final db = AppDatabase(NativeDatabase.memory());
    await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
    await setSyncMeta(db, 'now', '1000');
    if (checkin) {
      await db.into(db.reminders).insert(RemindersCompanion.insert(type: 'checkin', page: 'weekly', rule: encodeRule(checkinRule), enabled: const Value(true)));
    }
    return db;
  }

  Future<int> catId(AppDatabase db, String name) async => (await (db.select(db.categories)..where((c) => c.name.equals(name))).getSingle()).id;

  bool has15(FakeNotifier n) => n.scheduled.any((p) => isCheckinId(p.id) && p.when == DateTime(2026, 12, 1, 15));

  group('재예약: 직전 알람 (TC-SY-18)', () {
    test('연결됐으면 첫 체크인 2분 전, 아니면 취소', () async {
      final db = await device();
      final bg = FakeBackgroundSync();
      final n = FakeNotifier();
      await rescheduleAll(db, n, DateTime(2026, 12, 1, 14), preSync: bg);
      expect(bg.preSyncCalls, 1);
      expect(bg.preSyncAt, isNull); // 연결 안 됨
      await setSyncMeta(db, 'account', 'me@example.com');
      await rescheduleAll(db, n, DateTime(2026, 12, 1, 14), preSync: bg);
      expect(bg.preSyncAt, DateTime(2026, 12, 1, 14, 58));
      // 체크인을 끄면 취소
      await db.update(db.reminders).write(const RemindersCompanion(enabled: Value(false)));
      await rescheduleAll(db, n, DateTime(2026, 12, 1, 14), preSync: bg);
      expect(bg.preSyncAt, isNull);
      await db.close();
    });
  });

  group('백그라운드 동기화 (TC-SY-19)', () {
    late MemoryRemote remote;
    late AppDatabase a;
    late FakeNotifier n;
    late FakeBackgroundSync bg;
    late FakeSyncAuth auth;
    final now = DateTime(2026, 12, 1, 14, 58);

    setUp(() async {
      remote = MemoryRemote();
      // B: 13–14 기록을 올려 둠
      final b = await device(checkin: false);
      await BlockRepo(b).insert(BlockDraft(kind: 'actual', categoryId: await catId(b, '공부'), span: Span(at(13), at(14))), now: 0);
      await syncOnce(b, remote, now: at(14, 30));
      await b.close();
      // A: 연결됨, 15:00 체크인이 예약된 상태
      a = await device();
      await setSyncMeta(a, 'account', 'me@example.com');
      n = FakeNotifier();
      bg = FakeBackgroundSync();
      auth = FakeSyncAuth();
      await rescheduleAll(a, n, DateTime(2026, 12, 1, 14), preSync: bg);
      expect(has15(n), isTrue);
    });

    tearDown(() => a.close());

    Future<SyncOutcome> run() => backgroundSyncOnce(a, auth: auth, remote: (_) => remote, notifier: n, preSync: bg, clock: () => now);

    test('다른 기기 기록을 받아 그 구간 체크인이 빠짐, 다음 직전 알람', () async {
      final out = await run();
      expect(out.received, greaterThan(0));
      expect(await a.select(a.timeBlocks).get(), hasLength(1));
      expect(has15(n), isFalse);
      expect(bg.preSyncAt, DateTime(2026, 12, 1, 16, 58));
      expect(remote.files, hasLength(2)); // A도 올림
    });

    test('미연결이면 원격을 건드리지 않음 (재예약은 함)', () async {
      await setSyncMeta(a, 'account', null);
      final out = await run();
      expect(out.received, 0);
      expect(auth.backgroundCalls, 0);
      expect(remote.files, hasLength(1));
      expect(bg.preSyncAt, isNull);
    });

    test('배경 인증 실패면 체크인 그대로 (대비책)', () async {
      auth.backgroundFails = true;
      final out = await run();
      expect(out.ok, isFalse);
      expect(has15(n), isTrue);
    });

    test('30초 안에 동기화했으면 받지 않음', () async {
      await setSyncMeta(a, 'last_sync_at', '${now.millisecondsSinceEpoch - 10000}');
      await run();
      expect(auth.backgroundCalls, 0);
      expect(has15(n), isTrue);
    });
  });

  group('주기 작업 (TC-SY-20)', () {
    test('연결하면 켜짐, 끊으면 꺼짐·직전 알람 취소, 연결된 채 시작하면 켜짐', () async {
      final db = await device();
      final bg = FakeBackgroundSync();
      final auth = FakeSyncAuth();
      ProviderContainer make() => ProviderContainer(overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(() => DateTime(2026, 12, 1, 14)),
            syncAuthProvider.overrideWithValue(auth),
            syncRemoteFactoryProvider.overrideWithValue((_) => MemoryRemote()),
            backgroundSyncProvider.overrideWithValue(bg),
          ]);
      var c = make();
      expect((await c.read(syncProvider.notifier).connect()).ok, isTrue);
      expect(bg.periodic, isTrue);
      await c.read(syncProvider.notifier).disconnect();
      expect(bg.periodic, isFalse);
      expect(bg.preSyncAt, isNull);
      expect(bg.preSyncCalls, greaterThan(0));
      c.dispose();

      await setSyncMeta(db, 'account', 'me@example.com');
      c = make();
      c.read(syncProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bg.periodic, isTrue);
      c.dispose();
      await db.close();
    });
  });
}
