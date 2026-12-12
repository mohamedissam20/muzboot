import 'package:shopping/user/core/failures/database_failures/database_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/resource_failures/resource_failures.dart';

class SQLiteFailureMapper {
  static Failure fromDatabaseException(Object error, [StackTrace? stackTrace]) {
    final String rawMessage = error.toString();
    final String message = rawMessage.toLowerCase();

    if (message.contains('not created') || message.contains('not opened')) {
      return DatabaseNotOpenFailure(rawError: error, stackTrace: stackTrace);
    }
    if (message.contains('unable to open') ||
        message.contains('open database')) {
      return DatabaseOpenFailure(rawError: error, stackTrace: stackTrace);
    }
    if (message.contains('no such table')) {
      final String tableName = extractName(rawMessage, 'no such table:');
      return TableNotFoundFailure(
        tableName: tableName,
        rawError: error,
        stackTrace: stackTrace,
      );
    }
    if (message.contains('no such column')) {
      return DatabaseFailure(
        message: rawMessage,
        rawError: error,
        stackTrace: stackTrace,
      );
    }
    if (message.contains('unique constraint') ||
        message.contains('already exists') ||
        message.contains('is not unique')) {
      return RepeatedValueFailure(rawError: error, stackTrace: stackTrace);
    }
    if (message.contains('constraint')) {
      return DatabaseConstraintFailure(rawError: error, stackTrace: stackTrace);
    }
    if (message.contains('not found') || message.contains('no record')) {
      return NotFoundFailure(
        message: rawMessage,
        rawError: error,
        stackTrace: stackTrace,
      );
    }
    if (message.contains('corrupt') || message.contains('malformed')) {
      return DatabaseCorruptedFailure(rawError: error, stackTrace: stackTrace);
    }
    if (message.contains('locked') ||
        message.contains('busy') ||
        message.contains('transaction')) {
      return DatabaseTransactionFailure(
        rawError: error,
        stackTrace: stackTrace,
      );
    }
    if (message.contains('read') || message.contains('query')) {
      return DatabaseReadFailure(
        message: rawMessage,
        rawError: error,
        stackTrace: stackTrace,
      );
    }
    if (message.contains('insert') ||
        message.contains('update') ||
        message.contains('write')) {
      return DatabaseWriteFailure(
        message: rawMessage,
        rawError: error,
        stackTrace: stackTrace,
      );
    }
    if (message.contains('delete')) {
      return DatabaseDeleteFailure(
        message: rawMessage,
        rawError: error,
        stackTrace: stackTrace,
      );
    }

    return DatabaseFailure(
      message: rawMessage,
      rawError: error,
      stackTrace: stackTrace,
    );
  }

  static String extractName(String message, String prefix) {
    final int start = message.toLowerCase().indexOf(prefix.toLowerCase());
    if (start < 0) return 'unknown';

    final String name = message.substring(start + prefix.length).trim();
    return name.isEmpty ? 'unknown' : name.split(RegExp(r'\s')).first;
  }
}
