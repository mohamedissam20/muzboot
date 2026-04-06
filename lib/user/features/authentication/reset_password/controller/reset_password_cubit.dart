import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/constants.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/toast.dart';
import 'package:shopping/user/features/authentication/reset_password/controller/reset_password_states.dart';

import '../../../../../shared/methods/authentication_methods/email_check_and_send_verification/domain/use_cases/send_reset_password_email_use_case.dart';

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

    final Either<Failure, bool> result = await Constants.secureStorageHelper
        .containsKey(key: Constants.secureStorageHelper.refreshTokenEndPoint);

    result.fold((Failure failure) {}, (bool isKeyStored) {});

    final Either<Failure, Unit> sending = await sendResetPasswordEmailUseCase
        .call(email: email, cancelToken: cancelToken!);

    sending.fold(
      (Failure failure) {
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
