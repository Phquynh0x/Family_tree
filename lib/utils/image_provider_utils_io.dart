import 'dart:io';

import 'package:flutter/material.dart';

/// Mobile: hỗ trợ NetworkImage (URL) và FileImage (path local)
ImageProvider? getImageProvider(String pathOrUrl) {
  if (pathOrUrl.isEmpty) return null;
  if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
    return NetworkImage(pathOrUrl);
  }
  final file = File(pathOrUrl);
  if (!file.existsSync()) return null;
  return FileImage(file);
}
