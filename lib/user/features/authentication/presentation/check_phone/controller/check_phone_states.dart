import 'package:equatable/equatable.dart';

class CheckPhoneStates extends Equatable {
  final bool startLoading;
  final int seconds;
  final bool activeContinueButton;

  const CheckPhoneStates({
    required this.seconds,
    required this.startLoading,
    required this.activeContinueButton,
  });

  factory CheckPhoneStates.initial() {
    return CheckPhoneStates(
      seconds: 30,
      startLoading: true,
      activeContinueButton: false,
    );
  }

  CheckPhoneStates copyWith({
    int? seconds,
    bool? startLoading,
    bool? activeContinueButton
  }) {
    return CheckPhoneStates(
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

class SuccessfulState extends CheckPhoneStates {
  SuccessfulState({
    required CheckPhoneStates previousState,
  }) : super(
    seconds: previousState.seconds,
    startLoading: false,
    activeContinueButton : previousState.activeContinueButton,
  );
}

class FailToSendPhone extends CheckPhoneStates {
  FailToSendPhone({
    required CheckPhoneStates previousState,
  }) : super(
    seconds: previousState.seconds,
    startLoading: false,
    activeContinueButton : previousState.activeContinueButton,
  );
}