import 'package:equatable/equatable.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';

class RegisterStates extends Equatable {
  final bool isSigningIn;
  final bool isCreatingAccount;
  final bool isContinuingAsGuest;
  final int selectedIndex;
  final bool rememberMe;
  final bool shouldAnimateLogin;
  final bool shouldAnimateRegister;

  const RegisterStates({
    required this.isSigningIn,
    required this.isCreatingAccount,
    required this.isContinuingAsGuest,
    required this.selectedIndex,
    required this.rememberMe,
    required this.shouldAnimateLogin,
    required this.shouldAnimateRegister,
  });

  factory RegisterStates.initial() {
    return const RegisterStates(
      isSigningIn: false,
      isCreatingAccount: false,
      isContinuingAsGuest: false,
      selectedIndex: 0,
      rememberMe: false,
      shouldAnimateLogin: true,
      shouldAnimateRegister: false,
    );
  }

  bool get isAnyActionLoading =>
      isSigningIn || isCreatingAccount || isContinuingAsGuest;

  RegisterStates copyWith({
    bool? isSigningIn,
    bool? isCreatingAccount,
    bool? isContinuingAsGuest,
    int? selectedIndex,
    bool? rememberMe,
    bool? shouldAnimateLogin,
    bool? shouldAnimateRegister,
  }) {
    return RegisterStates(
      isSigningIn: isSigningIn ?? this.isSigningIn,
      isCreatingAccount: isCreatingAccount ?? this.isCreatingAccount,
      isContinuingAsGuest: isContinuingAsGuest ?? this.isContinuingAsGuest,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      rememberMe: rememberMe ?? this.rememberMe,
      shouldAnimateLogin: shouldAnimateLogin ?? this.shouldAnimateLogin,
      shouldAnimateRegister:
          shouldAnimateRegister ?? this.shouldAnimateRegister,
    );
  }

  @override
  List<Object?> get props => [
    isSigningIn,
    isCreatingAccount,
    isContinuingAsGuest,
    selectedIndex,
    rememberMe,
    shouldAnimateLogin,
    shouldAnimateRegister,
  ];
}

class NavigateToHomeScreen extends RegisterStates {
  final AuthenticationUserEntity authenticationUserEntity;

  NavigateToHomeScreen({
    required RegisterStates previousState,
    required this.authenticationUserEntity,
  }) : super(
         isSigningIn: previousState.isSigningIn,
         isCreatingAccount: previousState.isCreatingAccount,
         isContinuingAsGuest: previousState.isContinuingAsGuest,
         selectedIndex: previousState.selectedIndex,
         rememberMe: previousState.rememberMe,
         shouldAnimateLogin: previousState.shouldAnimateLogin,
         shouldAnimateRegister: previousState.shouldAnimateRegister,
       );

  @override
  List<Object?> get props => [...super.props, authenticationUserEntity];
}

class NavigateGuestToHomeScreen extends RegisterStates {
  NavigateGuestToHomeScreen({required RegisterStates previousState})
    : super(
        isSigningIn: previousState.isSigningIn,
        isCreatingAccount: previousState.isCreatingAccount,
        isContinuingAsGuest: previousState.isContinuingAsGuest,
        selectedIndex: previousState.selectedIndex,
        rememberMe: previousState.rememberMe,
        shouldAnimateLogin: previousState.shouldAnimateLogin,
        shouldAnimateRegister: previousState.shouldAnimateRegister,
      );
}

class NavigateToEmailVerificationScreen extends RegisterStates {
  final String email;
  final String? registrationAttemptId;

  NavigateToEmailVerificationScreen({
    required RegisterStates previousState,
    required this.email,
    this.registrationAttemptId,
  }) : super(
         isSigningIn: previousState.isSigningIn,
         isCreatingAccount: previousState.isCreatingAccount,
         isContinuingAsGuest: previousState.isContinuingAsGuest,
         selectedIndex: previousState.selectedIndex,
         rememberMe: previousState.rememberMe,
         shouldAnimateLogin: previousState.shouldAnimateLogin,
         shouldAnimateRegister: previousState.shouldAnimateRegister,
       );

  @override
  List<Object?> get props => [...super.props, email, registrationAttemptId];
}
