import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:decription_flees/featuers/encryptImage/presentation/controllers/encrypt_image_controller.dart';

class EncryptImageView extends StatefulWidget {
  const EncryptImageView({super.key});

  @override
  State<EncryptImageView> createState() => _EncryptImageViewState();
}

class _EncryptImageViewState extends State<EncryptImageView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تشفير الصور')),
      body: GetBuilder<EncryptImageController>(
        init: EncryptImageController(),
        builder: (controller) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Encryption passphrase
                TextField(
                  controller: controller.passphraseController,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    labelText: 'مفتاح التشفير',
                    hintText: 'أدخل مفتاح التشفير',
                    border: OutlineInputBorder(),
                    floatingLabelAlignment: FloatingLabelAlignment.start,
                  ),
                ),
                const SizedBox(height: 16),

                // Buttons for picking or capturing images
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed:
                            controller.isLoading
                                ? null
                                : controller.pickImageFromGallery,
                        icon: const Icon(Icons.photo),
                        label: const Text('اختر من المعرض'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed:
                            controller.isLoading
                                ? null
                                : controller.captureImageWithCamera,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('التقاط صورة'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Selected images list
                if (controller.images.isNotEmpty)
                  Expanded(
                    child: GridView.builder(
                      cacheExtent: 500,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: controller.images.length,

                      itemBuilder: (context, index) {
                        return Stack(
                          alignment: Alignment.topLeft,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                cacheHeight: 200,
                                File(controller.images[index].path),
                                height: 160,
                                width: 120,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 4,
                              left: 4,
                              child: InkWell(
                                onTap: () => controller.removeImageAt(index),
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.black54,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  )
                else
                  Spacer(),

                // Encrypt button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        controller.isLoading || controller.images.isEmpty
                            ? null
                            : () => controller.handelImages(context),
                    child:
                        controller.isLoading
                            ? const CircularProgressIndicator()
                            : const Text('تشفير الصور'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
