import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import '../failure.dart';
import '../network_failures/network_failures.dart';
import 'bad_response_failures.dart';

class BadResponseFailureMapper {
  const BadResponseFailureMapper._();

  // ── Helper ────────────────────────────────────────────────────────────

  static bool _matches(List<Pattern> patterns, String message) {
    return patterns.any(
      (p) => p is RegExp ? p.hasMatch(message) : p == message,
    );
  }

  // ── Email Already In Use ──────────────────────────────────────────────
  // Firebase : EMAIL_EXISTS · EMAIL_ALREADY_IN_USE · EMAIL-ALREADY-IN-USE
  // Supabase : email_exists · user_already_exists
  // Generic  : DUPLICATE_EMAIL · EMAIL_CONFLICT · EMAIL_TAKEN

  static final List<Pattern> _emailExistsPatterns = [
    'EMAIL_EXISTS',
    'EMAIL-EXISTS',
    'EMAIL_ALREADY_IN_USE',
    'EMAIL-ALREADY-IN-USE',
    'email_already_in_use',
    'email_exists',
    'email_already_registered',
    'user_already_exists',
    'DUPLICATE_EMAIL',
    'EMAIL_CONFLICT',
    'EMAIL_TAKEN',
    RegExp(r'email.*(already|exists|taken|in use)', caseSensitive: false),
    RegExp(r'user.*already.*registered', caseSensitive: false),
  ];

  static bool isEmailAlreadyInUse(String message) =>
      _matches(_emailExistsPatterns, message);

  // ── Weak Password ─────────────────────────────────────────────────────
  // Firebase : WEAK_PASSWORD
  // Generic  : PASSWORD_TOO_WEAK · PASSWORD_TOO_SHORT · INVALID_PASSWORD_STRENGTH

  static final List<Pattern> _weakPasswordPatterns = [
    'WEAK_PASSWORD',
    'WEAK-PASSWORD',
    'PASSWORD_TOO_WEAK',
    'PASSWORD-TOO-WEAK',
    'PASSWORD_TOO_SHORT',
    'INVALID_PASSWORD_STRENGTH',
    'PASSWORD_STRENGTH_INSUFFICIENT',
    RegExp(r'password.*(too weak|too short|strength)', caseSensitive: false),
    RegExp(r'Password should be at least \d+ characters', caseSensitive: false),
    RegExp(r'weak.*password', caseSensitive: false),
  ];

  static bool isWeakPassword(String message) =>
      _matches(_weakPasswordPatterns, message);

  // ── Invalid Credential ────────────────────────────────────────────────
  // Firebase : INVALID_LOGIN_CREDENTIALS · INVALID_PASSWORD · INVALID-CREDENTIAL · WRONG_PASSWORD
  // Supabase : invalid_credentials · invalid_grant
  // Generic  : BAD_CREDENTIALS · AUTH_FAILED · AUTHENTICATION_FAILED

  static final List<Pattern> _invalidCredentialPatterns = [
    'INVALID_LOGIN_CREDENTIALS',
    'INVALID-LOGIN-CREDENTIALS',
    'INVALID_CREDENTIAL',
    'INVALID-CREDENTIAL',
    'INVALID_PASSWORD',
    'INVALID-PASSWORD',
    'WRONG_PASSWORD',
    'WRONG-PASSWORD',
    'BAD_CREDENTIALS',
    'BAD-CREDENTIALS',
    'AUTH_FAILED',
    'AUTHENTICATION_FAILED',
    'LOGIN_FAILED',
    'invalid_credentials',
    'invalid_grant',
    'INVALID_GRANT',
    RegExp(r'invalid.*(credential|password|login)', caseSensitive: false),
    RegExp(r'wrong.*(password|credentials)', caseSensitive: false),
    RegExp(r'(authentication|auth).*(failed|error)', caseSensitive: false),
  ];

  static bool isInvalidCredential(String message) =>
      _matches(_invalidCredentialPatterns, message);

  static bool isRefreshTokenInvalid(String message) => _matches(const <Pattern>[
    'INVALID_REFRESH_TOKEN',
    'INVALID-REFRESH-TOKEN',
    'REFRESH_TOKEN_REVOKED',
    'REFRESH-TOKEN-REVOKED',
  ], message);

  // ── User Disabled ─────────────────────────────────────────────────────
  // Firebase : USER_DISABLED · USER-DISABLED
  // Generic  : ACCOUNT_DISABLED · ACCOUNT_SUSPENDED · ACCOUNT_BLOCKED · ACCOUNT_BANNED

  static final List<Pattern> _userDisabledPatterns = [
    'USER_DISABLED',
    'USER-DISABLED',
    'ACCOUNT_DISABLED',
    'ACCOUNT-DISABLED',
    'ACCOUNT_SUSPENDED',
    'ACCOUNT-SUSPENDED',
    'ACCOUNT_BLOCKED',
    'ACCOUNT-BLOCKED',
    'ACCOUNT_BANNED',
    'USER_SUSPENDED',
    'USER_BLOCKED',
    'USER_BANNED',
    RegExp(
      r'account.*(disabled|suspended|blocked|banned)',
      caseSensitive: false,
    ),
    RegExp(r'user.*(disabled|suspended|blocked|banned)', caseSensitive: false),
  ];

  static bool isUserDisabled(String message) =>
      _matches(_userDisabledPatterns, message);

  // ── User Not Found ────────────────────────────────────────────────────
  // Firebase : EMAIL_NOT_FOUND · USER_NOT_FOUND · USER-NOT-FOUND
  // Generic  : ACCOUNT_NOT_FOUND · USER_DOES_NOT_EXIST · NO_ACCOUNT_FOUND

  static final List<Pattern> _userNotFoundPatterns = [
    'EMAIL_NOT_FOUND',
    'EMAIL-NOT-FOUND',
    'USER_NOT_FOUND',
    'USER-NOT-FOUND',
    'ACCOUNT_NOT_FOUND',
    'ACCOUNT-NOT-FOUND',
    'USER_DOES_NOT_EXIST',
    'NO_ACCOUNT_FOUND',
    'user_not_found',
    RegExp(
      r'user.*(not found|does not exist|no account)',
      caseSensitive: false,
    ),
    RegExp(r'no.*(user|account).*(found|exists)', caseSensitive: false),
    RegExp(r'email.*(not found|not registered)', caseSensitive: false),
  ];

  static bool isUserNotFound(String message) =>
      _matches(_userNotFoundPatterns, message);

  // ── Token Expired ─────────────────────────────────────────────────────
  // Firebase : TOKEN_EXPIRED · ID-TOKEN-EXPIRED · ID_TOKEN_EXPIRED
  // Supabase : session_expired · token_expired
  // Generic  : JWT_EXPIRED · ACCESS_TOKEN_EXPIRED · SESSION_EXPIRED

  static final List<Pattern> _tokenExpiredPatterns = [
    'TOKEN_EXPIRED',
    'TOKEN-EXPIRED',
    'ID_TOKEN_EXPIRED',
    'ID-TOKEN-EXPIRED',
    'ACCESS_TOKEN_EXPIRED',
    'JWT_EXPIRED',
    'SESSION_EXPIRED',
    'SESSION-EXPIRED',
    'session_expired',
    'token_expired',
    'REFRESH_TOKEN_EXPIRED',
    RegExp(r'token.*(expired|invalid|revoked)', caseSensitive: false),
    RegExp(r'(session|jwt).*(expired|invalid)', caseSensitive: false),
    RegExp(r'Firebase ID token has expired', caseSensitive: false),
  ];

  static bool isTokenExpired(String message) =>
      _matches(_tokenExpiredPatterns, message);

  // ── Too Many Requests ─────────────────────────────────────────────────
  // Firebase : TOO_MANY_ATTEMPTS_TRY_LATER · TOO-MANY-REQUESTS
  // Generic  : RATE_LIMIT_EXCEEDED · RATE_LIMITED · 429

  static final List<Pattern> _tooManyRequestsPatterns = [
    'TOO_MANY_ATTEMPTS_TRY_LATER',
    'TOO-MANY-ATTEMPTS-TRY-LATER',
    'TOO_MANY_REQUESTS',
    'TOO-MANY-REQUESTS',
    'RATE_LIMIT_EXCEEDED',
    'RATE-LIMIT-EXCEEDED',
    'RATE_LIMITED',
    'REQUEST_LIMIT_EXCEEDED',
    '429',
    RegExp(r'too many.*(attempts|requests)', caseSensitive: false),
    RegExp(r'rate.*(limit|exceeded|throttl)', caseSensitive: false),
    RegExp(r'try again later', caseSensitive: false),
  ];

  static bool isTooManyRequests(String message) =>
      _matches(_tooManyRequestsPatterns, message);

  // ── Operation Not Allowed ─────────────────────────────────────────────
  // Firebase : OPERATION_NOT_ALLOWED · OPERATION-NOT-ALLOWED
  // Generic  : FORBIDDEN_OPERATION · METHOD_NOT_ALLOWED · FEATURE_DISABLED

  static final List<Pattern> _operationNotAllowedPatterns = [
    'OPERATION_NOT_ALLOWED',
    'OPERATION-NOT-ALLOWED',
    'FORBIDDEN_OPERATION',
    'FORBIDDEN-OPERATION',
    'METHOD_NOT_ALLOWED',
    'METHOD-NOT-ALLOWED',
    'ACTION_NOT_ALLOWED',
    'FEATURE_DISABLED',
    RegExp(
      r'operation.*(not allowed|forbidden|disabled)',
      caseSensitive: false,
    ),
    RegExp(r'(method|action).*(not allowed|forbidden)', caseSensitive: false),
  ];

  static bool isOperationNotAllowed(String message) =>
      _matches(_operationNotAllowedPatterns, message);

  // ── Permission Denied ─────────────────────────────────────────────────
  // Firestore : PERMISSION_DENIED · PERMISSION-DENIED
  // Supabase  : insufficient_privilege · violates row-level security
  // Generic   : ACCESS_DENIED · FORBIDDEN · NOT_AUTHORIZED

  static final List<Pattern> _permissionDeniedPatterns = [
    'PERMISSION_DENIED',
    'PERMISSION-DENIED',
    'ACCESS_DENIED',
    'ACCESS-DENIED',
    'NOT_AUTHORIZED',
    'NOT-AUTHORIZED',
    'UNAUTHORIZED_ACCESS',
    'FORBIDDEN',
    'FORBIDDEN_ACCESS',
    'INSUFFICIENT_PERMISSIONS',
    'INSUFFICIENT_PRIVILEGE',
    'insufficient_privilege',
    RegExp(r'permission.*(denied|not granted)', caseSensitive: false),
    RegExp(r'access.*(denied|forbidden|not allowed)', caseSensitive: false),
    RegExp(r'not.*(authorized|permitted)', caseSensitive: false),
    RegExp(r'violates row.?level security', caseSensitive: false),
    RegExp(r'insufficient.*(privilege|permission)', caseSensitive: false),
  ];

  static bool isPermissionDenied(String message) =>
      _matches(_permissionDeniedPatterns, message);

  // ── Not Found ─────────────────────────────────────────────────────────
  // Firestore : NOT_FOUND · NOT-FOUND
  // Supabase  : PGRST116 (no rows returned)
  // Generic   : RESOURCE_NOT_FOUND · ENTITY_NOT_FOUND · 404

  static final List<Pattern> _notFoundPatterns = [
    'NOT_FOUND',
    'NOT-FOUND',
    'RESOURCE_NOT_FOUND',
    'RESOURCE-NOT-FOUND',
    'ENTITY_NOT_FOUND',
    'RECORD_NOT_FOUND',
    'DATA_NOT_FOUND',
    '404',
    'PGRST116',
    RegExp(r'^Document ".*" not found\.$'),
    RegExp(
      r'(resource|entity|record|document|item|object|row).*(not found|does not exist)',
      caseSensitive: false,
    ),
    RegExp(r'no rows (returned|found)', caseSensitive: false),
    RegExp(r'could not find', caseSensitive: false),
    RegExp(r'does not exist', caseSensitive: false),
  ];

  static bool isNotFound(String message) =>
      _matches(_notFoundPatterns, message);

  // ── Already Exists ────────────────────────────────────────────────────
  // Firebase  : ALREADY_EXISTS · ALREADY-EXISTS
  // PostgreSQL: 23505 (unique violation)
  // Generic   : CONFLICT · DUPLICATE_ENTRY · UNIQUE_VIOLATION · 409

  static final List<Pattern> _alreadyExistsPatterns = [
    'ALREADY_EXISTS',
    'ALREADY-EXISTS',
    'CONFLICT',
    'DUPLICATE_ENTRY',
    'DUPLICATE-ENTRY',
    'DUPLICATE_KEY',
    'UNIQUE_VIOLATION',
    'UNIQUE-VIOLATION',
    'DUPLICATE_RESOURCE',
    'RESOURCE_CONFLICT',
    '23505',
    '409',
    RegExp(r'already.*(exists|registered|taken)', caseSensitive: false),
    RegExp(r'duplicate.*(entry|key|value|record)', caseSensitive: false),
    RegExp(r'unique.*constraint', caseSensitive: false),
    RegExp(
      r'(resource|record|entity).*(already|conflict|duplicate)',
      caseSensitive: false,
    ),
  ];

  static bool isAlreadyExists(String message) =>
      _matches(_alreadyExistsPatterns, message);

  // ── Unavailable ───────────────────────────────────────────────────────
  // Firebase : UNAVAILABLE · SERVICE_UNAVAILABLE
  // Generic  : SERVER_DOWN · BACKEND_UNAVAILABLE · 503

  static final List<Pattern> _unavailablePatterns = [
    'UNAVAILABLE',
    'SERVICE_UNAVAILABLE',
    'SERVICE-UNAVAILABLE',
    'SERVER_UNAVAILABLE',
    'SERVER_DOWN',
    'BACKEND_UNAVAILABLE',
    '503',
    RegExp(r'service.*(unavailable|down|unreachable)', caseSensitive: false),
    RegExp(r'server.*(unavailable|down|not responding)', caseSensitive: false),
    RegExp(r'temporarily unavailable', caseSensitive: false),
  ];

  static bool isUnavailable(String message) =>
      _matches(_unavailablePatterns, message);

  // ── Storage: Object Not Found ─────────────────────────────────────────
  // Firebase Storage : STORAGE_OBJECT_NOT_FOUND · OBJECT-NOT-FOUND · object-not-found
  // Generic          : FILE_NOT_FOUND · BLOB_NOT_FOUND · ASSET_NOT_FOUND

  static final List<Pattern> _storageObjectNotFoundPatterns = [
    'STORAGE_OBJECT_NOT_FOUND',
    'STORAGE-OBJECT-NOT-FOUND',
    'OBJECT_NOT_FOUND',
    'OBJECT-NOT-FOUND',
    'object-not-found',
    'FILE_NOT_FOUND',
    'FILE-NOT-FOUND',
    'BLOB_NOT_FOUND',
    'ASSET_NOT_FOUND',
    'STORAGE_FILE_NOT_FOUND',
    RegExp(
      r'(file|object|blob|asset|storage).*(not found|does not exist|missing)',
      caseSensitive: false,
    ),
    RegExp(r'no such (object|file|blob)', caseSensitive: false),
  ];

  static bool isStorageObjectNotFound(String message) =>
      _matches(_storageObjectNotFoundPatterns, message);

  // ── Storage: Unauthorized ─────────────────────────────────────────────
  // Firebase Storage : STORAGE_UNAUTHORIZED · UNAUTHORIZED · unauthorized
  // Generic          : STORAGE_ACCESS_DENIED · STORAGE_FORBIDDEN

  static final List<Pattern> _storageUnauthorizedPatterns = [
    'STORAGE_UNAUTHORIZED',
    'STORAGE-UNAUTHORIZED',
    'STORAGE_ACCESS_DENIED',
    'STORAGE-ACCESS-DENIED',
    'UNAUTHORIZED',
    'UNAUTHORIZED_ACCESS',
    'unauthorized',
    'STORAGE_FORBIDDEN',
    RegExp(
      r'storage.*(unauthorized|forbidden|access denied)',
      caseSensitive: false,
    ),
    RegExp(
      r'(unauthorized|not authorized).*(storage|file|upload|download)',
      caseSensitive: false,
    ),
  ];

  static bool isStorageUnauthorized(String message) =>
      _matches(_storageUnauthorizedPatterns, message);

  // ── Storage: Quota Exceeded ───────────────────────────────────────────
  // Firebase Storage : STORAGE_QUOTA_EXCEEDED · QUOTA-EXCEEDED · quota-exceeded
  // Generic          : STORAGE_LIMIT_EXCEEDED · DISK_QUOTA_EXCEEDED · STORAGE_FULL

  static final List<Pattern> _storageQuotaExceededPatterns = [
    'STORAGE_QUOTA_EXCEEDED',
    'STORAGE-QUOTA-EXCEEDED',
    'QUOTA_EXCEEDED',
    'QUOTA-EXCEEDED',
    'quota-exceeded',
    'STORAGE_LIMIT_EXCEEDED',
    'DISK_QUOTA_EXCEEDED',
    'STORAGE_FULL',
    RegExp(
      r'(storage|disk).*(quota|limit).*(exceeded|full)',
      caseSensitive: false,
    ),
    RegExp(r'quota.*(exceeded|over|limit)', caseSensitive: false),
    RegExp(r'storage.*(full|capacity|out of space)', caseSensitive: false),
  ];

  static bool isStorageQuotaExceeded(String message) =>
      _matches(_storageQuotaExceededPatterns, message);

  // ── Storage: Retry Limit Exceeded ────────────────────────────────────
  // Firebase Storage : STORAGE_RETRY_LIMIT_EXCEEDED · RETRY-LIMIT-EXCEEDED · retry-limit-exceeded
  // Generic          : MAX_RETRIES_EXCEEDED · UPLOAD_RETRY_LIMIT

  static final List<Pattern> _storageRetryLimitExceededPatterns = [
    'STORAGE_RETRY_LIMIT_EXCEEDED',
    'STORAGE-RETRY-LIMIT-EXCEEDED',
    'RETRY_LIMIT_EXCEEDED',
    'RETRY-LIMIT-EXCEEDED',
    'retry-limit-exceeded',
    'MAX_RETRIES_EXCEEDED',
    'UPLOAD_RETRY_LIMIT',
    RegExp(r'retry.*(limit|exceeded|max)', caseSensitive: false),
    RegExp(
      r'(upload|download).*(failed|retry|attempt).*(limit|exceeded|max)',
      caseSensitive: false,
    ),
    RegExp(r'too many.*(retries|retry attempts)', caseSensitive: false),
  ];

  static bool isStorageRetryLimitExceeded(String message) =>
      _matches(_storageRetryLimitExceededPatterns, message);

  // ── Cloud Function: Not Found ─────────────────────────────────────────
  // Firebase Functions : FUNCTION_NOT_FOUND · functions/not-found
  // Generic            : ENDPOINT_NOT_FOUND · FUNCTION_MISSING

  static final List<Pattern> _functionNotFoundPatterns = [
    'FUNCTION_NOT_FOUND',
    'FUNCTION-NOT-FOUND',
    'functions/not-found',
    'ENDPOINT_NOT_FOUND',
    'ENDPOINT-NOT-FOUND',
    'FUNCTION_MISSING',
    'CLOUD_FUNCTION_NOT_FOUND',
    RegExp(
      r'function.*(not found|missing|does not exist)',
      caseSensitive: false,
    ),
    RegExp(
      r'endpoint.*(not found|missing|does not exist)',
      caseSensitive: false,
    ),
  ];

  static bool isFunctionNotFound(String message) =>
      _matches(_functionNotFoundPatterns, message);

  // ── Cloud Function: Internal ──────────────────────────────────────────
  // Firebase Functions : FUNCTION_INTERNAL · INTERNAL · functions/internal
  // Generic            : INTERNAL_SERVER_ERROR · SERVER_ERROR

  static final List<Pattern> _functionInternalPatterns = [
    'FUNCTION_INTERNAL',
    'FUNCTION-INTERNAL',
    'INTERNAL',
    'INTERNAL_ERROR',
    'INTERNAL-ERROR',
    'functions/internal',
    'INTERNAL_SERVER_ERROR',
    'CLOUD_FUNCTION_ERROR',
    RegExp(
      r'function.*(internal|error|failed|exception)',
      caseSensitive: false,
    ),
    RegExp(r'internal.*(error|server|function)', caseSensitive: false),
  ];

  static bool isFunctionInternal(String message) =>
      _matches(_functionInternalPatterns, message);

  // ── Unauthenticated ───────────────────────────────────────────────────
  // Firebase : UNAUTHENTICATED · TOKEN_REVOKED
  // Supabase : not_authenticated · invalid_jwt
  // Generic  : NOT_AUTHENTICATED · AUTH_REQUIRED · INVALID_TOKEN · INVALID_JWT

  static final List<Pattern> _unauthenticatedPatterns = [
    'UNAUTHENTICATED',
    'UNAUTHENTICATED_ERROR',
    'TOKEN_REVOKED',
    'TOKEN-REVOKED',
    'NOT_AUTHENTICATED',
    'NOT-AUTHENTICATED',
    'AUTH_REQUIRED',
    'AUTHENTICATION_REQUIRED',
    'INVALID_TOKEN',
    'INVALID-TOKEN',
    'INVALID_JWT',
    'JWT_INVALID',
    'not_authenticated',
    'invalid_jwt',
    'SESSION_NOT_FOUND',
    RegExp(r'token.*(revoked|invalid|not found)', caseSensitive: false),
    RegExp(r'(not|un).?authenticated', caseSensitive: false),
    RegExp(r'(auth|authentication).*(required|missing)', caseSensitive: false),
    RegExp(r'jwt.*(invalid|malformed|expired)', caseSensitive: false),
    RegExp(r'Firebase ID token has been revoked', caseSensitive: false),
  ];

  static bool isUnauthenticated(String message) =>
      _matches(_unauthenticatedPatterns, message);

  // ── Network Error ─────────────────────────────────────────────────────
  // Generic : NETWORK_ERROR · CONNECTION_ERROR · ECONNREFUSED · ETIMEDOUT · ENOTFOUND

  static final List<Pattern> _networkPatterns = [
    'NETWORK_ERROR',
    'NETWORK-ERROR',
    'CONNECTION_ERROR',
    'CONNECTION-ERROR',
    'NETWORK_FAILURE',
    'CONNECTION_FAILED',
    'CONNECTION_TIMEOUT',
    'ECONNREFUSED',
    'ETIMEDOUT',
    'ENOTFOUND',
    'ENETUNREACH',
    RegExp(r'network.*(error|failure|unavailable)', caseSensitive: false),
    RegExp(
      r'connection.*(error|failed|refused|timeout|reset)',
      caseSensitive: false,
    ),
    RegExp(r'(no|lost).*(internet|network|connection)', caseSensitive: false),
  ];

  static bool isNetworkError(String message) =>
      _matches(_networkPatterns, message);

  static final List<Pattern> _invalidArgumentPatterns = [
    'INVALID_ARGUMENT',
    'INVALID-ARGUMENT',
    'BAD_REQUEST',
    'BAD-REQUEST',
    RegExp(r'lacks a collection id', caseSensitive: false),
    RegExp(r'document parent name', caseSensitive: false),
    RegExp(r'invalid.*path', caseSensitive: false),
    RegExp(r'invalid.*argument', caseSensitive: false),
  ];

  static bool isInvalidArgument(String message) =>
      _matches(_invalidArgumentPatterns, message);
  // ── Main Mapper ───────────────────────────────────────────────────────

  static Failure fromBadResponseFailure(DioException e, [StackTrace? st]) {
    final String message = _extractErrorMessage(e.response?.data);

    if (isEmailAlreadyInUse(message)) {
      return EmailAlreadyInUseFailure(rawError: e, stackTrace: st);
    } else if (isWeakPassword(message)) {
      return WeakPasswordFailure(rawError: e, stackTrace: st);
    } else if (isInvalidCredential(message)) {
      return InvalidCredentialFailure(rawError: e, stackTrace: st);
    } else if (isRefreshTokenInvalid(message)) {
      return RefreshTokenInvalidFailure(rawError: e, stackTrace: st);
    } else if (isUserDisabled(message)) {
      return UserDisabledFailure(rawError: e, stackTrace: st);
    } else if (isUserNotFound(message)) {
      return UserNotFoundFailure(rawError: e, stackTrace: st);
    } else if (isTokenExpired(message)) {
      return TokenExpiredFailure(rawError: e, stackTrace: st);
    } else if (isTooManyRequests(message)) {
      return TooManyRequestsFailure(rawError: e, stackTrace: st);
    } else if (isOperationNotAllowed(message)) {
      return OperationNotAllowedFailure(rawError: e, stackTrace: st);
    } else if (isPermissionDenied(message)) {
      return InsufficientRoleFailure(rawError: e, stackTrace: st);
    } else if (isNotFound(message)) {
      return NotFoundFailure(rawError: e, stackTrace: st);
    } else if (isAlreadyExists(message)) {
      return ConflictFailure(rawError: e, stackTrace: st);
    } else if (isUnavailable(message)) {
      return ServiceUnavailableFailure(rawError: e, stackTrace: st);
    } else if (isStorageObjectNotFound(message)) {
      return StorageObjectNotFoundFailure(rawError: e, stackTrace: st);
    } else if (isStorageUnauthorized(message)) {
      return StorageUnauthorizedFailure(rawError: e, stackTrace: st);
    } else if (isStorageQuotaExceeded(message)) {
      return StorageQuotaExceededFailure(rawError: e, stackTrace: st);
    } else if (isStorageRetryLimitExceeded(message)) {
      return StorageRetryLimitExceededFailure(rawError: e, stackTrace: st);
    } else if (isFunctionNotFound(message)) {
      return FunctionNotFoundFailure(rawError: e, stackTrace: st);
    } else if (isFunctionInternal(message)) {
      return FunctionInternalFailure(rawError: e, stackTrace: st);
    } else if (isUnauthenticated(message)) {
      return UnauthenticatedFailure(rawError: e, stackTrace: st);
    } else if (isNetworkError(message)) {
      return NetworkFailure(rawError: e, stackTrace: st);
    } else if (isInvalidArgument(message)) {
      return InvalidArgumentFailure(rawError: e, stackTrace: st);
    } else {
      return BadRequestFailure(rawError: e, stackTrace: st);
    }
  }

  // ── Error Message Extractor ───────────────────────────────────────────

  static String _extractErrorMessage(dynamic data) {
    const String dummyCode = 'unknown error';

    if (data is! Map<String, dynamic>) return dummyCode;

    // Firebase:  { "error": { "code": 400, "message": "INVALID_LOGIN_CREDENTIALS" } }
    if (data.containsKey('error') && data['error'] is Map<String, dynamic>) {
      final errorMap = data['error'] as Map<String, dynamic>;
      final code = errorMap['code'];
      if (code != null && code == 400) {
        return errorMap['message']?.toString() ?? dummyCode;
      }
      return code?.toString() ?? dummyCode;
    }

    // Supabase:  { "statusCode": 400, "error": "invalid_credentials", "message": "..." }
    if (data.containsKey('statusCode') &&
        data.containsKey('error') &&
        data['error'] is String) {
      final code = data['statusCode'];
      if (code != null && code == 400) return data['error'] as String;
      return code?.toString() ?? dummyCode;
    }

    // Generic backend:  { "errorCode": 400, "status": "INVALID_LOGIN", "message": "..." }
    if (data.containsKey('errorCode') && data.containsKey('message')) {
      final code = data['errorCode'];
      if (code != null && code == 400) {
        return data['status']?.toString() ?? dummyCode;
      }
      return code?.toString() ?? dummyCode;
    }

    // Flat message:  { "message": "NOT_FOUND" }
    if (data.containsKey('message') && data['message'] is String) {
      return data['message'] as String;
    }

    // Flat code:  { "code": "PERMISSION_DENIED" }
    if (data.containsKey('code') && data['code'] is String) {
      return data['code'] as String;
    }

    return dummyCode;
  }
}
