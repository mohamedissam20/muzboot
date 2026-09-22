import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import '../../../../../core/components/toast.dart';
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

    emit(state.copyWith(startLoading: true));

    // Wait slightly to ensure BlocListener is fully mounted and can listen to this state change
    await Future.delayed(const Duration(milliseconds: 100));

    if (AppConstants.verifiedPhoneTimes[phone] != null &&
        AppConstants.verifiedPhoneTimes[phone]! >= 5) {
      showToast(text: "You have sent 5 verification codes to this phone", state: ToastStates.error);
      emit(FailToSendPhone(previousState: state));
      return;
    }
    
    cancelToken = CancelToken();

    final Either<Failure, String> result =
        await sendWhatsappVerificationUseCase.call(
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
        AppConstants.verifiedPhoneTimes[phone] = (AppConstants.verifiedPhoneTimes[phone] ?? 0) + 1;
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
