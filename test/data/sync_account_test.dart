import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/category_icons.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/data/providers.dart';
import 'package:time_tracker/data/repos/category_repo.dart';
import 'package:time_tracker/services/sync/background_sync.dart';
import 'package:time_tracker/services/sync/google_auth.dart';
import 'package:time_tracker/services/sync/remote.dart';
import 'package:time_tracker/services/sync/sync_engine.dart';
import 'package:time_tracker/services/sync/sync_service.dart';

/// 설계 25 3절: 연결 끊기 권한 철회·계정 바뀜 (TC-SC-13~14).
void main() {
  late AppDatabase db;
  late FakeSyncAuth auth;
  late ProviderContainer c;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await CategoryRepo(db).createFromSeeds(onboardingSeeds, now: 0);
    auth = FakeSyncAuth(email: 'a@example.com');
    final remote = MemoryRemote();
    c = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 3, 9)),
      syncAuthProvider.overrideWithValue(auth),
      syncRemoteFactoryProvider.overrideWithValue((_) => remote),
      backgroundSyncProvider.overrideWithValue(FakeBackgroundSync()),
    ]);
  });

  tearDown(() async {
    c.dispose();
    await db.close();
  });

  SyncController ctl() => c.read(syncProvider.notifier);

  Future<void> markSynced() async {
    await setSyncMeta(db, 'seen:f9', '3');
    await setSyncMeta(db, firstZeroedKey, '1');
  }

  test('연결 끊기 = 권한 철회, 철회가 실패해도 끊김 (TC-SC-13)', () async {
    expect((await ctl().connect()).ok, isTrue);
    await ctl().disconnect();
    expect(auth.disconnectCalls, 1);
    expect(await syncMeta(db, 'account'), isNull);

    expect((await ctl().connect()).ok, isTrue);
    auth.disconnectFails = true;
    await ctl().disconnect();
    expect(auth.disconnectCalls, 2);
    expect(await syncMeta(db, 'account'), isNull);
    expect(c.read(syncProvider).connected, isFalse);
  });

  test('다른 계정이면 동기화 상태 초기화, 같은 계정이면 유지 (TC-SC-14)', () async {
    expect((await ctl().connect()).ok, isTrue);
    await markSynced();
    await ctl().disconnect();
    expect(await syncMeta(db, lastAccountKey), 'a@example.com');

    // 같은 계정으로 다시: 유지
    await ctl().connect();
    expect(await syncMeta(db, 'seen:f9'), '3');
    expect(await syncMeta(db, firstZeroedKey), '1');
    await ctl().disconnect();

    // 다른 계정: 처음부터
    auth.email = 'b@example.com';
    await setSyncMeta(db, 'seen:f9', '3');
    await ctl().connect();
    expect(await syncMeta(db, 'seen:f9'), isNull);
    expect(await syncMeta(db, firstZeroedKey), isNull);
    expect(await syncMeta(db, lastAccountKey), 'b@example.com');
  });
}
