import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/features/authentication/payment_pin/presentation/controller/payment_pin_states.dart';

import '../../domain/use_cases/set_pin_use_case.dart';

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

  Future<void> createUserPinCaller({required String? pin,required UserDataEntity userData}) async {
    if (pin == null) {
      emit(SuccessfulState(previousState: state,userDataEntity: userData));
      return;
    }

    emit(state.copyWith(startLoading: true));

    cancelToken = CancelToken();

    final Either<Failure, Unit> result = await setPinUseCase.call(
      pin: pin,
      userId: userData.userEntity.id!,
      cancelToken: cancelToken!,
    );

    return result.fold(
      (Failure failure) {
        showToast(text: failure.message, state: ToastStates.error);
        emit(state.copyWith(startLoading: false));
      },
      (_) {
        userData = userData.copyWith(
          userEntity: userData.userEntity.copyWith(pin: pin),
        );
        emit(SuccessfulState(previousState: state,userDataEntity: userData));
      },
    );
  }

  void enableOrDisableContinueButton(bool activeContinueButton) {
    emit(state.copyWith(activeContinueButton: activeContinueButton));
  }
}
