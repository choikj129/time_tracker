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
import 'backup.dart';
import 'notifier.dart';
import 'scheduler.dart';

/// 설정 "데이터" 화면 동작 (F-S02, 06-m3 2절). 기기 기능(공유 시트·파일 선택)을 쓰므로 실기기에서 확인.

/// 백업 파일 만들기 → 내 저장장치에 저장 (복원과 같은 "내 파일", 2026-12-02).
Future<void> exportBackup(BuildContext context, WidgetRef ref) async {
  try {
    final dir = await getTemporaryDirectory();
    final now = ref.read(clockProvider)();
    final name = backupFileName(now);
    final file = File('${dir.path}/$name');
    Object? saved;
    try {
      await writeBackup(ref.read(databaseProvider), file.path);
      saved = await FilePicker.saveFile(fileName: name, bytes: await file.readAsBytes(), dialogTitle: '백업 파일 저장');
    } finally {
      // 임시 사본은 실패해도 지운다 (설계 24 2.6절)
      if (await file.exists()) await file.delete();
    }
    if (saved != null && context.mounted) showToast(context, '내 파일에 저장했어요');
  } catch (e) {
    if (context.mounted) showToast(context, '백업을 만들지 못했어요: $e');
  }
}

/// 백업에서 복원: 파일 고르기 → 검증 → 확인 → 교체 → 다시 시작 안내.
Future<void> restoreBackup(BuildContext context, WidgetRef ref) async {
  final picked = await FilePicker.pickFile(dialogTitle: '백업 파일 고르기');
  final path = picked?.path;
  if (path == null || !context.mounted) return;
  final db = ref.read(databaseProvider);
  final check = verifyBackup(path, maxVersion: db.schemaVersion);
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
    await replaceDatabase(db, sourcePath: path, dbPath: dbPath, safetyPath: safetyCopyPath(docs, ref.read(clockProvider)()));
  } catch (e) {
    if (context.mounted) showToast(context, '복원하지 못했어요: $e. 앱을 다시 실행해 주세요.');
    return;
  } finally {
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
