import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Auth Failures  (independent of any backend — works with Firebase, REST, etc.)
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all authentication and authorization failures.
class AuthFailure extends Failure {
  const AuthFailure(
    super.message, {
    super.code,
    super.originalException,
    super.stackTrace,
  });
}

/// The user is not logged in and must authenticate first.
class UnauthenticatedFailure extends AuthFailure {
  const UnauthenticatedFailure([
    String message = 'You must be logged in to continue',
  ]) : super(message, code: 'UNAUTHENTICATED');
}

/// The session has expired — the user needs to log in again.
class SessionExpiredFailure extends AuthFailure {
  const SessionExpiredFailure([
    String message = 'Session expired — please log in again',
  ]) : super(message, code: 'SESSION_EXPIRED');
}

/// The access token has expired and needs to be refreshed.
class TokenExpiredFailure extends AuthFailure {
  const TokenExpiredFailure([String message = 'Access token expired'])
    : super(message, code: 'TOKEN_EXPIRED');
}

/// The refresh token is invalid or has been revoked.
class RefreshTokenInvalidFailure extends AuthFailure {
  const RefreshTokenInvalidFailure([
    String message = 'Login session is no longer valid',
  ]) : super(message, code: 'REFRESH_TOKEN_INVALID');
}

/// The provided credentials (username/password) are wrong.
class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure([
    String message = 'Invalid username or password',
  ]) : super(message, code: 'INVALID_CREDENTIALS');
}

/// The user account has been disabled by an administrator.
class AccountDisabledFailure extends AuthFailure {
  const AccountDisabledFailure([
    String message = 'This account has been disabled',
  ]) : super(message, code: 'ACCOUNT_DISABLED');
}

/// The account has been temporarily locked after too many failed attempts.
class AccountLockedFailure extends AuthFailure {
  const AccountLockedFailure([
    String message = 'Account locked — try again later',
  ]) : super(message, code: 'ACCOUNT_LOCKED');
}

/// The user's email address has not been verified yet.
class EmailNotVerifiedFailure extends AuthFailure {
  const EmailNotVerifiedFailure([
    String message = 'Please verify your email address first',
  ]) : super(message, code: 'EMAIL_NOT_VERIFIED');
}

/// The user's phone number has not been verified yet.
class PhoneNotVerifiedFailure extends AuthFailure {
  const PhoneNotVerifiedFailure([
    String message = 'Please verify your phone number first',
  ]) : super(message, code: 'PHONE_NOT_VERIFIED');
}

/// Two-factor authentication is required to proceed.
class TwoFactorRequiredFailure extends AuthFailure {
  const TwoFactorRequiredFailure([
    String message = 'Two-factor authentication required',
  ]) : super(message, code: 'TWO_FACTOR_REQUIRED');
}

/// The OTP / verification code entered is invalid or expired.
class InvalidOtpFailure extends AuthFailure {
  const InvalidOtpFailure([
    super.message = 'Invalid or expired verification code',
  ]) : super(code: 'INVALID_OTP');
}

/// Biometric authentication failed (fingerprint / Face ID).
class BiometricAuthFailure extends AuthFailure {
  const BiometricAuthFailure([
    super.message = 'Biometric authentication failed',
  ]) : super(code: 'BIOMETRIC_AUTH_FAILED');
}

/// Biometric authentication is not available on this device.
class BiometricNotAvailableFailure extends AuthFailure {
  const BiometricNotAvailableFailure([
    super.message = 'Biometric authentication is not available',
  ]) : super(code: 'BIOMETRIC_NOT_AVAILABLE');
}

/// Sign-in with a third-party provider (Google, Apple, etc.) failed.
class SocialAuthFailure extends AuthFailure {
  final String? provider;
  const SocialAuthFailure(
    this.provider, [
    String message = 'Social sign-in failed',
  ]) : super(message, code: 'SOCIAL_AUTH_FAILED');

  @override
  List<Object?> get props => [...super.props, provider];
}

/// The user's account does not have the required role or permission.
class InsufficientRoleFailure extends AuthFailure {
  const InsufficientRoleFailure([
    super.message = 'You do not have permission to perform this action',
  ]) : super(code: 'INSUFFICIENT_ROLE');
}
