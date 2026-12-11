import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/database_failures/database_failures.dart';
import 'package:sqflite/sqflite.dart';

import '../sqflite_configuration.dart';
import '../sqflite_failure_mapper.dart';

Database? globalDatabaseProvider() => SQFLiteDatabaseService.shared.database;

/// Shared database access and error handling for the SQLite CRUD services.
abstract class SQFLiteCrudService {
  final Database? Function() databaseProvider;

  const SQFLiteCrudService({Database? Function()? databaseProvider})
    : databaseProvider = databaseProvider ?? globalDatabaseProvider;

  Future<Either<Failure, T>> withDatabase<T>(
    Future<T> Function(Database database) operation,
  ) async {
    try {
      final Database? database = databaseProvider();
      if (database == null || !database.isOpen) {
        final StateError error = StateError(
          'SQLite database has not been opened',
        );
        return Left(
          DatabaseNotOpenFailure(
            rawError: error,
            stackTrace: StackTrace.current,
          ),
        );
      }
      return Right(await operation(database));
    } on DatabaseException catch (error, stackTrace) {
      return Left(
        SQFLiteFailureMapper.fromDatabaseException(error, stackTrace),
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  /// SQLite identifiers cannot be passed as query arguments, so reject values
  /// outside the simple identifier form before passing them to sqflite.
  String validateIdentifier(String value, {String label = 'identifier'}) {
    if (!RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$').hasMatch(value)) {
      throw ArgumentError.value(value, label, 'Invalid SQLite identifier');
    }
    return value;
  }

  List<String>? validateColumns(List<String>? columns) => columns
      ?.map((String column) => validateIdentifier(column, label: 'column'))
      .toList();

  Map<String, Object?> validateValues(Map<String, Object?> values) {
    for (final String key in values.keys) {
      validateIdentifier(key, label: 'column');
    }
    return values;
  }
}
