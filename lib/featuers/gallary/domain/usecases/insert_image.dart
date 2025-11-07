import 'package:decription_flees/featuers/gallary/domain/entities/image_decrypt.dart';
import 'package:decription_flees/featuers/gallary/domain/repositories/gallary_repository.dart';
import 'package:fluttertoast/fluttertoast.dart';

class InsertImage {
  final GallaryRepository repository;

  InsertImage(this.repository);

  Future<ImageDecrypt?> call(ImageDecrypt image) async {
    final result = await repository.addImageToGallary(image);
    if (result.isLeft) {
      Fluttertoast.showToast(msg: result.left.message,toastLength: Toast.LENGTH_LONG);
      return null; // Insertion failed
    }
    return image.copyWith(id: result.right); // Insertion successful
  }
}
