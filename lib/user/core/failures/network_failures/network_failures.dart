import '../failure.dart';

// DiskFullFailure (FileSystemFailure subclass) is used for HTTP 507 mapping.

// ──── Auth Failures ────────────────────────────────────────────────────────────

class AuthFailure extends Failure {
  const AuthFailure({
    required super.message,
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class UnauthenticatedFailure extends AuthFailure {
  const UnauthenticatedFailure({
    super.message = 'You must be logged in to continue',
    required super.rawError,
    required super.stackTrace,
  });
}

class SessionExpiredFailure extends AuthFailure {
  const SessionExpiredFailure({
    super.message = 'Session expired - please log in again',
    required super.rawError,
    required super.stackTrace,
  });
}

class TokenExpiredFailure extends AuthFailure {
  const TokenExpiredFailure({
    super.message = 'Access token expired',
    required super.rawError,
    required super.stackTrace,
  });
}

class RefreshTokenInvalidFailure extends AuthFailure {
  const RefreshTokenInvalidFailure({
    super.message = 'Login session is no longer valid',
    required super.rawError,
    required super.stackTrace,
  });
}

class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure({
    super.message = 'Invalid username or password',
    required super.rawError,
    required super.stackTrace,
  });
}

class AccountDisabledFailure extends AuthFailure {
  const AccountDisabledFailure({
    super.message = 'This account has been disabled',
    required super.rawError,
    required super.stackTrace,
  });
}

class AccountLockedFailure extends AuthFailure {
  const AccountLockedFailure({
    super.message = 'Account locked - try again later',
    required super.rawError,
    required super.stackTrace,
  });
}

class EmailNotVerifiedFailure extends AuthFailure {
  const EmailNotVerifiedFailure({
    super.message = 'Please verify your email address first',
    required super.rawError,
    required super.stackTrace,
  });
}

class PhoneNotVerifiedFailure extends AuthFailure {
  const PhoneNotVerifiedFailure({
    super.message = 'Please verify your phone number first',
    required super.rawError,
    required super.stackTrace,
  });
}

class TwoFactorRequiredFailure extends AuthFailure {
  const TwoFactorRequiredFailure({
    super.message = 'Two-factor authentication required',
    required super.rawError,
    required super.stackTrace,
  });
}

class InvalidOtpFailure extends AuthFailure {
  const InvalidOtpFailure({
    super.message = 'Invalid or expired verification code',
    required super.rawError,
    required super.stackTrace,
  });
}

class BiometricAuthFailure extends AuthFailure {
  const BiometricAuthFailure({
    super.message = 'Biometric authentication failed',
    required super.rawError,
    required super.stackTrace,
  });
}

class BiometricNotAvailableFailure extends AuthFailure {
  const BiometricNotAvailableFailure({
    super.message = 'Biometric authentication is not available',
    required super.rawError,
    required super.stackTrace,
  });
}

class SocialAuthFailure extends AuthFailure {
  final String? provider;

  const SocialAuthFailure({
    this.provider,
    super.message = 'Social sign-in failed',
    required super.rawError,
    required super.stackTrace,
  });

  @override
  List<Object?> get props => <Object?>[...super.props, provider];
}

class InsufficientRoleFailure extends AuthFailure {
  const InsufficientRoleFailure({
    super.message = 'You do not have permission to perform this action',
    required super.rawError,
    required super.stackTrace,
  });
}

// ──── Network Failures ────────────────────────────────────────────────────────────

class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'Network error',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class ConnectivityFailure extends NetworkFailure {
  const ConnectivityFailure({
    super.message = 'Connectivity error',
    required super.rawError,
    required super.stackTrace,
  });
}

class NoInternetConnectionFailure extends ConnectivityFailure {
  const NoInternetConnectionFailure({
    super.message = 'No internet connection',
    required super.rawError,
    required super.stackTrace,
  });
}

class WifiOnlyRestrictionFailure extends ConnectivityFailure {
  const WifiOnlyRestrictionFailure({
    super.message = 'This operation requires a Wi-Fi connection',
    required super.rawError,
    required super.stackTrace,
  });
}

class VpnRequiredFailure extends ConnectivityFailure {
  const VpnRequiredFailure({
    super.message = 'A VPN connection is required',
    required super.rawError,
    required super.stackTrace,
  });
}

class ProxyFailure extends ConnectivityFailure {
  const ProxyFailure({
    super.message = 'Proxy server error',
    required super.rawError,
    required super.stackTrace,
  });
}

class SslHandshakeFailure extends ConnectivityFailure {
  const SslHandshakeFailure({
    super.message = 'SSL handshake failed',
    required super.rawError,
    required super.stackTrace,
  });
}

class DnsResolutionFailure extends ConnectivityFailure {
  const DnsResolutionFailure({
    super.message = 'DNS resolution failed',
    required super.rawError,
    required super.stackTrace,
  });
}

class ConnectionRefusedFailure extends ConnectivityFailure {
  const ConnectionRefusedFailure({
    super.message = 'Connection refused by server',
    required super.rawError,
    required super.stackTrace,
  });
}

class NetworkUnavailableFailure extends ConnectivityFailure {
  const NetworkUnavailableFailure({
    super.message = 'Network is unavailable',
    required super.rawError,
    required super.stackTrace,
  });
}

class ConnectionTimeoutFailure extends NetworkFailure {
  const ConnectionTimeoutFailure({
    super.message = 'Connection timed out',
    super.code = "408",
    required super.rawError,
    required super.stackTrace,
  });
}

class BadCertificateFailure extends SslHandshakeFailure {
  const BadCertificateFailure({
    super.message = 'Invalid SSL certificate',
    required super.rawError,
    required super.stackTrace,
  });
}

class CancelledRequestFailure extends NetworkFailure {
  const CancelledRequestFailure({
    super.message = 'Request was cancelled',
    required super.rawError,
    required super.stackTrace,
  });
}

class BadRequestFailure extends NetworkFailure {
  const BadRequestFailure({
    super.message = 'Bad request',
    super.code = '400',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnauthorizedFailure extends NetworkFailure {
  const UnauthorizedFailure({
    super.message = 'Unauthorized - please log in',
    super.code = '401',
    required super.rawError,
    required super.stackTrace,
  });
}

class ForbiddenFailure extends NetworkFailure {
  const ForbiddenFailure({
    super.message = 'Access forbidden',
    super.code = '403',
    required super.rawError,
    required super.stackTrace,
  });
}

class NotFoundFailure extends NetworkFailure {
  const NotFoundFailure({
    super.message = 'Resource not found',
    super.code = '404',
    required super.rawError,
    required super.stackTrace,
  });
}



class ConflictFailure extends NetworkFailure {
  const ConflictFailure({
    super.message = 'Resource already exists',
    super.code = '409',
    required super.rawError,
    required super.stackTrace,
  });
}

class PayloadTooLargeFailure extends NetworkFailure {
  const PayloadTooLargeFailure({
    super.message = 'Payload too large',
    super.code = '413',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnsupportedMediaTypeFailure extends NetworkFailure {
  const UnsupportedMediaTypeFailure({
    super.message = 'Unsupported media type',
    super.code = '415',
    required super.rawError,
    required super.stackTrace,
  });
}

class ServerFailure extends NetworkFailure {
  const ServerFailure({
    super.message = 'Server error',
    super.code = '500',
    required super.rawError,
    required super.stackTrace,
  });
}

class ServiceUnavailableFailure extends ServerFailure {
  const ServiceUnavailableFailure({
    super.message = 'Service temporarily unavailable',
    super.code = '503',
    required super.rawError,
    required super.stackTrace,
  });
}

class RedirectFailure extends NetworkFailure {
  const RedirectFailure({
    super.message = 'Too many redirects',
    required super.rawError,
    required super.stackTrace,
  });
}

class InvalidResponseFailure extends NetworkFailure {
  const InvalidResponseFailure({
    super.message = 'Invalid server response',
    required super.rawError,
    required super.stackTrace,
  });
}

class ServiceBlockedFailure extends NetworkFailure {
  const ServiceBlockedFailure({
    super.message = 'Service blocked by provider',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnprocessableEntityFailure extends NetworkFailure {
  const UnprocessableEntityFailure({
    super.message = 'Unprocessable content',
    super.code = '422',
    required super.rawError,
    required super.stackTrace,
  });
}

class TooManyRequestsFailure extends NetworkFailure {
  const TooManyRequestsFailure({
    super.message = 'Too many attempts - try again later',
    required super.rawError,
    required super.stackTrace
  });
}

class DioFailure extends NetworkFailure {
  const DioFailure({
    super.message = 'Network request failed',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}
