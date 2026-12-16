import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Saves picked images on the device's app documents directory.
class StorageService {
  static const _folderName = 'user_images';

  Future<Directory> _imagesDir() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docsDir.path, _folderName));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Copies [sourcePath] into local app storage and returns the saved file name.
  Future<String> saveImage(String sourcePath) async {
    final dir = await _imagesDir();
    final ext = p.extension(sourcePath).isNotEmpty ? p.extension(sourcePath) : '.jpg';
    final fileName = '${DateTime.now().microsecondsSinceEpoch}$ext';
    final targetPath = p.join(dir.path, fileName);
    await File(sourcePath).copy(targetPath);
    return fileName;
  }

  /// Resolves a stored [fileName] (or legacy absolute path) to an existing [File].
  Future<File?> getImageFile(String? fileName) async {
    if (fileName == null || fileName.isEmpty) return null;
    if (p.isAbsolute(fileName)) {
      final file = File(fileName);
      return await file.exists() ? file : null;
    }
    final dir = await _imagesDir();
    final file = File(p.join(dir.path, fileName));
    return await file.exists() ? file : null;
  }
}
