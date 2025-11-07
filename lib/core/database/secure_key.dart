import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureKey {
  SecureKey._privateConstructor();

  static AndroidOptions _getAndroidOptions() {
    return const AndroidOptions(encryptedSharedPreferences: true);
  }

  static final FlutterSecureStorage storage= FlutterSecureStorage(aOptions: _getAndroidOptions());
}
