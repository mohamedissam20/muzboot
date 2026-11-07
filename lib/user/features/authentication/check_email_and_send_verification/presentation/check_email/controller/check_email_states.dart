import 'package:equatable/equatable.dart';

class CheckMailStates extends Equatable {
  final bool startLoading;
  final int seconds;
  final bool activeContinueButton;
  final String? errorMessage;

  const CheckMailStates({
    required this.seconds,
    required this.startLoading,
    required this.activeContinueButton,
    this.errorMessage,
  });

  factory CheckMailStates.initial() {
    return CheckMailStates(
      seconds: 0,
      startLoading: true,
      activeContinueButton: false,
    );
  }

  CheckMailStates copyWith({
    int? seconds,
    bool? startLoading,
    bool? activeContinueButton,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CheckMailStates(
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

class SuccessfulState extends CheckMailStates {
  SuccessfulState({required CheckMailStates previousState})
    : super(
        seconds: previousState.seconds,
        startLoading: false,
        activeContinueButton: previousState.activeContinueButton,
      );
}
