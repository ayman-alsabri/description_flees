import 'dart:developer';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

const _platform = MethodChannel('media-scanner');

const pageSize = 20;

late final String tempDirectoryPath;

String formatItemCount(int count) {
  return Intl.plural(
    count,
    zero: 'لا عناصر',
    one: 'عنصر واحد',
    two: 'عنصرين',
    few: '$count عناصر',
    many: '$count عنصر',
    other: '$count عنصر',
    name: 'formatItemCount',
    args: [count],
    locale: 'ar',
  );
}

Future<bool> saveImage(
  dynamic bytes,
  String oldName,
  String folderName, [
  bool showToast = true,
]) async {
  assert(
    bytes is Uint8List || bytes is String,
    'Bytes must be of type Uint8List',
  );
  try {
    // Read and encrypt the image bytes

    // Build the downloads/cyphered directory pa  th (Windows example)
    final imageName = 'encrypted_${oldName.split('.').first}.png';
    final directory = Directory(
      "/storage/emulated/0/Pictures/Encryption Flees/$folderName",
    )..createSync(recursive: true);
    final newPath = '${directory.path}/$imageName';
    if (bytes is String) {
      File(bytes).copySync(newPath);
    } else {
      final file = File(newPath)..writeAsBytesSync(bytes, flush: true);
    }
    await _platform.invokeMethod('scanFile', {
      'path': newPath,
      'mime': 'image/png',
    });

    Fluttertoast.cancel();
    Fluttertoast.showToast(
      msg: 'تم حفظ الصورة في $newPath',
      toastLength: Toast.LENGTH_LONG,
    );

    return true;
  } catch (e) {
    log(e.toString());
    Fluttertoast.cancel();
    Fluttertoast.showToast(
      msg: 'خطأ في حفظ الصورة: ${e.toString()}',
      toastLength: Toast.LENGTH_LONG,
    );

    return false;
  }
}
