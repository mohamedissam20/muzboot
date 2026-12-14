import 'package:shopping/user/core/services/local/sqlite/tables/sqlite_table.dart';

class SQLiteDatabaseMigrationTable extends SQLiteTable {
  static const String name = 'local_database_migrations';

  const SQLiteDatabaseMigrationTable()
    : super(
        tableName: name,
        columns: const <SQLiteColumn>[
          SQLiteColumn(
            name: 'migration_id',
            type: SQLiteColumnType.text,
            primaryKey: true,
            notNull: true,
          ),
          SQLiteColumn(
            name: 'completed_at',
            type: SQLiteColumnType.integer,
            notNull: true,
          ),
        ],
      );
}
