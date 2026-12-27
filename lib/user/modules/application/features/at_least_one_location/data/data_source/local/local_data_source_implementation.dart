import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/database_failures/database_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/local/sqlite/sqlite_database_service.dart';
import 'package:shopping/user/core/services/local/sqlite/sqlite_failure_mapper.dart';
import 'package:shopping/user/modules/application/features/at_least_one_location/data/data_source/local/at_least_one_location_draft_sqlite_table.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:sqflite/sqflite.dart';

import 'local_data_source_abstraction.dart';

class LocalDataSourceImplementation implements LocalDataSourceAbstraction {
  final SQLiteDatabaseService sqliteDatabaseService;

  LocalDataSourceImplementation({required this.sqliteDatabaseService});

  @override
  Future<Either<Failure, LocationLatLngAndDisplayNameEntity?>>
  getSelectedPlace({required String accountId}) async {
    final Either<Failure, Database> databaseResult = getDatabase();
    if (databaseResult.isLeft()) {
      final Failure failure = databaseResult.swap().getOrElse(
        () => throw StateError('Expected a database open failure'),
      );
      return Left(failure);
    }

    final Database database = databaseResult.getOrElse(
      () => throw StateError('Expected an open database'),
    );
    try {
      final List<Map<String, Object?>> rows = await database.query(
        AtLeastOneLocationDraftSQLiteTable.name,
        where: 'account_id = ?',
        whereArgs: <Object?>[accountId],
        limit: 1,
      );
      if (rows.isEmpty) return const Right(null);

      final Map<String, Object?> row = rows.first;
      final Object? latitude = row['latitude'];
      final Object? longitude = row['longitude'];
      final Object? displayName = row['display_name'];
      if (latitude is! num ||
          longitude is! num ||
          !latitude.isFinite ||
          !longitude.isFinite ||
          displayName is! String) {
        final FormatException error = FormatException(
          'The stored location draft has invalid values.',
        );
        return Left(
          DatabaseFailure(
            message: 'The saved location could not be restored.',
            rawError: error,
            stackTrace: StackTrace.current,
          ),
        );
      }

      return Right(
        LocationLatLngAndDisplayNameEntity(
          lat: latitude,
          lon: longitude,
          displayName: displayName,
        ),
      );
    } on DatabaseException catch (error, stackTrace) {
      return Left(SQLiteFailureMapper.fromDatabaseException(error, stackTrace));
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveSelectedPlace({
    required String accountId,
    required LocationLatLngAndDisplayNameEntity location,
  }) async {
    final Either<Failure, Database> databaseResult = getDatabase();
    if (databaseResult.isLeft()) {
      final Failure failure = databaseResult.swap().getOrElse(
        () => throw StateError('Expected a database open failure'),
      );
      return Left(failure);
    }

    final Database database = databaseResult.getOrElse(
      () => throw StateError('Expected an open database'),
    );
    try {
      await database.insert(
        AtLeastOneLocationDraftSQLiteTable.name,
        <String, Object?>{
          'account_id': accountId,
          'latitude': location.lat.toDouble(),
          'longitude': location.lon.toDouble(),
          'display_name': location.displayName,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return const Right(unit);
    } on DatabaseException catch (error, stackTrace) {
      return Left(SQLiteFailureMapper.fromDatabaseException(error, stackTrace));
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteSelectedPlace({
    required String accountId,
  }) async {
    final Either<Failure, Database> databaseResult = getDatabase();
    if (databaseResult.isLeft()) {
      final Failure failure = databaseResult.swap().getOrElse(
        () => throw StateError('Expected a database open failure'),
      );
      return Left(failure);
    }

    final Database database = databaseResult.getOrElse(
      () => throw StateError('Expected an open database'),
    );
    try {
      await database.delete(
        AtLeastOneLocationDraftSQLiteTable.name,
        where: 'account_id = ?',
        whereArgs: <Object?>[accountId],
      );
      return const Right(unit);
    } on DatabaseException catch (error, stackTrace) {
      return Left(SQLiteFailureMapper.fromDatabaseException(error, stackTrace));
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  Either<Failure, Database> getDatabase() {
    final Database? database = sqliteDatabaseService.database;
    if (database == null || !database.isOpen) {
      return Left(SQLiteDatabaseService.databaseNotOpenFailure());
    }

    return Right(database);
  }
}
