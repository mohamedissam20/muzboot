import 'package:equatable/equatable.dart';

class CheckPhoneStates extends Equatable {
  final bool startLoading;
  final int seconds;
  final bool activeContinueButton;
  final String? errorMessage;

  const CheckPhoneStates({
    required this.seconds,
    required this.startLoading,
    required this.activeContinueButton,
    this.errorMessage,
  });

  factory CheckPhoneStates.initial() {
    return CheckPhoneStates(
      seconds: 0,
      startLoading: true,
      activeContinueButton: false,
    );
  }

  CheckPhoneStates copyWith({
    int? seconds,
    bool? startLoading,
    bool? activeContinueButton,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CheckPhoneStates(
      seconds: seconds ?? this.seconds,
      startLoading: startLoading ?? this.startLoading,
      activeContinueButton: activeContinueButton ?? this.activeContinueButton,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    seconds,
    startLoading,
    activeContinueButton,
    errorMessage,
  ];
}

class SuccessfulState extends CheckPhoneStates {
  SuccessfulState({required CheckPhoneStates previousState})
    : super(
        seconds: previousState.seconds,
        startLoading: false,
        activeContinueButton: previousState.activeContinueButton,
      );
}
