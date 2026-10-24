import 'package:dartz/dartz.dart';
import 'package:path/path.dart' as path;
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/sqfLite_failures/sqflite_failure_mapper.dart';
import 'package:shopping/user/core/failures/sqfLite_failures/sqflite_failures.dart';
import 'package:sqflite/sqflite.dart';

import 'Tables/table_template.dart';

typedef SQFLiteUpgradeCallback =
    Future<void> Function(Database database, int oldVersion, int newVersion);

/// Owns the SQLite connection and its lifecycle.
class SQFLiteDatabaseService {
  SQFLiteDatabaseService({Database? initialDatabase})
    : _database = initialDatabase;

  static final SQFLiteDatabaseService shared = SQFLiteDatabaseService();

  Database? _database;

  Database? get database => _database;
  bool get isOpen => _database?.isOpen ?? false;

  Future<Either<Failure, Database>> open({
    required List<SQFLiteTable> tables,
    String databaseName = 'trainingDB.db',
    int version = 1,
    String? directory,
    SQFLiteUpgradeCallback? onUpgrade,
  }) async {
    try {
      _validateDatabaseConfiguration(tables, databaseName, version);
      final databaseDirectory = directory ?? await getDatabasesPath();
      final databasePath = path.join(databaseDirectory, databaseName);
      final openedDatabase = await openDatabase(
        databasePath,
        version: version,
        onConfigure: (database) async {
          await database.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (database, _) => _createTables(database, tables),
        // New tables are safe to add automatically. Column changes still need
        // an explicit migration callback.
        onUpgrade:
            onUpgrade ??
            (database, _, _) async => _createTables(database, tables),
      );
      _database = openedDatabase;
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
    final currentDatabase = _database;
    if (currentDatabase == null || !currentDatabase.isOpen) {
      return Left(_databaseNotOpenFailure());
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
    final currentDatabase = _database;
    if (currentDatabase == null || !currentDatabase.isOpen) {
      _database = null;
      return const Right(unit);
    }
    try {
      await currentDatabase.close();
      _database = null;
      return const Right(unit);
    } on DatabaseException catch (error, stackTrace) {
      return Left(
        SQFLiteFailureMapper.fromDatabaseException(error, stackTrace),
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  static void _validateDatabaseConfiguration(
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
    final tableNames = tables.map((table) => table.tableName.toLowerCase());
    if (tableNames.toSet().length != tables.length) {
      throw ArgumentError('Database configuration contains duplicate tables');
    }
    for (final table in tables) {
      table.createStatement;
    }
  }

  static Future<void> _createTables(
    Database database,
    List<SQFLiteTable> tables,
  ) async {
    for (final table in tables) {
      await database.execute(table.createStatement);
    }
  }

  static Failure _databaseNotOpenFailure() => DatabaseNotCreatedFailure(
    rawError: StateError('SQLite database has not been opened'),
    stackTrace: StackTrace.current,
  );
}

/// Backward-compatible entry point for the original database setup call.
class CreatingDatabase {
  const CreatingDatabase._();

  static Future<Either<Failure, Database>> createDatabase({
    required List<SQFLiteTable> tables,
    String databaseName = 'trainingDB.db',
    int version = 1,
    String? directory,
    SQFLiteUpgradeCallback? onUpgrade,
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
