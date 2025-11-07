import 'package:decription_flees/core/utils.dart';
import 'package:decription_flees/featuers/gallary/presentation/controllers/gallery_controller.dart';
import 'package:decription_flees/featuers/gallary/presentation/widgets/key_placer.dart';
import 'package:flutter/material.dart';
import 'dart:math';

import 'package:get/get.dart';

class HeaderDelegate extends SliverPersistentHeaderDelegate {
  final String title;

  HeaderDelegate({required this.title});

  @override
  double get minExtent => kToolbarHeight + _minExtentExtra; // AppBar height + flexible space

  static double _minExtentExtra = 16;
  @override
  double get maxExtent => 166;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final double animationValue =
        ((1 - (shrinkOffset) / (maxExtent - minExtent))).clamp(0, 1);

    final theme = Theme.of(context);
    return GetBuilder<GalleryController>(
      id: 'header',
      builder: (controller) {
        final selection = controller.selectionController.value;
        if (selection.isSelecting) {
          _minExtentExtra = 16 + 48;
        } else {
          _minExtentExtra = 16;
        }
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _BackgroundPainter(
                stripeColor: theme.colorScheme.primaryContainer,
                stripeWidth: 8.0,
                backgroundColor: theme.colorScheme.tertiaryContainer,
                animationValue: animationValue,
              ),
            ),

            // Background with a Flutter logo
            if (!selection.isSelecting)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 32),
                alignment: Alignment.topCenter,
                child: Opacity(
                  opacity: animationValue * animationValue,
                  child: IgnorePointer(
                    ignoring: animationValue < 0.6,
                    child: KeyPlacer(),
                  ),
                ),
              )
            else
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 32),
                alignment: Alignment.topCenter,
                child: RichText(
                  text: TextSpan(
                    style: DefaultTextStyle.of(context).style.copyWith(
                      color: theme.colorScheme.onTertiaryContainer,
                      fontSize: 4 * animationValue + 12,
                    ),
                    children: [
                      TextSpan(text: 'تم تحديد '),
                      TextSpan(
                        text: formatItemCount(selection.amount),
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: ' من '),
                      TextSpan(
                        text: formatItemCount(controller.images.length),
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),

            // Positioned AppBar with title
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Row(
                spacing: 4,
                children: [
                  IconButton.filledTonal(
                    tooltip: selection.isSelecting ? 'حذف الصور' : 'القائمة',
                    style: IconButton.styleFrom(
                      backgroundColor: theme.colorScheme.tertiary.withValues(
                        alpha: selection.isSelecting ? 0.3 : 0,
                      ),
                    ),
                    icon: Icon(
                      selection.isSelecting ? Icons.delete : Icons.menu_rounded,
                      color: theme.colorScheme.onTertiaryContainer,
                    ),
                    onPressed:
                        () =>
                            selection.isSelecting
                                ? controller.deleteSelectedImages(context)
                                : Scaffold.of(context).openDrawer(),
                  ),

                  Expanded(
                    child: Align(
                      alignment:
                          selection.isSelecting
                              ? Alignment.center
                              : Alignment(animationValue, 0),
                      child: Text(
                        title,
                        style: TextStyle.lerp(
                          theme.textTheme.headlineLarge,
                          theme.textTheme.headlineSmall,
                          animationValue,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    style: IconButton.styleFrom(
                      backgroundColor: theme.colorScheme.tertiary.withValues(
                        alpha: 0.3,
                      ),
                    ),
                    icon: Icon(
                      selection.isSelecting ? Icons.save_rounded : Icons.filter,
                      color: theme.colorScheme.onTertiaryContainer,
                    ),
                    onPressed:
                        () =>
                            selection.isSelecting
                                ? controller.saveSelectedImages(context)
                                : controller.pickImages(),
                    tooltip:
                        selection.isSelecting ? 'تحميل الصور' : 'إضافة صور',
                  ),
                ],
              ),
            ),

            // Flexible space at the bottom
          ],
        );
      },
    );
  }

  @override
  bool shouldRebuild(covariant HeaderDelegate oldDelegate) {
    return title != oldDelegate.title;
  }
}

class _BackgroundPainter extends CustomPainter {
  final Color stripeColor;
  final double stripeWidth;
  final Color backgroundColor;
  final Random random = Random();
  final double animationValue;

  _BackgroundPainter({
    required this.stripeColor,
    required this.stripeWidth,
    required this.backgroundColor,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipPath(
      Path.combine(
        PathOperation.difference,

        Path()
          ..addRect(Rect.fromLTWH(0, 0, size.width, size.height + 16))
          ..close(),
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(0, size.height, size.width, size.height),
              Radius.elliptical(20, 16),
            ),
          )
          ..close(),
      ),
    );
    canvas.drawColor(backgroundColor, BlendMode.srcOver);
  }

  @override
  bool shouldRepaint(covariant _BackgroundPainter oldDelegate) {
    return stripeColor != oldDelegate.stripeColor ||
        stripeWidth != oldDelegate.stripeWidth;
  }
}
