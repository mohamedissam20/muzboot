import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/resource_failures/resource_failures.dart';
import 'package:sqflite/sqflite.dart';

import 'sqlite_crud_service.dart';

class SQLiteGetService extends SQLiteCrudService {
  const SQLiteGetService({required super.databaseProvider});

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
    final Either<Failure, List<Map<String, Object?>>>
    result = await withDatabase((Database database) {
      return database.query(
        validateIdentifier(tableName, label: 'tableName'),
        columns: validateColumns(columns),
        where:
            '${validateIdentifier(tablePrimaryKeyEndpoint, label: 'primaryKey')} = ?',
        whereArgs: [primaryKeyValue],
        limit: 1,
      );
    });

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a database query failure'),
      );
      return Left(failure);
    }

    final List<Map<String, Object?>> rows = result.getOrElse(
      () => throw StateError('Expected database query rows'),
    );
    if (rows.isEmpty) {
      return Left(
        NotFoundFailure(
          message: 'No record found for the requested primary key',
          rawError: StateError('SQLite record was not found'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    return Right(rows.first);
  }
}
