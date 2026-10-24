import 'table_template.dart';

class PlayersTable extends SQFLiteTable {
  static const String table = 'Players';
  static const String playersColumn = table;
  static const String id = 'id';
  static const String name = 'name';
  static const String image = 'image';
  static const String birthDate = 'birthDate';
  static const String playingPosition = 'playingPosition';
  static const String nationalTeamRepresented = 'nationalTeamRepresented';

  PlayersTable()
    : super(
        tableName: table,
        columns: const [
          SQFLiteColumn(
            name: id,
            type: SQFLiteColumnType.text,
            primaryKey: true,
          ),
          SQFLiteColumn(name: name, type: SQFLiteColumnType.text),
          SQFLiteColumn(name: image, type: SQFLiteColumnType.text),
          SQFLiteColumn(name: birthDate, type: SQFLiteColumnType.text),
          SQFLiteColumn(name: playingPosition, type: SQFLiteColumnType.text),
          SQFLiteColumn(
            name: nationalTeamRepresented,
            type: SQFLiteColumnType.text,
          ),
        ],
      );
}
