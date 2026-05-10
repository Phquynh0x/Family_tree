import 'image_storage_stub.dart'
    if (dart.library.io) 'image_storage_io.dart' as impl;

/// Lưu ảnh - chỉ path, không base64.
/// Mobile: copy vào thư mục app. Web: giữ path tạm.
class ImageStorage {
  ImageStorage._();

  static Future<String?> saveImage(String sourcePath, String memberId) =>
      impl.ImageStorage.saveImage(sourcePath, memberId);

  static Future<void> deleteImage(String? path) =>
      impl.ImageStorage.deleteImage(path);

  static bool isLocalPath(String? path) =>
      impl.ImageStorage.isLocalPath(path);
}
