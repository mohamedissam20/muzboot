import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Database Failures (SQLite / Hive / any local DB)
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all local-database failures.
class DatabaseFailure extends Failure {
  const DatabaseFailure(
    super.message, {
    super.code,
    super.originalException,
    super.stackTrace,
  });
}

/// A UNIQUE or FOREIGN KEY constraint was violated.
class DatabaseConstraintFailure extends DatabaseFailure {
  const DatabaseConstraintFailure([
    super.message = 'Database constraint violation',
  ]) : super(code: 'DB_CONSTRAINT');
}

/// The database file is corrupted and cannot be read.
class DatabaseCorruptionFailure extends DatabaseFailure {
  const DatabaseCorruptionFailure([
    super.message = 'Database file is corrupted',
  ]) : super(code: 'DB_CORRUPTED');
}

/// A schema migration failed — version mismatch or missing migration step.
class DatabaseMigrationFailure extends DatabaseFailure {
  const DatabaseMigrationFailure([super.message = 'Database migration failed'])
    : super(code: 'DB_MIGRATION');
}

/// The SQL query or database operation was malformed.
class DatabaseQueryFailure extends DatabaseFailure {
  const DatabaseQueryFailure([super.message = 'Invalid database query'])
    : super(code: 'DB_QUERY');
}

/// The database file could not be opened.
class DatabaseOpenFailure extends DatabaseFailure {
  const DatabaseOpenFailure([super.message = 'Failed to open database'])
    : super(code: 'DB_OPEN');
}

/// A key/record lookup returned no results.
class DatabaseRecordNotFoundFailure extends DatabaseFailure {
  const DatabaseRecordNotFoundFailure([
    super.message = 'Record not found in database',
  ]) : super(code: 'DB_RECORD_NOT_FOUND');
}

/// The write operation (insert/update/delete) failed.
class DatabaseWriteFailure extends DatabaseFailure {
  const DatabaseWriteFailure([
    super.message = 'Database write operation failed',
  ]) : super(code: 'DB_WRITE');
}

/// The database is currently locked by another transaction.
class DatabaseLockedFailure extends DatabaseFailure {
  const DatabaseLockedFailure([super.message = 'Database is locked'])
    : super(code: 'DB_LOCKED');
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom Database Exceptions (for throwing in data layer)
// ─────────────────────────────────────────────────────────────────────────────

class DatabaseException implements Exception {
  final String message;
  const DatabaseException(this.message);

  @override
  String toString() => 'DatabaseException: $message';
}
