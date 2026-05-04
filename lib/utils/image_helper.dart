import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' as io;

ImageProvider getImageProvider(String? url) {
  if (url == null || url.isEmpty) {
    return const AssetImage('assets/placeholder.png'); // Fallback
  }

  if (url.startsWith('http') || kIsWeb) {
    // On web, even local files are often blob URLs or similar
    return NetworkImage(url);
  }

  return FileImage(io.File(url));
}
