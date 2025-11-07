import 'package:flutter/material.dart';

class ModernDrawer extends StatelessWidget {
  final void Function()? onPickImage;
  final void Function()? onChangePassword;

  const ModernDrawer({super.key, this.onPickImage, this.onChangePassword});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: theme.colorScheme.tertiaryContainer,
              ),
              child: Image.asset(
                'assets/logo.png',
                height: 40,
                fit: BoxFit.fitWidth,
              ),
            ),

            // Pick Image
            ListTile(
              leading: const Icon(Icons.broken_image_outlined),
              title: const Text('تشفير صور'),
              onTap: onPickImage,
            ),

            // Change Password
            

            const Spacer(),

            // Footer
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    ' هذا التطبيق مجاني بالكامل.\n'
                    'يشفّر فقط محتوى الصورة المرئي ولا يشفر البيانات الوصفية (metadata).',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'تم التطوير بواسطة م. أيمن الصبري',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText.rich(
                    TextSpan(
                      text: 'للاقتراحات أو الدعم:\n',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      children: [
                        TextSpan(
                          text: 'aalsbry171@gmail.com',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
