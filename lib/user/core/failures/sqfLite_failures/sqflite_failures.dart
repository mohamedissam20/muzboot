import 'package:shopping/user/core/failures/failure.dart';

/// Kept as an alias for code that already uses the original plural base name.
abstract class SQFLiteFailures extends Failure{
  const SQFLiteFailures({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseFailure extends SQFLiteFailures {
  const DatabaseFailure({
    super.message = 'SQLite database operation failed',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseNotCreatedFailure extends SQFLiteFailures {
  const DatabaseNotCreatedFailure({
    super.message = 'SQLite database has not been created or opened',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseOpenFailure extends SQFLiteFailures {
  const DatabaseOpenFailure({
    super.message = 'Unable to open the SQLite database',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseCloseFailure extends SQFLiteFailures {
  const DatabaseCloseFailure({
    super.message = 'Unable to close the SQLite database',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseReadFailure extends SQFLiteFailures {
  const DatabaseReadFailure({
    super.message = 'Unable to read data from the SQLite database',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseWriteFailure extends SQFLiteFailures {
  const DatabaseWriteFailure({
    super.message = 'Unable to write data to the SQLite database',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseDeleteFailure extends SQFLiteFailures {
  const DatabaseDeleteFailure({
    super.message = 'Unable to delete data from the SQLite database',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseTransactionFailure extends SQFLiteFailures {
  const DatabaseTransactionFailure({
    super.message = 'SQLite database transaction failed',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseMigrationFailure extends SQFLiteFailures {
  const DatabaseMigrationFailure({
    super.message = 'SQLite database migration failed',
    required super.rawError,
    required super.stackTrace,
  });
}

class TableNotFoundFailure extends SQFLiteFailures {
  final String tableName;

  const TableNotFoundFailure({
    required this.tableName,
    required super.rawError,
    required super.stackTrace,
  }) : super(
         message: 'Table "$tableName" was not found in the SQLite database',
       );
}

class NotFoundFailure extends SQFLiteFailures {
  const NotFoundFailure({
    super.message = 'No matching record was found in the SQLite database',
    required super.rawError,
    required super.stackTrace,
  });
}

class RepeatedValueFailure extends SQFLiteFailures {
  const RepeatedValueFailure({
    super.message = 'A record with the same value already exists',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseConstraintFailure extends SQFLiteFailures {
  const DatabaseConstraintFailure({
    super.message = 'SQLite database constraint was violated',
    required super.rawError,
    required super.stackTrace,
  });
}

class DatabaseCorruptedFailure extends SQFLiteFailures {
  const DatabaseCorruptedFailure({
    super.message = 'SQLite database is corrupted or unreadable',
    required super.rawError,
    required super.stackTrace,
  });
}
