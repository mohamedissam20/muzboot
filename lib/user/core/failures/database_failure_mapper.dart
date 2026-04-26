import 'package:shopping/user/core/error/app_error.dart';

class DatabaseException implements Exception {
  final String message;
  final String code;
  const DatabaseException(this.message, this.code);

  @override
  String toString() => 'DatabaseException: $message (Code: $code)';
}

abstract class DatabaseFailure extends AppError {
  const DatabaseFailure({
    required super.message,
    required super.type,
    required super.raw,
    required super.stackTrace,
    required super.errorCategory,
  });
}

class DatabaseConstraintFailure extends DatabaseFailure {
  const DatabaseConstraintFailure({
    super.message = 'Database constraint violation',
    super.type = 'DB_CONSTRAINT',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class DatabaseCorruptionFailure extends DatabaseFailure {
  const DatabaseCorruptionFailure({
    super.message = 'Database file is corrupted',
    super.type = 'DB_CORRUPTION',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class DatabaseMigrationFailure extends DatabaseFailure {
  const DatabaseMigrationFailure({
    super.message = 'Database migration failed',
    super.type = 'DB_MIGRATION',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class DatabaseQueryFailure extends DatabaseFailure {
  const DatabaseQueryFailure({
    super.message = 'Malformed SQL query or database operation',
    super.type = 'DB_QUERY',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class DatabaseOpenFailure extends DatabaseFailure {
  const DatabaseOpenFailure({
    super.message = 'Failed to open database file',
    super.type = 'DB_OPEN',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class DatabaseRecordNotFoundFailure extends DatabaseFailure {
  const DatabaseRecordNotFoundFailure({
    super.message = 'Database record not found',
    super.type = 'DB_RECORD_NOT_FOUND',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class DatabaseWriteFailure extends DatabaseFailure {
  const DatabaseWriteFailure({
    super.message = 'Database write operation failed',
    super.type = 'DB_WRITE',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class DatabaseLockedFailure extends DatabaseFailure {
  const DatabaseLockedFailure({
    super.message = 'Database is locked by another transaction',
    super.type = 'DB_LOCKED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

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
