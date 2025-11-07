import 'dart:typed_data';

import 'package:decription_flees/featuers/gallary/domain/entities/image_decrypt.dart';

class ImageDecryptModel extends ImageDecrypt {
  ImageDecryptModel({
    required super.id,
    required super.imagePath,
    required super.specificPassphrase,
    Uint8List? decryptedBytes,
  }) : super(decryptedBytes: decryptedBytes ?? Uint8List(0));

  factory ImageDecryptModel.fromEntity(ImageDecrypt entity) {
    return ImageDecryptModel(
      id: entity.id,
      imagePath: entity.imagePath,
      specificPassphrase:
          (entity.specificPassphrase == null ||
                  entity.specificPassphrase!.isEmpty)
              ? null
              : entity.specificPassphrase,
      decryptedBytes: entity.decryptedBytes,
    );
  }

  @override
  ImageDecryptModel copyWith({
    int? id,
    String? imagePath,
    String? specificPassphrase,
    Uint8List? decryptedBytes,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ImageDecryptModel(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      specificPassphrase: specificPassphrase ?? this.specificPassphrase,
      decryptedBytes: decryptedBytes ?? this.decryptedBytes,

      
    );
  }
}
