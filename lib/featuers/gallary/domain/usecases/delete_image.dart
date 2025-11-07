import 'package:decription_flees/featuers/gallary/domain/repositories/gallary_repository.dart';
import 'package:fluttertoast/fluttertoast.dart';

class DeleteImage {
  final GallaryRepository _repository;
  DeleteImage(this._repository);

  Future<int?> call(DeleteImageParams params) async {
    final result = await _repository.removeImageFromGallary(params.imageId);
    if (result.isLeft) {
      Fluttertoast.showToast(msg: result.left.message);
      return null;
    }
    return result.right;
  }
}

class DeleteImageParams {
  final int imageId;
  DeleteImageParams({required this.imageId});
}
