import 'package:shopping/user/core/failures/failure.dart';

class AccountAccessTerminatedFailure extends Failure {
  const AccountAccessTerminatedFailure({
    required super.message,
    required super.code,
    required super.rawError,
    required super.stackTrace,
  });
}
