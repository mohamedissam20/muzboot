import '../failure.dart';

/// Shared base for failures produced by database operations.
class DatabaseFailure extends Failure {
  const DatabaseFailure({
    super.message = 'Database operation failed',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseNotOpenFailure extends DatabaseFailure {
  const DatabaseNotOpenFailure({
    super.message = 'The database is not open',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseOpenFailure extends DatabaseFailure {
  const DatabaseOpenFailure({
    super.message = 'Unable to open the database',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseCloseFailure extends DatabaseFailure {
  const DatabaseCloseFailure({
    super.message = 'Unable to close the database',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseReadFailure extends DatabaseFailure {
  const DatabaseReadFailure({
    super.message = 'Unable to read data from the database',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseWriteFailure extends DatabaseFailure {
  const DatabaseWriteFailure({
    super.message = 'Unable to write data to the database',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseDeleteFailure extends DatabaseFailure {
  const DatabaseDeleteFailure({
    super.message = 'Unable to delete data from the database',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseTransactionFailure extends DatabaseFailure {
  const DatabaseTransactionFailure({
    super.message = 'Database transaction failed',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseMigrationFailure extends DatabaseFailure {
  const DatabaseMigrationFailure({
    super.message = 'Database migration failed',
    required super.rawError,
    required super.stackTrace,
  });
}

class TableNotFoundFailure extends DatabaseFailure {
  final String tableName;

  const TableNotFoundFailure({
    required this.tableName,
    required super.rawError,
    required super.stackTrace,
  }) : super(message: 'Table "$tableName" was not found');
}

class RepeatedValueFailure extends DatabaseFailure {
  const RepeatedValueFailure({
    super.message = 'A record with the same value already exists',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseConstraintFailure extends DatabaseFailure {
  const DatabaseConstraintFailure({
    super.message = 'A database constraint was violated',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseCorruptedFailure extends DatabaseFailure {
  const DatabaseCorruptedFailure({
    super.message = 'The database is corrupted or unreadable',
    required super.rawError,
    required super.stackTrace,
  });
}
