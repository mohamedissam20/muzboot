import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import '../../../../../../../shared/components/toast.dart';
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
        emit(state.copyWith(startLoading: false));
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
