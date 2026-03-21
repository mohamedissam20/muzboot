import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/constants.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/toast.dart';
import 'package:shopping/shared/features/authentication/domain/use_cases/set_pin_use_case.dart';
import 'package:shopping/user/features/authentication/presentation/payment_pin/controller/payment_pin_states.dart';

import '../../../../../../shared/app_constants.dart';

class PaymentPinCubit extends Cubit<PaymentPinStates> {
  final SetPinUseCase setPinUseCase;
  PaymentPinCubit({required this.setPinUseCase})
    : super(PaymentPinStates.initial());

  String? myCode;

  CancelToken? cancelToken;

  @override
  void emit(PaymentPinStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    cancelToken?.cancel();
    return super.close();
  }

  Future<void> createUserPinCaller({required String? pin}) async {
    emit(state.copyWith(startLoading: true));

    cancelToken = CancelToken();

    final Either<Failure, Unit> result = await setPinUseCase.call(
      accessToken: AppConstants.accessToken!,
      pin: pin,
      userId: Constants.user!.id!,
      cancelToken: cancelToken!,
    );

    return result.fold(
      (Failure failure) {
        showToast(text: failure.message, state: ToastStates.error);
        emit(state.copyWith(startLoading: false));
      },
      (_) {
        Constants.user = Constants.user!.copyWith(pin: pin);
        emit(SuccessfulState(previousState: state));
      },
    );
  }

  void enableOrDisableContinueButton(bool activeContinueButton) {
    emit(state.copyWith(activeContinueButton: activeContinueButton));
  }
}
