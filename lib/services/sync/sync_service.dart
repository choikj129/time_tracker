import 'package:drift/drift.dart' show Variable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../data/db/app_database.dart';
import '../../data/providers.dart';
import '../log.dart';
import 'background_sync.dart';
import 'google_auth.dart';
import 'remote.dart';
import 'sync_engine.dart';

/// 첫 연결 0 처리를 했다는 표시 (설계 24 2.1절). 드라이브 데이터 지우기·백업 복원 때 지운다.
const firstZeroedKey = 'first_zeroed';

/// 마지막으로 연결했던 계정 (끊어도 남김, 계정이 바뀌었는지 보려고 — 설계 25 3절).
const lastAccountKey = 'last_account';

/// 한 번의 동기화 결과.
class SyncOutcome {
  const SyncOutcome.ok(this.received) : error = null;
  const SyncOutcome.failed(this.error) : received = 0;
  const SyncOutcome.skipped()
      : received = 0,
        error = null;

  /// 받아서 반영한 변경 수.
  final int received;
  final String? error;

  bool get ok => error == null;
}

/// 원격 하나와 한 번 맞추기 (설계 20 3.4절): 바뀐 다른 기기 파일 합치기 → 내 스냅샷 올리기.
Future<SyncOutcome> syncOnce(AppDatabase db, SyncRemote remote, {required int now}) async {
  try {
    final me = await deviceIdOf(db);
    final files = await remote.list();
    final mine = files.where((f) => f.name == syncFileName(me)).firstOrNull;
    final firstTime = await syncMeta(db, 'last_sync_at') == null;
    final others = files.where((f) => deviceOfFile(f.name) != null && deviceOfFile(f.name) != me).toList();
    if (firstTime && others.isNotEmpty && await syncMeta(db, firstZeroedKey) == null) {
      // 처음 연결하는 기기: 이미 동기화된 쪽이 우선 (새로 깐 기본 카테고리·설정이 기존 것을 덮지 않게).
      // 한 번만 — 첫 동기화가 실패해 다시 시도할 때 그 사이 쓴 기록까지 지지 않게 (설계 24 2.1절)
      await db.transaction(() async {
        await db.customStatement('UPDATE sync_rows SET updated_at = 0');
        await setSyncMeta(db, firstZeroedKey, '1');
      });
    }
    var received = 0;
    for (final f in others) {
      if (await syncMeta(db, 'seen:${f.id}') == f.modified) continue;
      try {
        final snap = Snapshot.decode(await remote.download(f.id));
        received += (await mergeSnapshot(db, snap, now: now)).applied;
        await setSyncMeta(db, 'seen:${f.id}', f.modified);
      } on FormatException catch (e) {
        // 읽을 수 없는 파일(손상·형식·크기)은 그 파일만 건너뛰고 다음에 다시 시도 (설계 24 2.1절)
        logFailure('동기화 파일 건너뜀', e);
      }
    }
    final bytes = (await exportSnapshot(db, now: now)).encode();
    await remote.upload(syncFileName(me), bytes, existingId: mine?.id);
    await setSyncMeta(db, 'last_sync_at', '$now');
    return SyncOutcome.ok(received);
  } catch (e) {
    logFailure('동기화 실패', e);
    return SyncOutcome.failed(logError(e));
  }
}

/// 동기화 상태 (설정 화면용).
class SyncState {
  const SyncState({this.email, this.lastSyncAt, this.running = false, this.configured = true});

  final String? email;
  final int? lastSyncAt;
  final bool running;
  final bool configured;

  bool get connected => email != null;

  SyncState copyWith({String? email, bool clearEmail = false, int? lastSyncAt, bool? running}) => SyncState(
        email: clearEmail ? null : (email ?? this.email),
        lastSyncAt: lastSyncAt ?? this.lastSyncAt,
        running: running ?? this.running,
        configured: configured,
      );
}

final syncAuthProvider = Provider<SyncAuth>((ref) => GoogleSyncAuth());

/// 인증된 http 클라이언트 → 원격. 테스트는 MemoryRemote로 바꾼다.
final syncRemoteFactoryProvider = Provider<SyncRemote Function(http.Client)>((ref) => DriveRemote.new);

final syncProvider = NotifierProvider<SyncController, SyncState>(SyncController.new);

/// 자동 동기화: 시작·복귀가 연달아 올 때 중복만 막는 간격 (설계 22 2절, 예전 5분).
const autoSyncEvery = Duration(seconds: 30);

/// 자동 동기화가 인증을 못 받았을 때 한 번 더 시도하기까지 (앱을 막 켠 순간 대비, 설계 22 2절).
const autoSyncRetryAfter = Duration(seconds: 3);

class SyncController extends Notifier<SyncState> {
  late Future<void> _loading;

  @override
  SyncState build() {
    final auth = ref.watch(syncAuthProvider);
    _loading = Future(_load);
    return SyncState(configured: auth.configured);
  }

  AppDatabase get _db => ref.read(databaseProvider);

  Future<void> _load() async {
    final email = await syncMeta(_db, 'account');
    final last = int.tryParse(await syncMeta(_db, 'last_sync_at') ?? '');
    state = SyncState(email: email, lastSyncAt: last, configured: state.configured);
    // 이전 버전에서 연결해 둔 계정도 "마지막 계정"으로 (설계 25 3절)
    if (email != null && await syncMeta(_db, lastAccountKey) == null) await setSyncMeta(_db, lastAccountKey, email);
    // 연결된 채 시작: 앱 업데이트·재부팅 뒤에도 주기 동기화가 이어지게 (설계 23 5절)
    if (email != null) await ref.read(backgroundSyncProvider).setPeriodic(true);
  }

  /// [구글 계정 연결] → 바로 한 번 동기화.
  Future<SyncOutcome> connect() async {
    final email = await ref.read(syncAuthProvider).connect();
    if (email == null) return const SyncOutcome.failed('연결하지 못했어요');
    // 다른 계정이면 동기화 상태를 처음부터 (같은 계정이면 끊긴 사이 쓴 기록이 지지 않게 유지, 설계 25 3절)
    final previous = await syncMeta(_db, lastAccountKey);
    if (previous != null && previous != email) await _resetSyncState();
    await setSyncMeta(_db, lastAccountKey, email);
    await setSyncMeta(_db, 'account', email);
    state = state.copyWith(email: email);
    await ref.read(backgroundSyncProvider).setPeriodic(true);
    return syncNow();
  }

  /// 구글 권한도 돌려준다(설계 25 3절, 구 Q-23). 철회가 실패해도 이 기기에서는 끊는다.
  Future<void> disconnect() async {
    try {
      await ref.read(syncAuthProvider).disconnect();
    } catch (e) {
      logFailure('연결 끊기(권한 철회) 실패', e);
    }
    await setSyncMeta(_db, 'account', null);
    state = state.copyWith(clearEmail: true);
    final bg = ref.read(backgroundSyncProvider);
    await bg.setPeriodic(false);
    await bg.setPreSync(null);
  }

  /// 받은 파일 기록·마지막 동기화·첫 연결 표시를 지운다(다음 동기화는 처음 연결처럼).
  Future<void> _resetSyncState() async {
    final keys = await _db.customSelect("SELECT k FROM sync_meta WHERE k LIKE 'seen:%' OR k = 'last_sync_at' OR k = '$firstZeroedKey'").get();
    for (final k in keys) {
      await setSyncMeta(_db, k.read<String>('k'), null);
    }
  }

  /// 드라이브의 동기화 파일을 모두 지운다(이 기기 데이터는 그대로).
  Future<bool> clearRemote() async {
    final client = await ref.read(syncAuthProvider).silentClient();
    if (client == null) return false;
    try {
      await ref.read(syncRemoteFactoryProvider)(client).deleteAll();
      await _resetSyncState();
      state = SyncState(email: state.email, configured: state.configured);
      return true;
    } catch (e) {
      logFailure('드라이브 데이터 지우기 실패', e);
      return false;
    }
  }

  /// [지금 동기화] 또는 자동. 연결 안 됐거나 이미 도는 중이면 건너뜀.
  Future<SyncOutcome> syncNow() async {
    await _loading;
    if (!state.connected || state.running) return const SyncOutcome.skipped();
    state = state.copyWith(running: true);
    try {
      final client = await ref.read(syncAuthProvider).silentClient();
      if (client == null) return const SyncOutcome.failed('구글 계정 연결이 끊겼어요');
      final now = ref.read(clockProvider)().millisecondsSinceEpoch;
      final out = await syncOnce(_db, ref.read(syncRemoteFactoryProvider)(client), now: now);
      if (out.ok) state = state.copyWith(lastSyncAt: now);
      return out;
    } finally {
      state = state.copyWith(running: false);
    }
  }

  /// 앱 시작·복귀: 마지막 동기화가 [autoSyncEvery] 넘었으면 매번, 실패하면 [retryAfter] 뒤 한 번 더 (설계 22 2절).
  Future<void> autoSync({Duration retryAfter = autoSyncRetryAfter}) async {
    await _loading;
    final last = state.lastSyncAt ?? int.tryParse(await syncMeta(_db, 'last_sync_at') ?? '');
    final now = ref.read(clockProvider)().millisecondsSinceEpoch;
    if (last != null && now - last < autoSyncEvery.inMilliseconds) return;
    final out = await syncNow();
    if (!out.ok && state.connected) {
      await Future<void>.delayed(retryAfter);
      await syncNow();
    }
  }

  /// 마지막 동기화 뒤 이 기기에서 바뀐 것이 있는가.
  Future<bool> hasLocalChanges() async {
    await _loading;
    final last = state.lastSyncAt;
    if (last == null) return true;
    final r = await _db.customSelect('SELECT 1 FROM sync_rows WHERE updated_at > ? LIMIT 1', variables: [Variable.withInt(last)]).getSingleOrNull();
    return r != null;
  }

  /// 앱이 백그라운드로 갈 때: 바뀐 게 있으면 올린다.
  Future<void> syncIfChanged() async {
    if (state.connected && await hasLocalChanges()) await syncNow();
  }
}
