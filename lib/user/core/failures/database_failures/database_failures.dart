import 'package:shopping/user/core/error/app_error.dart';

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
