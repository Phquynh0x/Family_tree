/// Web: không có filesystem, trả về path gốc (tạm).
class ImageStorage {
  ImageStorage._();

  static Future<String?> saveImage(String sourcePath, String memberId) async {
    return sourcePath; // Web: giữ path tạm, không copy được
  }

  static Future<void> deleteImage(String? path) async {}

  static bool isLocalPath(String? path) {
    if (path == null || path.isEmpty) return false;
    return !path.startsWith('http://') && !path.startsWith('https://');
  }
}
