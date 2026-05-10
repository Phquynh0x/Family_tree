import 'image_provider_utils_stub.dart'
    if (dart.library.io) 'image_provider_utils_io.dart' as impl;

import 'package:flutter/material.dart';

/// Trả về ImageProvider phù hợp cho [pathOrUrl].
/// - http/https: NetworkImage
/// - Đường dẫn file local: FileImage (chỉ mobile)
/// - Web với file path: null (hiển thị placeholder)
ImageProvider? getImageProvider(String pathOrUrl) => impl.getImageProvider(pathOrUrl);
