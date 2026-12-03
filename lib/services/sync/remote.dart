import 'dart:async';

import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;

import 'sync_engine.dart' show Snapshot;

/// 원격 파일 하나 (설계 20 3.4절).
class RemoteFile {
  const RemoteFile(this.id, this.name, this.modified);

  final String id;
  final String name;

  /// 수정 표시(드라이브 modifiedTime ISO 문자열 등). 바뀌었는지만 본다.
  final String modified;
}

/// 동기화 파일 저장소.
abstract class SyncRemote {
  Future<List<RemoteFile>> list();
  Future<List<int>> download(String id);

  /// [existingId]가 있으면 그 파일을 바꾼다. 새/바뀐 파일 id.
  Future<String> upload(String name, List<int> bytes, {String? existingId});

  Future<void> deleteAll();
}

/// 동기화 파일 이름: `tt-<기기ID>.json.gz`.
String syncFileName(String deviceId) => 'tt-$deviceId.json.gz';

String? deviceOfFile(String name) =>
    name.startsWith('tt-') && name.endsWith('.json.gz') ? name.substring(3, name.length - '.json.gz'.length) : null;

/// 테스트용 (같은 객체를 두 DB가 나눠 쓰면 두 기기처럼).
class MemoryRemote implements SyncRemote {
  final files = <String, (String, List<int>, int)>{}; // id → (이름, 내용, 판)
  var _next = 0;
  var _version = 0;
  bool failing = false;
  int downloads = 0;

  void _check() {
    if (failing) throw http.ClientException('오프라인');
  }

  @override
  Future<List<RemoteFile>> list() async {
    _check();
    return [for (final e in files.entries) RemoteFile(e.key, e.value.$1, '${e.value.$3}')];
  }

  @override
  Future<List<int>> download(String id) async {
    _check();
    downloads++;
    return files[id]!.$2;
  }

  @override
  Future<String> upload(String name, List<int> bytes, {String? existingId}) async {
    _check();
    final id = existingId != null && files.containsKey(existingId) ? existingId : 'f${_next++}';
    files[id] = (name, bytes, ++_version);
    return id;
  }

  @override
  Future<void> deleteAll() async {
    _check();
    files.clear();
  }
}

/// 구글 드라이브 appDataFolder (scope `drive.appdata`).
class DriveRemote implements SyncRemote {
  DriveRemote(http.Client client) : _api = drive.DriveApi(client);

  final drive.DriveApi _api;
  static const _space = 'appDataFolder';

  @override
  Future<List<RemoteFile>> list() async {
    final out = <RemoteFile>[];
    String? page;
    do {
      final r = await _api.files.list(spaces: _space, q: "name contains 'tt-'", $fields: 'nextPageToken, files(id, name, modifiedTime)', pageToken: page);
      for (final f in r.files ?? const <drive.File>[]) {
        out.add(RemoteFile(f.id!, f.name ?? '', f.modifiedTime?.toIso8601String() ?? ''));
      }
      page = r.nextPageToken;
    } while (page != null);
    return out;
  }

  @override
  Future<List<int>> download(String id) async {
    final media = await _api.files.get(id, downloadOptions: drive.DownloadOptions.fullMedia) as drive.Media;
    final bytes = <int>[];
    await for (final chunk in media.stream) {
      bytes.addAll(chunk);
      // 너무 큰 파일은 받다가 멈춘다 (설계 24 2.1절)
      if (bytes.length > Snapshot.maxFileBytes) throw const FormatException('동기화 파일이 너무 큼');
    }
    return bytes;
  }

  @override
  Future<String> upload(String name, List<int> bytes, {String? existingId}) async {
    final media = drive.Media(Stream.value(bytes), bytes.length, contentType: 'application/gzip');
    if (existingId != null) {
      final f = await _api.files.update(drive.File(), existingId, uploadMedia: media);
      return f.id!;
    }
    final f = await _api.files.create(drive.File(name: name, parents: [_space]), uploadMedia: media);
    return f.id!;
  }

  @override
  Future<void> deleteAll() async {
    for (final f in await list()) {
      await _api.files.delete(f.id);
    }
  }
}
