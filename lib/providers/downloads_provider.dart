import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/download_status.dart';
import '../services/download_service.dart';
import '../services/storage_service.dart';

class DownloadsProvider extends ChangeNotifier {
  final _service = DownloadService();
  final Map<String, DownloadInfo> _items = {};

  DownloadInfo info(String id) => _items[id] ?? const DownloadInfo();

  Future<void> load() async {
    for (final key in StorageService.box.keys) {
      final m = StorageService.meta(key.toString());
      if (m == null) continue;
      final path = m['path'] as String?;
      if (path != null && File(path).existsSync()) {
        _items[key.toString()] = DownloadInfo(
          state: DownloadState.downloaded,
          progress: 1,
          localPath: path,
          bytes: m['bytes'] as int?,
          completedAt: DateTime.tryParse(m['completedAt'] ?? ''),
        );
      } else {
        await StorageService.removeMeta(key.toString());
      }
    }
    notifyListeners();
  }

  Future<void> start({
    required String id,
    required String url,
    required String kind, // audio|pdf|gallery
    required String ext,
  }) async {
    if (info(id).state == DownloadState.downloaded) return;
    _items[id] = const DownloadInfo(state: DownloadState.downloading);
    notifyListeners();
    try {
      final path = await StorageService.targetPath(kind, id, ext);
      final file = await _service.download(
        id: id,
        url: url,
        savePath: path,
        onProgress: (p) {
          _items[id] = _items[id]!.copyWith(progress: p);
          notifyListeners();
        },
      );
      final bytes = await file.length();
      _items[id] = DownloadInfo(
        state: DownloadState.downloaded,
        progress: 1,
        localPath: file.path,
        bytes: bytes,
        completedAt: DateTime.now(),
      );
      await StorageService.saveMeta(id, {
        'path': file.path,
        'bytes': bytes,
        'completedAt': DateTime.now().toIso8601String(),
        'kind': kind,
      });
    } catch (e) {
      _items[id] = DownloadInfo(state: DownloadState.failed, progress: 0);
    }
    notifyListeners();
  }

  void cancel(String id) {
    _service.cancel(id);
    _items[id] = const DownloadInfo();
    notifyListeners();
  }

  Future<void> delete(String id) async {
    final i = _items[id];
    if (i?.localPath != null) {
      final f = File(i!.localPath!);
      if (await f.exists()) await f.delete();
    }
    await StorageService.removeMeta(id);
    _items.remove(id);
    notifyListeners();
  }

  List<MapEntry<String, DownloadInfo>> allDownloaded() => _items.entries
      .where((e) => e.value.state == DownloadState.downloaded)
      .toList();
}
