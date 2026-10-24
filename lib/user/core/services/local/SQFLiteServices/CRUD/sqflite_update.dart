import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:sqflite/sqflite.dart';

import 'sqflite_crud_service.dart';

class SQFLiteUpdate extends SQFLiteCrudService {
  const SQFLiteUpdate({super.databaseProvider});

  /// Updates matching rows and returns the number of affected rows.
  /// Use `?` placeholders in [where] and provide values through [whereArgs].
  Future<Either<Failure, int>> update({
    required String tableName,
    required Map<String, Object?> values,
    required String where,
    required List<Object?> whereArgs,
    ConflictAlgorithm? conflictAlgorithm,
  }) {
    return withDatabase((database) {
      if (values.isEmpty) {
        throw ArgumentError.value(values, 'values', 'Must not be empty');
      }

      return database.update(
        validateIdentifier(tableName, label: 'tableName'),
        validateValues(values),
        where: where,
        whereArgs: whereArgs,
        conflictAlgorithm: conflictAlgorithm,
      );
    });
  }
}
