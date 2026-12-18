import 'package:shopping/user/core/failures/failure.dart';

abstract class AuthFailure extends Failure {
  const AuthFailure({
    required super.message,
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class EmailAlreadyInUseFailure extends AuthFailure {
  const EmailAlreadyInUseFailure({
    super.message = 'This email is already registered',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class WeakPasswordFailure extends AuthFailure {
  const WeakPasswordFailure({
    super.message = 'Choose a longer, stronger password that follows the required character rules.',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class SamePasswordFailure extends AuthFailure {
  const SamePasswordFailure({
    super.message =
        'Choose a new password that is different from your current password.',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class InvalidCredentialFailure extends AuthFailure {
  const InvalidCredentialFailure({
    super.message = 'Incorrect email or password',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class AuthenticationRequestFailure extends AuthFailure {
  const AuthenticationRequestFailure({
    super.message = 'The server could not complete this authentication request. Check your information and try again.',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class AuthenticationRateLimitFailure extends AuthFailure {
  const AuthenticationRateLimitFailure({
    super.message =
        'Too many authentication attempts. Wait a few minutes, then try again.',
    super.code = '429',
    required super.rawError,
    required super.stackTrace,
  });
}

class UserDisabledFailure extends AuthFailure {
  const UserDisabledFailure({
    super.message = 'This account is disabled and cannot be used',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class UserNotFoundFailure extends AuthFailure {
  const UserNotFoundFailure({
    super.message = 'No account was found for this user',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class OperationNotAllowedFailure extends AuthFailure {
  const OperationNotAllowedFailure({
    super.message = 'This action is not allowed for this account',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class UnauthenticatedFailure extends AuthFailure {
  const UnauthenticatedFailure({
    super.message = 'You must be logged in to continue',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class UnauthorizedFailure extends AuthFailure {
  const UnauthorizedFailure({
    super.message = 'Authentication is required to access this resource',
    super.code = '401',
    required super.rawError,
    required super.stackTrace,
  });
}

class SessionExpiredFailure extends AuthFailure {
  const SessionExpiredFailure({
    super.message = 'Session expired - please log in again',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class TokenExpiredFailure extends AuthFailure {
  const TokenExpiredFailure({
    super.message = 'Access token expired',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class RefreshTokenInvalidFailure extends AuthFailure {
  const RefreshTokenInvalidFailure({
    super.message = 'Login session is no longer valid',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class RememberedAccountSessionRemovedFailure
    extends RefreshTokenInvalidFailure {
  const RememberedAccountSessionRemovedFailure({
    super.message =
        'The saved account session on this device could not be restored and was cleared. Please sign in again.',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class AccountLockedFailure extends AuthFailure {
  const AccountLockedFailure({
    super.message = 'Account locked - try again later',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class EmailNotVerifiedFailure extends AuthFailure {
  const EmailNotVerifiedFailure({
    super.message = 'Please verify your email address first',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class PhoneNotVerifiedFailure extends AuthFailure {
  const PhoneNotVerifiedFailure({
    super.message = 'Please verify your phone number first',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class TwoFactorRequiredFailure extends AuthFailure {
  const TwoFactorRequiredFailure({
    super.message = 'Two-factor authentication required',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class InvalidOtpFailure extends AuthFailure {
  const InvalidOtpFailure({
    super.message = 'Invalid or expired verification code',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class BiometricAuthFailure extends AuthFailure {
  const BiometricAuthFailure({
    super.message = 'Biometric authentication failed',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class BiometricNotAvailableFailure extends AuthFailure {
  const BiometricNotAvailableFailure({
    super.message = 'Biometric authentication is not available',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class SocialAuthFailure extends AuthFailure {
  final String? provider;

  const SocialAuthFailure({
    this.provider,
    super.message = 'Social sign-in failed',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });

  @override
  List<Object?> get props => <Object?>[...super.props, provider];
}

class ProxyAuthenticationRequiredFailure extends AuthFailure {
  const ProxyAuthenticationRequiredFailure({
    super.message = 'Proxy authentication is required',
    super.code = '407',
    required super.rawError,
    required super.stackTrace,
  });
}

class NetworkAuthenticationRequiredFailure extends AuthFailure {
  const NetworkAuthenticationRequiredFailure({
    super.message = 'Authentication is required to access this network',
    super.code = '511',
    required super.rawError,
    required super.stackTrace,
  });
}
