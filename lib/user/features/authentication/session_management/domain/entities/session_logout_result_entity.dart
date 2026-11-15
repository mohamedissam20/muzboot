import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';

class SessionLogoutResultEntity extends Equatable {
  final bool wasRememberMe;
  final Failure? refreshTokenRemovalFailure;

  const SessionLogoutResultEntity({
    required this.wasRememberMe,
    this.refreshTokenRemovalFailure,
  });

  @override
  List<Object?> get props => [wasRememberMe, refreshTokenRemovalFailure];
}
