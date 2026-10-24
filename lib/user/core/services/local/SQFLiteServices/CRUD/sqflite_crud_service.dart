import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/sqfLite_failures/sqflite_failure_mapper.dart';
import 'package:shopping/user/core/failures/sqfLite_failures/sqflite_failures.dart';
import 'package:sqflite/sqflite.dart';

import '../sqflite_configuration.dart';

typedef DatabaseProvider = Database? Function();

Database? _globalDatabaseProvider() => SQFLiteDatabaseService.shared.database;

/// Shared database access and error handling for the SQLite CRUD services.
abstract class SQFLiteCrudService {
  final DatabaseProvider databaseProvider;

  const SQFLiteCrudService({DatabaseProvider? databaseProvider})
    : databaseProvider = databaseProvider ?? _globalDatabaseProvider;

  Future<Either<Failure, T>> withDatabase<T>(
    Future<T> Function(Database database) operation,
  ) async {
    try {
      final database = databaseProvider();
      if (database == null || !database.isOpen) {
        final error = StateError('SQLite database has not been opened');
        return Left(
          DatabaseNotCreatedFailure(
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
      ?.map((column) => validateIdentifier(column, label: 'column'))
      .toList();

  Map<String, Object?> validateValues(Map<String, Object?> values) {
    for (final key in values.keys) {
      validateIdentifier(key, label: 'column');
    }
    return values;
  }
}
