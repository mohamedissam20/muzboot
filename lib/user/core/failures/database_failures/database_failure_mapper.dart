import 'package:shopping/user/core/error/app_error.dart';
import 'database_failures.dart';
import 'database_exceptions.dart';

class DatabaseFailureMapper {
  const DatabaseFailureMapper._();

  /// Maps DatabaseException to appropriate database failure
  static AppError fromDatabaseException(DatabaseException e, StackTrace? st) {
    switch (e.code) {
      case 'constraint':
      case 'unique':
      case 'foreign_key':
        return DatabaseConstraintFailure(raw: e, stackTrace: st);
      case 'locked':
      case 'busy':
        return DatabaseLockedFailure(raw: e, stackTrace: st);
      case 'corrupt':
      case 'malformed':
        return DatabaseCorruptionFailure(raw: e, stackTrace: st);
      case 'migration':
        return DatabaseMigrationFailure(raw: e, stackTrace: st);
      case 'open':
        return DatabaseOpenFailure(raw: e, stackTrace: st);
      case 'not_found':
        return DatabaseRecordNotFoundFailure(raw: e, stackTrace: st);
      case 'write':
      case 'insert':
      case 'update':
      case 'delete':
        return DatabaseWriteFailure(raw: e, stackTrace: st);
      case 'query':
      case 'syntax':
      case 'no_such_table':
      default:
        return DatabaseQueryFailure(raw: e, stackTrace: st);
    }
  }
}
