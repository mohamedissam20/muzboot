import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:sqflite/sqflite.dart';

import 'sqlite_crud_service.dart';

class SQLiteInsertService extends SQLiteCrudService {
  const SQLiteInsertService({required super.databaseProvider});

  /// Inserts a row and returns its SQLite row id.
  Future<Either<Failure, int>> insert({
    required String tableName,
    required Map<String, Object?> values,
    ConflictAlgorithm? conflictAlgorithm,
  }) {
    return withDatabase((database) {
      if (values.isEmpty) {
        throw ArgumentError.value(values, 'values', 'Must not be empty');
      }

      return database.insert(
        validateIdentifier(tableName, label: 'tableName'),
        validateValues(values),
        conflictAlgorithm: conflictAlgorithm,
      );
    });
  }
}
