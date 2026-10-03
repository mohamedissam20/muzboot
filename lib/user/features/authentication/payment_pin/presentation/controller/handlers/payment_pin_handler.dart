import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';

import '../../../domain/use_cases/set_pin_use_case.dart';
import '../payment_pin_cubit.dart';
import '../payment_pin_states.dart';

class PaymentPinHandler {
  final PaymentPinCubit _cubit;
  final SetPinUseCase setPinUseCase;

  CancelToken? cancelToken;

  PaymentPinHandler(this._cubit, {required this.setPinUseCase});

  Future<void> createUserPinCaller({
    required String? pin,
    required UserDataEntity userData,
  }) async {
    if (_cubit.isClosed) return;

    if (pin == null) {
      _cubit.emit(
        SuccessfulState(previousState: _cubit.state, userDataEntity: userData),
      );
      return;
    }

    _cubit.emit(_cubit.state.copyWith(startLoading: true));

    cancelToken = CancelToken();

    final Either<Failure, Unit> result = await setPinUseCase.call(
      pin: pin,
      userId: userData.userEntity.id!,
      cancelToken: cancelToken!,
    );

    if (_cubit.isClosed) return;

    result.fold(
          (Failure failure) {
        showToast(text: failure.message, state: ToastStates.error);
        _cubit.emit(_cubit.state.copyWith(startLoading: false));
      },
          (_) {
        final updatedUserData = userData.copyWith(
          userEntity: userData.userEntity.copyWith(pin: pin),
        );
        _cubit.emit(
          SuccessfulState(
            previousState: _cubit.state,
            userDataEntity: updatedUserData,
          ),
        );
      },
    );
  }

  void enableOrDisableContinueButton(bool activeContinueButton) {
    if (_cubit.isClosed) return;
    _cubit.emit(_cubit.state.copyWith(activeContinueButton: activeContinueButton));
  }

  void dispose() {
    cancelToken?.cancel();
  }
}
