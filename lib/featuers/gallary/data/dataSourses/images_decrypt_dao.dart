import 'package:decription_flees/core/database/app_database.dart';
import 'package:decription_flees/featuers/gallary/data/dataSourses/images_decrypt_table.dart';
import 'package:decription_flees/featuers/gallary/data/models/image_decrypt_model.dart';
import 'package:drift/drift.dart';

part 'images_decrypt_dao.g.dart';

@DriftAccessor(tables: [ImagesDecrypt])
class ImagesDecryptDao extends DatabaseAccessor<AppDatabase>
    with _$ImagesDecryptDaoMixin {
  final AppDatabase db;

  ImagesDecryptDao(this.db) : super(db);

  Future<List<ImageDecryptModel>> getPaginatedImages(int page, int pageSize) {
    final offset = (page - 1) * pageSize;
    final query =
        (select(imagesDecrypt)
          ..orderBy([(tbl) => OrderingTerm(expression: tbl.id)])
          ..limit(pageSize, offset: offset));
    return query.get();
  }

  Future<int> insertImage(ImageDecryptModel image) {
    return into(imagesDecrypt).insert(
      ImagesDecryptCompanion(
        imagePath: Value(image.imagePath),
        specificPassphrase: Value(image.specificPassphrase),
      ),
    );
  }

  Future<bool> updateImage(ImageDecryptModel image) {
    return update(imagesDecrypt).replace(
      ImagesDecryptCompanion(
        id: Value(image.id),
        imagePath: Value(image.imagePath),
        specificPassphrase: Value(image.specificPassphrase),
      ),
    );
  }

  Future<int> deleteImage(int id) {
    return (delete(imagesDecrypt)..where((tbl) => tbl.id.equals(id))).go();
  }
}
