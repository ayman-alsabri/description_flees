import 'dart:developer';

import 'package:decription_flees/core/utils.dart';
import 'package:flutter/foundation.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:decription_flees/core/encryption_utils.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

Future<Uint8List> computationCallback(List<dynamic> data) async {
  return await encryptImage(data[0] as String, data[1] as String);
}

class EncryptImageController extends GetxController {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController passphraseController = TextEditingController();

  /// New: multiple selected images
  List<XFile> images = [];

  bool isLoading = false;

  Future<void> pickImageFromGallery() async {
    final List<XFile> pickedImages = await _picker.pickMultiImage(
      requestFullMetadata: true,
    );
    if (pickedImages.isNotEmpty) {
      images.addAll(pickedImages);
      update();
    }
  }

  Future<void> captureImageWithCamera() async {
    final XFile? capturedImage = await _picker.pickImage(
      source: ImageSource.camera,
    );
    if (capturedImage != null) {
      images.add(capturedImage);
      update();
    }
  }

  void removeImageAt(int index) {
    if (index >= 0 && index < images.length) {
      images.removeAt(index);
      update();
    }
  }

  Future<void> handelImages(BuildContext context) async {
    if (images.isEmpty) {
      Fluttertoast.showToast(
        msg: 'الرجاء اختيار صورة واحدة على الأقل',
        toastLength: Toast.LENGTH_SHORT,
      );
      return;
    }
    if (passphraseController.text.trim().isEmpty) {
      Fluttertoast.showToast(
        msg: 'الرجاء إدخال عبارة المرور',
        toastLength: Toast.LENGTH_SHORT,
      );
      return;
    }

    final text = passphraseController.text.trim().replaceAll(
      RegExp(r'\s+'),
      '_',
    );
    isLoading = true;
    update();

    try {
      final temp = [...images];
      for (final image in temp) {
        final path = image.path;
        final ext = path.split('.').last.toLowerCase();
        if (ext != 'png') {
          Fluttertoast.showToast(
            msg:
                'سيتم تحويل الصورة تلقائياً إلى PNG، وقد يستغرق ذلك وقتاً إضافياً.',
            toastLength: Toast.LENGTH_LONG,
          );
        }
        final encrypted = await compute(computationCallback, [path, text]);
        final completed = await saveImage(encrypted, image.name, 'encrypted');
        images.remove(image);
        update();
        if (!completed) {
          Fluttertoast.cancel();

          Fluttertoast.showToast(msg: 'فشل حفظ الصورة: ${image.name}');
        }
      }

      // Reset after success
      images.clear();
      passphraseController.clear();
      Fluttertoast.cancel();
      Fluttertoast.showToast(msg: 'تم تشفير الصور وحفظها بنجاح');
    } catch (e) {
      Fluttertoast.showToast(
        msg:
            'حدث خطأ أثناء التشفير: ${e.toString().replaceAll('Exception: ', '')}',
        toastLength: Toast.LENGTH_LONG,
      );
      log('Encryption error: $e');
    } finally {
      isLoading = false;
      update();
    }
  }

  @override
  void onClose() {
    passphraseController.dispose();
    super.onClose();
  }
}
