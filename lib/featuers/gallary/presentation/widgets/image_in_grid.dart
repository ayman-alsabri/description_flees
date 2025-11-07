import 'dart:io';

import 'package:decription_flees/core/utils.dart';
import 'package:decription_flees/featuers/gallary/domain/entities/image_decrypt.dart';
import 'package:decription_flees/featuers/gallary/presentation/controllers/gallery_controller.dart';
import 'package:decription_flees/featuers/gallary/presentation/views/display_images_full.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' show basename;

class ImageInGrid extends StatelessWidget {
  final int index;
  final bool isSelected;
  const ImageInGrid({
    required super.key,
    required this.index,
    required this.isSelected,
  });

  Future<void> _displayFullScreen(BuildContext context) async {
    try {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DisplayImagesFull(initalIndex: index),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      // prompt specific passphrase
      Fluttertoast.showToast(msg: 'حدث خطأ أثناء عرض الصورة: ${e.toString()}');
    }
  }

  Future<void> _changeSpecificPhrase(
    BuildContext context,
    GalleryController controller,
    ImageDecrypt image,
  ) async {
    final input = await showDialog<String>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('ادخل مفتاح التشفير الخاص'),
            content: TextFormField(
              controller:
                  controller.specificPassphraseController
                    ..text = image.specificPassphrase ?? '',
              decoration: InputDecoration(hintText: 'مفتاح التشفير'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(null),
                child: Text('إلغاء'),
              ),
              TextButton(
                onPressed: () async {
                  final input = controller.specificPassphraseController.text
                      .trim()
                      .replaceAll(RegExp(r'\s+'), '_');
                  Navigator.of(context).pop(input);
                },
                child: Text('تأكيد'),
              ),
            ],
          ),
    );
    if (input != null && context.mounted) {
      controller.setSpecificPassphrase(index, input);
      // retry
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GetBuilder<GalleryController>(
      key: key,
      id: 'image$index',
      builder: (controller) {
        final image = controller.images[index];
        return GestureDetector(
          onDoubleTap: () => _changeSpecificPhrase(context, controller, image),
          // onLongPress: () => _deleteImage(image, context, controller),
          onTap: image.isLoading ? null : () => _displayFullScreen(context),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: AnimatedScale(
                  duration: Duration(milliseconds: 100),
                  scale: isSelected ? 0.95 : 1,
                  child: Container(
                    padding:
                        (image.isDeleting || image.isSaving)
                            ? EdgeInsets.all(8)
                            : EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    foregroundDecoration:
                        isSelected
                            ? BoxDecoration(
                              color: theme.colorScheme.primaryContainer
                                  .withValues(alpha: 0.4),
                              border: Border.all(
                                color: theme.colorScheme.primary,
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            )
                            : null,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child:
                        image.isLoading
                            ? Center(child: CircularProgressIndicator())
                            : image.isDeleting
                            ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,

                                children: [
                                  Text(
                                    'جاري حذف الصورة...',
                                    style: TextStyle(
                                      color: theme.colorScheme.error,
                                      fontSize: 12,
                                    ),
                                  ),
                                  SizedBox(height: 4),

                                  LinearProgressIndicator(
                                    color: theme.colorScheme.error,
                                    backgroundColor:
                                        theme.colorScheme.errorContainer,
                                  ),
                                ],
                              ),
                            )
                            : image.isSaving
                            ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'جاري حفظ الصورة...',
                                    style: TextStyle(
                                      color: theme.colorScheme.tertiary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  LinearProgressIndicator(
                                    color: theme.colorScheme.tertiary,
                                    backgroundColor:
                                        theme.colorScheme.tertiaryContainer,
                                  ),
                                ],
                              ),
                            )
                            : Image.memory(
                              image.decryptedBytes,
                              errorBuilder:
                                  (context, error, stackTrace) =>
                                      Icon(Icons.hourglass_empty_rounded),
                              filterQuality: FilterQuality.low,

                              fit: BoxFit.cover,
                            ),
                  ),
                ),
              ),
              if (image.specificPassphrase != null &&
                  image.specificPassphrase!.isNotEmpty)
                Positioned(
                  top: -8,
                  right: -8,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${image.specificPassphrase}',
                      style: TextStyle(
                        color: theme.colorScheme.onPrimary,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
