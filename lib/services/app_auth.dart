import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

import 'log.dart';

/// 기기 인증 포트 (설계 18 3절). 테스트는 [FakeAuthenticator].
abstract class AppAuthenticator {
  /// 지문·얼굴 또는 기기 PIN·패턴·비밀번호 중 하나라도 쓸 수 있는가.
  Future<bool> isSupported();

  /// 인증 창을 띄운다. 성공이면 true, 취소·실패·오류는 false.
  Future<bool> authenticate(String reason);
}

final authenticatorProvider = Provider<AppAuthenticator>((ref) => LocalAuthenticator());

/// 우리 인증 창(기기 PIN 화면은 별도 화면)이 떠 있는 동안 true — 그 사이 백그라운드는 잠금 시간에서 뺀다.
bool appAuthInProgress = false;

/// [appAuthInProgress]를 켠 채 인증.
Future<bool> guardedAuth(AppAuthenticator auth, String reason) async {
  appAuthInProgress = true;
  try {
    return await auth.authenticate(reason);
  } finally {
    appAuthInProgress = false;
  }
}

class LocalAuthenticator implements AppAuthenticator {
  LocalAuthenticator({this.deviceSupported});

  final _auth = LocalAuthentication();

  /// 테스트용 (기본: `local_auth`의 기기 지원 확인).
  final Future<bool> Function()? deviceSupported;

  /// 확인 자체가 오류면 "지원됨"으로 본다 — 앱 잠금은 "기기 잠금이 없음"이 확실할 때만 꺼진다.
  /// 그다음 인증 창이 실패하면 잠금 화면에 남아 다시 시도 (설계 24 2.5절, 실패 시 잠금 유지).
  @override
  Future<bool> isSupported() async {
    try {
      return await (deviceSupported ?? _auth.isDeviceSupported)();
    } catch (e) {
      logFailure('인증 지원 확인 실패', e);
      return true;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
        authMessages: const [
          AndroidAuthMessages(signInTitle: '하루칸 잠금 해제', cancelButton: '취소', signInHint: '지문이나 얼굴로 확인해요'),
        ],
      );
    } catch (e) {
      logFailure('인증 실패', e);
      return false;
    }
  }
}

class FakeAuthenticator implements AppAuthenticator {
  FakeAuthenticator({this.supported = true, this.result = true});

  bool supported;
  bool result;
  int calls = 0;

  @override
  Future<bool> isSupported() async => supported;

  @override
  Future<bool> authenticate(String reason) async {
    calls++;
    return supported && result;
  }
}
