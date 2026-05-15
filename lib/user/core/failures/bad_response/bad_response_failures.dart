import 'package:shopping/user/core/failures/failure.dart';

abstract class BadResponseFailure extends Failure {
  const BadResponseFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

// ── Auth ─────────────────────────────────────────────────────────────

class EmailAlreadyInUseFailure extends BadResponseFailure {
  const EmailAlreadyInUseFailure({
    super.message = 'Email already in use',
    required super.rawError,
    required super.stackTrace
  });
}

class WeakPasswordFailure extends BadResponseFailure {
  const WeakPasswordFailure({
    super.message = 'Password is too weak',
    required super.rawError,
    required super.stackTrace
  });
}

class InvalidCredentialFailure extends BadResponseFailure {
  const InvalidCredentialFailure({
    super.message = 'Invalid username or password',
    required super.rawError,
    required super.stackTrace
  });
}

class InvalidArgumentFailure extends BadResponseFailure {
  const InvalidArgumentFailure({
    super.message = 'Invalid argument',
    required super.rawError,
    required super.stackTrace
  });
}

class UserDisabledFailure extends BadResponseFailure {
  const UserDisabledFailure({
    super.message = 'This account has been disabled',
    required super.rawError,
    required super.stackTrace
  });
}

class UserNotFoundFailure extends BadResponseFailure {
  const UserNotFoundFailure({
    super.message = 'No account found for this email',
    required super.rawError,
    required super.stackTrace
  });
}

class OperationNotAllowedFailure extends BadResponseFailure {
  const OperationNotAllowedFailure({
    super.message = 'This operation is not allowed',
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