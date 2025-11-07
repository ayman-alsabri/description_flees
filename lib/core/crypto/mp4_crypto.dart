import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:iso_base_media/iso_base_media.dart';


Stream<Uint8List> parseMp4Boxes(String filePath) async* {
  final fileBox = await ISOBox.openFileBoxFromPath(filePath);
  final fileData = await File(filePath).readAsBytes();

  final moov = await fileBox.getChildByTypePath([ 'moov']);
  if (moov == null) {
    print('No moov box found in the file.');
    return;
  }
  final traks = await moov.getDirectChildrenByTypes({
    'moov',
    'trak',
    'mdia',
    'minf',
    'stbl',
    'dinf',
    'edts',
    'udta',
    'mvex',
    'meta',
    'iref',
    'iprp',
    'ipco',
    'grpl',
  });

  for (final trak in traks) {
    if (trak.type != 'trak') {
      continue;
    }
    final hdlr = await trak.getChildByTypePath(['mdia', 'hdlr']);
    final handlerType = hdlr?.type; // usually 'vide' or 'soun'

    if (handlerType == 'soun') {
      // This is the audio track
      final stco = await trak.getChildByTypePath([
        'mdia',
        'minf',
        'stbl',
        'stco',
      ]);
      final stsz = await trak.getChildByTypePath([
        'mdia',
        'minf',
        'stbl',
        'stsz',
      ]);
      if (stco == null && stsz == null) {
        yield Uint8List.fromList(
          fileData.sublist(
            trak.currentOffset,
            trak.currentOffset + trak.boxSize,
          ),
        );
        continue;
      }

      final start = stco!.dataOffset;
      final size = stsz!.boxSize; // list of audio sample sizes

      final sampleData = fileData.sublist(start, start + size);

      // 🧠 Apply your processing here
      final modified =
          sampleData.map((byte) {
            // Example: simple XOR encryption with a key
            final key = 0xAA; // Example key
            return byte;
          }).toList();
      yield Uint8List.fromList(modified);
      // 🧾 Write it back or store for new file construction
    }
  }
}

Future<void> copyBoxes(String inputPath, String outputPath) async {
  final output = File(outputPath).openWrite();

  await for (final box in parseMp4Boxes(inputPath)) {
    output.add(box);
  }

  await output.close();
  print('✅ Done writing to $outputPath');
}
