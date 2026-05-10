import 'file_picker_utils_stub.dart'
    if (dart.library.io) 'file_picker_utils_io.dart' as impl;

import 'package:file_picker/file_picker.dart';

/// Đọc nội dung text từ file đã chọn.
/// Web: dùng bytes. Mobile: dùng path hoặc bytes.
Future<String?> readFileAsString(PlatformFile file) =>
    impl.readFileAsString(file);
