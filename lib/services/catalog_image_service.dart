import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class CatalogImageService {
  CatalogImageService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  static const _folderName = 'catalog_images';
  static const _maxDimension = 900;
  static const _jpgQuality = 78;

  final ImagePicker _picker;

  Future<String?> pickAndStoreFromCamera() {
    return _pickAndStore(ImageSource.camera);
  }

  Future<String?> pickAndStoreFromGallery() {
    return _pickAndStore(ImageSource.gallery);
  }

  Future<void> deleteImage(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) return;

    final file = File(imagePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<String?> _pickAndStore(ImageSource source) async {
    final picked = await _picker.pickImage(source: source);
    if (picked == null) return null;

    final bytes = await picked.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw const CatalogImageException('invalidImage');
    }

    final oriented = img.bakeOrientation(decoded);
    final resized = _resizeIfNeeded(oriented);
    final jpgBytes = img.encodeJpg(resized, quality: _jpgQuality);
    final directory = await _catalogImageDirectory();
    final fileName = 'catalog_${DateTime.now().microsecondsSinceEpoch}.jpg';
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(jpgBytes, flush: true);
    return file.path;
  }

  img.Image _resizeIfNeeded(img.Image source) {
    final longestSide = source.width > source.height
        ? source.width
        : source.height;
    if (longestSide <= _maxDimension) return source;

    if (source.width >= source.height) {
      return img.copyResize(source, width: _maxDimension);
    }

    return img.copyResize(source, height: _maxDimension);
  }

  static Future<Directory> catalogImageDirectory() => _catalogImageDirectory();

  static Future<Directory> _catalogImageDirectory() async {
    final base = await getApplicationDocumentsDirectory();
    final directory = Directory('${base.path}/$_folderName');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }
}

class CatalogImageException implements Exception {
  final String code;

  const CatalogImageException(this.code);

  @override
  String toString() => code;
}
