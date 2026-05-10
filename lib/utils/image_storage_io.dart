import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Mobile: copy ảnh vào thư mục app, trả về path.
class ImageStorage {
  ImageStorage._();

  static const String _subDir = 'members_images';

  static Future<Directory> get _imagesDir async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, _subDir);
    return Directory(path)..createSync(recursive: true);
  }

  static Future<String?> saveImage(String sourcePath, String memberId) async {
    try {
      final source = File(sourcePath);
      if (!await source.exists()) return null;

      final ext = p.extension(sourcePath).toLowerCase();
      final safeExt = ['.jpg', '.jpeg', '.png', '.gif', '.webp'].contains(ext)
          ? ext
          : '.jpg';

      final dir = await _imagesDir;
      final destPath = p.join(dir.path, '$memberId$safeExt');
      await source.copy(destPath);
      return destPath;
    } catch (_) {
      return null;
    }
  }

  static Future<void> deleteImage(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }

  static bool isLocalPath(String? path) {
    if (path == null || path.isEmpty) return false;
    return !path.startsWith('http://') && !path.startsWith('https://');
  }
}
