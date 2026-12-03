import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart' show GoogleSignInException;

/// 로그에 남길 예외 요약 (설계 24 2.2절): 예외 종류만, 구글 로그인은 오류 코드까지.
/// 예외 메시지에는 기록 제목·메모(SQL 값), 이메일, 토큰이 섞일 수 있어 남기지 않는다.
/// 릴리스 빌드에서도 `debugPrint`는 logcat에 남는다.
String logError(Object e) {
  if (e is GoogleSignInException) return 'GoogleSignInException(${e.code.name})';
  return '${e.runtimeType}';
}

/// `debugPrint('$what: <예외 종류>')`.
void logFailure(String what, Object e) => debugPrint('$what: ${logError(e)}');
