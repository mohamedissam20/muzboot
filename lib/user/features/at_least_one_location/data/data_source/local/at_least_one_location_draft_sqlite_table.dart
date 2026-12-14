import 'package:shopping/user/core/services/local/sqlite/tables/sqlite_table.dart';

class AtLeastOneLocationDraftSQLiteTable extends SQLiteTable {
  static const String name = 'at_least_one_location_draft';

  const AtLeastOneLocationDraftSQLiteTable()
    : super(
        tableName: name,
        columns: const <SQLiteColumn>[
          SQLiteColumn(
            name: 'account_id',
            type: SQLiteColumnType.text,
            primaryKey: true,
            notNull: true,
          ),
          SQLiteColumn(
            name: 'latitude',
            type: SQLiteColumnType.real,
            notNull: true,
          ),
          SQLiteColumn(
            name: 'longitude',
            type: SQLiteColumnType.real,
            notNull: true,
          ),
          SQLiteColumn(
            name: 'display_name',
            type: SQLiteColumnType.text,
            notNull: true,
          ),
        ],
      );
}
