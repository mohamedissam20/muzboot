import 'package:equatable/equatable.dart';

class AuthenticationStates extends Equatable {
  const AuthenticationStates();

  factory AuthenticationStates.initial() {
    return const AuthenticationStates();
  }

  AuthenticationStates copyWith() {
    return const AuthenticationStates();
  }

  @override
  List<Object?> get props => [];
}
