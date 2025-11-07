import 'dart:async';
import 'dart:developer' as dev;
import 'dart:math';
import 'dart:convert';
import 'package:decription_flees/core/crypto/png_crypto.dart';
import 'package:decription_flees/core/file_serilization.dart';
import 'package:decription_flees/core/keys.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart';

/*************************************************************************
 *                                                                        *
 *          NOTE: IT ONLY ENCRYPTS THE FOLLOWING FORMATS:                 *
 *                png, jpg, jpeg, webp, gif images to                     *
 *                              png format                                *
 **************************************************************************/

/// Encrypts only the *pixel bytes* of a JPEG/PNG and returns
/// a  Uint8List that viewers will still open (as noise).
Future<Uint8List> encryptImage(String filePath, String passphrase) async {
  Uint8List? imageList;
  final pathExtention = filePath.split('.').last.toLowerCase();
  if (pathExtention != 'png') {
    imageList = await converToPngTemp(filePath);
  }
  final imageHelper = PngCrypto();

  ///encrypting
  final key = await _deriveKey(passphrase, fixedSalt);
  final encodingStopwatch = Stopwatch()..start();
  final random = MyRandom(key.bytes);
  final image = imageHelper.encryptImageFile((pixelBytes) {
    for (var i = 0; i < pixelBytes.length; i++) {
      pixelBytes[i] = pixelBytes[i] ^ key.bytes[i % key.bytes.length];
      pixelBytes[i] = (pixelBytes[i] + random.nextByte()) % 256;
    }
  }, imageList ?? filePath);

  encodingStopwatch.stop();
  dev.log('Encryption took: ${encodingStopwatch.elapsedMilliseconds} ms');

  return image;
}

/// Decrypts the pixel‐stream of an encrypted image produced above.
/// You must supply the SAME salt & iv used when encrypting.
Future<Uint8List> decryptImage(String filePath, String passphrase) async {
  if (filePath.split('.').last.toLowerCase() != 'png') {
    throw Exception('تنسيق الصورة غير مدعوم, يجب استخدام تنسيق png.');
  }

  final imageHelper = PngCrypto();

  ///decrypting
  final key = await _deriveKey(passphrase, fixedSalt);
  final decryptionStopWatch = Stopwatch()..start();
  final random = MyRandom(key.bytes);

  final image = imageHelper.decryptImageFIle((pixelBytes) {
    for (var i = 0; i < pixelBytes.length; i++) {
      pixelBytes[i] = (pixelBytes[i] + random.coNextByte()) % 256;
      pixelBytes[i] = pixelBytes[i] ^ key.bytes[i % key.bytes.length];
    }
  }, filePath);
  // pixelBytes.shuffle(random);

  decryptionStopWatch.stop();
  dev.log('Decryption took: ${decryptionStopWatch.elapsedMilliseconds} ms');

  return image;
}

Future<encrypt.Key> _deriveKey(String passphrase, Uint8List salt) async {
  final stopwatch = Stopwatch()..start();
  final pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 10000,
    bits: 256,
  );
  final newKey = await pbkdf2
      .deriveKey(secretKey: SecretKey(utf8.encode(passphrase)), nonce: salt)
      .then((key) => key.extract());
  final key = encrypt.Key(Uint8List.fromList(newKey.bytes));
  stopwatch.stop();
  dev.log('Key derivation took: ${stopwatch.elapsedMilliseconds} ms');
  return key;
}

Future<Uint8List> converToPngTemp(String path) async {
  final serializer = FileSerilization();
  final image = await serializer.decodeImageFile(path);
  if (image == null) {
    throw Exception('تنسيق الصورة غير مدعوم أو فشل فك التشفير.');
  }
  final encodedImage = encodePng(image);

  return encodedImage;
}

class MyRandom {
  late final Random _random1;
  late final Random _random2;
  MyRandom(List<int> seed) {
    final firstPart = seed.sublist(0, seed.length ~/ 2);
    _random1 = Random(
      firstPart.reduce(
        (value, element) => (value << element.bitLength) + element,
      ),
    );
    final secondPart = seed.sublist(firstPart.length - 1);
    _random2 = Random(
      secondPart.reduce(
        (value, element) => (value << element.bitLength) + element,
      ),
    );
  }

  int nextByte() => _random1.nextInt(256) ^ _random2.nextInt(256);
  int coNextByte() => 256 - (_random1.nextInt(256) ^ _random2.nextInt(256));
}
