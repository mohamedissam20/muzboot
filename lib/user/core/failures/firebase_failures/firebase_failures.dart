import 'package:shopping/user/core/error/app_error.dart';

abstract class FirebaseFailure extends AppError {
  final String? firebaseCode;

  const FirebaseFailure({
    required super.message,
    required super.type,
    this.firebaseCode,
    super.code,
    required super.raw,
    required super.stackTrace,
    required super.errorCategory,
  });
}

// ── Firebase Auth ─────────────────────────────────────────────────────────────

class EmailAlreadyInUseFailure extends FirebaseFailure {
  const EmailAlreadyInUseFailure({
    super.message = 'Email already in use',
    super.type = 'EMAIL_ALREADY_IN_USE',
    super.firebaseCode = 'EMAIL_EXISTS',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class WeakPasswordFailure extends FirebaseFailure {
  const WeakPasswordFailure({
    super.message = 'Password is too weak',
    super.type = 'WEAK_PASSWORD',
    super.firebaseCode = 'WEAK_PASSWORD',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class InvalidCredentialFailure extends FirebaseFailure {
  const InvalidCredentialFailure({
    super.message = 'Invalid username or password',
    super.type = 'INVALID_CREDENTIAL',
    super.firebaseCode = 'INVALID_LOGIN_CREDENTIALS',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class FirebaseUserDisabledFailure extends FirebaseFailure {
  const FirebaseUserDisabledFailure({
    super.message = 'This account has been disabled',
    super.type = 'FIREBASE_USER_DISABLED',
    super.firebaseCode = 'USER_DISABLED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class FirebaseUserNotFoundFailure extends FirebaseFailure {
  const FirebaseUserNotFoundFailure({
    super.message = 'No account found for this email',
    super.type = 'FIREBASE_USER_NOT_FOUND',
    super.firebaseCode = 'EMAIL_NOT_FOUND',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class FirebaseTokenExpiredFailure extends FirebaseFailure {
  const FirebaseTokenExpiredFailure({
    super.message = 'Session expired - please log in again',
    super.type = 'FIREBASE_TOKEN_EXPIRED',
    super.firebaseCode = 'TOKEN_EXPIRED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class FirebaseTooManyRequestsFailure extends FirebaseFailure {
  const FirebaseTooManyRequestsFailure({
    super.message = 'Too many attempts - try again later',
    super.type = 'FIREBASE_TOO_MANY_REQUESTS',
    super.firebaseCode = 'TOO_MANY_ATTEMPTS_TRY_LATER',
    super.code = 429,
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class FirebaseOperationNotAllowedFailure extends FirebaseFailure {
  const FirebaseOperationNotAllowedFailure({
    super.message = 'This operation is not allowed',
    super.type = 'FIREBASE_OPERATION_NOT_ALLOWED',
    super.firebaseCode = 'OPERATION_NOT_ALLOWED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

// ── Firestore ─────────────────────────────────────────────────────────────────

class FirestorePermissionFailure extends FirebaseFailure {
  const FirestorePermissionFailure({
    super.message = 'Permission denied',
    super.type = 'FIRESTORE_PERMISSION_DENIED',
    super.firebaseCode = 'PERMISSION_DENIED',
    super.code = 403,
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class FirestoreNotFoundFailure extends FirebaseFailure {
  const FirestoreNotFoundFailure({
    super.message = 'Document not found',
    super.type = 'FIRESTORE_NOT_FOUND',
    super.firebaseCode = 'NOT_FOUND',
    super.code = 404,
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class FirestoreAlreadyExistsFailure extends FirebaseFailure {
  const FirestoreAlreadyExistsFailure({
    super.message = 'Document already exists',
    super.type = 'FIRESTORE_ALREADY_EXISTS',
    super.firebaseCode = 'ALREADY_EXISTS',
    super.code = 409,
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class FirestoreUnavailableFailure extends FirebaseFailure {
  const FirestoreUnavailableFailure({
    super.message = 'Firestore is temporarily unavailable',
    super.type = 'FIRESTORE_UNAVAILABLE',
    super.firebaseCode = 'UNAVAILABLE',
    super.code = 503,
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class FirestoreDeadlineExceededFailure extends FirebaseFailure {
  const FirestoreDeadlineExceededFailure({
    super.message = 'Firestore operation timed out',
    super.type = 'FIRESTORE_DEADLINE_EXCEEDED',
    super.firebaseCode = 'DEADLINE_EXCEEDED',
    super.code = 504,
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class FirestoreResourceExhaustedFailure extends FirebaseFailure {
  const FirestoreResourceExhaustedFailure({
    super.message = 'Firestore quota exceeded',
    super.type = 'FIRESTORE_RESOURCE_EXHAUSTED',
    super.firebaseCode = 'RESOURCE_EXHAUSTED',
    super.code = 429,
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

// ── Firebase Storage ──────────────────────────────────────────────────────────

class StorageObjectNotFoundFailure extends FirebaseFailure {
  const StorageObjectNotFoundFailure({
    super.message = 'File not found in storage',
    super.type = 'STORAGE_OBJECT_NOT_FOUND',
    super.firebaseCode = 'STORAGE_OBJECT_NOT_FOUND',
    super.code = 404,
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class StorageUnauthorizedFailure extends FirebaseFailure {
  const StorageUnauthorizedFailure({
    super.message = 'Unauthorized access to storage',
    super.type = 'STORAGE_UNAUTHORIZED',
    super.firebaseCode = 'STORAGE_UNAUTHORIZED',
    super.code = 403,
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class StorageQuotaExceededFailure extends FirebaseFailure {
  const StorageQuotaExceededFailure({
    super.message = 'Storage quota exceeded',
    super.type = 'STORAGE_QUOTA_EXCEEDED',
    super.firebaseCode = 'STORAGE_QUOTA_EXCEEDED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class StorageRetryLimitExceededFailure extends FirebaseFailure {
  const StorageRetryLimitExceededFailure({
    super.message = 'Storage upload failed after too many retries',
    super.type = 'STORAGE_RETRY_LIMIT_EXCEEDED',
    super.firebaseCode = 'STORAGE_RETRY_LIMIT_EXCEEDED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

// ── Cloud Functions ───────────────────────────────────────────────────────────

class FunctionNotFoundFailure extends FirebaseFailure {
  const FunctionNotFoundFailure({
    super.message = 'Cloud function not found',
    super.type = 'FUNCTION_NOT_FOUND',
    super.firebaseCode = 'FUNCTION_NOT_FOUND',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class FunctionInternalFailure extends FirebaseFailure {
  const FunctionInternalFailure({
    super.message = 'Cloud function internal error',
    super.type = 'FUNCTION_INTERNAL',
    super.firebaseCode = 'FUNCTION_INTERNAL',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

// ── Custom Firebase Exception ─────────────────────────────────────────────────
