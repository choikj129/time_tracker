import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:http/http.dart' as http;

import '../log.dart';
import 'google_config.dart';

/// 동기화용 계정 연결 포트 (설계 20 3.5절). 테스트는 [FakeSyncAuth].
abstract class SyncAuth {
  /// 설정(클라이언트 ID)이 되어 있는가.
  bool get configured;

  /// 사용자가 버튼을 눌렀을 때: 로그인 + 드라이브 앱 폴더 권한. 성공하면 이메일.
  Future<String?> connect();

  /// 조용히 드라이브 클라이언트를 얻는다(창 없음). 안 되면 null.
  Future<http.Client?> silentClient();

  Future<void> disconnect();

  /// 화면 없이(앱이 꺼져 있을 때) 연결 계정 [email]의 드라이브 클라이언트. 사용자 확인이 필요하면 null (설계 23 2절).
  Future<http.Client?> backgroundClient(String email);
}

class GoogleSyncAuth implements SyncAuth {
  bool _ready = false;
  GoogleSignInAccount? _account;

  @override
  bool get configured => googleWebClientId.isNotEmpty;

  Future<void> _init() async {
    if (_ready) return;
    await GoogleSignIn.instance.initialize(serverClientId: googleWebClientId);
    _ready = true;
  }

  @override
  Future<String?> connect() async {
    if (!configured) return null;
    await _init();
    final account = await GoogleSignIn.instance.authenticate(scopeHint: driveScopes);
    await account.authorizationClient.authorizeScopes(driveScopes);
    _account = account;
    return account.email;
  }

  @override
  Future<http.Client?> silentClient() async {
    if (!configured) return null;
    try {
      await _init();
      _account ??= await GoogleSignIn.instance.attemptLightweightAuthentication();
      final auth = await _account?.authorizationClient.authorizationForScopes(driveScopes);
      return auth?.authClient(scopes: driveScopes);
    } catch (e) {
      logFailure('조용한 구글 인증 실패', e);
      return null;
    }
  }

  /// 권한 철회 + 로그아웃 (설계 25 3절, 구 Q-23). 철회가 실패하면(오프라인 등) 로그아웃만.
  @override
  Future<void> disconnect() async {
    if (!configured) return;
    await _init();
    _account = null;
    try {
      await GoogleSignIn.instance.disconnect();
    } catch (e) {
      logFailure('구글 권한 철회 실패', e);
      await GoogleSignIn.instance.signOut();
    }
  }

  /// 계정 확인(`attemptLightweightAuthentication`)은 Activity가 필요해 배경에서 실패한다.
  /// 이미 허용된 드라이브 권한의 토큰은 묻지 않는 권한 요청으로 화면 없이 받는다.
  @override
  Future<http.Client?> backgroundClient(String email) async {
    if (!configured) return null;
    try {
      await _init();
      final tokens = await GoogleSignInPlatform.instance.clientAuthorizationTokensForScopes(
        ClientAuthorizationTokensForScopesParameters(
          request: AuthorizationRequestDetails(scopes: driveScopes, userId: null, email: email, promptIfUnauthorized: false),
        ),
      );
      if (tokens == null) return null;
      return GoogleSignInClientAuthorization(accessToken: tokens.accessToken).authClient(scopes: driveScopes);
    } catch (e) {
      logFailure('배경 구글 인증 실패', e);
      return null;
    }
  }
}

class FakeSyncAuth implements SyncAuth {
  FakeSyncAuth({this.configured = true, this.email = 'me@example.com', this.error});

  @override
  bool configured;
  String? email;
  bool connected = false;

  /// 있으면 [connect]가 이것을 던진다 (TC-SY-15).
  Object? error;

  /// 이 횟수만큼 조용한 인증이 실패한다 (앱을 막 켠 순간 흉내, TC-SY-16).
  int silentFailures = 0;

  @override
  Future<String?> connect() async {
    if (error != null) throw error!;
    connected = email != null;
    return email;
  }

  @override
  Future<http.Client?> silentClient() async {
    if (silentFailures > 0) {
      silentFailures--;
      return null;
    }
    return connected ? http.Client() : null;
  }

  @override
  Future<void> disconnect() async {
    disconnectCalls++;
    if (disconnectFails) throw StateError('철회 실패');
    connected = false;
  }

  /// [disconnect](권한 철회) 호출 수·실패 흉내 (TC-SC-13).
  int disconnectCalls = 0;
  bool disconnectFails = false;

  /// 배경 인증이 실패하게 (TC-SY-19).
  bool backgroundFails = false;
  int backgroundCalls = 0;

  @override
  Future<http.Client?> backgroundClient(String email) async {
    backgroundCalls++;
    return backgroundFails ? null : http.Client();
  }
}

/// 연결 실패 원인 안내와 오류 코드 (설계 20 3.6절 "연결 실패 창").
({String hint, String code}) describeConnectError(Object e) {
  if (e is GoogleSignInException) {
    final hint = switch (e.code) {
      GoogleSignInExceptionCode.canceled => '로그인이 취소됐어요. 직접 닫지 않았다면 구글 클라우드의 앱 등록(SHA-1)과 테스트 사용자를 확인해 주세요.',
      GoogleSignInExceptionCode.clientConfigurationError => '앱 등록 정보가 맞지 않아요. 구글 클라우드의 Android 클라이언트(패키지·SHA-1)와 웹 클라이언트 ID를 확인해 주세요.',
      GoogleSignInExceptionCode.providerConfigurationError => '이 기기의 Google Play 서비스를 확인해 주세요.',
      GoogleSignInExceptionCode.uiUnavailable || GoogleSignInExceptionCode.interrupted => '로그인 창이 중간에 닫혔어요. 다시 시도해 주세요.',
      _ => '인터넷 연결과 구글 계정을 확인해 주세요.',
    };
    final desc = e.description;
    return (hint: hint, code: desc == null || desc.isEmpty ? e.code.name : '${e.code.name}: $desc');
  }
  final text = e.toString();
  return (hint: '인터넷 연결과 구글 계정을 확인해 주세요.', code: text.length > 200 ? text.substring(0, 200) : text);
}
