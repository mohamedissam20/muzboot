import 'package:shopping/user/core/failures/failure.dart';

class AuthFailure extends Failure {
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

class PhoneAlreadyInUseFailure extends AuthFailure {
  const PhoneAlreadyInUseFailure({
    super.message = 'This phone number is already registered',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class WeakPasswordFailure extends AuthFailure {
  const WeakPasswordFailure({
    super.message = 'Password is too weak. Please choose a stronger one.',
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
