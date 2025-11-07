import 'dart:typed_data';
import 'package:equatable/equatable.dart';

class ImageDecrypt implements Equatable {
  final int id;
  final String imagePath;
  String? specificPassphrase;
  Uint8List decryptedBytes;
  bool isLoading = false;
  bool isSaving = false;
  bool isDeleting = false;

  bool get hasSpeceificPassPhrase =>
      specificPassphrase != null && specificPassphrase!.isNotEmpty;

  ImageDecrypt({
    required this.id,
    required this.imagePath,
    required this.specificPassphrase,
    required this.decryptedBytes,
  });

  ImageDecrypt copyWith({
    int? id,
    String? imagePath,
    String? specificPassphrase,
    Uint8List? decryptedBytes,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ImageDecrypt(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      specificPassphrase: specificPassphrase ?? this.specificPassphrase,
      decryptedBytes: decryptedBytes ?? this.decryptedBytes,
    );
  }

  @override
  List<Object?> get props => [id, imagePath];

  @override
  bool? get stringify => false;
}
