import 'dart:io';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

class StorageService {
  static final box = Hive.box('downloads');

  static Future<Directory> dirFor(String kind) async {
    final base = await getApplicationDocumentsDirectory();
    final d = Directory('${base.path}/$kind');
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  static Future<String> targetPath(String kind, String id, String ext) async {
    final d = await dirFor(kind);
    return '${d.path}/$id.$ext';
  }

  static Map<String, dynamic>? meta(String id) =>
      (box.get(id) as Map?)?.cast<String, dynamic>();

  static Future<void> saveMeta(String id, Map<String, dynamic> data) =>
      box.put(id, data);

  static Future<void> removeMeta(String id) => box.delete(id);
}
