import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import '../../../../../../../shared/components/toast.dart';
import '../../../domain/use_cases/send_phone_verification_use_case.dart';
import 'check_phone_states.dart';

class CheckPhoneCubit extends Cubit<CheckPhoneStates> {
  final SendPhoneVerificationUseCase sendWhatsappVerificationUseCase;

  CheckPhoneCubit({required this.sendWhatsappVerificationUseCase})
    : super(CheckPhoneStates.initial());

  String? myCode;
  bool clearText = false;
  Timer? timer;
  String? smsCode;
  CancelToken? cancelToken;

  @override
  void emit(CheckPhoneStates state) {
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

  Future<void> sendMessage({required String phone}) async {
    cancelToken = CancelToken();

    final Either<Failure, String> result = await sendWhatsappVerificationUseCase
        .call(
          fullPhoneNumberWithPlusAndCountryKey: phone,
          cancelToken: cancelToken!,
        );

    result.fold(
      (Failure failure) {
        showToast(text: failure.message, state: ToastStates.error);
        emit(FailToSendPhone(previousState: state));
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
