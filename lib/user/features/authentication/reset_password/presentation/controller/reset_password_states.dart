import 'package:equatable/equatable.dart';

class ResetPasswordStates extends Equatable {
  final bool startLoading;
  final bool emailSent;
  final String? errorMessage;

  const ResetPasswordStates({
    required this.startLoading,
    required this.emailSent,
    this.errorMessage,
  });

  factory ResetPasswordStates.initial() {
    return const ResetPasswordStates(startLoading: true, emailSent: false);
  }

  ResetPasswordStates copyWith({
    bool? startLoading,
    bool? emailSent,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return ResetPasswordStates(
      startLoading: startLoading ?? this.startLoading,
      emailSent: emailSent ?? this.emailSent,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [startLoading, emailSent, errorMessage];
}
