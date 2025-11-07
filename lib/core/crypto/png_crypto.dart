import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart';

part './png_crypto_mixin.dart';

////all the following is a custom slution inspired by the image package version ^4.5.4
class PngCrypto with PngCryptoMixin {
  Uint8List decryptImageFIle(
    void Function(Uint8List pixelBytes) decrypter,
    String imagePath,
  ) {
    Uint8List rawBytes;
    Uint8List imageData;
    final file = File(imagePath);
    rawBytes = file.readAsBytesSync();
    _startDecode(rawBytes);
    imageData = _decodeFrame();
    decrypter(imageData);
    rawBytes = _constructPng(imageData);
    return rawBytes;
  }

  Uint8List encryptImageFile(
    void Function(Uint8List pixelBytes) encrypter,
    dynamic image,
  ) {
    assert(image is String || image is Uint8List, 'image path or value');
    Uint8List rawBytes;
    Uint8List imageData;
    if (image is String) {
      final file = File(image);
      rawBytes = file.readAsBytesSync();
    } else {
      rawBytes = image;
    }
    _startDecode(rawBytes);
    imageData = _decodeFrame();
    encrypter(imageData);
    rawBytes = _constructPng(imageData);
    return rawBytes;
  }

  ////////////////
  ///
  ///
  ///
  ///
  ///
  ///       encoding
  ///
  ///
  ///
  ///
  ///
  //////////////////

  OutputBuffer? output;

  Uint8List _constructPng(Uint8List rawPixelData) {
    // PNG can't encode HDR formats, and can only encode formats with fewer
    // than 8 bits if they have a palette. In the case of incompatible
    // formats, convert them to uint8.

    if (output == null) {
      output = OutputBuffer(bigEndian: true);
      _writeHeader();

      if (_info.iccpData != null) {
        _writeICCPChunk();
      }

      if (_info.palette != null) {
        _writePalette();
      }
    }

    final nc = _getNumCollorssAndNumChannels().numChannels;
    final channelBytes = (_info.bits + 7) >> 3;

    final filteredImage = Uint8List(
      (_info.width * _info.height * nc * channelBytes) + _info.height,
    );

    _filter(rawPixelData, filteredImage);

    final compressed = ZLibEncoder(level: 6).convert(filteredImage);

    for (var key in _info.textData.keys) {
      _writeTextChunk(key, _info.textData[key]!);
    }

    if (_info.pixelDimensions != null) {
      final phys =
          OutputBuffer(bigEndian: true)
            ..writeUint32(_info.pixelDimensions!.xPxPerUnit)
            ..writeUint32(_info.pixelDimensions!.yPxPerUnit)
            ..writeByte(_info.pixelDimensions!.unitSpecifier);
      _writeChunk(output!, 'pHYs', phys.getBytes());
    }

    if (_info.isAnimated) {
      throw UnimplementedError('cant accept animated png');
    }

    _writeChunk(output!, 'IDAT', compressed);

    _writeChunk(output!, 'IEND', []);
    final bytes = output!.getBytes();
    output = null;
    return bytes;
  }

  void _writeHeader() {
    // PNG file signature
    output!.writeBytes([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);

    // IHDR chunk
    final chunk =
        OutputBuffer(bigEndian: true)
          ..writeUint32(_info.width) // width
          ..writeUint32(_info.height) // height
          ..writeByte(_info.bits) // bit depth
          ..writeByte(_info.colorType)
          ..writeByte(_info.compressionMethod) // compression method: 0:deflate
          ..writeByte(_info.filterMethod) // filter method: 0:adaptive
          ..writeByte(
            _info.interlaceMethod,
          ); // interlace method: 0:no interlace
    _writeChunk(output!, 'IHDR', chunk.getBytes());
  }

  void _writeICCPChunk() {
    final chunk =
        OutputBuffer(bigEndian: true)
          // name
          ..writeBytes(_info.iccpName.codeUnits)
          ..writeByte(0) //TODO: CHECK why it is more that the decoding
          // compression
          ..writeByte(_info.iccpCompression) // 0 - deflate
          // profile data
          ..writeBytes(_info.iccpData!);

    _writeChunk(output!, 'iCCP', chunk.getBytes());
  }

  void _writePalette() {
    _writeChunk(output!, 'PLTE', _info.palette!.map((e) => e ?? 0).toList());

    if (_info.transparency != null) {
      _writeChunk(output!, 'tRNS', _info.transparency!);
    }
  }

  void _filter(Uint8List rawPixelData, Uint8List out) {
    final temp = _getNumCollorssAndNumChannels();
    final format =
        _info.bits == 1
            ? Format.uint1
            : _info.bits == 2
            ? Format.uint2
            : _info.bits == 4
            ? Format.uint4
            : _info.bits == 16
            ? Format.uint16
            : Format.uint8;
    var oi = 0;
    final filter = PngFilter.paeth;
    final buffer = rawPixelData.buffer;
    final rowStride = _getRowStride(_info.width, temp.numChannels, format);
    final nc = temp.numChannels;
    final bpp = ((nc * _info.bits) + 7) >> 3;
    final bpc = (_info.bits + 7) >> 3;

    var rowOffset = 0;
    Uint8List? prevRow;
    for (var y = 0; y < _info.height; ++y) {
      final rowBytes = Uint8List.view(buffer, rowOffset, rowStride);
      rowOffset += rowStride;

      switch (filter) {
        case PngFilter.paeth:
          oi = _filterPaeth(rowBytes, prevRow, bpc, bpp, out, oi);
          break;
        default:
          oi = _filterNone(rowBytes, bpc, out, oi);
          break;
      }
      prevRow = rowBytes;
    }
  }

  int _filterPaeth(
    Uint8List row,
    Uint8List? prevRow,
    int bpc,
    int bpp,
    Uint8List out,
    int oi,
  ) {
    out[oi++] = PngFilter.paeth.index;
    final l = row.length;
    for (var x = 0; x < l; x += bpc) {
      for (int c = 0, c2 = bpc - 1; c < bpc; ++c, --c2) {
        final x2 = x + c2;
        final p0 = x2 < bpp ? 0 : row[x2 - bpp];
        final p1 = prevRow == null ? 0 : prevRow[x2];
        final p2 = x2 < bpp || prevRow == null ? 0 : prevRow[x2 - bpp];
        final p = row[x2];
        final pi = _paethPredictor(p0, p1, p2);
        out[oi++] = (p - pi) & 0xff;
      }
    }
    return oi;
  }

  int _paethPredictor(int a, int b, int c) {
    final p = a + b - c;
    final pa = (p > a) ? p - a : a - p;
    final pb = (p > b) ? p - b : b - p;
    final pc = (p > c) ? p - c : c - p;
    if (pa <= pb && pa <= pc) {
      return a;
    } else if (pb <= pc) {
      return b;
    }
    return c;
  }

  int _filterNone(Uint8List rowBytes, int bpc, Uint8List out, int oi) {
    out[oi++] = PngFilter.none.index;
    if (bpc == 1) {
      final l = rowBytes.length;
      for (int i = 0; i < l; ++i) {
        out[oi++] = rowBytes[i];
      }
    } else {
      final l = rowBytes.length;
      for (int i = 0; i < l; i += bpc) {
        oi = _write(bpc, rowBytes, i, out, oi);
      }
    }
    return oi;
  }

  int _write(int bpc, Uint8List row, int ri, Uint8List out, int oi) {
    bpc--;
    while (bpc >= 0) {
      out[oi++] = row[ri + bpc];
      bpc--;
    }
    return oi;
  }

  void _writeChunk(OutputBuffer out, String type, List<int> chunk) {
    out
      ..writeUint32(chunk.length)
      ..writeBytes(type.codeUnits)
      ..writeBytes(chunk);
    final crc = _crc(type, chunk);
    out.writeUint32(crc);
  }

  void _writeTextChunk(String keyword, String text) {
    final chunk =
        OutputBuffer(bigEndian: true)
          ..writeBytes(latin1.encode(keyword))
          ..writeByte(0)
          ..writeBytes(latin1.encode(text));
    _writeChunk(output!, 'tEXt', chunk.getBytes());
  }

  //////////////////
  ///
  ///
  ///
  ///   decoding
  ///
  ///
  ///
  ///
  ///
  ///
  ///
  ///
  ///
  ///
  ///////////

  final _info = PngInfo();
  final idat = <int>[];
  late InputBuffer _input;
  int _progressY = 0;

  void _resetBits() {
    _bitBuffer = 0;
    _bitBufferLen = 0;
  }

  int _bitBuffer = 0;
  int _bitBufferLen = 0;

  void _startDecode(Uint8List data) {
    _input = InputBuffer(data, bigEndian: true);

    final pngHeader = _input.readBytes(8);
    const expectedHeader = [137, 80, 78, 71, 13, 10, 26, 10];
    for (var i = 0; i < 8; ++i) {
      if (pngHeader[i] != expectedHeader[i]) {
        return;
      }
    }

    while (true) {
      final inputPos = _input.position;
      var chunkSize = _input.readUint32();
      final chunkType = _input.readString(4);
      switch (chunkType) {
        case 'tEXt':
          final txtData = _input.readBytes(chunkSize).toUint8List();
          final l = txtData.length;
          for (var i = 0; i < l; ++i) {
            if (txtData[i] == 0) {
              final key = latin1.decode(txtData.sublist(0, i));
              final text = latin1.decode(txtData.sublist(i + 1));
              _info.textData[key] = text;
              break;
            }
          }
          _input.skip(4); //crc
          break;
        case 'pHYs':
          final physData = InputBuffer.from(_input.readBytes(chunkSize));
          final x = physData.readUint32();
          final y = physData.readUint32();
          final unit = physData.readByte();
          _info.pixelDimensions = PngPhysicalPixelDimensions(
            xPxPerUnit: x,
            yPxPerUnit: y,
            unitSpecifier: unit,
          );
          _input.skip(4); // CRC
          break;
        case 'IHDR':
          final hdr = InputBuffer.from(_input.readBytes(chunkSize));
          final Uint8List hdrBytes = hdr.toUint8List();
          _info.width = hdr.readUint32();
          _info.height = hdr.readUint32();
          _info.bits = hdr.readByte();
          _info.colorType = hdr.readByte();
          _info.compressionMethod = hdr.readByte();
          _info.filterMethod = hdr.readByte();
          _info.interlaceMethod = hdr.readByte();

          // Validate some of the info in the header to make sure we support
          // the proposed image data.
          if (!PngColorType.isValid(_info.colorType)) {
            return;
          }

          if (_info.filterMethod != 0) {
            return;
          }

          switch (_info.colorType) {
            case PngColorType.grayscale:
              if (![1, 2, 4, 8, 16].contains(_info.bits)) {
                return;
              }
              break;
            case PngColorType.rgb:
              if (![8, 16].contains(_info.bits)) {
                return;
              }
              break;
            case PngColorType.indexed:
              if (![1, 2, 4, 8].contains(_info.bits)) {
                return;
              }
              break;
            case PngColorType.grayscaleAlpha:
              if (![8, 16].contains(_info.bits)) {
                return;
              }
              break;
            case PngColorType.rgba:
              if (![8, 16].contains(_info.bits)) {
                return;
              }
              break;
          }

          final crc = _input.readUint32();
          final computedCrc = _crc(chunkType, hdrBytes);
          if (crc != computedCrc) {
            throw ImageException('Invalid $chunkType checksum');
          }
          break;
        case 'PLTE':
          _info.palette = _input.readBytes(chunkSize).toUint8List();
          final crc = _input.readUint32();
          final computedCrc = _crc(chunkType, _info.palette as List<int>);
          if (crc != computedCrc) {
            throw ImageException('Invalid $chunkType checksum');
          }
          break;
        case 'tRNS':
          _info.transparency = _input.readBytes(chunkSize).toUint8List();
          final crc = _input.readUint32();
          final computedCrc = _crc(chunkType, _info.transparency!);
          if (crc != computedCrc) {
            throw ImageException('Invalid $chunkType checksum');
          }
          break;
        case 'IEND':
          // End of the image.
          _input.skip(4); // CRC
          break;
        case 'gAMA':
          if (chunkSize != 4) {
            throw ImageException('Invalid gAMA chunk');
          }
          final gammaInt = _input.readUint32();
          _input.skip(4); // CRC
          // A gamma of 1.0 doesn't have any affect, so pretend we didn't get
          // a gamma in that case.
          if (gammaInt != 100000) {
            _info.gamma = gammaInt / 100000.0;
          }
          break;
        case 'IDAT':
          idat.add(inputPos);
          _input.skip(chunkSize);
          _input.skip(4); // CRC
          break;
        case 'acTL':
          throw UnimplementedError('does not support animated PNGs');
        case 'fcTL': // Frame control chunk
          throw UnimplementedError('does not support animated PNGs');
        case 'fdAT':
          throw UnimplementedError('does not support animated PNGs');
        case 'bKGD':
          if (_info.colorType == PngColorType.indexed) {
            final paletteIndex = _input.readByte();
            chunkSize--;
            final p3 = paletteIndex * 3;
            final r = _info.palette![p3]!;
            final g = _info.palette![p3 + 1]!;
            final b = _info.palette![p3 + 2]!;
            if (_info.transparency != null) {
              final isTransparent = _info.transparency!.contains(paletteIndex);
              _info.backgroundColor = ColorRgba8(
                r,
                g,
                b,
                isTransparent ? 0 : 255,
              );
            } else {
              _info.backgroundColor = ColorRgb8(r, g, b);
            }
          } else if (_info.colorType == PngColorType.grayscale ||
              _info.colorType == PngColorType.grayscaleAlpha) {
            /*int gray =*/
            _input.readUint16();
            chunkSize -= 2;
          } else if (_info.colorType == PngColorType.rgb ||
              _info.colorType == PngColorType.rgba) {
            /*int r =*/
            _input
              ..readUint16()
              /*int g =*/
              ..readUint16()
              /*int b =*/
              ..readUint16();
            chunkSize -= 24;
          }
          if (chunkSize > 0) {
            _input.skip(chunkSize);
          }
          _input.skip(4); // CRC
          break;
        case 'iCCP':
          _info.iccpName = _input.readString();
          _info.iccpCompression = _input.readByte(); // 0: deflate
          chunkSize -= _info.iccpName.length + 2;
          final profile = _input.readBytes(chunkSize);
          _info.iccpData = profile.toUint8List();
          _input.skip(4); // CRC
          break;
        default:
          //print('Skipping $chunkType');
          _input.skip(chunkSize);
          _input.skip(4); // CRC
          break;
      }

      if (chunkType == 'IEND') {
        break;
      }

      if (_input.isEOS) {
        return;
      }
    }
  }

  Uint8List _decodeFrame() {
    Uint8List imageData;

    int? width = _info.width;
    int? height = _info.height;

    if (_info.isAnimated) {
      throw UnimplementedError('does not support animated PNGs');
    }

    final dataBlocks = <Uint8List>[];
    var totalSize = 0;
    final len = idat.length;
    for (var i = 0; i < len; ++i) {
      _input.offset = idat[i];
      final chunkSize = _input.readUint32();
      final chunkType = _input.readString(4);
      final data = _input.readBytes(chunkSize).toUint8List();
      totalSize += data.length;
      dataBlocks.add(data);
      final crc = _input.readUint32();
      final computedCrc = _crc(chunkType, data);
      if (crc != computedCrc) {
        throw ImageException('Invalid $chunkType checksum');
      }
    }
    imageData = Uint8List(totalSize);
    var offset = 0;
    for (var data in dataBlocks) {
      imageData.setAll(offset, data);
      offset += data.length;
    }

    var numChannels =
        _info.colorType == PngColorType.indexed
            ? 1
            : _info.colorType == PngColorType.grayscale
            ? 1
            : _info.colorType == PngColorType.grayscaleAlpha
            ? 2
            : _info.colorType == PngColorType.rgba
            ? 4
            : 3;

    List<int> uncompressed;
    try {
      uncompressed = ZLibDecoder().convert(imageData);
    } catch (error) {
      //print(error);
      rethrow;
    }

    // input is the decompressed data.
    final input = InputBuffer(uncompressed, bigEndian: true);
    _resetBits();

    PaletteUint8? palette;

    // Non-indexed PNGs may have a palette, but it only provides a suggested
    // set of colors to which an RGB color can be quantized if not displayed
    // directly. In this case, just ignore the palette.
    if (_info.colorType == PngColorType.indexed) {
      if (_info.palette != null) {
        final p = _info.palette!;
        final numColors = p.length ~/ 3;
        final t = _info.transparency;
        final tl = t != null ? t.length : 0;
        final nc = t != null ? 4 : 3;
        palette = PaletteUint8(numColors, nc);
        for (var i = 0, pi = 0; i < numColors; ++i, pi += 3) {
          var a = 255;
          if (nc == 4 && i < tl) {
            a = t![i];
          }
          palette.setRgba(i, p[pi]!, p[pi + 1]!, p[pi + 2]!, a);
        }
      }
    }

    // grayscale images with no palette but with transparency, get
    // converted to a indexed palette image.
    if (_info.colorType == PngColorType.grayscale &&
        _info.transparency != null &&
        palette == null &&
        _info.bits <= 8) {
      final t = _info.transparency!;
      final nt = t.length;
      final numColors = 1 << _info.bits;
      palette = PaletteUint8(numColors, 4);
      // palette color are 8-bit, so convert the grayscale bit value to the
      // 8-bit palette value.
      final to8bit =
          _info.bits == 1
              ? 255
              : _info.bits == 2
              ? 85
              : _info.bits == 4
              ? 17
              : 1;
      for (var i = 0; i < numColors; ++i) {
        final g = i * to8bit;
        palette.setRgba(i, g, g, g, 255);
      }
      for (var i = 0; i < nt; i += 2) {
        final ti = ((t[i] & 0xff) << 8) | (t[i + 1] & 0xff);
        if (ti < numColors) {
          palette.set(ti, 3, 0);
        }
      }
    }

    if (_info.colorType == PngColorType.grayscale &&
        _info.transparency != null &&
        _info.bits > 8) {
      numChannels = 4;
    }

    if (_info.colorType == PngColorType.rgb && _info.transparency != null) {
      numChannels = 4;
    }

    final origW = _info.width;
    final origH = _info.height;
    _info
      ..width = width
      ..height = height;

    final w = width;
    final h = height;
    final imglst = Uint8List(w * h * numChannels * ((_info.bits + 7) >> 3));
    _progressY = 0;
    if (_info.interlaceMethod != 0) {
      _processPass(input, imglst, 0, 0, 8, 8, (w + 7) >> 3, (h + 7) >> 3);
      _processPass(input, imglst, 4, 0, 8, 8, (w + 3) >> 3, (h + 7) >> 3);
      _processPass(input, imglst, 0, 4, 4, 8, (w + 3) >> 2, (h + 3) >> 3);
      _processPass(input, imglst, 2, 0, 4, 4, (w + 1) >> 2, (h + 3) >> 2);
      _processPass(input, imglst, 0, 2, 2, 4, (w + 1) >> 1, (h + 1) >> 2);
      _processPass(input, imglst, 1, 0, 2, 2, w >> 1, (h + 1) >> 1);
      _processPass(input, imglst, 0, 1, 1, 2, w, h >> 1);
    } else {
      _process(input, imglst);
    }

    _info
      ..width = origW
      ..height = origH;

    return imglst;
  }

  // Uint8List _decodeFrame() {
  //   Uint8List imageData;

  //   if (_info.isAnimated) {
  //     throw UnimplementedError('does not support animated PNGs');
  //   }

  //   final dataBlocks = <Uint8List>[];
  //   var totalSize = 0;
  //   final len = idat.length;
  //   for (var i = 0; i < len; ++i) {
  //     _input.offset = idat[i];
  //     final chunkSize = _input.readUint32();
  //     final chunkType = _input.readString(4);
  //     final data = _input.readBytes(chunkSize).toUint8List();
  //     totalSize += data.length;
  //     dataBlocks.add(data);
  //     final crc = _input.readUint32();
  //     final computedCrc = _crc(chunkType, data);
  //     if (crc != computedCrc) {
  //       throw ImageException('Invalid $chunkType checksum');
  //     }
  //   }
  //   imageData = Uint8List(totalSize);
  //   var offset = 0;
  //   for (var data in dataBlocks) {
  //     imageData.setAll(offset, data);
  //     offset += data.length;
  //   }

  //   List<int> uncompressed;

  //   uncompressed = ZLibDecoder().convert(imageData);
  //   _resetBits();
  //   final input = InputBuffer(uncompressed, bigEndian: true);
  //   final w = _info.width;
  //   final h = _info.height;
  //   if (_info.interlaceMethod != 0) {
  //     _processPass(
  //       input,
  //       Uint8List.fromList(uncompressed),
  //       0,
  //       0,
  //       8,
  //       8,
  //       (w + 7) >> 3,
  //       (h + 7) >> 3,
  //     );
  //     _processPass(
  //       input,
  //       Uint8List.fromList(uncompressed),
  //       4,
  //       0,
  //       8,
  //       8,
  //       (w + 3) >> 3,
  //       (h + 7) >> 3,
  //     );
  //     _processPass(
  //       input,
  //       Uint8List.fromList(uncompressed),
  //       0,
  //       4,
  //       4,
  //       8,
  //       (w + 3) >> 2,
  //       (h + 3) >> 3,
  //     );
  //     _processPass(
  //       input,
  //       Uint8List.fromList(uncompressed),
  //       2,
  //       0,
  //       4,
  //       4,
  //       (w + 1) >> 2,
  //       (h + 3) >> 2,
  //     );
  //     _processPass(
  //       input,
  //       Uint8List.fromList(uncompressed),
  //       0,
  //       2,
  //       2,
  //       4,
  //       (w + 1) >> 1,
  //       (h + 1) >> 2,
  //     );
  //     _processPass(
  //       input,
  //       Uint8List.fromList(uncompressed),
  //       1,
  //       0,
  //       2,
  //       2,
  //       w >> 1,
  //       (h + 1) >> 1,
  //     );
  //     _processPass(
  //       input,
  //       Uint8List.fromList(uncompressed),
  //       0,
  //       1,
  //       1,
  //       2,
  //       w,
  //       h >> 1,
  //     );
  //   } else {
  //     _process(input, Uint8List.fromList(uncompressed));
  //   }
  //   return Uint8List.fromList(uncompressed);
  // }

  int _crc(String type, List<int> bytes) {
    final crc = _getCrc32(type.codeUnits);
    return _getCrc32(bytes, crc);
  }
}

/////////
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///
///   taken from the archive
///
///
///
/////////
