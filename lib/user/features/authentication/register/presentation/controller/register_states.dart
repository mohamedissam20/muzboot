import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';

enum RegistrationIdentifier { email, phone }

class RegisterStates extends Equatable {
  final bool startLoading;
  final int selectedIndex;
  final bool rememberMe;
  final RegistrationIdentifier loginIdentifier;
  final RegistrationIdentifier signUpIdentifier;

  const RegisterStates({
    required this.startLoading,
    required this.selectedIndex,
    required this.rememberMe,
    required this.loginIdentifier,
    required this.signUpIdentifier,
  });

  factory RegisterStates.initial() {
    return RegisterStates(
      startLoading: false,
      selectedIndex: 0,
      rememberMe: false,
      loginIdentifier: RegistrationIdentifier.email,
      signUpIdentifier: RegistrationIdentifier.email,
    );
  }

  RegisterStates copyWith({
    bool? startLoading,
    int? selectedIndex,
    bool? rememberMe,
    RegistrationIdentifier? loginIdentifier,
    RegistrationIdentifier? signUpIdentifier,
  }) {
    return RegisterStates(
      startLoading: startLoading ?? this.startLoading,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      rememberMe: rememberMe ?? this.rememberMe,
      loginIdentifier: loginIdentifier ?? this.loginIdentifier,
      signUpIdentifier: signUpIdentifier ?? this.signUpIdentifier,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    selectedIndex,
    rememberMe,
    loginIdentifier,
    signUpIdentifier,
  ];
}

class NavigateToHomeScreen extends RegisterStates {
  final UserDataEntity userDataEntity;

  NavigateToHomeScreen({
    required RegisterStates previousState,
    required this.userDataEntity,
  }) : super(
         startLoading: previousState.startLoading,
         selectedIndex: previousState.selectedIndex,
         rememberMe: previousState.rememberMe,
         loginIdentifier: previousState.loginIdentifier,
         signUpIdentifier: previousState.signUpIdentifier,
       );

  @override
  List<Object?> get props => [...super.props, userDataEntity];
}
