part of './png_crypto.dart';

mixin PngCryptoMixin {
  ({int numColors, int numChannels}) _getNumCollorssAndNumChannels() {
    final _info = (this as PngCrypto)._info;
    int numColors;
    int numChannels =
        _info.colorType == PngColorType.indexed
            ? 1
            : _info.colorType == PngColorType.grayscale
            ? 1
            : _info.colorType == PngColorType.grayscaleAlpha
            ? 2
            : _info.colorType == PngColorType.rgba
            ? 4
            : 3;

    PaletteUint8? palette;

    if (_info.colorType == PngColorType.indexed) {
      if (_info.palette != null) {
        final p = _info.palette!;
        final t = _info.transparency;
        numColors = p.length ~/ 3;
        numChannels = t != null ? 4 : 3;
        palette = PaletteUint8(numColors, numChannels);
      }
    }
    if (_info.colorType == PngColorType.grayscale &&
        _info.transparency != null &&
        palette == null &&
        _info.bits <= 8) {
      numColors = 1 << _info.bits;
      numChannels = 4;
    }

    if (_info.colorType == PngColorType.grayscale &&
        _info.transparency != null &&
        _info.bits > 8) {
      numChannels = 4;
    }

    if (_info.colorType == PngColorType.rgb && _info.transparency != null) {
      numChannels = 4;
    }
    if (_info.colorType == PngColorType.rgb && _info.bits <= 8) {
      numColors = 1 << (3 * _info.bits);
    } else if (_info.colorType == PngColorType.rgb && _info.bits > 8) {
      numColors = 256;
    } else if (_info.colorType == PngColorType.grayscaleAlpha &&
        _info.bits <= 8) {
      numColors = 1 << (2 * _info.bits);
    } else if (_info.colorType == PngColorType.grayscaleAlpha &&
        _info.bits > 8) {
      numColors = 256;
    } else {
      numColors = 0;
    }
    return (numColors: numColors, numChannels: numChannels);
  }

  int _getRowStride(int width, int numChannels, Format format) =>
      (format == Format.uint1)
          ? ((width * numChannels) / 8).ceil()
          : (format == Format.uint2)
          ? ((width * numChannels) / 4).ceil()
          : (format == Format.uint4)
          ? ((width * numChannels) / 2).ceil()
          : width * numChannels * formatSize[format]!;

  ////////////////////////////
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
  /////////////
  // Read a number of bits from the input stream.
  int _readBits(InputBuffer input, int numBits) {
    if (numBits == 0) {
      return 0;
    }

    if (numBits == 8) {
      return input.readByte();
    }

    if (numBits == 16) {
      return input.readUint16();
    }

    // not enough buffer
    while ((this as PngCrypto)._bitBufferLen < numBits) {
      if (input.isEOS) {
        throw ImageException('Invalid PNG data.');
      }

      // input byte
      final octet = input.readByte();

      // concat octet
      (this as PngCrypto)._bitBuffer =
          octet << (this as PngCrypto)._bitBufferLen;
      (this as PngCrypto)._bitBufferLen += 8;
    }

    // output byte
    final mask =
        (numBits == 1)
            ? 1
            : (numBits == 2)
            ? 3
            : (numBits == 4)
            ? 0xf
            : (numBits == 8)
            ? 0xff
            : (numBits == 16)
            ? 0xffff
            : 0;

    final octet =
        ((this as PngCrypto)._bitBuffer >>
            ((this as PngCrypto)._bitBufferLen - numBits)) &
        mask;

    (this as PngCrypto)._bitBufferLen -= numBits;

    return octet;
  }

  // Read the next pixel from the input stream.
  void _readPixel(InputBuffer input, List<int> pixel) {
    switch ((this as PngCrypto)._info.colorType) {
      case PngColorType.grayscale:
        pixel[0] = _readBits(input, (this as PngCrypto)._info.bits);
        return;
      case PngColorType.rgb:
        pixel[0] = _readBits(input, (this as PngCrypto)._info.bits);
        pixel[1] = _readBits(input, (this as PngCrypto)._info.bits);
        pixel[2] = _readBits(input, (this as PngCrypto)._info.bits);
        return;
      case PngColorType.indexed:
        pixel[0] = _readBits(input, (this as PngCrypto)._info.bits);
        return;
      case PngColorType.grayscaleAlpha:
        pixel[0] = _readBits(input, (this as PngCrypto)._info.bits);
        pixel[1] = _readBits(input, (this as PngCrypto)._info.bits);
        return;
      case PngColorType.rgba:
        pixel[0] = _readBits(input, (this as PngCrypto)._info.bits);
        pixel[1] = _readBits(input, (this as PngCrypto)._info.bits);
        pixel[2] = _readBits(input, (this as PngCrypto)._info.bits);
        pixel[3] = _readBits(input, (this as PngCrypto)._info.bits);
        return;
    }

    throw ImageException(
      'Invalid color type: ${(this as PngCrypto)._info.colorType}.',
    );
  }

  // Get the color with the list of components.
  void _setPixel(Pixel p, List<int> raw) {
    switch ((this as PngCrypto)._info.colorType) {
      case PngColorType.grayscale:
        if ((this as PngCrypto)._info.transparency != null &&
            (this as PngCrypto)._info.bits > 8) {
          final t = (this as PngCrypto)._info.transparency!;
          final a = ((t[0] & 0xff) << 24) | (t[1] & 0xff);
          final g = raw[0];
          p.setRgba(g, g, g, g != a ? p.maxChannelValue : 0);
          return;
        }
        p.setRgb(raw[0], 0, 0);
        return;
      case PngColorType.rgb:
        final r = raw[0];
        final g = raw[1];
        final b = raw[2];

        if ((this as PngCrypto)._info.transparency != null) {
          final t = (this as PngCrypto)._info.transparency!;
          final tr = ((t[0] & 0xff) << 8) | (t[1] & 0xff);
          final tg = ((t[2] & 0xff) << 8) | (t[3] & 0xff);
          final tb = ((t[4] & 0xff) << 8) | (t[5] & 0xff);
          if (raw[0] != tr || raw[1] != tg || raw[2] != tb) {
            p.setRgba(r, g, b, p.maxChannelValue);
            return;
          }
        }

        p.setRgb(r, g, b);
        return;
      case PngColorType.indexed:
        p.index = raw[0];
        return;
      case PngColorType.grayscaleAlpha:
        p.setRgb(raw[0], raw[1], 0);
        return;
      case PngColorType.rgba:
        p.setRgba(raw[0], raw[1], raw[2], raw[3]);
        return;
    }

    throw ImageException('Invalid color type: .');
  }

  // Process a pass of an interlaced image.
  void _processPass(
    InputBuffer input,
    Uint8List imageData,
    int xOffset,
    int yOffset,
    int xStep,
    int yStep,
    int passWidth,
    int passHeight,
  ) {
    final info = (this as PngCrypto)._info;
    final channels =
        (info.colorType == PngColorType.grayscaleAlpha)
            ? 2
            : (info.colorType == PngColorType.rgb)
            ? 3
            : (info.colorType == PngColorType.rgba)
            ? 4
            : 1;

    final pixelDepth = channels * info.bits;
    final bpp = (pixelDepth + 7) >> 3;
    final rowBytes = (pixelDepth * passWidth + 7) >> 3;

    final inData = <Uint8List?>[null, null];

    final pixel = [0, 0, 0, 0];

    for (
      var srcY = 0, dstY = yOffset, ri = 0;
      srcY < passHeight;
      ++srcY, dstY += yStep, ri = 1 - ri, (this as PngCrypto)._progressY++
    ) {
      final filterType = PngFilterType.values[input.readByte()];
      inData[ri] = input.readBytes(rowBytes).toUint8List();

      final row = inData[ri];
      final prevRow = inData[1 - ri];

      // Before the image is compressed, it was filtered to improve compression.
      // Reverse the filter now.
      _unfilter(filterType, bpp, row!, prevRow);

      // Scanlines are always on byte boundaries, so for bit depths < 8,
      // reset the bit stream counter.
      (this as PngCrypto)._resetBits();

      final rowInput = InputBuffer(row, bigEndian: true);

      final blockHeight = xStep;
      final blockWidth = xStep - xOffset;

      for (
        var srcX = 0, dstX = xOffset;
        srcX < passWidth;
        ++srcX, dstX += xStep
      ) {
        _readPixel(rowInput, pixel);
        final offset = (dstY * info.width + dstX) * channels;
        for (int c = 0; c < channels; c++) {
          imageData[offset + c] = pixel[c];
        }

        if (blockWidth > 1 || blockHeight > 1) {
          for (var i = 0; i < blockHeight; ++i) {
            final y = dstY + i;
            if (y >= info.height) continue;

            for (var j = 0; j < blockWidth; ++j) {
              final x = dstX + j;
              if (x >= info.width) continue;

              final offset = (y * info.width + x) * channels;
              for (int c = 0; c < channels; c++) {
                imageData[offset + c] = pixel[c];
              }
            }
          }
        }
      }
    }
  }

  void _process(InputBuffer input, Uint8List imageData) {
    if (this is! PngCrypto) return;
    final info = (this as PngCrypto)._info;
    this as PngCrypto;
    final channels =
        (info.colorType == PngColorType.grayscaleAlpha)
            ? 2
            : (info.colorType == PngColorType.rgb)
            ? 3
            : (info.colorType == PngColorType.rgba)
            ? 4
            : 1;

    final pixelDepth = channels * info.bits;

    final w = info.width;
    final h = info.height;

    final rowBytes = (w * pixelDepth + 7) >> 3;
    final bpp = (pixelDepth + 7) >> 3;

    final line = List<int>.filled(rowBytes, 0);
    final inData = [line, line];

    final pixel = [0, 0, 0, 0];

    for (var y = 0, ri = 0; y < h; ++y, ri = 1 - ri) {
      final filterType = PngFilterType.values[input.readByte()];
      inData[ri] = input.readBytes(rowBytes).toUint8List();

      final row = inData[ri];
      final prevRow = inData[1 - ri];

      // Before the image is compressed, it was filtered to improve compression.
      // Reverse the filter now.
      _unfilter(filterType, bpp, row, prevRow);

      // Scanlines are always on byte boundaries, so for bit depths < 8,
      // reset the bit stream counter.
      (this as PngCrypto)._resetBits();

      final rowInput = InputBuffer(inData[ri], bigEndian: true);

      for (var x = 0; x < w; ++x) {
        _readPixel(rowInput, pixel);
        final offset = (y * w + x) * channels;
        for (int c = 0; c < channels; c++) {
          imageData[offset + c] = pixel[c];
        }
      }
    }
  }

  void _unfilter(
    PngFilterType filterType,
    int bpp,
    List<int> row,
    List<int>? prevRow,
  ) {
    final rowBytes = row.length;

    switch (filterType) {
      case PngFilterType.none:
        break;
      case PngFilterType.sub:
        for (var x = bpp; x < rowBytes; ++x) {
          row[x] = (row[x] + row[x - bpp]) & 0xff;
        }
        break;
      case PngFilterType.up:
        for (var x = 0; x < rowBytes; ++x) {
          final b = prevRow != null ? prevRow[x] : 0;
          row[x] = (row[x] + b) & 0xff;
        }
        break;
      case PngFilterType.average:
        for (var x = 0; x < rowBytes; ++x) {
          final a = x < bpp ? 0 : row[x - bpp];
          final b = prevRow != null ? prevRow[x] : 0;
          row[x] = (row[x] + ((a + b) >> 1)) & 0xff;
        }
        break;
      case PngFilterType.paeth:
        for (var x = 0; x < rowBytes; ++x) {
          final a = x < bpp ? 0 : row[x - bpp];
          final b = prevRow != null ? prevRow[x] : 0;
          final c = x < bpp || prevRow == null ? 0 : prevRow[x - bpp];

          final p = a + b - c;

          final pa = (p - a).abs();
          final pb = (p - b).abs();
          final pc = (p - c).abs();

          var paeth = 0;
          if (pa <= pb && pa <= pc) {
            paeth = a;
          } else if (pb <= pc) {
            paeth = b;
          } else {
            paeth = c;
          }

          row[x] = (row[x] + paeth) & 0xff;
        }
        break;
    }
  }

  int _getCrc32(List<int> array, [int crc = 0]) {
    var len = array.length;
    crc = crc ^ 0xffffffff;
    var ip = 0;
    while (len >= 8) {
      crc = _crc32Table[(crc ^ array[ip++]) & 0xff] ^ (crc >> 8);
      crc = _crc32Table[(crc ^ array[ip++]) & 0xff] ^ (crc >> 8);
      crc = _crc32Table[(crc ^ array[ip++]) & 0xff] ^ (crc >> 8);
      crc = _crc32Table[(crc ^ array[ip++]) & 0xff] ^ (crc >> 8);
      crc = _crc32Table[(crc ^ array[ip++]) & 0xff] ^ (crc >> 8);
      crc = _crc32Table[(crc ^ array[ip++]) & 0xff] ^ (crc >> 8);
      crc = _crc32Table[(crc ^ array[ip++]) & 0xff] ^ (crc >> 8);
      crc = _crc32Table[(crc ^ array[ip++]) & 0xff] ^ (crc >> 8);
      len -= 8;
    }
    if (len > 0) {
      do {
        crc = _crc32Table[(crc ^ array[ip++]) & 0xff] ^ (crc >> 8);
      } while (--len > 0);
    }
    return crc ^ 0xffffffff;
  }

  final _crc32Table = <int>[
    0,
    1996959894,
    3993919788,
    2567524794,
    124634137,
    1886057615,
    3915621685,
    2657392035,
    249268274,
    2044508324,
    3772115230,
    2547177864,
    162941995,
    2125561021,
    3887607047,
    2428444049,
    498536548,
    1789927666,
    4089016648,
    2227061214,
    450548861,
    1843258603,
    4107580753,
    2211677639,
    325883990,
    1684777152,
    4251122042,
    2321926636,
    335633487,
    1661365465,
    4195302755,
    2366115317,
    997073096,
    1281953886,
    3579855332,
    2724688242,
    1006888145,
    1258607687,
    3524101629,
    2768942443,
    901097722,
    1119000684,
    3686517206,
    2898065728,
    853044451,
    1172266101,
    3705015759,
    2882616665,
    651767980,
    1373503546,
    3369554304,
    3218104598,
    565507253,
    1454621731,
    3485111705,
    3099436303,
    671266974,
    1594198024,
    3322730930,
    2970347812,
    795835527,
    1483230225,
    3244367275,
    3060149565,
    1994146192,
    31158534,
    2563907772,
    4023717930,
    1907459465,
    112637215,
    2680153253,
    3904427059,
    2013776290,
    251722036,
    2517215374,
    3775830040,
    2137656763,
    141376813,
    2439277719,
    3865271297,
    1802195444,
    476864866,
    2238001368,
    4066508878,
    1812370925,
    453092731,
    2181625025,
    4111451223,
    1706088902,
    314042704,
    2344532202,
    4240017532,
    1658658271,
    366619977,
    2362670323,
    4224994405,
    1303535960,
    984961486,
    2747007092,
    3569037538,
    1256170817,
    1037604311,
    2765210733,
    3554079995,
    1131014506,
    879679996,
    2909243462,
    3663771856,
    1141124467,
    855842277,
    2852801631,
    3708648649,
    1342533948,
    654459306,
    3188396048,
    3373015174,
    1466479909,
    544179635,
    3110523913,
    3462522015,
    1591671054,
    702138776,
    2966460450,
    3352799412,
    1504918807,
    783551873,
    3082640443,
    3233442989,
    3988292384,
    2596254646,
    62317068,
    1957810842,
    3939845945,
    2647816111,
    81470997,
    1943803523,
    3814918930,
    2489596804,
    225274430,
    2053790376,
    3826175755,
    2466906013,
    167816743,
    2097651377,
    4027552580,
    2265490386,
    503444072,
    1762050814,
    4150417245,
    2154129355,
    426522225,
    1852507879,
    4275313526,
    2312317920,
    282753626,
    1742555852,
    4189708143,
    2394877945,
    397917763,
    1622183637,
    3604390888,
    2714866558,
    953729732,
    1340076626,
    3518719985,
    2797360999,
    1068828381,
    1219638859,
    3624741850,
    2936675148,
    906185462,
    1090812512,
    3747672003,
    2825379669,
    829329135,
    1181335161,
    3412177804,
    3160834842,
    628085408,
    1382605366,
    3423369109,
    3138078467,
    570562233,
    1426400815,
    3317316542,
    2998733608,
    733239954,
    1555261956,
    3268935591,
    3050360625,
    752459403,
    1541320221,
    2607071920,
    3965973030,
    1969922972,
    40735498,
    2617837225,
    3943577151,
    1913087877,
    83908371,
    2512341634,
    3803740692,
    2075208622,
    213261112,
    2463272603,
    3855990285,
    2094854071,
    198958881,
    2262029012,
    4057260610,
    1759359992,
    534414190,
    2176718541,
    4139329115,
    1873836001,
    414664567,
    2282248934,
    4279200368,
    1711684554,
    285281116,
    2405801727,
    4167216745,
    1634467795,
    376229701,
    2685067896,
    3608007406,
    1308918612,
    956543938,
    2808555105,
    3495958263,
    1231636301,
    1047427035,
    2932959818,
    3654703836,
    1088359270,
    936918000,
    2847714899,
    3736837829,
    1202900863,
    817233897,
    3183342108,
    3401237130,
    1404277552,
    615818150,
    3134207493,
    3453421203,
    1423857449,
    601450431,
    3009837614,
    3294710456,
    1567103746,
    711928724,
    3020668471,
    3272380065,
    1510334235,
    755167117,
  ];
}
