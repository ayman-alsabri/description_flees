import 'dart:typed_data';
import 'package:encrypt/encrypt.dart' as encrypt;


Uint8List _xorBytes(Uint8List data, Uint8List mask) {
  final result = Uint8List(data.length);
  for (int i = 0; i < data.length; i++) {
    result[i] = data[i] ^ mask[i % mask.length];
  }
  return result;
}

Uint8List get fixedSalt {
  // XOR-encrypted salt bytes
  final encryptedSalt = Uint8List.fromList([
    0x9a,
    0xcf,
    0x9b,
    0x9f,
    0xf1,
    0xdc,
    0xeb,
    0xc8,
    0x8f,
    0xbb,
    0x92,
    0x91,
    0xa3,
    0xbb,
    0x8a,
    0x93,
  ]);

  // secret mask (keep this complex and private)
  final mask = Uint8List.fromList([0x88, 0x6b, 0xcd, 0xf7]);

  return _xorBytes(encryptedSalt, mask);
}

encrypt.IV get fixedIV {
  // XOR-encrypted IV bytes
  final encryptedIV = Uint8List.fromList([
    0x6b,
    0x6a,
    0x4f,
    0x5a,
    0x48,
    0x68,
    0x60,
    0x6b,
    0x63,
    0x6e,
    0x75,
    0x7d,
    0x7b,
    0x66,
    0x7d,
    0x79,
  ]);

  final mask = Uint8List.fromList([0x6b, 0x6b, 0x4d, 0x59]);

  return encrypt.IV(_xorBytes(encryptedIV, mask));
}
