import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';

class SessionLogoutResultEntity extends Equatable {
  final bool wasRememberMe;
  final Failure? sessionCleanupFailure;

  const SessionLogoutResultEntity({
    required this.wasRememberMe,
    this.sessionCleanupFailure,
  });

  @override
  List<Object?> get props => [wasRememberMe, sessionCleanupFailure];
}
