enum SQFLiteColumnType { integer, real, text, blob, numeric }

class SQFLiteColumn {
  final String name;
  final SQFLiteColumnType type;
  final bool primaryKey;
  final bool autoIncrement;
  final bool notNull;
  final bool unique;
  final Object? defaultValue;

  const SQFLiteColumn({
    required this.name,
    required this.type,
    this.primaryKey = false,
    this.autoIncrement = false,
    this.notNull = false,
    this.unique = false,
    this.defaultValue,
  });

  String toSql() {
    validateIdentifier(name, 'column name');
    if (autoIncrement && (!primaryKey || type != SQFLiteColumnType.integer)) {
      throw ArgumentError(
        'AUTOINCREMENT requires an INTEGER PRIMARY KEY column ($name)',
      );
    }

    final List<String> parts = <String>[
      '${quoteIdentifier(name)} ${type.name.toUpperCase()}',
    ];
    if (primaryKey) parts.add('PRIMARY KEY');
    if (autoIncrement) parts.add('AUTOINCREMENT');
    if (notNull) parts.add('NOT NULL');
    if (unique) parts.add('UNIQUE');
    final Object? value = defaultValue;
    if (value != null) parts.add('DEFAULT ${sqlLiteral(value)}');
    return parts.join(' ');
  }
}

abstract class SQFLiteTable {
  final String tableName;
  final List<SQFLiteColumn> columns;

  const SQFLiteTable({required this.tableName, required this.columns});

  String get createStatement {
    validateIdentifier(tableName, 'table name');
    if (columns.isEmpty) {
      throw ArgumentError.value(columns, 'columns', 'A table needs columns');
    }
    final Set<String> names = columns
        .map((SQFLiteColumn column) => column.name.toLowerCase())
        .toSet();
    if (names.length != columns.length) {
      throw ArgumentError('Table "$tableName" contains duplicate column names');
    }
    return 'CREATE TABLE IF NOT EXISTS ${quoteIdentifier(tableName)} '
        '(${columns.map((SQFLiteColumn column) => column.toSql()).join(', ')})';
  }
}

void validateIdentifier(String value, String label) {
  if (!RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$').hasMatch(value)) {
    throw ArgumentError.value(value, label, 'Invalid SQLite identifier');
  }
}

String quoteIdentifier(String value) => '"$value"';

String sqlLiteral(Object value) {
  if (value is bool) return value ? '1' : '0';
  if (value is num) return value.toString();
  if (value is String) return "'${value.replaceAll("'", "''")}'";
  throw ArgumentError.value(value, 'defaultValue', 'Unsupported SQL default');
}
