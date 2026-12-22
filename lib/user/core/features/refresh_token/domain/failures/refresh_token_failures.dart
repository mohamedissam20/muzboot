import 'package:shopping/user/core/failures/failure.dart';

class RefreshTokenInvalidFailure extends Failure {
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
    super.message = 'The saved account session on this device could not be restored and was cleared. Please sign in again.',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}
