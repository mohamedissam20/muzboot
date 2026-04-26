import 'package:shopping/user/core/error/app_error.dart';
import 'firebase_failures.dart';
import 'firebase_exceptions.dart';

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
