import 'dart:developer' as developer;

import 'package:dartz/dartz.dart';
import 'package:path/path.dart' as path;
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/local/sqlite/sqlite_database_service.dart';
import 'package:shopping/user/core/services/local/sqlite/sqlite_failure_mapper.dart';
import 'package:shopping/user/core/services/local/sqlite/tables/sqlite_database_migration_table.dart';
import 'package:shopping/user/features/at_least_one_location/data/data_source/local/at_least_one_location_draft_sqlite_table.dart';
import 'package:sqflite/sqflite.dart';

class AtLeastOneLocationDraftDatabaseMigration {
  static const String legacyDatabaseName = 'at_least_one_location_draft.db';
  static const String migrationId =
      'at_least_one_location_draft_to_shopping_database_v1';

  Future<Either<Failure, Unit>> migrateLegacyDatabase({
    required SQLiteDatabaseService sqliteDatabaseService,
  }) async {
    final Database? targetDatabase = sqliteDatabaseService.database;
    if (targetDatabase == null || !targetDatabase.isOpen) {
      return Left(SQLiteDatabaseService.databaseNotOpenFailure());
    }

    try {
      final DatabaseFactory databaseFactory =
          sqliteDatabaseService.databaseFactory;
      final String databaseDirectory = await databaseFactory.getDatabasesPath();
      final String legacyDatabasePath = path.join(
        databaseDirectory,
        legacyDatabaseName,
      );
      final bool legacyDatabaseExists = await databaseFactory.databaseExists(
        legacyDatabasePath,
      );
      if (!legacyDatabaseExists) return const Right(unit);

      final List<Map<String, Object?>> migrationRows = await targetDatabase
          .query(
            SQLiteDatabaseMigrationTable.name,
            where: 'migration_id = ?',
            whereArgs: <Object?>[migrationId],
            limit: 1,
          );
      if (migrationRows.isNotEmpty) {
        await deleteLegacyDatabase(
          databaseFactory: databaseFactory,
          databasePath: legacyDatabasePath,
        );
        return const Right(unit);
      }

      final Database legacyDatabase = await databaseFactory.openDatabase(
        legacyDatabasePath,
      );
      final List<Map<String, Object?>> legacyRows;
      try {
        legacyRows = await legacyDatabase.query(
          AtLeastOneLocationDraftSQLiteTable.name,
        );
      } finally {
        await legacyDatabase.close();
      }

      final Either<Failure, Unit> migrationResult = await sqliteDatabaseService
          .transaction<Unit>((Transaction transaction) async {
            final List<Map<String, Object?>> completedMigrations =
                await transaction.query(
                  SQLiteDatabaseMigrationTable.name,
                  where: 'migration_id = ?',
                  whereArgs: <Object?>[migrationId],
                  limit: 1,
                );
            if (completedMigrations.isNotEmpty) return unit;

            for (final Map<String, Object?> row in legacyRows) {
              await transaction.insert(
                AtLeastOneLocationDraftSQLiteTable.name,
                <String, Object?>{
                  'account_id': row['account_id'],
                  'latitude': row['latitude'],
                  'longitude': row['longitude'],
                  'display_name': row['display_name'],
                },
                conflictAlgorithm: ConflictAlgorithm.ignore,
              );
            }

            await transaction.insert(
              SQLiteDatabaseMigrationTable.name,
              <String, Object?>{
                'migration_id': migrationId,
                'completed_at': DateTime.now().toUtc().millisecondsSinceEpoch,
              },
              conflictAlgorithm: ConflictAlgorithm.ignore,
            );
            return unit;
          });

      if (migrationResult.isLeft()) {
        final Failure failure = migrationResult.swap().getOrElse(
          () => throw StateError('Expected a location draft migration failure'),
        );
        return Left(failure);
      }

      await deleteLegacyDatabase(
        databaseFactory: databaseFactory,
        databasePath: legacyDatabasePath,
      );
      return const Right(unit);
    } on DatabaseException catch (error, stackTrace) {
      return Left(SQLiteFailureMapper.fromDatabaseException(error, stackTrace));
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  Future<void> deleteLegacyDatabase({
    required DatabaseFactory databaseFactory,
    required String databasePath,
  }) async {
    try {
      await databaseFactory.deleteDatabase(databasePath);
    } catch (error, stackTrace) {
      developer.log(
        'The old location draft database could not be removed. The migration '
        'record prevents it from being imported again.',
        name: 'AtLeastOneLocationDraftDatabaseMigration',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
