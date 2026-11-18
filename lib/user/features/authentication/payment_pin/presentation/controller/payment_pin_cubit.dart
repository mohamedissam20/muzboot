import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/features/authentication/payment_pin/presentation/controller/payment_pin_states.dart';

import '../../domain/use_cases/set_pin_use_case.dart';
import 'handlers/payment_pin_handler.dart';

class PaymentPinCubit extends Cubit<PaymentPinStates> {
  final SetPinUseCase setPinUseCase;

  late final PaymentPinHandler paymentPinHandler;

  PaymentPinCubit({required this.setPinUseCase})
    : super(PaymentPinStates.initial()) {
    paymentPinHandler = PaymentPinHandler(this, setPinUseCase: setPinUseCase);
  }

  String? pinCode;

  @override
  void emit(PaymentPinStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    paymentPinHandler.dispose();
    await super.close();
  }

  Future<void> createUserPinCaller({
    required String? pin,
    required UserDataEntity userData,
  }) => paymentPinHandler.createUserPinCaller(pin: pin, userData: userData);

  void onPinCodeChanged(String value) {
    if (isClosed || state.startLoading) return;

    final bool isCompletePin = RegExp(r'^[0-9]{6}$').hasMatch(value);
    pinCode = isCompletePin ? value : null;
    emit(
      state.copyWith(activeContinueButton: isCompletePin, clearFailure: true),
    );
  }
}
