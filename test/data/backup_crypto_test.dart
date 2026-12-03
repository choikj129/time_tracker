import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/data/db/app_database.dart';
import 'package:time_tracker/services/backup.dart';
import 'package:time_tracker/services/backup_crypto.dart';

/// 설계 25 2절: 백업 비밀번호 암호화 (TC-SC-11). 테스트는 반복 수를 줄여 빠르게.
void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('tt_crypto'));
  tearDown(() async => dir.delete(recursive: true));

  test('암호화 왕복, 틀린 비밀번호·머리 조작·반복 수 범위 밖 거부, 평문 백업 인식 (TC-SC-11)', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final plainFile = await writeBackup(db, '${dir.path}/p.ttbak');
    await db.close();
    final plain = await plainFile.readAsBytes();
    expect(isEncryptedBackup(plain), isFalse); // 예전 평문 SQLite 백업

    final enc = await encryptBackup(plain, '하루칸1234', iterations: 1000);
    expect(isEncryptedBackup(enc), isTrue);
    expect(String.fromCharCodes(enc.sublist(0, 16)), isNot(contains('SQLite')));
    expect(await decryptBackup(enc, '하루칸1234'), plain);

    // 같은 비밀번호라도 매번 다른 salt·nonce
    final enc2 = await encryptBackup(plain, '하루칸1234', iterations: 1000);
    expect(enc2.sublist(12, 40), isNot(enc.sublist(12, 40)));

    await expectLater(decryptBackup(enc, '틀림'), throwsA(isA<BackupPasswordException>()));
    final tampered = Uint8List.fromList(enc)..[20] ^= 1; // salt 1바이트
    await expectLater(decryptBackup(tampered, '하루칸1234'), throwsA(isA<BackupPasswordException>()));
    final body = Uint8List.fromList(enc)..[enc.length - 30] ^= 1; // 암호문 1바이트
    await expectLater(decryptBackup(body, '하루칸1234'), throwsA(isA<BackupPasswordException>()));
    for (final n in [0, 100000000]) {
      final h = Uint8List.fromList(enc);
      ByteData.sublistView(h, 8, 12).setUint32(0, n);
      await expectLater(decryptBackup(h, '하루칸1234'), throwsFormatException);
    }
    await expectLater(decryptBackup(plain, 'x'), throwsFormatException);
    expect(backupKdfIterations, 600000);
  });
}
