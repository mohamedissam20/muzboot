import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import '../../../../../../core/components/toast.dart';
import '../../../../../../core/failures/failure.dart';
import '../../../domain/use_cases/send_email_verification_use_case.dart';
import 'check_email_states.dart';

class CheckMailCubit extends Cubit<CheckMailStates> {
  final SendEmailVerificationUseCase sendEmailVerificationUseCase;
  CheckMailCubit({required this.sendEmailVerificationUseCase})
    : super(CheckMailStates.initial());

  String? myCode;
  bool clearText = false;
  Timer? timer;
  String? smsCode;
  CancelToken? cancelToken;

  @override
  void emit(CheckMailStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  void startTimer() {
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (state.seconds > 0) {
        emit(state.copyWith(seconds: state.seconds - 1));
      } else {
        timer.cancel();
      }
    });
  }

  @override
  Future<void> close() {
    timer?.cancel();
    cancelToken?.cancel();
    return super.close();
  }

  Future<void> sendMessage({required String email}) async {

    emit(state.copyWith(startLoading: true));

    // Wait slightly to ensure BlocListener is fully mounted and can listen to this state change
    await Future.delayed(const Duration(milliseconds: 100));

    if (AppConstants.verifiedEmailTimes[email] != null &&
        AppConstants.verifiedEmailTimes[email]! >= 5) {
      showToast(text: "You have sent 5 verification codes to this email", state: ToastStates.error);
      emit(FailToSendEmail(previousState: state));
      return;
    }
    cancelToken = CancelToken();

    final Either<Failure, String> result = await sendEmailVerificationUseCase
        .call(email: email, cancelToken: cancelToken!);

    result.fold(
      (Failure failure) {
        showToast(text: failure.message, state: ToastStates.error);
        emit(FailToSendEmail(previousState: state));
      },
      (String smsC) {
        showToast(text: smsC, state: ToastStates.success);
        smsCode = smsC;
        AppConstants.verifiedEmailTimes[email] = (AppConstants.verifiedEmailTimes[email] ?? 0) + 1;
        emit(state.copyWith(startLoading: false,seconds: 30));
        startTimer();
      },
    );
  }

  void submitCode(String code) {
    emit(state.copyWith(startLoading: true));
    if (smsCode == code) {
      emit(SuccessfulState(previousState: state));
    } else {
      showToast(text: "Wrong code", state: ToastStates.error);
      myCode = null;
      clearText = true;
      emit(state.copyWith(startLoading: false, activeContinueButton: false));
    }
  }

  void enableOrDisableContinueButton(bool activeContinueButton) {
    emit(state.copyWith(activeContinueButton: activeContinueButton));
  }
}
