import 'package:equatable/equatable.dart';
import 'package:shopping/user/features/authentication/domain/entities/authentication_user_entity.dart';

enum VerifyOtpFlow { signUp, passwordRecovery }

class VerifyOtpStates extends Equatable {
  static const int resendCooldownSeconds = 60;

  final bool startLoading;
  final int seconds;
  final bool activeContinueButton;
  final bool clearText;
  final String? errorMessage;

  const VerifyOtpStates({
    required this.startLoading,
    required this.seconds,
    required this.activeContinueButton,
    required this.clearText,
    this.errorMessage,
  });

  factory VerifyOtpStates.initial() {
    return const VerifyOtpStates(
      startLoading: false,
      seconds: resendCooldownSeconds,
      activeContinueButton: false,
      clearText: false,
    );
  }

  VerifyOtpStates copyWith({
    bool? startLoading,
    int? seconds,
    bool? activeContinueButton,
    bool? clearText,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VerifyOtpStates(
      startLoading: startLoading ?? this.startLoading,
      seconds: seconds ?? this.seconds,
      activeContinueButton: activeContinueButton ?? this.activeContinueButton,
      clearText: clearText ?? this.clearText,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    seconds,
    activeContinueButton,
    clearText,
    errorMessage,
  ];
}

class NavigateToHomeAfterEmailVerification extends VerifyOtpStates {
  final AuthenticationUserEntity authenticationUserEntity;

  NavigateToHomeAfterEmailVerification({
    required VerifyOtpStates previousState,
    required this.authenticationUserEntity,
  }) : super(
         startLoading: false,
         seconds: previousState.seconds,
         activeContinueButton: previousState.activeContinueButton,
         clearText: previousState.clearText,
       );

  @override
  List<Object?> get props => [...super.props, authenticationUserEntity];
}

class NavigateToResetPasswordAfterRecovery extends VerifyOtpStates {
  final String email;
  final String accessToken;

  NavigateToResetPasswordAfterRecovery({
    required VerifyOtpStates previousState,
    required this.email,
    required this.accessToken,
  }) : super(
         startLoading: false,
         seconds: previousState.seconds,
         activeContinueButton: previousState.activeContinueButton,
         clearText: previousState.clearText,
       );

  @override
  List<Object?> get props => [...super.props, email, accessToken];
}
