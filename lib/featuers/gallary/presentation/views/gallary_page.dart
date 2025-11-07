import 'package:decription_flees/core/widgets/drawer.dart';
import 'package:decription_flees/featuers/encryptImage/presentation/views/encrypt_image_view.dart';
import 'package:decription_flees/featuers/gallary/presentation/controllers/gallery_controller.dart';
import 'package:decription_flees/featuers/gallary/presentation/controllers/key_focus_controller.dart';
import 'package:decription_flees/featuers/gallary/presentation/widgets/haeder.dart';
import 'package:decription_flees/featuers/gallary/presentation/widgets/image_in_grid.dart';

import 'package:drag_select_grid_view/drag_select_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    MediaQuery.sizeOf(context).width; // for initalizing Get.width
    final statusBrightnes =
        theme.brightness == Brightness.light
            ? Brightness.dark
            : Brightness.light;
    final keyController = Get.find<KeyFocusController>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        final resutl = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text('هل تريد الخروج؟'),
              content: Text('الخروج من المعرض سيؤدي إلى فقدان التشفير الحالي.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text('نعم'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text('لا'),
                ),
              ],
            );
          },
        );
        if (resutl != true || !context.mounted) return;
        Navigator.pop(context);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarIconBrightness: statusBrightnes,
          systemNavigationBarIconBrightness: statusBrightnes,

          statusBarColor: theme.colorScheme.tertiaryContainer,
          systemNavigationBarColor: theme.colorScheme.surface,
        ),
        // sy
        child: Scaffold(
          drawer: ModernDrawer(
            onPickImage:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EncryptImageView()),
                ),
          ),
          body: SafeArea(
            child: NestedScrollView(
              headerSliverBuilder:
                  (context, innerBoxIsScrolled) => [
                    SliverPersistentHeader(
                      pinned: true,

                      delegate: HeaderDelegate(title: 'المعرض'),
                    ),
                  ],
              body: Obx(() {
                return InkWell(
                  autofocus: false,
                  canRequestFocus: false,
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  onTap:
                      keyController.isFocued.value
                          ? () => keyController.dispatchFocus(context)
                          : null,
                  child: IgnorePointer(
                    ignoring: keyController.isFocued.value,
                    child: GetBuilder<GalleryController>(
                      id: 'galleryGrid',
                      builder: (controller) {
                        if (controller.images.isEmpty) {
                          return Center(child: Text('لا توجد صور مشفرة بعد'));
                        }
                        return SingleChildScrollView(
                          controller: controller.scrollController,
                          child: DragSelectGridView(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            gridController: controller.selectionController,
                            padding: EdgeInsets.all(12),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,                              
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  childAspectRatio: 1.0,
                                ),
                            itemCount: controller.images.length,
                            itemBuilder: (context, index, isSelected) {
                              final image = controller.images[index];
                              
                              return ImageInGrid(
                                isSelected: isSelected,
                                key: ValueKey(image.id),
                                index: index,
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
