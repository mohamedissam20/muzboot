import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/database_failures/database_failures.dart';
import 'package:shopping/user/core/failures/error_failures/runtime_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/resource_failures/resource_failures.dart';
import 'package:shopping/user/core/services/local/sqlite/sqlite_failure_mapper.dart';
import 'package:shopping/user/core/services/local/sqlite/sqlite_services.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  group('SQLite schema definitions', () {
    test(
      'builds escaped SQL with validated identifiers and literal defaults',
      () {
        const TestTable table = TestTable(
          tableName: 'items',
          columns: <SQLiteColumn>[
            SQLiteColumn(
              name: 'id',
              type: SQLiteColumnType.integer,
              primaryKey: true,
              autoIncrement: true,
              notNull: true,
            ),
            SQLiteColumn(
              name: 'name',
              type: SQLiteColumnType.text,
              defaultValue: "O'Neil",
            ),
            SQLiteColumn(
              name: 'active',
              type: SQLiteColumnType.integer,
              defaultValue: true,
            ),
          ],
        );

        expect(
          table.createStatement,
          'CREATE TABLE IF NOT EXISTS "items" '
          '("id" INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, '
          '"name" TEXT DEFAULT \'O\'\'Neil\', "active" INTEGER DEFAULT 1)',
        );
        expect(
          () => quoteIdentifier('items; DROP TABLE users'),
          throwsArgumentError,
        );
        expect(
          () => const SQLiteColumn(
            name: 'identifier',
            type: SQLiteColumnType.text,
            autoIncrement: true,
          ).toSql(),
          throwsArgumentError,
        );
        expect(() => sqlLiteral(double.infinity), throwsArgumentError);
      },
    );

    test(
      'rejects duplicate columns and unsupported composite primary keys',
      () {
        const TestTable duplicateTable = TestTable(
          tableName: 'items',
          columns: <SQLiteColumn>[
            SQLiteColumn(name: 'id', type: SQLiteColumnType.integer),
            SQLiteColumn(name: 'ID', type: SQLiteColumnType.text),
          ],
        );
        const TestTable compositeKeyTable = TestTable(
          tableName: 'items',
          columns: <SQLiteColumn>[
            SQLiteColumn(
              name: 'firstId',
              type: SQLiteColumnType.integer,
              primaryKey: true,
            ),
            SQLiteColumn(
              name: 'secondId',
              type: SQLiteColumnType.integer,
              primaryKey: true,
            ),
          ],
        );

        expect(() => duplicateTable.createStatement, throwsArgumentError);
        expect(() => compositeKeyTable.createStatement, throwsArgumentError);
      },
    );
  });

  group('SQLiteDatabaseService configuration', () {
    test('rejects unsafe names, duplicate tables, empty schemas, and invalid versions', () {
      const TestTable firstTable = TestTable(
        tableName: 'items',
        columns: <SQLiteColumn>[
          SQLiteColumn(name: 'id', type: SQLiteColumnType.integer),
        ],
      );
      const TestTable duplicateTable = TestTable(
        tableName: 'ITEMS',
        columns: <SQLiteColumn>[
          SQLiteColumn(name: 'id', type: SQLiteColumnType.integer),
        ],
      );

      expect(
        () => SQLiteDatabaseService.validateDatabaseConfiguration(
          <SQLiteTable>[firstTable],
          'shopping.db',
          1,
        ),
        returnsNormally,
      );
      expect(
        () => SQLiteDatabaseService.validateDatabaseConfiguration(
          <SQLiteTable>[firstTable],
          '../outside.db',
          1,
        ),
        throwsArgumentError,
      );
      expect(
        () => SQLiteDatabaseService.validateDatabaseConfiguration(
          <SQLiteTable>[firstTable, duplicateTable],
          'shopping.db',
          1,
        ),
        throwsArgumentError,
      );
      expect(
        () => SQLiteDatabaseService.validateDatabaseConfiguration(
          <SQLiteTable>[],
          'shopping.db',
          1,
        ),
        throwsArgumentError,
      );
      expect(
        () => SQLiteDatabaseService.validateDatabaseConfiguration(
          <SQLiteTable>[firstTable],
          'shopping.db',
          0,
        ),
        throwsArgumentError,
      );
    });

    test(
      'creates each table through the supplied connection in order',
      () async {
        final RecordingDatabase database = RecordingDatabase();
        const TestTable firstTable = TestTable(
          tableName: 'items',
          columns: <SQLiteColumn>[
            SQLiteColumn(name: 'id', type: SQLiteColumnType.integer),
          ],
        );
        const TestTable secondTable = TestTable(
          tableName: 'brands',
          columns: <SQLiteColumn>[
            SQLiteColumn(name: 'id', type: SQLiteColumnType.integer),
          ],
        );

        await SQLiteDatabaseService.createTables(database, <SQLiteTable>[
          firstTable,
          secondTable,
        ]);

        expect(
          database.calls
              .map((Invocation call) => call.positionalArguments.first)
              .toList(),
          [firstTable.createStatement, secondTable.createStatement],
        );
      },
    );

    test(
      'opens with foreign keys and schema creation, then closes its connection',
      () async {
        final RecordingDatabase database = RecordingDatabase();
        final RecordingDatabaseFactory factory = RecordingDatabaseFactory(
          database: database,
        );
        final SQLiteDatabaseService service = SQLiteDatabaseService(
          factory: factory,
        );
        const TestTable table = TestTable(
          tableName: 'items',
          columns: <SQLiteColumn>[
            SQLiteColumn(name: 'id', type: SQLiteColumnType.integer),
          ],
        );

        final Either<Failure, Database> openResult = await service.open(
          tables: <SQLiteTable>[table],
          databaseName: 'shopping.db',
          directory: 'test-databases',
        );

        expect(openResult.isRight(), isTrue);
        expect(factory.openedPath, endsWith('shopping.db'));
        expect(
          database.calls
              .map((Invocation call) => call.positionalArguments.first)
              .toList(),
          ['PRAGMA foreign_keys = ON', table.createStatement],
        );
        expect(service.isOpen, isTrue);

        final Either<Failure, Database> duplicateOpenResult = await service
            .open(
              tables: <SQLiteTable>[table],
              databaseName: 'another.db',
              directory: 'test-databases',
            );
        expect(duplicateOpenResult.isLeft(), isTrue);
        expect(
          duplicateOpenResult.swap().getOrElse(
            () => throw StateError('Expected failure'),
          ),
          isA<DatabaseOpenFailure>(),
        );

        final Either<Failure, Unit> closeResult = await service.close();
        expect(closeResult.isRight(), isTrue);
        expect(service.database, isNull);
        expect(service.isOpen, isFalse);
      },
    );

    test(
      'adds missing tables automatically during a version upgrade',
      () async {
        final RecordingDatabase database = RecordingDatabase();
        final RecordingDatabaseFactory factory = RecordingDatabaseFactory(
          database: database,
          existingVersion: 1,
        );
        final SQLiteDatabaseService service = SQLiteDatabaseService(
          factory: factory,
        );
        const TestTable table = TestTable(
          tableName: 'newItems',
          columns: <SQLiteColumn>[
            SQLiteColumn(name: 'id', type: SQLiteColumnType.integer),
          ],
        );

        final Either<Failure, Database> result = await service.open(
          tables: <SQLiteTable>[table],
          databaseName: 'shopping.db',
          version: 2,
          directory: 'test-databases',
        );

        expect(result.isRight(), isTrue);
        expect(
          database.calls
              .map((Invocation call) => call.positionalArguments.first)
              .toList(),
          <String>['PRAGMA foreign_keys = ON', table.createStatement],
        );
      },
    );

    test(
      'uses the caller migration callback instead of guessing column changes',
      () async {
        final RecordingDatabase database = RecordingDatabase();
        final RecordingDatabaseFactory factory = RecordingDatabaseFactory(
          database: database,
          existingVersion: 1,
        );
        final SQLiteDatabaseService service = SQLiteDatabaseService(
          factory: factory,
        );
        const TestTable table = TestTable(
          tableName: 'items',
          columns: <SQLiteColumn>[
            SQLiteColumn(name: 'id', type: SQLiteColumnType.integer),
          ],
        );
        int migrationCallCount = 0;

        final Either<Failure, Database> result = await service.open(
          tables: <SQLiteTable>[table],
          databaseName: 'shopping.db',
          version: 2,
          directory: 'test-databases',
          onUpgrade: (Database database, int oldVersion, int newVersion) async {
            migrationCallCount++;
          },
        );

        expect(result.isRight(), isTrue);
        expect(migrationCallCount, 1);
        expect(database.calls, hasLength(1));
        expect(
          database.calls.single.positionalArguments.first,
          'PRAGMA foreign_keys = ON',
        );
      },
    );
  });

  group('SQLiteDatabaseService resource lifecycle', () {
    test('runs a transaction and preserves its typed result', () async {
      final RecordingDatabase database = RecordingDatabase();
      final SQLiteDatabaseService service = SQLiteDatabaseService(
        initialDatabase: database,
      );
      bool actionWasCalled = false;

      final Either<Failure, int> result = await service.transaction<int>((
        Transaction transaction,
      ) async {
        actionWasCalled = true;
        return 42;
      }, exclusive: true);

      expect(result, const Right(42));
      expect(actionWasCalled, isTrue);
      expect(database.transactionCallCount, 1);
      expect(database.recordedExclusive, isTrue);
    });

    test(
      'maps transaction and close errors and keeps the failed close owned',
      () async {
        final RecordingDatabase database = RecordingDatabase(
          transactionFailure: StateError('transaction failed'),
          closeFailure: TestDatabaseException('close failed'),
        );
        final SQLiteDatabaseService service = SQLiteDatabaseService(
          initialDatabase: database,
        );

        final Either<Failure, int> transactionResult = await service
            .transaction<int>((Transaction transaction) async => 42);
        final Either<Failure, Unit> closeResult = await service.close();

        expect(transactionResult.isLeft(), isTrue);
        expect(
          transactionResult.swap().getOrElse(
            () => throw StateError('Expected transaction failure'),
          ),
          isA<InvalidStateFailure>(),
        );
        expect(closeResult.isLeft(), isTrue);
        expect(
          closeResult.swap().getOrElse(
            () => throw StateError('Expected close failure'),
          ),
          isA<DatabaseCloseFailure>(),
        );
        expect(service.database, same(database));
      },
    );
  });

  group('SQLite CRUD services', () {
    test('uses bound values for insert, query, update, and delete', () async {
      final RecordingDatabase database = RecordingDatabase(
        rows: <Map<String, Object?>>[
          <String, Object?>{'id': 1},
        ],
      );
      final SQLiteInsertService insertService = SQLiteInsertService(
        databaseProvider: () => database,
      );
      final SQLiteGetService getService = SQLiteGetService(
        databaseProvider: () => database,
      );
      final SQLiteUpdateService updateService = SQLiteUpdateService(
        databaseProvider: () => database,
      );
      final SQLiteDeleteService deleteService = SQLiteDeleteService(
        databaseProvider: () => database,
      );

      final Either<Failure, int> insertResult = await insertService.insert(
        tableName: 'items',
        values: <String, Object?>{'name': 'Chair'},
      );
      final Either<Failure, List<Map<String, Object?>>> queryResult =
          await getService.getAll(
            tableName: 'items',
            where: 'name = ?',
            whereArgs: <Object?>['Chair'],
          );
      final Either<Failure, int> updateResult = await updateService.update(
        tableName: 'items',
        values: <String, Object?>{'name': 'Desk'},
        where: 'id = ?',
        whereArgs: <Object?>[1],
      );
      final Either<Failure, int> deleteResult = await deleteService.delete(
        tableName: 'items',
        where: 'id = ?',
        whereArgs: <Object?>[1],
      );

      expect(insertResult.getOrElse(() => -1), 1);
      expect(queryResult.getOrElse(() => <Map<String, Object?>>[]), [
        <String, Object?>{'id': 1},
      ]);
      expect(updateResult.getOrElse(() => -1), 1);
      expect(deleteResult.getOrElse(() => -1), 1);
      expect(
        database.calls.map((Invocation call) => call.memberName).toList(),
        [#insert, #query, #update, #delete],
      );
    });

    test('rejects invalid identifiers and unsafe empty updates', () async {
      final RecordingDatabase database = RecordingDatabase();
      final SQLiteUpdateService updateService = SQLiteUpdateService(
        databaseProvider: () => database,
      );
      final Either<Failure, int> invalidTable = await updateService.update(
        tableName: 'items; DROP TABLE users',
        values: <String, Object?>{'name': 'Desk'},
        where: 'id = ?',
        whereArgs: <Object?>[1],
      );
      final Either<Failure, int> allRows = await updateService.update(
        tableName: 'items',
        values: <String, Object?>{'name': 'Desk'},
        where: '  ',
        whereArgs: <Object?>[],
      );

      expect(invalidTable.isLeft(), isTrue);
      expect(
        invalidTable.swap().getOrElse(
          () => throw StateError('Expected failure'),
        ),
        isA<ArgumentErrorFailure>(),
      );
      expect(allRows.isLeft(), isTrue);
      expect(database.calls, isEmpty);
    });

    test(
      'maps missing rows and closed connections to typed failures',
      () async {
        final RecordingDatabase database = RecordingDatabase(
          rows: <Map<String, Object?>>[],
        );
        final SQLiteGetService getService = SQLiteGetService(
          databaseProvider: () => database,
        );
        final Either<Failure, Map<String, Object?>> rowResult = await getService
            .getById(
              tableName: 'items',
              tablePrimaryKeyEndpoint: 'id',
              primaryKeyValue: 'private-id',
            );
        final SQLiteInsertService closedService = SQLiteInsertService(
          databaseProvider: () => null,
        );
        final Either<Failure, int> closedResult = await closedService.insert(
          tableName: 'items',
          values: <String, Object?>{'name': 'Chair'},
        );

        expect(rowResult.isLeft(), isTrue);
        expect(
          rowResult.swap().getOrElse(
            () => throw StateError('Expected failure'),
          ),
          isA<NotFoundFailure>(),
        );
        expect(closedResult.isLeft(), isTrue);
        expect(
          closedResult.swap().getOrElse(
            () => throw StateError('Expected failure'),
          ),
          isA<DatabaseNotOpenFailure>(),
        );
      },
    );
  });

  test('maps common SQLite provider errors', () {
    expect(
      SQLiteFailureMapper.fromDatabaseException(
        StateError('no such table: items'),
      ),
      isA<TableNotFoundFailure>(),
    );
    expect(
      SQLiteFailureMapper.fromDatabaseException(
        StateError('UNIQUE constraint failed'),
      ),
      isA<RepeatedValueFailure>(),
    );
    expect(
      SQLiteFailureMapper.fromDatabaseException(
        StateError('database is locked'),
      ),
      isA<DatabaseTransactionFailure>(),
    );
  });
}

class TestTable extends SQLiteTable {
  const TestTable({required super.tableName, required super.columns});
}

class RecordingDatabase implements Database {
  final List<Invocation> calls = <Invocation>[];
  final List<Map<String, Object?>> rows;
  @override
  final bool isOpen;
  final Object? transactionFailure;
  final Object? closeFailure;
  int transactionCallCount = 0;
  bool? recordedExclusive;

  RecordingDatabase({
    this.rows = const <Map<String, Object?>>[],
    this.isOpen = true,
    this.transactionFailure,
    this.closeFailure,
  });

  @override
  Future<T> transaction<T>(
    Future<T> Function(Transaction transaction) action, {
    bool? exclusive,
  }) async {
    transactionCallCount++;
    recordedExclusive = exclusive ?? false;
    final Object? error = transactionFailure;
    if (error != null) throw error;
    return action(RecordingTransaction());
  }

  @override
  Future<void> close() async {
    final Object? error = closeFailure;
    if (error != null) throw error;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation);
    return switch (invocation.memberName) {
      #insert || #update || #delete => Future<int>.value(1),
      #query => Future<List<Map<String, Object?>>>.value(rows),
      #execute || #close => Future<void>.value(),
      _ => super.noSuchMethod(invocation),
    };
  }
}

class RecordingDatabaseFactory implements DatabaseFactory {
  final RecordingDatabase database;
  final int existingVersion;
  String? openedPath;

  RecordingDatabaseFactory({required this.database, this.existingVersion = 0});

  @override
  Future<String> getDatabasesPath() async => 'default-databases';

  @override
  Future<Database> openDatabase(
    String path, {
    OpenDatabaseOptions? options,
  }) async {
    openedPath = path;
    if (options != null) {
      await options.onConfigure?.call(database);
      final int newVersion = options.version ?? 1;
      if (existingVersion == 0) {
        await options.onCreate?.call(database, newVersion);
      } else if (existingVersion < newVersion) {
        await options.onUpgrade?.call(database, existingVersion, newVersion);
      }
    }
    return database;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class RecordingTransaction implements Transaction {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class TestDatabaseException extends DatabaseException {
  TestDatabaseException(super.message);

  @override
  int? getResultCode() => null;

  @override
  Object? get result => null;
}
