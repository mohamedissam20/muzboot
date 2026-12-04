import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

import '../../../domain/domain.dart';
import '../reset_password_cubit.dart';

class ResetPasswordHandler {
  final ResetPasswordCubit cubit;
  final SendResetPasswordEmailUseCase sendResetPasswordEmailUseCase;

  CancelToken? cancelToken;

  ResetPasswordHandler(
    this.cubit, {
    required this.sendResetPasswordEmailUseCase,
  });

  Future<void> sendResetPasswordMessage({required String email}) async {
    if (cubit.isClosed || cancelToken != null) return;

    cancelToken = CancelToken();
    cubit.emit(
      cubit.state.copyWith(
        startLoading: true,
        emailSent: false,
        clearErrorMessage: true,
      ),
    );

    try {
      final Either<Failure, Unit> sending = await sendResetPasswordEmailUseCase
          .call(email: email, cancelToken: cancelToken!);

      if (cubit.isClosed || cancelToken?.isCancelled == true) return;

      if (sending.isLeft()) {
        final Failure failure = sending.swap().getOrElse(
          () => throw Exception(),
        );
        cubit.emit(
          cubit.state.copyWith(
            startLoading: false,
            emailSent: false,
            errorMessage: failure.message,
          ),
        );
        return;
      }

      sending.getOrElse(() => throw Exception());
      cubit.emit(
        cubit.state.copyWith(
          startLoading: false,
          emailSent: true,
          clearErrorMessage: true,
        ),
      );
    } finally {
      cancelToken?.cancel();
      cancelToken = null;
    }
  }

  void dispose() {
    cancelToken?.cancel();
  }
}
