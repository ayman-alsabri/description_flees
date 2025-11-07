import 'package:decription_flees/featuers/gallary/presentation/controllers/key_focus_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class KeyPlacer extends StatelessWidget {
  const KeyPlacer({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<KeyFocusController>();
    return Obx(() {
      return Row(
        children: [
          // Wrap the TextField with GestureDetector.
          IconButton.outlined(
            style: IconButton.styleFrom(
              side: BorderSide(
                color: Theme.of(context).colorScheme.tertiary,
                width: 1.0,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
            onPressed: controller.toggleVisibility,
            icon: Icon(
              color: Theme.of(context).colorScheme.tertiary,
              controller.isObscure.value
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
            ),
          ),
          const SizedBox(width: 4.0),
          Expanded(
            child: GestureDetector(
              onTap:
                  controller.isFocued.value
                      ? null
                      : () {
                        // Trigger the confirmation dialog to focus.

                        controller.attemptToFocus(context);
                      },
              child: AbsorbPointer(
                absorbing: !controller.isFocued.value,
                child: TextField(
                  onSubmitted: (value) => controller.dispatchFocus(context),
                  focusNode: controller.focusNode,
                  controller: controller.textController,
                  onTapOutside: (event) => controller.dispatchFocus(context),
                  obscureText: controller.isObscure.value,
                  readOnly: !controller.isFocued.value,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  decoration: InputDecoration(
                    labelText: 'مفتاح التشفير',
                    alignLabelWithHint: true,
                    labelStyle: TextStyle(
                      color: Theme.of(
                        context,
                      ).colorScheme.tertiary.withValues(alpha: 0.7),

                    ),


                    enabledBorder: OutlineInputBorder(
                      gapPadding: 8,
                      borderRadius: BorderRadius.all(Radius.circular(8.0)),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.tertiary,
                        width: 1.0,
                      ),
                    ),
                    border: OutlineInputBorder(
                      gapPadding: 8,
                      borderRadius: BorderRadius.all(Radius.circular(8.0)),

                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.secondary,
                        width: 1.0,
                      ),
                    ),
                    suffixIcon: Icon(
                      Icons.key_rounded,
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}
