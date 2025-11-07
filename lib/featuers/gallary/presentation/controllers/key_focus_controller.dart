import 'package:decription_flees/featuers/gallary/presentation/controllers/gallery_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class KeyFocusController extends GetxController {
  final GalleryController galleryController;
  KeyFocusController(this.galleryController);
  final isFocued = false.obs;
  final isObscure = true.obs;

  final TextEditingController textController = TextEditingController();
  final FocusNode focusNode = FocusNode();

  void dispatchFocus(BuildContext context) {
    // When focus is lost, ask confirmation.
    if (isFocued.value) {
      Future.microtask(() async {
        if (!context.mounted) return;
        bool confirm = await _showConfirmationDialog(
          context,
          'حفظ المفتاح',
          'سيتم حفظ المفتاح الذي أدخلته',
          'حفظ',
          'متابعة التعديل',
        );
        // If not confirmed, re-request focus.
        if (!confirm) {
          focusNode.requestFocus();
          return;
        }
        focusNode.unfocus();
        isFocued.value = false;
        galleryController.generalPassphrase = textController.text;
      });
    }
  }

  Future<void> attemptToFocus(BuildContext context) async {
    // Only ask to focus if not already editable.
    if (!isFocued.value) {
      bool confirm = await _showConfirmationDialog(
        context,
        'تعديل المفتاح',
        'هل تريد تعديل المفتاح؟',
      );
      if (confirm) {
        isFocued.value = true;
        focusNode.requestFocus();
      }
    }
  }

  Future<bool> _showConfirmationDialog(
    BuildContext context,
    String title,
    String content, [
    String? confirm,
    String? cancel,
  ]) async {
    bool? result = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(title),
            content: Text(content),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(cancel ?? 'لا'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(confirm ?? 'نعم'),
              ),
            ],
          ),
    );
    return result ?? false;
  }

  void toggleVisibility() {
    isObscure.value = !isObscure.value;
  }

  @override
  void onClose() {
    textController.dispose();
    super.onClose();
  }
}
