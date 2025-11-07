import 'dart:typed_data';

import 'package:decription_flees/core/supported_extentions_enum.dart';
import 'package:get/utils.dart';
import 'package:image/image.dart';

class FileSerilization {
  static final FileSerilization _instance = FileSerilization._internal();
  FileSerilization._internal();
  factory FileSerilization() => _instance;

  Future<Image?> decodeImageFile(String filePath) async {
    final ext = _getSupportedExtension(filePath);
    if (ext == null) return null;
    switch (ext) {
      case SupportedExtentions.png:
        return decodePngFile(filePath);
      case SupportedExtentions.jpeg:
      case SupportedExtentions.jpg:
        return decodeJpgFile(filePath);
      case SupportedExtentions.gif:
        return decodeGifFile(filePath);
    }
  }

  Future<Uint8List?> encodeImage(Image image, String filePath) async {
    final ext = _getSupportedExtension(filePath);
    if (ext == null) return null;
    switch (ext) {
      case SupportedExtentions.png:
        return encodePng(image);
      case SupportedExtentions.jpeg:
      case SupportedExtentions.jpg:
        return encodeJpg(image);
      case SupportedExtentions.gif:
        return encodeGif(image);
    }
  }

  SupportedExtentions? _getSupportedExtension(String filePath) {
    final ext = filePath.split('.').last.toLowerCase();
    return SupportedExtentions.values.firstWhereOrNull(
      (supportedExtention) => supportedExtention.name == ext,
    );
  }
}
