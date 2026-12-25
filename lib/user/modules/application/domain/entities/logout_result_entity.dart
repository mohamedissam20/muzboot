import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';

class LogoutResultEntity extends Equatable {
  final bool wasRememberMe;
  final Failure? warningFailure;

  const LogoutResultEntity({required this.wasRememberMe, this.warningFailure});

  @override
  List<Object?> get props => <Object?>[wasRememberMe, warningFailure];
}
