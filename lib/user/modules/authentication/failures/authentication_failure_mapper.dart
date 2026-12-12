import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/bad_response/from_bad_response.dart';

import 'authentication_failures.dart';
import 'authorization_failures.dart';

class AuthenticationFailureMapper {
  static Failure fromFailure(Failure failure) {
    if (failure is AuthFailure || failure is AuthorizationFailure) {
      return failure;
    }

    final Object? rawError = failure.rawError;
    final DioException? dioException = rawError is DioException
        ? rawError
        : null;
    final Response<dynamic>? response = dioException?.response;
    final int? statusCode = response?.statusCode;

    final Object? responseData = response?.data;
    final String? responseCode =
        FromBadResponse.codeFromData(responseData) ?? failure.code;
    final String? responseMessage = FromBadResponse.messageFromData(
      responseData,
    );
    final Object mappedRawError = rawError ?? failure;
    final StackTrace mappedStackTrace =
        failure.stackTrace ?? StackTrace.current;
    final Failure? applicationFailure = failureFromApplicationCode(
      responseCode: responseCode,
      responseMessage: responseMessage,
      rawError: mappedRawError,
      stackTrace: mappedStackTrace,
    );

    if (applicationFailure != null) return applicationFailure;

    if (statusCode == null) return failure;

    final String failureCode = responseCode ?? statusCode.toString();
    final String message = responseMessage ?? failure.message;

    switch (statusCode) {
      case 401:
        return UnauthorizedFailure(
          message: message,
          code: failureCode,
          rawError: mappedRawError,
          stackTrace: mappedStackTrace,
        );
      case 403:
        return ForbiddenFailure(
          message: message,
          code: failureCode,
          rawError: mappedRawError,
          stackTrace: mappedStackTrace,
        );
      case 407:
        return ProxyAuthenticationRequiredFailure(
          message: message,
          code: failureCode,
          rawError: mappedRawError,
          stackTrace: mappedStackTrace,
        );
      case 511:
        return NetworkAuthenticationRequiredFailure(
          message: message,
          code: failureCode,
          rawError: mappedRawError,
          stackTrace: mappedStackTrace,
        );
      case 429:
        return AuthenticationRateLimitFailure(
          message: message,
          code: failureCode,
          rawError: mappedRawError,
          stackTrace: mappedStackTrace,
        );
      default:
        if (statusCode >= 400 && statusCode < 500) {
          return AuthenticationRequestFailure(
            message: message,
            code: failureCode,
            rawError: mappedRawError,
            stackTrace: mappedStackTrace,
          );
        }
        return failure;
    }
  }

  static Failure? failureFromApplicationCode({
    required String? responseCode,
    required String? responseMessage,
    required Object rawError,
    required StackTrace stackTrace,
  }) {
    if (responseCode == null) return null;

    final String normalizedCode = responseCode
        .trim()
        .toLowerCase()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');
    switch (normalizedCode) {
      case 'email_already_in_use':
      case 'email_exists':
      case 'user_already_exists':
        return EmailAlreadyInUseFailure(
          message: responseMessage ?? 'This email is already registered',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'weak_password':
        return WeakPasswordFailure(
          message:
              responseMessage ??
              'Password is too weak. Please choose a stronger one.',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'invalid_credential':
      case 'invalid_credentials':
        return InvalidCredentialFailure(
          message: responseMessage ?? 'Incorrect email or password',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'refresh_token_invalid':
      case 'refresh_token_not_found':
      case 'refresh_token_already_used':
        return RefreshTokenInvalidFailure(
          message: responseMessage ?? 'Login session is no longer valid',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'user_disabled':
      case 'account_disabled':
        return UserDisabledFailure(
          message:
              responseMessage ?? 'This account is disabled and cannot be used',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'user_not_found':
        return UserNotFoundFailure(
          message: responseMessage ?? 'No account was found for this user',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'token_expired':
        return TokenExpiredFailure(
          message: responseMessage ?? 'Access token expired',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'session_expired':
        return SessionExpiredFailure(
          message: responseMessage ?? 'Session expired - please log in again',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'unauthenticated':
      case 'not_authenticated':
        return UnauthenticatedFailure(
          message: responseMessage ?? 'You must be logged in to continue',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'operation_not_allowed':
        return OperationNotAllowedFailure(
          message:
              responseMessage ?? 'This action is not allowed for this account',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'account_locked':
        return AccountLockedFailure(
          message: responseMessage ?? 'Account locked - try again later',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'email_not_verified':
      case 'email_not_confirmed':
        return EmailNotVerifiedFailure(
          message: responseMessage ?? 'Please verify your email address first',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'phone_not_verified':
        return PhoneNotVerifiedFailure(
          message: responseMessage ?? 'Please verify your phone number first',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'two_factor_required':
      case 'mfa_required':
        return TwoFactorRequiredFailure(
          message: responseMessage ?? 'Two-factor authentication required',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'invalid_otp':
      case 'otp_expired':
        return InvalidOtpFailure(
          message: responseMessage ?? 'Invalid or expired verification code',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'insufficient_role':
        return InsufficientRoleFailure(
          message:
              responseMessage ??
              'You do not have permission to perform this action',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'access_denied':
        return AccessDeniedFailure(
          message: responseMessage ?? 'You do not have access to this resource',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'forbidden':
        return ForbiddenFailure(
          message: responseMessage ?? 'Access to this resource is forbidden',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'rate_limit_exceeded':
      case 'too_many_requests':
        return AuthenticationRateLimitFailure(
          message:
              responseMessage ??
              'Too many authentication requests. Try again later',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'proxy_authentication_required':
        return ProxyAuthenticationRequiredFailure(
          message: responseMessage ?? 'Proxy authentication is required',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'network_authentication_required':
        return NetworkAuthenticationRequiredFailure(
          message:
              responseMessage ??
              'Authentication is required to access this network',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'not_found':
        return UserNotFoundFailure(
          message: responseMessage ?? 'No account was found for this user',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      default:
        return null;
    }
  }
}
