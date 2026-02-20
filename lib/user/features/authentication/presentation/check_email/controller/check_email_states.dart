import 'package:equatable/equatable.dart';

class CheckMailStates extends Equatable {
  final bool startLoading;
  final int seconds;
  final bool activeContinueButton;

  const CheckMailStates({
    required this.seconds,
    required this.startLoading,
    required this.activeContinueButton,
  });

  factory CheckMailStates.initial() {
    return CheckMailStates(
      seconds: 30,
      startLoading: true,
      activeContinueButton: false,
    );
  }

  CheckMailStates copyWith({
    int? seconds,
    bool? startLoading,
    bool? activeContinueButton
  }) {
    return CheckMailStates(
      seconds: seconds ?? this.seconds,
      startLoading: startLoading ?? this.startLoading,
      activeContinueButton: activeContinueButton ?? this.activeContinueButton,
    );
  }

  @override
  List<Object?> get props => [
    seconds,
    startLoading,
    activeContinueButton,
  ];
}

class SuccessfulState extends CheckMailStates {
  SuccessfulState({
    required CheckMailStates previousState,
  }) : super(
    seconds: previousState.seconds,
    startLoading: false,
    activeContinueButton : previousState.activeContinueButton,
  );
}

class FailToSendEmail extends CheckMailStates {
  FailToSendEmail({
    required CheckMailStates previousState,
  }) : super(
    seconds: previousState.seconds,
    startLoading: false,
    activeContinueButton : previousState.activeContinueButton,
  );
}