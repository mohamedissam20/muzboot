import 'dart:io';

import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';

// DiskFullFailure (FileSystemFailure subclass) is used for HTTP 507 mapping.
import 'format_failure_mapper.dart';

// ──── Auth Failures ────────────────────────────────────────────────────────────

class AuthFailure extends AppError {
  const AuthFailure({
    required super.message,
    required super.type,
    super.code,
    required super.raw,
    required super.stackTrace,
    required super.errorCategory,
  });
}

class UnauthenticatedFailure extends AuthFailure {
  const UnauthenticatedFailure({
    super.message = 'You must be logged in to continue',
    super.type = 'UNAUTHENTICATED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class SessionExpiredFailure extends AuthFailure {
  const SessionExpiredFailure({
    super.message = 'Session expired - please log in again',
    super.type = 'SESSION_EXPIRED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class TokenExpiredFailure extends AuthFailure {
  const TokenExpiredFailure({
    super.message = 'Access token expired',
    super.type = 'TOKEN_EXPIRED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class RefreshTokenInvalidFailure extends AuthFailure {
  const RefreshTokenInvalidFailure({
    super.message = 'Login session is no longer valid',
    super.type = 'REFRESH_TOKEN_INVALID',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure({
    super.message = 'Invalid username or password',
    super.type = 'INVALID_CREDENTIALS',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class AccountDisabledFailure extends AuthFailure {
  const AccountDisabledFailure({
    super.message = 'This account has been disabled',
    super.type = 'ACCOUNT_DISABLED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class AccountLockedFailure extends AuthFailure {
  const AccountLockedFailure({
    super.message = 'Account locked - try again later',
    super.type = 'ACCOUNT_LOCKED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class EmailNotVerifiedFailure extends AuthFailure {
  const EmailNotVerifiedFailure({
    super.message = 'Please verify your email address first',
    super.type = 'EMAIL_NOT_VERIFIED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class PhoneNotVerifiedFailure extends AuthFailure {
  const PhoneNotVerifiedFailure({
    super.message = 'Please verify your phone number first',
    super.type = 'PHONE_NOT_VERIFIED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class TwoFactorRequiredFailure extends AuthFailure {
  const TwoFactorRequiredFailure({
    super.message = 'Two-factor authentication required',
    super.type = 'TWO_FACTOR_REQUIRED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class InvalidOtpFailure extends AuthFailure {
  const InvalidOtpFailure({
    super.message = 'Invalid or expired verification code',
    super.type = 'INVALID_OTP',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class BiometricAuthFailure extends AuthFailure {
  const BiometricAuthFailure({
    super.message = 'Biometric authentication failed',
    super.type = 'BIOMETRIC_AUTH_FAILED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class BiometricNotAvailableFailure extends AuthFailure {
  const BiometricNotAvailableFailure({
    super.message = 'Biometric authentication is not available',
    super.type = 'BIOMETRIC_NOT_AVAILABLE',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class SocialAuthFailure extends AuthFailure {
  final String? provider;

  const SocialAuthFailure({
    this.provider,
    super.message = 'Social sign-in failed',
    super.type = 'SOCIAL_AUTH_FAILED',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });

  @override
  List<Object?> get props => <Object?>[...super.props, provider];
}

class InsufficientRoleFailure extends AuthFailure {
  const InsufficientRoleFailure({
    super.message = 'You do not have permission to perform this action',
    super.type = 'INSUFFICIENT_ROLE',
    required super.raw,
    required super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

// ──── Network Failures ────────────────────────────────────────────────────────────

class NetworkFailure extends AppError {
  const NetworkFailure({
    super.message = 'Network error',
    super.type = 'NETWORK_ERROR',
    super.code,
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class ConnectivityFailure extends NetworkFailure {
  const ConnectivityFailure({
    super.message = 'Connectivity error',
    super.type = 'CONNECTIVITY_ERROR',
    super.code,
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class NoInternetConnectionFailure extends ConnectivityFailure {
  const NoInternetConnectionFailure({
    super.message = 'No internet connection',
    super.type = 'NO_INTERNET',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class WifiOnlyRestrictionFailure extends ConnectivityFailure {
  const WifiOnlyRestrictionFailure({
    super.message = 'This operation requires a Wi-Fi connection',
    super.type = 'WIFI_ONLY',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class VpnRequiredFailure extends ConnectivityFailure {
  const VpnRequiredFailure({
    super.message = 'A VPN connection is required',
    super.type = 'VPN_REQUIRED',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class ProxyFailure extends ConnectivityFailure {
  const ProxyFailure({
    super.message = 'Proxy server error',
    super.type = 'PROXY_ERROR',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class SslHandshakeFailure extends ConnectivityFailure {
  const SslHandshakeFailure({
    super.message = 'SSL handshake failed',
    super.type = 'SSL_HANDSHAKE',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class DnsResolutionFailure extends ConnectivityFailure {
  const DnsResolutionFailure({
    super.message = 'DNS resolution failed',
    super.type = 'DNS_RESOLUTION',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class ConnectionRefusedFailure extends ConnectivityFailure {
  const ConnectionRefusedFailure({
    super.message = 'Connection refused by server',
    super.type = 'CONNECTION_REFUSED',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class NetworkUnavailableFailure extends ConnectivityFailure {
  const NetworkUnavailableFailure({
    super.message = 'Network is unavailable',
    super.type = 'NETWORK_UNAVAILABLE',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class ConnectionTimeoutFailure extends NetworkFailure {
  const ConnectionTimeoutFailure({
    super.message = 'Connection timed out',
    super.type = 'CONNECTION_TIMEOUT',
    super.code = 408,
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class BadCertificateFailure extends SslHandshakeFailure {
  const BadCertificateFailure({
    super.message = 'Invalid SSL certificate',
    super.type = 'BAD_CERTIFICATE',
    super.raw,
    super.stackTrace,
  });
}

class CancelledRequestFailure extends NetworkFailure {
  const CancelledRequestFailure({
    super.message = 'Request was cancelled',
    super.type = 'REQUEST_CANCELLED',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class BadRequestFailure extends NetworkFailure {
  const BadRequestFailure({
    super.message = 'Bad request',
    super.type = 'BAD_REQUEST',
    super.code = 400,
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class UnauthorizedFailure extends NetworkFailure {
  const UnauthorizedFailure({
    super.message = 'Unauthorized - please log in',
    super.type = 'UNAUTHORIZED',
    super.code = 401,
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class ForbiddenFailure extends NetworkFailure {
  const ForbiddenFailure({
    super.message = 'Access forbidden',
    super.type = 'FORBIDDEN',
    super.code = 403,
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class NotFoundFailure extends NetworkFailure {
  const NotFoundFailure({
    super.message = 'Resource not found',
    super.type = 'NOT_FOUND',
    super.code = 404,
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class ConflictFailure extends NetworkFailure {
  const ConflictFailure({
    super.message = 'Resource already exists',
    super.type = 'CONFLICT',
    super.code = 409,
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class PayloadTooLargeFailure extends NetworkFailure {
  const PayloadTooLargeFailure({
    super.message = 'Payload too large',
    super.type = 'PAYLOAD_TOO_LARGE',
    super.code = 413,
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class UnsupportedMediaTypeFailure extends NetworkFailure {
  const UnsupportedMediaTypeFailure({
    super.message = 'Unsupported media type',
    super.type = 'UNSUPPORTED_MEDIA_TYPE',
    super.code = 415,
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class TooManyRequestsFailure extends NetworkFailure {
  const TooManyRequestsFailure({
    super.message = 'Too many requests - please try again later',
    super.type = 'TOO_MANY_REQUESTS',
    super.code = 429,
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class ServerFailure extends NetworkFailure {
  const ServerFailure({
    super.message = 'Server error',
    super.type = 'SERVER_ERROR',
    super.code = 500,
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.system,
  });
}

class ServiceUnavailableFailure extends ServerFailure {
  const ServiceUnavailableFailure({
    super.message = 'Service temporarily unavailable',
    super.type = 'SERVICE_UNAVAILABLE',
    super.code = 503,
    super.raw,
    super.stackTrace,
  });
}

class RedirectFailure extends NetworkFailure {
  const RedirectFailure({
    super.message = 'Too many redirects',
    super.type = 'REDIRECT_LOOP',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class InvalidResponseFailure extends NetworkFailure {
  const InvalidResponseFailure({
    super.message = 'Invalid server response',
    super.type = 'INVALID_RESPONSE',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class ServiceBlockedFailure extends NetworkFailure {
  const ServiceBlockedFailure({
    super.message = 'Service blocked by provider',
    super.type = 'SERVICE_BLOCKED',
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class UnprocessableEntityFailure extends NetworkFailure {
  const UnprocessableEntityFailure({
    super.message = 'Unprocessable content',
    super.type = 'UNPROCESSABLE_ENTITY',
    super.code = 422,
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.programming,
  });
}

class DioFailure extends NetworkFailure {
  const DioFailure({
    super.message = 'Network request failed',
    super.type = 'DIO_FAILURE',
    super.code,
    super.raw,
    super.stackTrace,
    super.errorCategory = ErrorCategory.network,
  });
}

class NetworkFailureMapper {
  const NetworkFailureMapper._();

  /// Maps DioException to appropriate network failure
  static AppError fromDioException(DioException e, StackTrace? st) {
    switch (e.type) {
      case DioExceptionType.connectionError:
        if (e.error is SocketException) {
          return _fromSocketException(e.error as SocketException, st);
        }
        return NoInternetConnectionFailure(raw: e, stackTrace: st);

      case DioExceptionType.cancel:
        return CancelledRequestFailure(raw: e, stackTrace: st);

      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionTimeout:
        return ConnectionTimeoutFailure(raw: e, stackTrace: st);

      case DioExceptionType.badCertificate:
        return BadCertificateFailure(raw: e, stackTrace: st);

      case DioExceptionType.badResponse:
        return _fromBadResponse(e, st);

      default:
        return DioFailure(
          message: e.message ?? 'Unexpected network error',
          raw: e,
          stackTrace: st,
        );
    }
  }

  /// Maps HTTP status codes and response data to network failures
  static AppError _fromBadResponse(DioException e, StackTrace? st) {
    final response = e.response;
    final status = response?.statusCode;
    final data = response?.data;

    // Check for gateway/proxy blocking (HTML response for API)
    if (data is String && data.contains('<html')) {
      return ServiceBlockedFailure(raw: e, stackTrace: st);
    }

    // Handle HTTP status codes
    switch (status) {
      case 400:
        return BadRequestFailure(raw: e, stackTrace: st);
      case 401:
        if (_containsAny(data?.toString().toLowerCase(), const <String>[
          'token',
          'expired',
          'session',
        ])) {
          return SessionExpiredFailure(raw: e, stackTrace: st);
        }
        return UnauthorizedFailure(raw: e, stackTrace: st);
      case 403:
        if (_containsAny(data?.toString().toLowerCase(), const <String>[
          'role',
          'permission',
          'not allowed',
        ])) {
          return InsufficientRoleFailure(raw: e, stackTrace: st);
        }
        return ForbiddenFailure(raw: e, stackTrace: st);
      case 404:
        return NotFoundFailure(raw: e, stackTrace: st);
      case 408:
        return ConnectionTimeoutFailure(
          message: 'Request timeout',
          raw: e,
          stackTrace: st,
        );
      case 409:
        return ConflictFailure(raw: e, stackTrace: st);
      case 413:
        return PayloadTooLargeFailure(raw: e, stackTrace: st);
      case 415:
        return UnsupportedMediaTypeFailure(raw: e, stackTrace: st);
      case 422:
        return UnprocessableEntityFailure(raw: e, stackTrace: st);
      case 423:
        return AccountLockedFailure(raw: e, stackTrace: st);
      case 429:
        return TooManyRequestsFailure(raw: e, stackTrace: st);
      case 499:
        return CancelledRequestFailure(raw: e, stackTrace: st);
      case 500:
        return ServerFailure(
          message: 'Internal server error',
          code: 500,
          raw: e,
          stackTrace: st,
        );
      case 502:
        return ServerFailure(
          message: 'Bad gateway',
          type: 'BAD_GATEWAY',
          code: 502,
          raw: e,
          stackTrace: st,
        );
      case 503:
        return ServiceUnavailableFailure(raw: e, stackTrace: st);
      case 504:
        return ServerFailure(
          message: 'Gateway timeout',
          type: 'GATEWAY_TIMEOUT',
          code: 504,
          raw: e,
          stackTrace: st,
        );
      case 507:
        return DiskFullFailure(raw: e, stackTrace: st);

      default:
        if (status != null && status >= 500) {
          return ServerFailure(
            message: 'Server error',
            code: status,
            raw: e,
            stackTrace: st,
          );
        }
        if (status != null) {
          return DioFailure(
            message: 'HTTP error $status',
            code: status,
            raw: e,
            stackTrace: st,
          );
        }
        return InvalidResponseFailure(raw: e, stackTrace: st);
    }
  }

  /// Maps SocketException to appropriate connectivity failure
  static AppError _fromSocketException(SocketException e, [StackTrace? st]) {
    final message = e.message.toLowerCase();
    final osErrorCode = e.osError?.errorCode;

    if (message.contains('failed host lookup') ||
        message.contains('getaddrinfo')) {
      return DnsResolutionFailure(message: e.message, raw: e, stackTrace: st);
    }

    if (osErrorCode == 111 ||
        osErrorCode == 61 ||
        message.contains('connection refused')) {
      return ConnectionRefusedFailure(
        message: e.message,
        raw: e,
        stackTrace: st,
      );
    }

    if (osErrorCode == 101 ||
        osErrorCode == 51 ||
        osErrorCode == 113 ||
        osErrorCode == 65 ||
        message.contains('network is unreachable') ||
        message.contains('no route to host')) {
      return NetworkUnavailableFailure(
        message: e.message,
        raw: e,
        stackTrace: st,
      );
    }

    return NoInternetConnectionFailure(
      message: e.message,
      raw: e,
      stackTrace: st,
    );
  }

  /// Helper to check if any needle is contained in source
  static bool _containsAny(String? source, List<String> needles) {
    if (source == null) return false;
    for (final needle in needles) {
      if (source.contains(needle)) return true;
    }
    return false;
  }
}
