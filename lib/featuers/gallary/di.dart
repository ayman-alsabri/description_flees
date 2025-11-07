import 'package:decription_flees/featuers/gallary/data/dataSourses/images_decrypt_dao.dart';
import 'package:decription_flees/featuers/gallary/data/repositories/gallary_repository_imp.dart';
import 'package:decription_flees/featuers/gallary/domain/repositories/gallary_repository.dart';
import 'package:decription_flees/featuers/gallary/domain/usecases/delete_image.dart';
import 'package:decription_flees/featuers/gallary/domain/usecases/get_images.dart';
import 'package:decription_flees/featuers/gallary/domain/usecases/insert_image.dart';
import 'package:decription_flees/featuers/gallary/domain/usecases/update_image.dart';
import 'package:decription_flees/featuers/gallary/presentation/controllers/gallery_controller.dart';
import 'package:decription_flees/featuers/gallary/presentation/controllers/key_focus_controller.dart';
import 'package:get/get.dart';

class GallaryDi {
  GallaryDi._();

  static void init() {
    // Register dependencies for the gallery feature
    Get.lazyPut(() => ImagesDecryptDao(Get.find()), fenix: true);
    Get.lazyPut<GallaryRepository>(() => GallaryRepositoryImp(Get.find()), fenix: true);

    /// usecase
    Get.lazyPut(() => GetImages(Get.find()), fenix: true);
    Get.lazyPut(() => UpdateImage(Get.find()), fenix: true);
    Get.lazyPut(() => InsertImage(Get.find()), fenix: true);
    Get.lazyPut(() => DeleteImage(Get.find()), fenix: true);

    /// controller
    Get.lazyPut(
      () => GalleryController(Get.find(), Get.find(), Get.find(),Get.find()),
      fenix: true,
    );
    Get.lazyPut(() => KeyFocusController(Get.find()),);
  }
}
