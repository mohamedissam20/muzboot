import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';

enum SupabaseFailureContext {
  authentication,
  emailSignUp,
  phoneOtpRequest,
  emailPasswordSignIn,
  otpVerification,
  sessionRefresh,
  profile,
}

class SupabaseFailureMapper {
  static Failure mapFailure({
    required Failure failure,
    required SupabaseFailureContext context,
  }) {
    final dynamic rawError = failure.rawError;
    if (rawError is! DioException) return failure;

    final Response<dynamic>? response = rawError.response;
    final int? statusCode = response?.statusCode;
    final dynamic responseData = response?.data;
    final Map<String, dynamic>? errorData = responseData is Map<String, dynamic>
        ? responseData
        : null;
    final String errorCode = readErrorCode(errorData).toLowerCase();
    final StackTrace stackTrace = failure.stackTrace ?? StackTrace.current;

    if (statusCode == 429 ||
        errorCode.contains('rate_limit') ||
        errorCode.contains('too_many')) {
      return TooManyRequestsFailure(rawError: rawError, stackTrace: stackTrace);
    }

    if (context == SupabaseFailureContext.sessionRefresh &&
        (statusCode == 400 ||
            statusCode == 401 ||
            errorCode.contains('refresh_token') ||
            errorCode == 'invalid_grant')) {
      return RefreshTokenInvalidFailure(
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.otpVerification &&
        (errorCode.contains('otp') ||
            errorCode.contains('token_expired') ||
            errorCode.contains('invalid_token'))) {
      return InvalidOtpFailure(rawError: rawError, stackTrace: stackTrace);
    }

    if (errorCode == 'email_not_confirmed') {
      return EmailNotVerifiedFailure(
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (errorCode == 'phone_not_confirmed') {
      return PhoneNotVerifiedFailure(
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.emailSignUp &&
        errorCode == 'user_already_exists') {
      return EmailAlreadyInUseFailure(
        message: 'Could not complete signup. Try signing in or resetting your password.',
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.phoneOtpRequest &&
        (errorCode == 'user_already_exists' ||
            errorCode == 'phone_exists' ||
            errorCode == 'phone_already_exists')) {
      return AuthFailure(
        message: 'Could not send a code. If you already have an account, switch to sign in.',
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.emailPasswordSignIn &&
        (errorCode == 'invalid_credentials' ||
            errorCode == 'invalid_grant' ||
            statusCode == 400 ||
            statusCode == 401)) {
      return InvalidCredentialFailure(
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.profile && statusCode == 401) {
      return SessionExpiredFailure(rawError: rawError, stackTrace: stackTrace);
    }

    if (errorCode == 'weak_password') {
      return WeakPasswordFailure(rawError: rawError, stackTrace: stackTrace);
    }

    return failure;
  }

  static String readErrorCode(Map<String, dynamic>? errorData) {
    final dynamic errorCode = errorData?['error_code'];
    if (errorCode is String) return errorCode;
    final dynamic code = errorData?['code'];
    if (code is String) return code;
    final dynamic error = errorData?['error'];
    if (error is String) return error;
    return '';
  }
}
