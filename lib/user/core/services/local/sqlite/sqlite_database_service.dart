import 'package:dartz/dartz.dart';
import 'package:path/path.dart' as path;
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/database_failures/database_failures.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

import 'sqlite_failure_mapper.dart';
import 'tables/sqlite_table.dart';

/// Owns the SQLite connection and its lifecycle.
class SQLiteDatabaseService {
  SQLiteDatabaseService({Database? initialDatabase, DatabaseFactory? factory}) : databaseConnection = initialDatabase, databaseFactoryOverride = factory;

  final DatabaseFactory? databaseFactoryOverride;
  Database? databaseConnection;

  DatabaseFactory get databaseFactory => databaseFactoryOverride ?? sqflite.databaseFactory;

  Database? get database => databaseConnection;

  bool get isOpen => databaseConnection?.isOpen ?? false;

  Future<Either<Failure, Database>> open({required List<SQLiteTable> tables, required String databaseName, int version = 1, String? directory, Future<void> Function(Database database, int oldVersion, int newVersion)? onUpgrade}) async {
    try {
      if (isOpen) {
        return Left(DatabaseOpenFailure(message: 'This SQLite service already owns an open database.', rawError: StateError('Close the existing database before opening another.'), stackTrace: StackTrace.current));
      }
      validateDatabaseConfiguration(tables, databaseName, version);
      final String databaseDirectory = directory ?? await databaseFactory.getDatabasesPath();
      final String databasePath = path.join(databaseDirectory, databaseName);
      final OpenDatabaseOptions options = OpenDatabaseOptions(
        version: version,
        onConfigure: (database) async {
          await database.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (database, createdVersion) => createTables(database, tables),
        // New tables are safe to add automatically. Column changes still need
        // an explicit migration callback.
        onUpgrade: onUpgrade ?? (database, oldVersion, newVersion) async => createTables(database, tables),
      );
      final Database openedDatabase = await databaseFactory.openDatabase(databasePath, options: options);
      databaseConnection = openedDatabase;
      return Right(openedDatabase);
    } on DatabaseException catch (error, stackTrace) {
      return Left(SQLiteFailureMapper.fromDatabaseException(error, stackTrace));
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  Future<Either<Failure, T>> transaction<T>(Future<T> Function(Transaction transaction) action, {bool exclusive = false}) async {
    final Database? currentDatabase = databaseConnection;
    if (currentDatabase == null || !currentDatabase.isOpen) {
      return Left(databaseNotOpenFailure());
    }
    try {
      return Right(await currentDatabase.transaction(action, exclusive: exclusive));
    } on DatabaseException catch (error, stackTrace) {
      return Left(SQLiteFailureMapper.fromDatabaseException(error, stackTrace));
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
      return Left(DatabaseCloseFailure(rawError: error, stackTrace: stackTrace));
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  static void validateDatabaseConfiguration(List<SQLiteTable> tables, String databaseName, int version) {
    if (databaseName.trim().isEmpty || databaseName == '.' || databaseName == '..' || path.basename(databaseName) != databaseName) {
      throw ArgumentError.value(databaseName, 'databaseName');
    }
    if (version < 1) throw ArgumentError.value(version, 'version');
    if (tables.isEmpty) throw ArgumentError.value(tables, 'tables');
    final Iterable<String> tableNames = tables.map((SQLiteTable table) => table.tableName.toLowerCase());
    if (tableNames.toSet().length != tables.length) {
      throw ArgumentError('Database configuration contains duplicate tables');
    }
    for (final SQLiteTable table in tables) {
      table.createStatement;
    }
  }

  static Future<void> createTables(Database database, List<SQLiteTable> tables) async {
    for (final SQLiteTable table in tables) {
      await database.execute(table.createStatement);
    }
  }

  static Failure databaseNotOpenFailure() => DatabaseNotOpenFailure(rawError: StateError('SQLite database has not been opened'), stackTrace: StackTrace.current);
}
