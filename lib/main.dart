import 'dart:io';

import 'package:decription_flees/app_lock_screen.dart';
import 'package:decription_flees/core/database/app_database.dart';
import 'package:decription_flees/core/theme/theme.dart';
import 'package:decription_flees/core/utils.dart';
import 'package:decription_flees/featuers/gallary/di.dart';
import 'package:decription_flees/featuers/gallary/presentation/views/gallary_page.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:path_provider/path_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tempDirectoryPath = (await getTemporaryDirectory()).path;
  final tempDir = Directory(tempDirectoryPath)..createSync(recursive: true);
  await tempDir.delete(recursive: true);
  Intl.defaultLocale = 'ar_EG';
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AppDatabase());
    GallaryDi.init();
    MaterialTheme theme = MaterialTheme();

    return MaterialApp(
      theme: theme.light(),
      darkTheme: theme.dark(),
      themeMode: ThemeMode.system,
      title: 'Encryption Flees',
      locale: const Locale('ar', 'EG'),
      supportedLocales: const [Locale('ar', 'EG')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: AppLockScreen(child: GalleryPage()),
    );
  }
}
