import 'package:equatable/equatable.dart';

class LogoutResultEntity extends Equatable {
  final bool wasRememberMe;

  const LogoutResultEntity({required this.wasRememberMe});

  @override
  List<Object?> get props => [wasRememberMe];
}
