import 'package:decription_flees/core/failures/failure.dart';
import 'package:decription_flees/featuers/gallary/data/dataSourses/images_decrypt_dao.dart';
import 'package:decription_flees/featuers/gallary/data/models/image_decrypt_model.dart';
import 'package:decription_flees/featuers/gallary/domain/entities/image_decrypt.dart';
import 'package:decription_flees/featuers/gallary/domain/repositories/gallary_repository.dart';
import 'package:decription_flees/featuers/gallary/domain/usecases/get_images.dart';
import 'package:either_dart/either.dart';

class GallaryRepositoryImp implements GallaryRepository {
  final ImagesDecryptDao loacalDataSource;
  GallaryRepositoryImp(this.loacalDataSource);
  @override
  Future<Either<Failure, int>> addImageToGallary(
    ImageDecrypt imageDecrypt,
  ) async {
    try {
      final id = await loacalDataSource.insertImage(
        ImageDecryptModel.fromEntity(imageDecrypt),
      );
      return Right(id);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ImageDecrypt>>> getGallaryImages(
    GetImagesParams params,
  ) async {
    try {
      final images = await loacalDataSource.getPaginatedImages(
        params.page,
        params.pageSize,
      );
      return Right(images);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> removeImageFromGallary(int id)async {
    try {
      final result = await loacalDataSource.deleteImage(id);
      if (result > 0) {
        return Right(result);
      } else {
        return Left(Failure("خطأ في حذف الصورة"));
      }
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ImageDecrypt>> updateImageInGallary(
    ImageDecrypt imageDecrypt,
  ) async {
    try {
      final updated = await loacalDataSource.updateImage(
        ImageDecryptModel.fromEntity(imageDecrypt),
      );
      if (updated) {
        return Right(imageDecrypt);
      } else {
        return Left(Failure("خطأ في تحديث الصورة"));
      }
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }
}
