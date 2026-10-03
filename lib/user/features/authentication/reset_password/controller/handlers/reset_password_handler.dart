import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

import '../../../check_email_and_send_verification/domain/use_cases/send_reset_password_email_use_case.dart';
import '../reset_password_cubit.dart';

class ResetPasswordHandler {
  final ResetPasswordCubit _cubit;
  final SendResetPasswordEmailUseCase sendResetPasswordEmailUseCase;

  CancelToken? cancelToken;

  ResetPasswordHandler(
    this._cubit, {
    required this.sendResetPasswordEmailUseCase,
  });

  Future<void> sendResetPasswordMessage({required String email}) async {
    if (_cubit.isClosed) return;

    cancelToken = CancelToken();

    final Either<Failure, bool> result = await AppConstants.secureStorageHelper
        .containsKey(
          key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
        );

    if (_cubit.isClosed) return;

    result.fold((Failure failure) {}, (bool isKeyStored) {});

    final Either<Failure, Unit> sending = await sendResetPasswordEmailUseCase.call(
      email: email,
      cancelToken: cancelToken!,
    );

    if (_cubit.isClosed) return;

    sending.fold(
      (Failure failure) {
        showToast(text: failure.message, state: ToastStates.error);
        _cubit.emit(_cubit.state.copyWith(startLoading: false));
      },
      (_) {
        showToast(
          text: 'email has been sent successfully',
          state: ToastStates.success,
        );
        _cubit.emit(_cubit.state.copyWith(startLoading: false));
      },
    );
  }

  void dispose() {
    cancelToken?.cancel();
  }
}
