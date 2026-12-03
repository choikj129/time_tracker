import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../app/widgets/common.dart';
import '../core/time/period.dart';
import '../data/db/app_database.dart';
import '../data/providers.dart';
import '../features/settings/backup_password_dialog.dart';
import 'backup.dart';
import 'backup_crypto.dart';
import 'notifier.dart';
import 'scheduler.dart';

/// 설정 "데이터" 화면 동작 (F-S02, 06-m3 2절). 기기 기능(공유 시트·파일 선택)을 쓰므로 실기기에서 확인.

/// 내보내기·복원 도중 앱이 죽어 남은 평문 임시 사본을 지운다 (앱 시작 때, 설계 25 2.2절).
Future<void> cleanStaleBackupTemps() async {
  try {
    final dir = await getTemporaryDirectory();
    for (final f in dir.listSync()) {
      if (f is File && RegExp(r'(time_tracker_\d{8}_\d{4}\.ttbak|restore_\d+\.sqlite)$').hasMatch(f.path)) await f.delete();
    }
  } catch (_) {}
}

/// 백업 파일 만들기 → 비밀번호로 암호화 → 내 저장장치에 저장 (설계 25 2.2절, 구 Q-24).
Future<void> exportBackup(BuildContext context, WidgetRef ref) async {
  final password = await askBackupPassword(context, confirm: true);
  if (password == null || !context.mounted) return;
  try {
    final dir = await getTemporaryDirectory();
    final now = ref.read(clockProvider)();
    final name = backupFileName(now);
    final file = File('${dir.path}/$name');
    Object? saved;
    try {
      await writeBackup(ref.read(databaseProvider), file.path);
      final bytes = await encryptBackup(await file.readAsBytes(), password);
      saved = await FilePicker.saveFile(fileName: name, bytes: bytes, dialogTitle: '백업 파일 저장');
    } finally {
      // 암호화 전 임시 사본은 실패해도 지운다 (설계 24 2.6절)
      if (await file.exists()) await file.delete();
    }
    if (saved != null && context.mounted) showToast(context, '암호화해서 내 파일에 저장했어요');
  } catch (e) {
    if (context.mounted) showToast(context, '백업을 만들지 못했어요: $e');
  }
}

/// 백업에서 복원: 파일 고르기 → (암호화면) 비밀번호 → 검증 → 확인 → 교체 → 다시 시작 안내.
Future<void> restoreBackup(BuildContext context, WidgetRef ref) async {
  final picked = await FilePicker.pickFile(dialogTitle: '백업 파일 고르기');
  final path = picked?.path;
  if (path == null || !context.mounted) return;
  final db = ref.read(databaseProvider);
  File? plainCopy;
  try {
    var source = path;
    final data = await File(path).readAsBytes();
    if (isEncryptedBackup(data)) {
      List<int>? plain;
      while (plain == null) {
        if (!context.mounted) return;
        final password = await askBackupPassword(context, confirm: false);
        if (password == null) return;
        try {
          plain = await decryptBackup(data, password);
        } on BackupPasswordException {
          if (context.mounted) showToast(context, '비밀번호가 맞지 않아요');
        } on FormatException {
          if (context.mounted) showToast(context, backupCheckMessages[BackupCheck.corrupt]!);
          return;
        }
      }
      // 풀린 사본은 앱 임시 폴더에만, 끝나면 지운다
      plainCopy = File('${(await getTemporaryDirectory()).path}/restore_${ref.read(clockProvider)().millisecondsSinceEpoch}.sqlite');
      await plainCopy.writeAsBytes(plain, flush: true);
      source = plainCopy.path;
    }
    if (!context.mounted) return;
    final check = verifyBackup(source, maxVersion: db.schemaVersion);
    if (check != BackupCheck.ok) {
      showToast(context, backupCheckMessages[check]!);
      return;
    }
    final ok = await confirm(
      context,
      title: '이 백업으로 복원할까요?',
      message: '현재 데이터를 덮어써요. 지금 데이터는 앱 안에 복원 직전 사본으로 남겨 둬요(최근 2개).',
      ok: '복원',
    );
    if (!ok || !context.mounted) return;
    final dbPath = await appDatabasePath();
    final docs = (await getApplicationDocumentsDirectory()).path;
    try {
      // 닫을 DB를 더 읽지 않게 재예약을 멈추고, 예전 데이터로 잡힌 알림을 지운다 (4.3절)
      ref.read(schedulerProvider).stop();
      await ref.read(notifierProvider).replaceAll(const []);
      await replaceDatabase(db, sourcePath: source, dbPath: dbPath, safetyPath: safetyCopyPath(docs, ref.read(clockProvider)()));
    } catch (e) {
      if (context.mounted) showToast(context, '복원하지 못했어요: $e. 앱을 다시 실행해 주세요.');
      return;
    }
  } catch (e) {
    if (context.mounted) showToast(context, '백업 파일을 읽지 못했어요: ${e.runtimeType}');
    return;
  } finally {
    if (plainCopy != null && await plainCopy.exists()) await plainCopy.delete();
    // 파일 선택기가 캐시에 만든 백업 사본 정리
    try {
      await FilePicker.clearTemporaryFiles();
    } catch (_) {}
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: const Text('복원했어요'),
      content: const Text('앱을 다시 실행하면 복원한 데이터로 열려요.'),
      actions: [TextButton(onPressed: () => SystemNavigator.pop(), child: const Text('앱 닫기'))],
    ),
  );
}

/// CSV 내보내기: 기간(논리적 날짜) 고르기 → 공유 시트.
Future<void> exportCsv(BuildContext context, WidgetRef ref) async {
  final today = ref.read(todayProvider);
  final range = await showDateRangePicker(
    context: context,
    firstDate: DateTime(2020),
    lastDate: addDays(today, 365),
    initialDateRange: DateTimeRange(start: DateTime(today.year, today.month, 1), end: today),
    helpText: 'CSV로 내보낼 기간',
  );
  if (range == null || !context.mounted) return;
  try {
    final prefs = ref.read(prefsProvider);
    final span = Span(
      dayRange(range.start, dayStartHour: prefs.dayStartHour).start,
      dayRange(range.end, dayStartHour: prefs.dayStartHour).end,
    );
    final rows = await ref.read(blockRepoProvider).inRange(span);
    final cats = {for (final c in await ref.read(categoryRepoProvider).active()) c.id: c};
    final all = await ref.read(databaseProvider).select(ref.read(databaseProvider).categories).get();
    for (final c in all) {
      cats.putIfAbsent(c.id, () => c);
    }
    final text = buildCsv(rows, cats, dayStartHour: prefs.dayStartHour);
    final dir = await getTemporaryDirectory();
    // 이전에 공유한 CSV 임시 파일 정리 (설계 24 2.6절)
    for (final old in dir.listSync()) {
      if (old is File && RegExp(r'time_tracker_\d{8}-\d{8}\.csv$').hasMatch(old.path)) await old.delete();
    }
    String d(DateTime x) => '${x.year}${x.month.toString().padLeft(2, '0')}${x.day.toString().padLeft(2, '0')}';
    final file = File('${dir.path}/time_tracker_${d(range.start)}-${d(range.end)}.csv');
    await file.writeAsString(text);
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: 'text/csv')], text: '하루칸 기록 ${rows.length}개'));
  } catch (e) {
    if (context.mounted) showToast(context, 'CSV를 만들지 못했어요: $e');
  }
}

/// 다른 화면 편의: 카테고리 맵 타입.
typedef CategoryMap = Map<int, CategoryEntry>;
