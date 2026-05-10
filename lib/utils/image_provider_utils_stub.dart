import 'package:flutter/material.dart';

/// Web: không hỗ trợ FileImage, trả về null cho file path
ImageProvider? getImageProvider(String pathOrUrl) {
  if (pathOrUrl.isEmpty) return null;
  if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
    return NetworkImage(pathOrUrl);
  }
  return null; // file path trên web - dùng placeholder
}
