import 'package:decription_flees/core/utils.dart' as utils;
import 'package:decription_flees/featuers/gallary/domain/entities/image_decrypt.dart';
import 'package:decription_flees/featuers/gallary/domain/repositories/gallary_repository.dart';
import 'package:fluttertoast/fluttertoast.dart';

class GetImages {
  final GallaryRepository _repo;
  GetImages(this._repo);

  Future<List<ImageDecrypt>> call(GetImagesParams params) async {
    final result = await _repo.getGallaryImages(params);
    if (result.isLeft) {
      Fluttertoast.showToast(
        msg: result.left.message,
        toastLength: Toast.LENGTH_LONG,
      );
      return [];
    }
    return result.right;
  }
}

class GetImagesParams {
  final int page;
  final int pageSize = utils.pageSize;

  GetImagesParams({required this.page});
}
