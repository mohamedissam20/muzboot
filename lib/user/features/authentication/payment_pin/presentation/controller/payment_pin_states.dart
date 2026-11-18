import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';

class PaymentPinStates extends Equatable {
  final bool startLoading;
  final bool activeContinueButton;
  final Failure? failure;

  const PaymentPinStates({
    required this.startLoading,
    required this.activeContinueButton,
    required this.failure,
  });

  factory PaymentPinStates.initial() {
    return PaymentPinStates(
      startLoading: false,
      activeContinueButton: false,
      failure: null,
    );
  }

  PaymentPinStates copyWith({
    bool? startLoading,
    bool? activeContinueButton,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return PaymentPinStates(
      startLoading: startLoading ?? this.startLoading,
      activeContinueButton: activeContinueButton ?? this.activeContinueButton,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [startLoading, activeContinueButton, failure];
}

class PaymentPinSuccessfulState extends PaymentPinStates {
  final UserDataEntity userDataEntity;

  const PaymentPinSuccessfulState({required this.userDataEntity})
    : super(startLoading: false, activeContinueButton: false, failure: null);

  @override
  List<Object?> get props => [...super.props, userDataEntity];
}
