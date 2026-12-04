import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';

import '../../../domain/use_cases/set_pin_use_case.dart';
import '../payment_pin_cubit.dart';
import '../payment_pin_states.dart';

class PaymentPinHandler {
  final PaymentPinCubit cubit;
  final SetPinUseCase setPinUseCase;

  CancelToken? cancelToken;

  PaymentPinHandler(this.cubit, {required this.setPinUseCase});

  Future<void> createUserPinCaller({
    required String? pin,
    required UserDataEntity userData,
  }) async {
    if (cubit.isClosed || cubit.state.startLoading) return;
    if (cubit.state is PaymentPinSuccessfulState) return;

    if (pin == null) {
      cubit.pinCode = null;
      cubit.emit(PaymentPinSuccessfulState(userDataEntity: userData));
      return;
    }

    cubit.emit(cubit.state.copyWith(startLoading: true, clearFailure: true));
    cancelToken?.cancel();
    cancelToken = CancelToken();

    try {
      final Either<Failure, Unit> result = await setPinUseCase.call(
        pin: pin,
        userId: userData.userEntity.id ?? '',
        cancelToken: cancelToken!,
      );

      if (cubit.isClosed || cancelToken?.isCancelled == true) return;

      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw StateError('Expected a payment PIN failure'),
        );
        cubit.emit(cubit.state.copyWith(startLoading: false, failure: failure));
        return;
      }

      result.getOrElse(() => throw StateError('Expected a payment PIN result'));
      final UserDataEntity updatedUserData = userData.copyWith(
        userEntity: userData.userEntity.copyWith(pin: pin),
      );
      cubit.pinCode = null;
      cubit.emit(PaymentPinSuccessfulState(userDataEntity: updatedUserData));
    } finally {
      cancelToken?.cancel();
      cancelToken = null;
    }
  }

  void dispose() {
    cancelToken?.cancel();
    cancelToken = null;
  }
}
