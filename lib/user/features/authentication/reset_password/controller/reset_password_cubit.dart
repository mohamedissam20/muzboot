import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/reset_password/controller/reset_password_states.dart';

import '../../../../core/features/email_check_and_send_verification/domain/use_cases/send_reset_password_email_use_case.dart';

class ResetPasswordCubit extends Cubit<ResetPasswordStates> {
  final SendResetPasswordEmailUseCase sendResetPasswordEmailUseCase;
  ResetPasswordCubit({required this.sendResetPasswordEmailUseCase})
    : super(ResetPasswordStates.initial());

  CancelToken? cancelToken;

  @override
  void emit(ResetPasswordStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    cancelToken?.cancel();
    return super.close();
  }

  Future<void> sendResetPasswordMessage({required String email}) async {
    cancelToken = CancelToken();

    final Either<AppError, bool> result = await AppConstants.secureStorageHelper
        .containsKey(
          key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
        );

    result.fold((AppError failure) {}, (bool isKeyStored) {});

    final Either<AppError, Unit> sending = await sendResetPasswordEmailUseCase
        .call(email: email, cancelToken: cancelToken!);

    sending.fold(
      (AppError failure) {
        showToast(text: failure.message, state: ToastStates.error);
        emit(state.copyWith(startLoading: false));
      },
      (_) {
        showToast(
          text: "email has been sent successfully",
          state: ToastStates.success,
        );
        emit(state.copyWith(startLoading: false));
      },
    );
  }
}
