import 'dart:io';
import 'dart:math';

import 'package:decription_flees/core/utils.dart';
import 'package:decription_flees/core/database/secure_key.dart';
import 'package:decription_flees/core/encryption_utils.dart';
import 'package:decription_flees/featuers/gallary/domain/entities/image_decrypt.dart';
import 'package:decription_flees/featuers/gallary/domain/usecases/delete_image.dart';
import 'package:decription_flees/featuers/gallary/domain/usecases/get_images.dart';
import 'package:decription_flees/featuers/gallary/domain/usecases/insert_image.dart';
import 'package:decription_flees/featuers/gallary/domain/usecases/update_image.dart';
import 'package:decription_flees/featuers/gallary/presentation/controllers/key_focus_controller.dart';
import 'package:drag_select_grid_view/drag_select_grid_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

Future<Uint8List> computationCallback(List<dynamic> data) async {
  return await decryptImage(data[0] as String, data[1] as String);
}

class GalleryController extends GetxController {
  final InsertImage _insertImage;
  final GetImages _getImages;
  final UpdateImage _updateImage;
  final DeleteImage _deleteImage;

  final _picker = ImagePicker();
  final scrollController = ScrollController(initialScrollOffset: 0);
  final selectionController = DragSelectGridViewController();
  final specificPassphraseController = TextEditingController();

  GalleryController(
    this._insertImage,
    this._getImages,
    this._updateImage,
    this._deleteImage,
  );

  int currentPage = -1;
  int scrollBuffer = 0;
  int _visibleStart = 0;
  int _visibleEnd = 0;
  double get screenWidth =>
      WidgetsBinding
          .instance
          .platformDispatcher
          .views
          .first
          .display
          .size
          .width /
      WidgetsBinding
          .instance
          .platformDispatcher
          .views
          .first
          .display
          .devicePixelRatio;

  bool canLoadMore = true;
  String _generalPassphrase = '';
  final List<ImageDecrypt> images = <ImageDecrypt>[];
  String get generalPassphrase => _generalPassphrase;
  set generalPassphrase(String value) {
    if (value.trim() == _generalPassphrase) return;
    _generalPassphrase = value;
    SecureKey.storage
        .write(key: 'key', value: value)
        .then((_) => _manageMemory(true));
  }

  Future<void> pickImages() async {
    final List<XFile> picks = await _picker.pickMultiImage();
    if (images.length > 25) {
      Fluttertoast.showToast(msg: 'اقصى عدد ملفات هو 25');
      return;
    }

    final Directory appDir = await getApplicationDocumentsDirectory();
    for (var file in picks) {
      final fileExtention = file.path.split('.').last;
      final isSupported = fileExtention.toLowerCase() == 'png';
      if (!isSupported) {
        Fluttertoast.cancel();
        Fluttertoast.showToast(msg: 'تنسيق $fileExtention غير مدعوم');
        continue;
      }
      final String newPath = join(
        appDir.path,
        basename(file.path),
      ); // Or give a custom name
      if (images.any((image) => image.imagePath == newPath)) {
        Fluttertoast.showToast(
          msg: 'الملف ${basename(file.path)} موجود بالفعل',
        );
        continue;
      }

      final image = ImageDecrypt(
        id: 0, // ID will be set later when inserted into the database
        imagePath: newPath,
        specificPassphrase: '',
        decryptedBytes: Uint8List(0), // Placeholder for decrypted bytes
      );
      final result = await _insertImage(image);
      if (result == null) continue;
      File(file.path).copySync(newPath);
      images.add(result);
    }
    update(['galleryGrid']);
    _onScroll();
  }

  Future<void> decodeImageAt(int index) async {
    final image = images[index];
    if (!image.hasSpeceificPassPhrase) image.specificPassphrase = null;
    image.isLoading = true;
    update(['image$index']);
    final path = image.imagePath;
    final pass = (image.specificPassphrase ?? generalPassphrase)
        .trim()
        .replaceAll(RegExp(r'\s+'), '_');
    if (pass.isEmpty) {
      image.decryptedBytes = File(image.imagePath).readAsBytesSync();
      image.isLoading = false;
      update(['image$index']);
      return;
    }
    try {
      final data = await compute(computationCallback, [path, pass]);
      if (!images.contains(image)) return;
      final newIndex = images.indexOf(image);
      image.decryptedBytes = data;
      image.isLoading = false;
      update(['image$newIndex']);
    } catch (e) {
      if (!images.contains(image)) return;
      final newIndex = images.indexOf(image);
      image.isLoading = false;
      update(['image$newIndex']);
      Fluttertoast.showToast(
        msg: e.toString().replaceAll('Exception: ', ''),
        toastLength: Toast.LENGTH_LONG,
      );
    }
  }

  Future<void> deleteImage(ImageDecrypt image) async {
    image.isDeleting = true;
    update(['image${images.indexOf(image)}']);
    final result = await _deleteImage(DeleteImageParams(imageId: image.id));
    if (result == null) {
      return;
    }
    images.remove(image);
    image.isDeleting = false;
    update(['galleryGrid', 'image${images.indexOf(image)}']);
  }

  Future<void> deleteSelectedImages(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('تأكيد الحذف'),
          content: Text(
            'هل أنت متأكد من حذف ${formatItemCount(selectionController.value.selectedIndexes.length)}؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('إلغاء'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('حذف'),
            ),
          ],
        );
      },
    );
    if (result != true) return;

    final selectedImages =
        selectionController.value.selectedIndexes
            .map((index) => images[index])
            .toList();
    if (selectedImages.isEmpty) return;

    final futures = selectedImages.map(deleteImage).toList();
    await Future.wait(futures);
    selectionController.clear();
  }

  Future<void> saveSelectedImages(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('تأكيد الحفظ'),
          content: Text(
            'هل أنت متأكد من حفظ ${formatItemCount(selectionController.value.selectedIndexes.length)}؟\n\n سيتم حفظ نسخة من الملفات بعد فك تشفيرها باستخدام المفتاح المطبق.',
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('إلغاء'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('حفظ'),
            ),
          ],
        );
      },
    );
    if (result != true) return;

    final selectedImages =
        selectionController.value.selectedIndexes
            .map((index) => images[index])
            .toList();

    final futures = selectedImages.map((image) async {
      final bytes = image.decryptedBytes;
      if (bytes.isEmpty) return false;
      image.isSaving = true;
      update(['image${images.indexOf(image)}']);
      final result = await saveImage(
        bytes,
        basename(image.imagePath),
        'decrypted',
        false,
      );
      image.isSaving = false;
      update(['image${images.indexOf(image)}']);
      return result;
    });

    final results = await Future.wait(futures);
    if (results.every((result) => result)) {
      Fluttertoast.showToast(msg: 'تم حفظ الصور بنجاح');
    } else {
      Fluttertoast.showToast(msg: 'فشل في حفظ بعض الصور');
    }
  }

  Future<void> setSpecificPassphrase(int index, String pass) async {
    final image = images[index];
    if (image.specificPassphrase == pass) return;

    final result = await _updateImage(image.copyWith(specificPassphrase: pass));

    if (result == null) return;
    images[index] = result;
    if (images[index].specificPassphrase == generalPassphrase &&
        (image.specificPassphrase?.isNotEmpty ?? true)) {
      return;
    }

    image.isLoading = true;
    update(['image$index']);
    await decodeImageAt(index);
    image.isLoading = false;
    update(['image$index']);
  }

  Future<void> _fetchImages() async {
    final fetchedImages = await _getImages(
      GetImagesParams(page: currentPage + 1),
    );
    if (fetchedImages.isEmpty || fetchedImages.length < pageSize) {
      canLoadMore = false;
    }
    if (fetchedImages.isNotEmpty) {
      images.addAll(fetchedImages);
      currentPage++;
      update(['galleryGrid']);
    }
  }

  void _onScroll() {
    final itemHeight = screenWidth / 3; // 3 sqare items per row
    final firstIndex = (scrollController.offset / itemHeight).floor() * 3;
    final visibleCount =
        ((scrollController.position.viewportDimension) / itemHeight).ceil() * 3;

    final newStart = (firstIndex - scrollBuffer).clamp(0, images.length);
    final newEnd = (firstIndex + visibleCount + scrollBuffer).clamp(
      0,
      images.length,
    );

    if (newStart != _visibleStart || newEnd != _visibleEnd) {
      _visibleStart = newStart;
      _visibleEnd = newEnd;
      _manageMemory(); // updates which images hold bytes
    }
  }

  bool isManagingMemory = false;
  bool hasCallWhileManagingMemory = false;

  Future<void> _manageMemory([bool forceDecoding = false]) async {
    if (isManagingMemory) {
      hasCallWhileManagingMemory = true;
      return;
    }
    isManagingMemory = true;
    for (int i = 0; i < images.length; i += 3) {
      final futures = <Future Function()>[];
      for (int j = i; j < min(i + 3, images.length); j++) {
        final img = images[j];
        if (j >= _visibleStart && j <= _visibleEnd) {
        // Load if nulle
          if (img.decryptedBytes.isEmpty && !img.isLoading) {
            futures.add(() => decodeImageAt(j));
          } else if (forceDecoding) {
        futures.add(() => decodeImageAt(j));
      }
        } else {
          // Unload bytes to free memory
          images[j].decryptedBytes = Uint8List(0);
          update(['image$j']);
        }
      }

      if (hasCallWhileManagingMemory &&
          (i > _visibleEnd || i < _visibleStart)) {
        break; // Stop if we have a call while managing memory
      }
      await Future.wait(futures.map((f) => f()));
      futures.clear();
    }
    isManagingMemory = false;
    if (hasCallWhileManagingMemory) {
      hasCallWhileManagingMemory = false;
      await _manageMemory(forceDecoding);
    }
  }

  @override
  void onInit() {
    _fetchImages().then(
      (_) => {_visibleStart = 0, _visibleEnd = min(images.length - 1, 3 * 7)},
    );
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
              scrollController.position.maxScrollExtent - 100 &&
          canLoadMore) {
        _fetchImages();
      }
      _onScroll();
    });
    SecureKey.storage.read(key: 'key').then((value) {
      generalPassphrase = value ?? '';
      if (generalPassphrase.isEmpty || value == null) return;
      Get.find<KeyFocusController>().textController.text = value;
      update(['header', 'galleryGrid']);
    });
    selectionController.addListener(() {
      update(['header']);
    });

    super.onInit();
  }

  @override
  void onClose() {
    scrollController.removeListener(() {});
    scrollController.dispose();
    selectionController.removeListener(() {});
    selectionController.dispose();
    specificPassphraseController.dispose();
    images.clear();
    super.onClose();
  }
}
