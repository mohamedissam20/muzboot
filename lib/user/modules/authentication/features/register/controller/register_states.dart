import 'package:equatable/equatable.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';

class RegisterStates extends Equatable {
  final bool startLoading;
  final int selectedIndex;
  final bool rememberMe;

  const RegisterStates({required this.startLoading, required this.selectedIndex, required this.rememberMe});

  factory RegisterStates.initial() {
    return const RegisterStates(startLoading: false, selectedIndex: 0, rememberMe: false);
  }

  RegisterStates copyWith({bool? startLoading, int? selectedIndex, bool? rememberMe}) {
    return RegisterStates(startLoading: startLoading ?? this.startLoading, selectedIndex: selectedIndex ?? this.selectedIndex, rememberMe: rememberMe ?? this.rememberMe);
  }

  @override
  List<Object?> get props => [startLoading, selectedIndex, rememberMe];
}

class NavigateToHomeScreen extends RegisterStates {
  final AuthenticationUserEntity authenticationUserEntity;

  NavigateToHomeScreen({required RegisterStates previousState, required this.authenticationUserEntity}) : super(startLoading: previousState.startLoading, selectedIndex: previousState.selectedIndex, rememberMe: previousState.rememberMe);

  @override
  List<Object?> get props => [...super.props, authenticationUserEntity];
}

class NavigateGuestToHomeScreen extends RegisterStates {
  NavigateGuestToHomeScreen({required RegisterStates previousState}) : super(startLoading: previousState.startLoading, selectedIndex: previousState.selectedIndex, rememberMe: previousState.rememberMe);
}

class NavigateToEmailVerificationScreen extends RegisterStates {
  final String email;
  final String? registrationAttemptId;

  NavigateToEmailVerificationScreen({required RegisterStates previousState, required this.email, this.registrationAttemptId}) : super(startLoading: previousState.startLoading, selectedIndex: previousState.selectedIndex, rememberMe: previousState.rememberMe);

  @override
  List<Object?> get props => [...super.props, email, registrationAttemptId];
}
