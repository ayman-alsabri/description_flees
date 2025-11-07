// lib/core/database/app_database.dart

import 'dart:io';
import 'package:decription_flees/featuers/gallary/data/dataSourses/images_decrypt_dao.dart';
import 'package:decription_flees/featuers/gallary/data/dataSourses/images_decrypt_table.dart';
import 'package:decription_flees/featuers/gallary/data/models/image_decrypt_model.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [ImagesDecrypt], daos: [ImagesDecryptDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase._() : super(_openConnection());
  static final AppDatabase _instance = AppDatabase._();
  factory AppDatabase() => _instance;

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'app_database.sqlite'));
    return NativeDatabase(file);
  });
}
