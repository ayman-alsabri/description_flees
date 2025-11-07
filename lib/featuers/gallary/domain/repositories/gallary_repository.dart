import 'package:decription_flees/core/failures/failure.dart';
import 'package:decription_flees/featuers/gallary/domain/entities/image_decrypt.dart';
import 'package:decription_flees/featuers/gallary/domain/usecases/get_images.dart';
import 'package:either_dart/either.dart';

abstract class GallaryRepository {
  Future<Either<Failure, List<ImageDecrypt>>> getGallaryImages(
    GetImagesParams params,
  );
  Future<Either<Failure, int>> addImageToGallary(
    ImageDecrypt imageDecrypt,
  );
  Future<Either<Failure, int>> removeImageFromGallary(int id);
  Future<Either<Failure, ImageDecrypt>> updateImageInGallary(
    ImageDecrypt imageDecrypt,
  );
}
