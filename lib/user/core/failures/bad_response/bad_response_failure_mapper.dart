import 'package:dio/dio.dart';
import '../failure.dart';
import '../network_failures/network_failures.dart';
import 'bad_response_failures.dart';

class BadResponseFailureMapper {
  const BadResponseFailureMapper._();

  static const Set<String> _emailExistsErrors = {'EMAIL_EXISTS', 'EMAIL-ALREADY-IN-USE'};
  static const Set<String> _weakPasswordErrors = {'WEAK_PASSWORD'};
  static const Set<String> _invalidCredentialErrors = {'INVALID_LOGIN_CREDENTIALS', 'INVALID-CREDENTIAL'};
  static const Set<String> _userDisabledErrors = {'USER_DISABLED', 'USER-DISABLED'};
  static const Set<String> _userNotFoundErrors = {'EMAIL_NOT_FOUND', 'USER-NOT-FOUND', 'USER_NOT_FOUND'};
  static const Set<String> _tokenExpiredErrors = {'TOKEN_EXPIRED', 'ID-TOKEN-EXPIRED'};
  static const Set<String> _tooManyRequestsErrors = {'TOO_MANY_ATTEMPTS_TRY_LATER', 'TOO-MANY-REQUESTS'};
  static const Set<String> _operationNotAllowedErrors = {'OPERATION_NOT_ALLOWED', 'OPERATION-NOT-ALLOWED'};
  static const Set<String> _permissionDeniedErrors = {'PERMISSION_DENIED', 'PERMISSION-DENIED'};
  static final List<Pattern> _notFoundPatterns = ['NOT_FOUND', 'NOT-FOUND', RegExp(r'^Document ".*" not found\.$')];

  static bool isNotFound(String message) {
    return _notFoundPatterns.any((pattern) => pattern is String ? pattern == message : (pattern as RegExp).hasMatch(message));
  }

  static const Set<String> _alreadyExistsErrors = {'ALREADY_EXISTS', 'ALREADY-EXISTS'};
  static const Set<String> _unavailableErrors = {'UNAVAILABLE'};
  static const Set<String> _storageObjectNotFoundErrors = {'STORAGE_OBJECT_NOT_FOUND', 'OBJECT-NOT-FOUND'};
  static const Set<String> _storageUnauthorizedErrors = {'STORAGE_UNAUTHORIZED', 'UNAUTHORIZED'};
  static const Set<String> _storageQuotaExceededErrors = {'STORAGE_QUOTA_EXCEEDED', 'QUOTA-EXCEEDED'};
  static const Set<String> _storageRetryLimitExceededErrors = {'STORAGE_RETRY_LIMIT_EXCEEDED', 'RETRY-LIMIT-EXCEEDED'};
  static const Set<String> _functionNotFoundErrors = {'FUNCTION_NOT_FOUND'};
  static const Set<String> _functionInternalErrors = {'FUNCTION_INTERNAL'};
  static const Set<String> _unauthenticatedErrors = {'UNAUTHENTICATED', 'UNAUTHENTICATED_ERROR', 'TOKEN_REVOKED'};
  static const Set<String> _networkErrors = {'NETWORK_ERROR', 'NETWORK-ERROR', 'CONNECTION_ERROR'};

  static Failure fromBadResponseFailure(DioException e, [StackTrace? st]) {
    final String message = _extractErrorMessage(e.response?.data);

    if (_emailExistsErrors.contains(message)) {
      return EmailAlreadyInUseFailure(rawError: e, stackTrace: st);
    } else if (_weakPasswordErrors.contains(message)) {
      return WeakPasswordFailure(rawError: e, stackTrace: st);
    } else if (_invalidCredentialErrors.contains(message)) {
      return InvalidCredentialFailure(rawError: e, stackTrace: st);
    } else if (_userDisabledErrors.contains(message)) {
      return UserDisabledFailure(rawError: e, stackTrace: st);
    } else if (_userNotFoundErrors.contains(message)) {
      return UserNotFoundFailure(rawError: e, stackTrace: st);
    } else if (_tokenExpiredErrors.contains(message)) {
      return TokenExpiredFailure(rawError: e, stackTrace: st);
    } else if (_tooManyRequestsErrors.contains(message)) {
      return TooManyRequestsFailure(rawError: e, stackTrace: st);
    } else if (_operationNotAllowedErrors.contains(message)) {
      return OperationNotAllowedFailure(rawError: e, stackTrace: st);
    } else if (_permissionDeniedErrors.contains(message)) {
      return InsufficientRoleFailure(rawError: e, stackTrace: st);
    } else if (isNotFound(message)) {
      return NotFoundFailure(rawError: e, stackTrace: st);
    } else if (_alreadyExistsErrors.contains(message)) {
      return ConflictFailure(rawError: e, stackTrace: st);
    } else if (_unavailableErrors.contains(message)) {
      return ServiceUnavailableFailure(rawError: e, stackTrace: st);
    } else if (_storageObjectNotFoundErrors.contains(message)) {
      return StorageObjectNotFoundFailure(rawError: e, stackTrace: st);
    } else if (_storageUnauthorizedErrors.contains(message)) {
      return StorageUnauthorizedFailure(rawError: e, stackTrace: st);
    } else if (_storageQuotaExceededErrors.contains(message)) {
      return StorageQuotaExceededFailure(rawError: e, stackTrace: st);
    } else if (_storageRetryLimitExceededErrors.contains(message)) {
      return StorageRetryLimitExceededFailure(rawError: e, stackTrace: st);
    } else if (_functionNotFoundErrors.contains(message)) {
      return FunctionNotFoundFailure(rawError: e, stackTrace: st);
    } else if (_functionInternalErrors.contains(message)) {
      return FunctionInternalFailure(rawError: e, stackTrace: st);
    } else if (_unauthenticatedErrors.contains(message)) {
      return UnauthenticatedFailure(rawError: e, stackTrace: st);
    } else if (_networkErrors.contains(message)) {
      return NetworkFailure(rawError: e, stackTrace: st);
    } else {
      return BadRequestFailure(rawError: e, stackTrace: st);
    }
  }

  static String _extractErrorMessage(dynamic data) {
    final String dummyCode = 'unknown error';

    // Firebase error format
    // {
    //    "error": {
    //        "code": 400,
    //        "message": "INVALID_LOGIN_CREDENTIALS",
    //        "errors": [{message: INVALID_LOGIN_CREDENTIALS, domain: global, reason: invalid}]
    //    }
    // }
    if (data is Map<String, dynamic>) {
      if (data.containsKey('error') && data['error'] is Map<String, dynamic>) {
        final code = data['error']['code'];
        if (code != null && code == 400) {
          return data['error']['message']?.toString() ?? dummyCode;
        } else {
          return code?.toString() ?? dummyCode;
        }
      } else {
        return dummyCode;
      }
    }
    // Supabase error format
    // {
    //   "statusCode": 400,
    //   "error": "invalid_login_credentials",
    //   "message": "Object not found"
    // }
    else if (data.containsKey('statusCode') && data.containsKey('error') && data.containsKey('message') && data['error'] is String) {
      final code = data['statusCode'];
      if (code != null && code == 400) {
        return data['error'];
      } else {
        return code.toString();
      }
    } else {
      // Backend error format
      // {
      //   "errorCode": 400,
      //   "status": "INVALID LOGIN CREDENTIALS"
      //   "message": "Object not found"
      // }
      if (data.containsKey('errorCode') && data.containsKey('message')) {
        final code = data['errorCode'];
        if (code != null && code == 400) {
          return data['status'];
        } else {
          return code.toString();
        }
      } else {
        return dummyCode;
      }
    }
  }
}
