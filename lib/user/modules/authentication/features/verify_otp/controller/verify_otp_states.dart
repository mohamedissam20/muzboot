import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';

enum VerifyOtpFlow { signUp, passwordRecovery }

class VerifyOtpStates extends Equatable {
  static const int resendCooldownSeconds = 60;

  final bool isVerifyingCode;
  final bool isResendingCode;
  final int seconds;
  final bool activeContinueButton;
  final bool clearText;
  final String? errorMessage;

  const VerifyOtpStates({
    required this.isVerifyingCode,
    required this.isResendingCode,
    required this.seconds,
    required this.activeContinueButton,
    required this.clearText,
    this.errorMessage,
  });

  bool get isAnyActionLoading => isVerifyingCode || isResendingCode;

  factory VerifyOtpStates.initial() {
    return const VerifyOtpStates(
      isVerifyingCode: false,
      isResendingCode: false,
      seconds: resendCooldownSeconds,
      activeContinueButton: false,
      clearText: false,
    );
  }

  VerifyOtpStates copyWith({
    bool? isVerifyingCode,
    bool? isResendingCode,
    int? seconds,
    bool? activeContinueButton,
    bool? clearText,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VerifyOtpStates(
      isVerifyingCode: isVerifyingCode ?? this.isVerifyingCode,
      isResendingCode: isResendingCode ?? this.isResendingCode,
      seconds: seconds ?? this.seconds,
      activeContinueButton: activeContinueButton ?? this.activeContinueButton,
      clearText: clearText ?? this.clearText,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isVerifyingCode,
    isResendingCode,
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
         isVerifyingCode: false,
         isResendingCode: false,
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
         isVerifyingCode: true,
         isResendingCode: false,
         seconds: previousState.seconds,
         activeContinueButton: previousState.activeContinueButton,
         clearText: previousState.clearText,
       );

  @override
  List<Object?> get props => [...super.props, email, accessToken];
}
