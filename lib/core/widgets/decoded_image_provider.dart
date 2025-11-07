// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// class DecodedImageProvider extends ImageProvider<DecodedImageProvider> {
//   final String path;
//   final Future<Uint8List> Function(String path) decodeImageFromPath;
//   final Key reloadKey;

//   const DecodedImageProvider({
//     required this.path,
//     required this.decodeImageFromPath,
//     required this.reloadKey ,
//   });

//   @override
//   Future<DecodedImageProvider> obtainKey(ImageConfiguration configuration) {
//     return SynchronousFuture(this);
//   }

//   @override
//   ImageStreamCompleter loadImage(
//     DecodedImageProvider key,
//     ImageDecoderCallback decode,
//   ) {
//     return OneFrameImageStreamCompleter(_loadAsync(key, decode));
//   }

//   Future<ImageInfo> _loadAsync(
//     DecodedImageProvider key,
//     ImageDecoderCallback decode,
//   ) async {
//     final bytes = await decodeImageFromPath(key.path);
//     if (bytes.isEmpty) throw StateError('Image bytes are empty');

//     final buffer = await ImmutableBuffer.fromUint8List(bytes);
//     final codec = await decode(buffer);
//     final frame = await codec.getNextFrame();

//     return ImageInfo(image: frame.image);
//   }

//   @override
//   bool operator ==(Object other) {
//     return other is DecodedImageProvider &&
//         path == other.path &&
//         reloadKey == other.reloadKey;
//   }

//   @override
//   int get hashCode => Object.hash(path, reloadKey);
// }
