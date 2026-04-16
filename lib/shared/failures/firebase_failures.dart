import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Firebase Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all Firebase-related failures.
/// [firebaseCode] is the raw code returned by Firebase (e.g. "EMAIL_EXISTS").
class FirebaseFailure extends Failure {
  final String? firebaseCode;
  const FirebaseFailure(
    String? message, {
    this.firebaseCode,
    super.originalException,
    super.stackTrace,
  }) : super(message ?? 'A Firebase error occurred',
            code: firebaseCode);
}

// ── Firebase Auth ─────────────────────────────────────────────────────────────

/// The email address is already registered.
class EmailAlreadyInUseFailure extends FirebaseFailure {
  const EmailAlreadyInUseFailure()
      : super('Email already in use', firebaseCode: 'EMAIL_EXISTS');
}

/// The password does not meet minimum security requirements.
class WeakPasswordFailure extends FirebaseFailure {
  const WeakPasswordFailure()
      : super('Password is too weak', firebaseCode: 'WEAK_PASSWORD');
}

/// The provided credentials (email + password) are invalid.
class InvalidCredentialFailure extends FirebaseFailure {
  const InvalidCredentialFailure()
      : super('Invalid username or password',
            firebaseCode: 'INVALID_LOGIN_CREDENTIALS');
}

/// The user account has been disabled by an administrator.
class FirebaseUserDisabledFailure extends FirebaseFailure {
  const FirebaseUserDisabledFailure()
      : super('This account has been disabled', firebaseCode: 'USER_DISABLED');
}

/// No user record found for the given email.
class FirebaseUserNotFoundFailure extends FirebaseFailure {
  const FirebaseUserNotFoundFailure()
      : super('No account found for this email',
            firebaseCode: 'EMAIL_NOT_FOUND');
}

/// The ID token / refresh token has expired.
class FirebaseTokenExpiredFailure extends FirebaseFailure {
  const FirebaseTokenExpiredFailure()
      : super('Session expired — please log in again',
            firebaseCode: 'TOKEN_EXPIRED');
}

/// Sent too many requests in a short period.
class FirebaseTooManyRequestsFailure extends FirebaseFailure {
  const FirebaseTooManyRequestsFailure()
      : super('Too many attempts — try again later',
            firebaseCode: 'TOO_MANY_ATTEMPTS_TRY_LATER');
}

/// The operation is not permitted for this project.
class FirebaseOperationNotAllowedFailure extends FirebaseFailure {
  const FirebaseOperationNotAllowedFailure()
      : super('This operation is not allowed',
            firebaseCode: 'OPERATION_NOT_ALLOWED');
}

// ── Firestore ─────────────────────────────────────────────────────────────────

/// The caller does not have permission to access the requested Firestore resource.
class FirestorePermissionFailure extends FirebaseFailure {
  const FirestorePermissionFailure()
      : super('Permission denied', firebaseCode: 'PERMISSION_DENIED');
}

/// The requested Firestore document does not exist.
class FirestoreNotFoundFailure extends FirebaseFailure {
  const FirestoreNotFoundFailure()
      : super('Document not found', firebaseCode: 'NOT_FOUND');
}

/// A Firestore document with this ID already exists.
class FirestoreAlreadyExistsFailure extends FirebaseFailure {
  const FirestoreAlreadyExistsFailure()
      : super('Document already exists', firebaseCode: 'ALREADY_EXISTS');
}

/// Firestore service is currently unavailable.
class FirestoreUnavailableFailure extends FirebaseFailure {
  const FirestoreUnavailableFailure()
      : super('Firestore is temporarily unavailable',
            firebaseCode: 'UNAVAILABLE');
}

/// The Firestore operation exceeded its deadline.
class FirestoreDeadlineExceededFailure extends FirebaseFailure {
  const FirestoreDeadlineExceededFailure()
      : super('Firestore operation timed out',
            firebaseCode: 'DEADLINE_EXCEEDED');
}

/// The Firestore resource has been exhausted (quota exceeded).
class FirestoreResourceExhaustedFailure extends FirebaseFailure {
  const FirestoreResourceExhaustedFailure()
      : super('Firestore quota exceeded', firebaseCode: 'RESOURCE_EXHAUSTED');
}

// ── Firebase Storage ──────────────────────────────────────────────────────────

/// The requested Storage object does not exist.
class StorageObjectNotFoundFailure extends FirebaseFailure {
  const StorageObjectNotFoundFailure()
      : super('File not found in storage',
            firebaseCode: 'STORAGE_OBJECT_NOT_FOUND');
}

/// The caller is not authorised to access the Storage object.
class StorageUnauthorizedFailure extends FirebaseFailure {
  const StorageUnauthorizedFailure()
      : super('Unauthorized access to storage',
            firebaseCode: 'STORAGE_UNAUTHORIZED');
}

/// The Storage project quota has been exceeded.
class StorageQuotaExceededFailure extends FirebaseFailure {
  const StorageQuotaExceededFailure()
      : super('Storage quota exceeded',
            firebaseCode: 'STORAGE_QUOTA_EXCEEDED');
}

/// Maximum retry attempts reached for a Storage operation.
class StorageRetryLimitExceededFailure extends FirebaseFailure {
  const StorageRetryLimitExceededFailure()
      : super('Storage upload failed after too many retries',
            firebaseCode: 'STORAGE_RETRY_LIMIT_EXCEEDED');
}

// ── Cloud Functions ───────────────────────────────────────────────────────────

/// The called Cloud Function was not found.
class FunctionNotFoundFailure extends FirebaseFailure {
  const FunctionNotFoundFailure()
      : super('Cloud function not found',
            firebaseCode: 'FUNCTION_NOT_FOUND');
}

/// The Cloud Function returned an internal error.
class FunctionInternalFailure extends FirebaseFailure {
  const FunctionInternalFailure()
      : super('Cloud function internal error',
            firebaseCode: 'FUNCTION_INTERNAL');
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom Firebase Exception (for code that throws its own Firebase-style errors)
//
// Named [AppFirebaseException] (not [FirebaseException]) to avoid shadowing
// the official `FirebaseException` from the `firebase_core` package.
// ─────────────────────────────────────────────────────────────────────────────

class AppFirebaseException implements Exception {
  final String? firebaseCode;
  final String message;
  const AppFirebaseException(this.message, [this.firebaseCode]);

  @override
  String toString() =>
      'AppFirebaseException(message: "$message"${firebaseCode != null ? ', code: "$firebaseCode"' : ''})';
}
