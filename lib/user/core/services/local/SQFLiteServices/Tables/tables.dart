import 'players_table.dart';
import 'table_template.dart';

/// Built-in application schemas. Pass [all] to the database service on open.
abstract final class SQFLiteTables {
  static final List<SQFLiteTable> all = List<SQFLiteTable>.unmodifiable([
    PlayersTable(),
  ]);
}
