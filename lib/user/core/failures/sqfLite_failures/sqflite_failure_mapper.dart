import '../failure.dart';
import 'sqflite_exceptions.dart';
import 'sqflite_failures.dart';

class SQFLiteFailureMapper {
  const SQFLiteFailureMapper._();

  /// Maps a database exception to the most relevant SQLite failure.
  static Failure fromDatabaseException(Object e, [StackTrace? st]) {
    final rawMessage = e is DatabaseException ? e.message : e.toString();
    final message = rawMessage.toLowerCase();

    if (message.contains('not created') || message.contains('not opened')) {
      return DatabaseNotCreatedFailure(rawError: e, stackTrace: st);
    }
    if (message.contains('unable to open') ||
        message.contains('open database')) {
      return DatabaseOpenFailure(rawError: e, stackTrace: st);
    }
    if (message.contains('no such table')) {
      final tableName = _extractName(rawMessage, 'no such table:');
      return TableNotFoundFailure(
        tableName: tableName,
        rawError: e,
        stackTrace: st,
      );
    }
    if (message.contains('no such column')) {
      return DatabaseFailure(message: rawMessage, rawError: e, stackTrace: st);
    }
    if (message.contains('unique constraint') ||
        message.contains('already exists') ||
        message.contains('is not unique')) {
      return RepeatedValueFailure(rawError: e, stackTrace: st);
    }
    if (message.contains('constraint')) {
      return DatabaseConstraintFailure(rawError: e, stackTrace: st);
    }
    if (message.contains('not found') || message.contains('no record')) {
      return NotFoundFailure(message: rawMessage, rawError: e, stackTrace: st);
    }
    if (message.contains('corrupt') || message.contains('malformed')) {
      return DatabaseCorruptedFailure(rawError: e, stackTrace: st);
    }
    if (message.contains('locked') ||
        message.contains('busy') ||
        message.contains('transaction')) {
      return DatabaseTransactionFailure(rawError: e, stackTrace: st);
    }
    if (message.contains('read') || message.contains('query')) {
      return DatabaseReadFailure(
        message: rawMessage,
        rawError: e,
        stackTrace: st,
      );
    }
    if (message.contains('insert') ||
        message.contains('update') ||
        message.contains('write')) {
      return DatabaseWriteFailure(
        message: rawMessage,
        rawError: e,
        stackTrace: st,
      );
    }
    if (message.contains('delete')) {
      return DatabaseDeleteFailure(
        message: rawMessage,
        rawError: e,
        stackTrace: st,
      );
    }

    return DatabaseFailure(message: rawMessage, rawError: e, stackTrace: st);
  }

  static String _extractName(String message, String prefix) {
    final start = message.toLowerCase().indexOf(prefix.toLowerCase());
    if (start == -1) return 'unknown';

    final name = message.substring(start + prefix.length).trim();
    return name.isEmpty ? 'unknown' : name.split(RegExp(r'\s')).first;
  }
}
