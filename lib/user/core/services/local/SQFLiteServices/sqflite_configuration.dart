import 'package:dartz/dartz.dart';
import 'package:path/path.dart' as path;
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/database_failures/database_failures.dart';
import 'package:sqflite/sqflite.dart';

import 'Tables/table_template.dart';
import 'sqflite_failure_mapper.dart';

/// Owns the SQLite connection and its lifecycle.
class SQFLiteDatabaseService {
  SQFLiteDatabaseService({Database? initialDatabase})
    : databaseConnection = initialDatabase;

  static final SQFLiteDatabaseService shared = SQFLiteDatabaseService();

  Database? databaseConnection;

  Database? get database => databaseConnection;
  bool get isOpen => databaseConnection?.isOpen ?? false;

  Future<Either<Failure, Database>> open({
    required List<SQFLiteTable> tables,
    String databaseName = 'trainingDB.db',
    int version = 1,
    String? directory,
    Future<void> Function(Database database, int oldVersion, int newVersion)?
    onUpgrade,
  }) async {
    try {
      validateDatabaseConfiguration(tables, databaseName, version);
      final String databaseDirectory = directory ?? await getDatabasesPath();
      final String databasePath = path.join(databaseDirectory, databaseName);
      final Database openedDatabase = await openDatabase(
        databasePath,
        version: version,
        onConfigure: (database) async {
          await database.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (database, createdVersion) => createTables(database, tables),
        // New tables are safe to add automatically. Column changes still need
        // an explicit migration callback.
        onUpgrade:
            onUpgrade ??
            (database, oldVersion, newVersion) async =>
                createTables(database, tables),
      );
      databaseConnection = openedDatabase;
      return Right(openedDatabase);
    } on DatabaseException catch (error, stackTrace) {
      return Left(
        SQFLiteFailureMapper.fromDatabaseException(error, stackTrace),
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  Future<Either<Failure, T>> transaction<T>(
    Future<T> Function(Transaction transaction) action, {
    bool exclusive = false,
  }) async {
    final Database? currentDatabase = databaseConnection;
    if (currentDatabase == null || !currentDatabase.isOpen) {
      return Left(databaseNotOpenFailure());
    }
    try {
      return Right(
        await currentDatabase.transaction(action, exclusive: exclusive),
      );
    } on DatabaseException catch (error, stackTrace) {
      return Left(
        SQFLiteFailureMapper.fromDatabaseException(error, stackTrace),
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  Future<Either<Failure, Unit>> close() async {
    final Database? currentDatabase = databaseConnection;
    if (currentDatabase == null || !currentDatabase.isOpen) {
      databaseConnection = null;
      return const Right(unit);
    }
    try {
      await currentDatabase.close();
      databaseConnection = null;
      return const Right(unit);
    } on DatabaseException catch (error, stackTrace) {
      return Left(
        DatabaseCloseFailure(rawError: error, stackTrace: stackTrace),
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  static void validateDatabaseConfiguration(
    List<SQFLiteTable> tables,
    String databaseName,
    int version,
  ) {
    if (databaseName.trim().isEmpty ||
        databaseName == '.' ||
        databaseName == '..' ||
        path.basename(databaseName) != databaseName) {
      throw ArgumentError.value(databaseName, 'databaseName');
    }
    if (version < 1) throw ArgumentError.value(version, 'version');
    if (tables.isEmpty) throw ArgumentError.value(tables, 'tables');
    final Iterable<String> tableNames = tables.map(
      (SQFLiteTable table) => table.tableName.toLowerCase(),
    );
    if (tableNames.toSet().length != tables.length) {
      throw ArgumentError('Database configuration contains duplicate tables');
    }
    for (final table in tables) {
      table.createStatement;
    }
  }

  static Future<void> createTables(
    Database database,
    List<SQFLiteTable> tables,
  ) async {
    for (final SQFLiteTable table in tables) {
      await database.execute(table.createStatement);
    }
  }

  static Failure databaseNotOpenFailure() => DatabaseNotOpenFailure(
    rawError: StateError('SQLite database has not been opened'),
    stackTrace: StackTrace.current,
  );
}

/// Backward-compatible entry point for the original database setup call.
class CreatingDatabase {
  const CreatingDatabase();

  static Future<Either<Failure, Database>> createDatabase({
    required List<SQFLiteTable> tables,
    String databaseName = 'trainingDB.db',
    int version = 1,
    String? directory,
    Future<void> Function(Database database, int oldVersion, int newVersion)?
    onUpgrade,
  }) {
    return SQFLiteDatabaseService.shared.open(
      tables: tables,
      databaseName: databaseName,
      version: version,
      directory: directory,
      onUpgrade: onUpgrade,
    );
  }
}
