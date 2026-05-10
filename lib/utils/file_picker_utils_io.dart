import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';

/// Mobile: hỗ trợ cả bytes và path
Future<String?> readFileAsString(PlatformFile file) async {
  if (file.bytes != null && file.bytes!.isNotEmpty) {
    return utf8.decode(file.bytes!);
  }
  if (file.path != null && file.path!.isNotEmpty) {
    return File(file.path!).readAsString();
  }
  return null;
}
