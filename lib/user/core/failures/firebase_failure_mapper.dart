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

class AppFirebaseException implements Exception {
  final String? firebaseCode;
  final String message;

  const AppFirebaseException(this.message, [this.firebaseCode]);

  @override
  String toString() =>
      'AppFirebaseException(message: "$message"${firebaseCode != null ? ', code: "$firebaseCode"' : ''})';
}

class FirebaseFailureMapper {
  const FirebaseFailureMapper._();

  static AppError fromFirebaseException(AppFirebaseException e, StackTrace? st) {
    final String code = e.firebaseCode ?? '';
    final String normalized = code.trim().toUpperCase();

    switch (normalized) {
      case 'EMAIL_EXISTS':
      case 'EMAIL-ALREADY-IN-USE':
        return EmailAlreadyInUseFailure(raw: e, stackTrace: st);
      case 'WEAK_PASSWORD':
        return WeakPasswordFailure(raw: e, stackTrace: st);
      case 'INVALID_LOGIN_CREDENTIALS':
      case 'INVALID-CREDENTIAL':
        return InvalidCredentialFailure(raw: e, stackTrace: st);
      case 'USER_DISABLED':
      case 'USER-DISABLED':
        return FirebaseUserDisabledFailure(raw: e, stackTrace: st);
      case 'EMAIL_NOT_FOUND':
      case 'USER-NOT-FOUND':
        return FirebaseUserNotFoundFailure(raw: e, stackTrace: st);
      case 'TOKEN_EXPIRED':
      case 'ID-TOKEN-EXPIRED':
        return FirebaseTokenExpiredFailure(raw: e, stackTrace: st);
      case 'TOO_MANY_ATTEMPTS_TRY_LATER':
      case 'TOO-MANY-REQUESTS':
        return FirebaseTooManyRequestsFailure(raw: e, stackTrace: st);
      case 'OPERATION_NOT_ALLOWED':
      case 'OPERATION-NOT-ALLOWED':
        return FirebaseOperationNotAllowedFailure(raw: e, stackTrace: st);
      case 'PERMISSION_DENIED':
      case 'PERMISSION-DENIED':
        return FirestorePermissionFailure(raw: e, stackTrace: st);
      case 'NOT_FOUND':
      case 'NOT-FOUND':
        return FirestoreNotFoundFailure(raw: e, stackTrace: st);
      case 'ALREADY_EXISTS':
      case 'ALREADY-EXISTS':
        return FirestoreAlreadyExistsFailure(raw: e, stackTrace: st);
      case 'UNAVAILABLE':
        return FirestoreUnavailableFailure(raw: e, stackTrace: st);
      case 'DEADLINE_EXCEEDED':
      case 'DEADLINE-EXCEEDED':
        return FirestoreDeadlineExceededFailure(raw: e, stackTrace: st);
      case 'RESOURCE_EXHAUSTED':
      case 'RESOURCE-EXHAUSTED':
        return FirestoreResourceExhaustedFailure(raw: e, stackTrace: st);
      case 'STORAGE_OBJECT_NOT_FOUND':
      case 'OBJECT-NOT-FOUND':
        return StorageObjectNotFoundFailure(raw: e, stackTrace: st);
      case 'STORAGE_UNAUTHORIZED':
      case 'UNAUTHORIZED':
        return StorageUnauthorizedFailure(raw: e, stackTrace: st);
      case 'STORAGE_QUOTA_EXCEEDED':
      case 'QUOTA-EXCEEDED':
        return StorageQuotaExceededFailure(raw: e, stackTrace: st);
      case 'STORAGE_RETRY_LIMIT_EXCEEDED':
      case 'RETRY-LIMIT-EXCEEDED':
        return StorageRetryLimitExceededFailure(raw: e, stackTrace: st);
      case 'FUNCTION_NOT_FOUND':
        return FunctionNotFoundFailure(raw: e, stackTrace: st);
      case 'FUNCTION_INTERNAL':
        return FunctionInternalFailure(raw: e, stackTrace: st);
      default:
        return AppError(
          message: _firebaseMessage(code),
          type: 'FIREBASE_ERROR',
          raw: e,
          stackTrace: st,
          errorCategory: ErrorCategory.system,
        );
    }
  }

  static AppError fromFirebaseRestEnvelope({
    required String rawMessage,
    required String normalizedStatus,
    required int? numericCode,
    required Object raw,
    required StackTrace? stackTrace,
  }) {
    if (normalizedStatus == 'NOT_FOUND' || numericCode == 404) {
      return FirestoreNotFoundFailure(raw: raw, stackTrace: stackTrace);
    }
    if (normalizedStatus == 'ALREADY_EXISTS' || numericCode == 409) {
      return FirestoreAlreadyExistsFailure(raw: raw, stackTrace: stackTrace);
    }
    if (normalizedStatus == 'PERMISSION_DENIED' || numericCode == 403) {
      return FirestorePermissionFailure(raw: raw, stackTrace: stackTrace);
    }
    if (normalizedStatus == 'UNAVAILABLE' || numericCode == 503) {
      return FirestoreUnavailableFailure(raw: raw, stackTrace: stackTrace);
    }
    if (normalizedStatus == 'DEADLINE_EXCEEDED' || numericCode == 504) {
      return FirestoreDeadlineExceededFailure(raw: raw, stackTrace: stackTrace);
    }
    if (normalizedStatus == 'RESOURCE_EXHAUSTED' || numericCode == 429) {
      return FirestoreResourceExhaustedFailure(raw: raw, stackTrace: stackTrace);
    }

    return AppError(
      message: _firebaseMessage(rawMessage),
      type: 'FIREBASE_ERROR',
      code: numericCode,
      raw: raw,
      stackTrace: stackTrace,
      errorCategory: ErrorCategory.system,
    );
  }

  static String _firebaseMessage(String code) {
    switch (code) {
      case 'EMAIL_EXISTS':
      case 'email-already-in-use':
        return 'Email already in use';
      case 'OPERATION_NOT_ALLOWED':
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled';
      case 'TOO_MANY_ATTEMPTS_TRY_LATER':
      case 'too-many-requests':
        return 'Too many attempts - please try again later';
      case 'EMAIL_NOT_FOUND':
      case 'user-not-found':
        return 'No account found for this email';
      case 'INVALID_PASSWORD':
      case 'wrong-password':
        return 'Incorrect password';
      case 'USER_DISABLED':
      case 'user-disabled':
        return 'This account has been disabled';
      case 'TOKEN_EXPIRED':
      case 'id-token-expired':
        return 'Session expired - please log in again';
      default:
        return 'Firebase error';
    }
  }
}

