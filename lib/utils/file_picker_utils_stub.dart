import 'dart:convert';

import 'package:file_picker/file_picker.dart';

/// Web: chỉ hỗ trợ bytes (path thường null)
Future<String?> readFileAsString(PlatformFile file) async {
  if (file.bytes != null && file.bytes!.isNotEmpty) {
    return utf8.decode(file.bytes!);
  }
  return null;
}
