import 'dart:io';

import 'package:csv/csv.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import '../core/blocks/block_info.dart';
import '../core/format.dart';
import '../core/time/day_boundary.dart';
import '../data/db/app_database.dart';
import '../data/repos/block_repo.dart';

/// 백업·복원·CSV (06-m3 2절, F-S02).

/// 백업 파일 확장자 (공유 시트에서 다른 앱이 SQLite로 오인하지 않게).
const backupExtension = 'ttbak';

String _two(int v) => v.toString().padLeft(2, '0');

String backupFileName(DateTime now) =>
    'time_tracker_${now.year}${_two(now.month)}${_two(now.day)}_${_two(now.hour)}${_two(now.minute)}.$backupExtension';

/// 현재 DB를 [targetPath]에 일관된 사본으로 쓴다 (`VACUUM INTO`, 트랜잭션 밖).
Future<File> writeBackup(AppDatabase db, String targetPath) async {
  final f = File(targetPath);
  if (await f.exists()) await f.delete();
  await db.customStatement('VACUUM INTO ?', [targetPath]);
  return f;
}

enum BackupCheck { ok, corrupt, tooNew, notOurs }

const backupCheckMessages = {
  BackupCheck.ok: '복원할 수 있어요',
  BackupCheck.corrupt: '파일이 손상됐거나 백업 파일이 아니에요',
  BackupCheck.tooNew: '더 새 버전의 앱에서 만든 백업이에요. 앱을 업데이트한 뒤 복원해 주세요',
  BackupCheck.notOurs: '이 앱의 백업 파일이 아니에요',
};

/// 복원할 파일 검증: 무결성, 스키마 버전(≤ [maxVersion]), 핵심 테이블.
BackupCheck verifyBackup(String path, {required int maxVersion}) {
  sql.Database? d;
  try {
    d = sql.sqlite3.open(path, mode: sql.OpenMode.readOnly);
    final ok = d.select('PRAGMA integrity_check').first.values.first;
    if (ok != 'ok') return BackupCheck.corrupt;
    final version = d.select('PRAGMA user_version').first.values.first as int;
    if (version > maxVersion) return BackupCheck.tooNew;
    final tables = d.select("SELECT name FROM sqlite_master WHERE type = 'table'").map((r) => r['name'] as String).toSet();
    if (!tables.containsAll({'settings', 'categories', 'time_blocks'})) return BackupCheck.notOurs;
    return BackupCheck.ok;
  } catch (_) {
    return BackupCheck.corrupt;
  } finally {
    d?.close();
  }
}

/// 복원: 현재 DB를 [safetyPath]에 남기고, DB를 닫은 뒤 [dbPath]를 [sourcePath]로 바꾼다.
/// 호출 뒤에는 DB를 쓸 수 없으므로 앱을 다시 시작해야 한다.
Future<void> replaceDatabase(AppDatabase db, {required String sourcePath, required String dbPath, required String safetyPath}) async {
  await writeBackup(db, safetyPath);
  await db.close();
  for (final suffix in const ['-wal', '-shm', '-journal']) {
    final f = File('$dbPath$suffix');
    if (await f.exists()) await f.delete();
  }
  final tmp = File('$dbPath.restoring');
  await File(sourcePath).copy(tmp.path);
  renewSyncIdentity(tmp.path);
  await tmp.rename(dbPath);
}

/// 복원한 사본이 다른 기기의 동기화 ID를 물려받지 않게 (설계 21 4-1절):
/// 기기 ID를 새로 만들고, 받은 파일 기록·마지막 동기화를 지운다. 연결 계정은 유지.
/// v6 이전 백업에는 `sync_meta`가 없어 건너뛴다(열 때 마이그레이션이 새 ID를 만든다).
void renewSyncIdentity(String path) {
  final d = sql.sqlite3.open(path);
  try {
    final has = d.select("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'sync_meta'").isNotEmpty;
    if (!has) return;
    d.execute("UPDATE sync_meta SET v = lower(hex(randomblob(16))) WHERE k = 'device_id'");
    d.execute("DELETE FROM sync_meta WHERE k LIKE 'seen:%' OR k = 'last_sync_at'");
  } finally {
    d.close();
  }
}

/// CSV 머리줄.
const csvHeader = ['날짜', '종류', '카테고리', '카테고리 종류', '시작', '끝', '분', '제목', '메모', '목표 상태', '원인'];

const _typeNames = {CategoryType.focus: '집중', CategoryType.waste: '낭비', CategoryType.neutral: '일반'};
const _statusNames = {'pending': '예정', 'done': '했음', 'skipped': '안 했음', 'auto': '자동'};

/// 블록 → CSV 문자열 (UTF-8 BOM 포함, 엑셀 한글 깨짐 방지). 날짜는 논리적 날짜.
String buildCsv(List<TimeBlock> rows, Map<int, CategoryEntry> cats, {required int dayStartHour}) {
  String dt(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    return '${d.year}-${_two(d.month)}-${_two(d.day)} ${formatClock(d)}';
  }

  final data = <List<Object?>>[
    csvHeader,
    for (final b in rows)
      [
        () {
          final d = logicalDateOf(DateTime.fromMillisecondsSinceEpoch(b.startAt), dayStartHour: dayStartHour);
          return '${d.year}-${_two(d.month)}-${_two(d.day)}';
        }(),
        b.kind == 'plan' ? '목표' : '기록',
        cats[b.categoryId]?.name ?? '',
        _typeNames[categoryTypeOf(cats[b.categoryId]?.type ?? 'neutral')],
        dt(b.startAt),
        dt(b.endAt),
        (b.endAt - b.startAt) ~/ 60000,
        b.title ?? '',
        b.note ?? '',
        b.planStatus == null ? '' : _statusNames[b.planStatus] ?? b.planStatus,
        decodeTags(b.tags).join(' '),
      ],
  ];
  return '\uFEFF${csv.encode(data)}';
}
