// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ImagesDecryptTable extends ImagesDecrypt
    with TableInfo<$ImagesDecryptTable, ImageDecryptModel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImagesDecryptTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _specificPassphraseMeta =
      const VerificationMeta('specificPassphrase');
  @override
  late final GeneratedColumn<String> specificPassphrase =
      GeneratedColumn<String>(
        'specific_passphrase',
        aliasedName,
        true,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 1,
          maxTextLength: 255,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [id, imagePath, specificPassphrase];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'images_decrypt';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImageDecryptModel> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    } else if (isInserting) {
      context.missing(_imagePathMeta);
    }
    if (data.containsKey('specific_passphrase')) {
      context.handle(
        _specificPassphraseMeta,
        specificPassphrase.isAcceptableOrUnknown(
          data['specific_passphrase']!,
          _specificPassphraseMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImageDecryptModel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImageDecryptModel(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      imagePath:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}image_path'],
          )!,
      specificPassphrase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}specific_passphrase'],
      ),
    );
  }

  @override
  $ImagesDecryptTable createAlias(String alias) {
    return $ImagesDecryptTable(attachedDatabase, alias);
  }
}

class ImagesDecryptCompanion extends UpdateCompanion<ImageDecryptModel> {
  final Value<int> id;
  final Value<String> imagePath;
  final Value<String?> specificPassphrase;
  const ImagesDecryptCompanion({
    this.id = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.specificPassphrase = const Value.absent(),
  });
  ImagesDecryptCompanion.insert({
    this.id = const Value.absent(),
    required String imagePath,
    this.specificPassphrase = const Value.absent(),
  }) : imagePath = Value(imagePath);
  static Insertable<ImageDecryptModel> custom({
    Expression<int>? id,
    Expression<String>? imagePath,
    Expression<String>? specificPassphrase,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (imagePath != null) 'image_path': imagePath,
      if (specificPassphrase != null) 'specific_passphrase': specificPassphrase,
    });
  }

  ImagesDecryptCompanion copyWith({
    Value<int>? id,
    Value<String>? imagePath,
    Value<String?>? specificPassphrase,
  }) {
    return ImagesDecryptCompanion(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      specificPassphrase: specificPassphrase ?? this.specificPassphrase,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (specificPassphrase.present) {
      map['specific_passphrase'] = Variable<String>(specificPassphrase.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImagesDecryptCompanion(')
          ..write('id: $id, ')
          ..write('imagePath: $imagePath, ')
          ..write('specificPassphrase: $specificPassphrase')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ImagesDecryptTable imagesDecrypt = $ImagesDecryptTable(this);
  late final ImagesDecryptDao imagesDecryptDao = ImagesDecryptDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [imagesDecrypt];
}

typedef $$ImagesDecryptTableCreateCompanionBuilder =
    ImagesDecryptCompanion Function({
      Value<int> id,
      required String imagePath,
      Value<String?> specificPassphrase,
    });
typedef $$ImagesDecryptTableUpdateCompanionBuilder =
    ImagesDecryptCompanion Function({
      Value<int> id,
      Value<String> imagePath,
      Value<String?> specificPassphrase,
    });

class $$ImagesDecryptTableFilterComposer
    extends Composer<_$AppDatabase, $ImagesDecryptTable> {
  $$ImagesDecryptTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get specificPassphrase => $composableBuilder(
    column: $table.specificPassphrase,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImagesDecryptTableOrderingComposer
    extends Composer<_$AppDatabase, $ImagesDecryptTable> {
  $$ImagesDecryptTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get specificPassphrase => $composableBuilder(
    column: $table.specificPassphrase,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImagesDecryptTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImagesDecryptTable> {
  $$ImagesDecryptTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get specificPassphrase => $composableBuilder(
    column: $table.specificPassphrase,
    builder: (column) => column,
  );
}

class $$ImagesDecryptTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImagesDecryptTable,
          ImageDecryptModel,
          $$ImagesDecryptTableFilterComposer,
          $$ImagesDecryptTableOrderingComposer,
          $$ImagesDecryptTableAnnotationComposer,
          $$ImagesDecryptTableCreateCompanionBuilder,
          $$ImagesDecryptTableUpdateCompanionBuilder,
          (
            ImageDecryptModel,
            BaseReferences<
              _$AppDatabase,
              $ImagesDecryptTable,
              ImageDecryptModel
            >,
          ),
          ImageDecryptModel,
          PrefetchHooks Function()
        > {
  $$ImagesDecryptTableTableManager(_$AppDatabase db, $ImagesDecryptTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ImagesDecryptTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$ImagesDecryptTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$ImagesDecryptTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> imagePath = const Value.absent(),
                Value<String?> specificPassphrase = const Value.absent(),
              }) => ImagesDecryptCompanion(
                id: id,
                imagePath: imagePath,
                specificPassphrase: specificPassphrase,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String imagePath,
                Value<String?> specificPassphrase = const Value.absent(),
              }) => ImagesDecryptCompanion.insert(
                id: id,
                imagePath: imagePath,
                specificPassphrase: specificPassphrase,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImagesDecryptTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImagesDecryptTable,
      ImageDecryptModel,
      $$ImagesDecryptTableFilterComposer,
      $$ImagesDecryptTableOrderingComposer,
      $$ImagesDecryptTableAnnotationComposer,
      $$ImagesDecryptTableCreateCompanionBuilder,
      $$ImagesDecryptTableUpdateCompanionBuilder,
      (
        ImageDecryptModel,
        BaseReferences<_$AppDatabase, $ImagesDecryptTable, ImageDecryptModel>,
      ),
      ImageDecryptModel,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ImagesDecryptTableTableManager get imagesDecrypt =>
      $$ImagesDecryptTableTableManager(_db, _db.imagesDecrypt);
}
