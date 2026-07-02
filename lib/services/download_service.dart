import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';

class DownloadService {
  final Dio _dio = Dio();
  final Map<String, CancelToken> _tokens = {};

  Future<File> download({
    required String id,
    required String url,
    required String savePath,
    required void Function(double progress) onProgress,
  }) async {
    final token = CancelToken();
    _tokens[id] = token;
    try {
      await _dio.download(
        url,
        savePath,
        cancelToken: token,
        onReceiveProgress: (rec, total) {
          if (total > 0) onProgress(rec / total);
        },
        options: Options(receiveTimeout: const Duration(minutes: 30)),
      );
      final f = File(savePath);
      if (!await f.exists() || (await f.length()) == 0) {
        throw Exception('Download verification failed');
      }
      return f;
    } finally {
      _tokens.remove(id);
    }
  }

  void cancel(String id) => _tokens[id]?.cancel('cancelled');
}
