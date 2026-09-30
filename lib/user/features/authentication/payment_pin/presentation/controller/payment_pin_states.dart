import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';

class PaymentPinStates extends Equatable {
  final bool startLoading;
  final bool activeContinueButton;

  const PaymentPinStates({
    required this.startLoading,
    required this.activeContinueButton,
  });

  factory PaymentPinStates.initial() {
    return PaymentPinStates(
      startLoading: false,
      activeContinueButton: false,
    );
  }

  PaymentPinStates copyWith({
    bool? startLoading,
    bool? activeContinueButton
  }) {
    return PaymentPinStates(
      startLoading: startLoading ?? this.startLoading,
      activeContinueButton: activeContinueButton ?? this.activeContinueButton,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    activeContinueButton,
  ];
}

class SuccessfulState extends PaymentPinStates {
  final UserDataEntity userDataEntity;
  SuccessfulState({
    required PaymentPinStates previousState,
    required this.userDataEntity,
  }) : super(
    startLoading: previousState.startLoading,
    activeContinueButton : previousState.activeContinueButton,
  );
}