import 'dart:async';
import 'dart:ui';

import 'package:decription_flees/core/utils.dart';
import 'package:decription_flees/featuers/gallary/domain/entities/image_decrypt.dart';
import 'package:decription_flees/featuers/gallary/presentation/controllers/gallery_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

class DisplayImagesFull extends StatefulWidget {
  final int initalIndex;
  const DisplayImagesFull({super.key, required this.initalIndex});

  @override
  State<DisplayImagesFull> createState() => _DisplayImagesFullState();
}

class _DisplayImagesFullState extends State<DisplayImagesFull> {
  final controller = Get.find<GalleryController>();

  late final pageController = PageController(
    initialPage: widget.initalIndex,
    keepPage: false,
  );
  final TextEditingController fileNameController = TextEditingController();
  bool _areOptionsVisible = false;
  bool _isSaving = false;
  bool _isDeleting = false;
  Timer? _hideOptionsTimer;
  final systemOptions = [
    () => SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive),
    () => SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge),
  ];

  void triggerOptions() {
    _hideOptionsTimer?.cancel();
    if (_areOptionsVisible) {
      setState(() {
        _areOptionsVisible = false;
        systemOptions[0]();
      });
    } else {
      systemOptions[1]();
      setState(() {
        _areOptionsVisible = true;
      });
    }
  }

  Future<void> handleSaveImage(ImageDecrypt image) async {
    setState(() {
      _isSaving = true;
    });
    fileNameController.text = image.imagePath.split('/').last.split('.').first;
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('ادخل اسم الصورة'),
          content: TextField(
            controller: fileNameController,
            decoration: InputDecoration(hintText: 'اسم الصورة'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('إلغاء'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('حفظ'),
            ),
          ],
        );
      },
    );
    final newName = fileNameController.text.trim().replaceAll('/', '_');
    if (newName.isEmpty) {
      Fluttertoast.showToast(msg: 'الرجاء إدخال الاسم');
    }

    final completed = await saveImage(
      image.decryptedBytes,
      '$newName.${image.imagePath.split('.').last}',
      'decrypted',
    );
    setState(() {
      _isSaving = false;
    });
    if (completed) {
      Fluttertoast.showToast(msg: 'تم حفظ الصورة بنجاح');
    } else {
      Fluttertoast.showToast(msg: 'فشل في حفظ الصورة');
    }
  }

  Future<void> handelDeleteImage(ImageDecrypt image) async {
    setState(() {
      _isDeleting = true;
    });
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('تأكيد الحذف'),
          content: Text(
            'هل أنت متأكد من حذف هذه الصورة؟\n\n سيتم حذفها فقط من داخل التطبيق وليس من تخزين الجهاز.',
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
    if (confirmed == true) {
      await controller.deleteImage(image);
      Fluttertoast.showToast(msg: 'تم حذف الصورة بنجاح');
    }
    setState(() {
      _isDeleting = false;
    });
  }

  @override
  void initState() {
    systemOptions[0]();
    super.initState();
  }

  @override
  void dispose() {
    _hideOptionsTimer?.cancel();
    systemOptions[1]();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusBrightnes =
        theme.brightness == Brightness.light
            ? Brightness.dark
            : Brightness.light;
    final bgColor =
        theme.brightness == Brightness.light ? Colors.white : Colors.black;
    final onBgColor =
        theme.brightness == Brightness.dark ? Colors.white : Colors.black;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: bgColor.withAlpha(1),
        systemNavigationBarContrastEnforced: true,
        systemStatusBarContrastEnforced: true,
        statusBarIconBrightness: statusBrightnes,
        systemNavigationBarIconBrightness: statusBrightnes,
      ),

      child: Scaffold(
        backgroundColor: bgColor.withAlpha(1),
        body: GestureDetector(
          onTap: triggerOptions,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PhotoViewGallery.builder(
                wantKeepAlive: false,
                backgroundDecoration: BoxDecoration(color: bgColor),
                gaplessPlayback: true,
                pageController: pageController,
                scrollPhysics: BouncingScrollPhysics(),
                itemCount: controller.images.length,
                builder: (context, index) {
                  final image = controller.images[index];
                  return PhotoViewGalleryPageOptions(
                    minScale: PhotoViewComputedScale.contained * 1.0001,
                    maxScale: 100.0,
                    imageProvider: MemoryImage(image.decryptedBytes),
                    errorBuilder: (context, error, stackTrace) => Icon(Icons.hourglass_empty_rounded, color: onBgColor),
                  );
                },
              ),
              AnimatedPositioned(
                bottom: _areOptionsVisible ? 0 : -100,
                height: 100,
                left: 0,
                right: 0,
                curve: Curves.easeInOut,
                duration: Duration(milliseconds: 250),
                child: ClipRect(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color: bgColor.withAlpha(10),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        color: bgColor.withAlpha(10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            IconButton(
                              icon:
                                  _isSaving
                                      ? CircularProgressIndicator()
                                      : Icon(Icons.save, color: onBgColor),
                              onPressed:
                                  _isSaving || _isDeleting
                                      ? null
                                      : () {
                                        final currentIndex =
                                            pageController.page?.round();
                                        if (currentIndex == null) return;
                                        final image =
                                            controller.images[currentIndex];
                                        handleSaveImage(image);
                                      },
                            ),
                            IconButton(
                              icon:
                                  _isDeleting
                                      ? CircularProgressIndicator(
                                        color: theme.colorScheme.error,
                                      )
                                      : Icon(Icons.delete, color: onBgColor),
                              onPressed:
                                  _isSaving || _isDeleting
                                      ? null
                                      : () {
                                        final currentIndex =
                                            pageController.page?.round();
                                        if (currentIndex == null) return;
                                        final image =
                                            controller.images[currentIndex];
                                        handelDeleteImage(image);
                                      },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
