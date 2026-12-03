import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart' show PlatformException;

import 'log.dart';

/// 백업 파일 암호화 (설계 25 2절, 구 Q-24).
/// 형식: 표지 `HRKNENC1`(8) | PBKDF2 반복 수 uint32 BE(4) | salt(16) | nonce(12) | AES-256-GCM 암호문 + 태그(16).
/// 앞 40바이트(머리)는 AAD — 머리를 바꾸면 복호화가 실패한다.

const _magic = 'HRKNENC1';
const _headerLength = 40;

/// 내보낼 때의 PBKDF2-HMAC-SHA256 반복 수 (OWASP 2023 권고).
const backupKdfIterations = 600000;

/// 읽을 때 받는 반복 수 범위 (조작된 머리로 오래 붙잡지 않게).
const maxBackupKdfIterations = 2000000;

/// 비밀번호 최소 길이.
const minBackupPasswordLength = 4;

/// 틀린 비밀번호(또는 손상·조작된 파일).
class BackupPasswordException implements Exception {
  const BackupPasswordException();
}

/// 암호화된 백업인가 (앞 8바이트 표지). 아니면 예전 평문 SQLite 백업.
bool isEncryptedBackup(List<int> bytes) => bytes.length >= _magic.length && ascii.decode(bytes.sublist(0, _magic.length), allowInvalid: true) == _magic;

Future<SecretKey> _key(String password, List<int> salt, int iterations) =>
    Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: iterations, bits: 256).deriveKeyFromPassword(password: password, nonce: salt);

List<int> _random(int n) {
  final r = Random.secure();
  return List<int>.generate(n, (_) => r.nextInt(256));
}

/// [plain]을 [password]로 암호화한다.
Future<Uint8List> encryptBackup(List<int> plain, String password, {int iterations = backupKdfIterations}) async {
  final salt = _random(16);
  final nonce = _random(12);
  final header = BytesBuilder()
    ..add(ascii.encode(_magic))
    ..add((ByteData(4)..setUint32(0, iterations)).buffer.asUint8List())
    ..add(salt)
    ..add(nonce);
  final head = header.toBytes();
  final box = await AesGcm.with256bits().encrypt(plain, secretKey: await _key(password, salt, iterations), nonce: nonce, aad: head);
  return (BytesBuilder(copy: false)
        ..add(head)
        ..add(box.cipherText)
        ..add(box.mac.bytes))
      .toBytes();
}

/// 암호화된 백업을 푼다. 틀린 비밀번호·조작·손상이면 [BackupPasswordException], 형식이 아니면 [FormatException].
Future<List<int>> decryptBackup(List<int> data, String password) async {
  if (!isEncryptedBackup(data) || data.length < _headerLength + 16) throw const FormatException('암호화된 백업이 아님');
  final bytes = Uint8List.fromList(data);
  final iterations = ByteData.sublistView(bytes, 8, 12).getUint32(0);
  if (iterations < 1 || iterations > maxBackupKdfIterations) throw const FormatException('지원하지 않는 백업 머리');
  final salt = bytes.sublist(12, 28);
  final nonce = bytes.sublist(28, _headerLength);
  final head = bytes.sublist(0, _headerLength);
  final box = SecretBox(bytes.sublist(_headerLength, bytes.length - 16), nonce: nonce, mac: Mac(bytes.sublist(bytes.length - 16)));
  try {
    return await AesGcm.with256bits().decrypt(box, secretKey: await _key(password, salt, iterations), aad: head);
  } on SecretBoxAuthenticationError {
    throw const BackupPasswordException();
  } on PlatformException catch (e) {
    // 안드로이드 네이티브 AES-GCM은 태그 불일치를 플랫폼 오류로 돌려줄 수 있다 (에뮬레이터 확인 2026-12-03)
    logFailure('백업 복호화 실패(${e.code})', e);
    throw const BackupPasswordException();
  }
}
