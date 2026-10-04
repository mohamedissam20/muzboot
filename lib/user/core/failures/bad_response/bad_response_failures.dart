import 'package:shopping/user/core/failures/failure.dart';

abstract class BadResponseFailure extends Failure {
  const BadResponseFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

class InvalidArgumentFailure extends BadResponseFailure {
  const InvalidArgumentFailure({
    super.message = 'Invalid request parameter',
    required super.rawError,
    required super.stackTrace
  });
}

// ── Storage ──────────────────────────────────────────────────────────

class StorageObjectNotFoundFailure extends BadResponseFailure {
  const StorageObjectNotFoundFailure({
    super.message = 'File not found in storage',
    required super.rawError,
    required super.stackTrace
  });
}

class StorageUnauthorizedFailure extends BadResponseFailure {
  const StorageUnauthorizedFailure({
    super.message = 'Unauthorized access to storage',
    required super.rawError,
    required super.stackTrace
  });
}

class StorageQuotaExceededFailure extends BadResponseFailure {
  const StorageQuotaExceededFailure({
    super.message = 'Storage quota exceeded',
    required super.rawError,
    required super.stackTrace
  });
}

class StorageRetryLimitExceededFailure extends BadResponseFailure {
  const StorageRetryLimitExceededFailure({
    super.message = 'Storage upload failed after too many retries',
    required super.rawError,
    required super.stackTrace
  });
}

// ── Cloud Functions ───────────────────────────────────────────────────────────

class FunctionNotFoundFailure extends BadResponseFailure {
  const FunctionNotFoundFailure({
    super.message = 'Cloud function not found',
    required super.rawError,
    required super.stackTrace
  });
}

class FunctionInternalFailure extends BadResponseFailure {
  const FunctionInternalFailure({
    super.message = 'Cloud function internal error',
    required super.rawError,
    required super.stackTrace
  });
}