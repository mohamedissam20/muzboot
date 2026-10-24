import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

import 'sqflite_crud_service.dart';

class SQFLiteDelete extends SQFLiteCrudService {
  const SQFLiteDelete({super.databaseProvider});

  /// Deletes matching rows and returns the number of affected rows.
  ///
  /// Pass an explicit [where] and [whereArgs] to limit which rows are deleted.
  /// An omitted [where] intentionally deletes all rows in the table.
  /// Use `?` placeholders in [where] and provide values through [whereArgs].
  Future<Either<Failure, int>> delete({
    required String tableName,
    String? where,
    List<Object?>? whereArgs,
  }) {
    return withDatabase((database) {
      return database.delete(
        validateIdentifier(tableName, label: 'tableName'),
        where: where,
        whereArgs: whereArgs,
      );
    });
  }
}
