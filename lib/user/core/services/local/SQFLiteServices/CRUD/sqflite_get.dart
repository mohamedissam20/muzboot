import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/resource_failures/resource_failures.dart';

import 'sqflite_crud_service.dart';

class SQFLiteGet extends SQFLiteCrudService {
  const SQFLiteGet({super.databaseProvider});

  /// Queries rows using sqflite's standard filtering and pagination options.
  /// Use `?` placeholders in [where] and provide values through [whereArgs].
  Future<Either<Failure, List<Map<String, Object?>>>> getAll({
    required String tableName,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
    int? limit,
    int? offset,
    bool distinct = false,
  }) {
    return withDatabase((database) {
      return database.query(
        validateIdentifier(tableName, label: 'tableName'),
        columns: validateColumns(columns),
        where: where,
        whereArgs: whereArgs,
        orderBy: orderBy,
        limit: limit,
        offset: offset,
        distinct: distinct,
      );
    });
  }

  Future<Either<Failure, Map<String, Object?>>> getById({
    required String tableName,
    required String tablePrimaryKeyEndpoint,
    required Object? primaryKeyValue,
    List<String>? columns,
  }) async {
    final result = await withDatabase((database) {
      return database.query(
        validateIdentifier(tableName, label: 'tableName'),
        columns: validateColumns(columns),
        where:
            '${validateIdentifier(tablePrimaryKeyEndpoint, label: 'primaryKey')} = ?',
        whereArgs: [primaryKeyValue],
        limit: 1,
      );
    });

    return result.fold(
      (failure) => Left(failure),
      (rows) => rows.isEmpty
          ? Left(
              NotFoundFailure(
                message: 'No record found for key "$primaryKeyValue"',
                rawError: StateError('SQLite record was not found'),
                stackTrace: StackTrace.current,
              ),
            )
          : Right(rows.first),
    );
  }
}
