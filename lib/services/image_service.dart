import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../di.dart';
import 'logger_service.dart';

class ImageService {
  final ImagePicker _picker = ImagePicker();
  final _logger = sl<LoggerService>();

  Future<String?> pickAndSaveImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        maxHeight: 1000,
        imageQuality: 85,
      );

      if (pickedFile == null) return null;

      if (kIsWeb) {
        // On web, we cannot save to local file system in the same way.
        // We return the path which is a blob URL.
        _logger.i('Image picked on web: ${pickedFile.path}');
        return pickedFile.path;
      }

      final directory = await getApplicationDocumentsDirectory();
      final String fileName = 'avatar_${DateTime.now().millisecondsSinceEpoch}${p.extension(pickedFile.path)}';
      final String filePath = p.join(directory.path, fileName);

      final File savedImage = await File(pickedFile.path).copy(filePath);
      _logger.i('Image saved to: ${savedImage.path}');
      
      return savedImage.path;
    } catch (e, stack) {
      _logger.e('Error picking/saving image', e, stack);
      return null;
    }
  }
}
