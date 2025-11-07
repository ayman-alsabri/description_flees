import 'package:decription_flees/featuers/gallary/data/models/image_decrypt_model.dart';
import 'package:drift/drift.dart';

@UseRowClass(ImageDecryptModel)
class ImagesDecrypt extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get imagePath => text().withLength(min: 1, max: 255)();
  TextColumn get specificPassphrase =>
      text().withLength(min: 1, max: 255).nullable()();
}
