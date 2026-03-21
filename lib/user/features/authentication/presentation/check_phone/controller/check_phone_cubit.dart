import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/features/authentication/domain/use_cases/send_whatsapp_verification_use_case.dart';
import '../../../../../../shared/Themes/color_manager.dart';
import '../../../../../../shared/Themes/text_styles.dart';
import '../../../../../../shared/components/toast.dart';
import 'check_phone_states.dart';

class CheckPhoneCubit extends Cubit<CheckPhoneStates> {
  final SendWhatsappVerificationUseCase sendWhatsappVerificationUseCase;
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

  Future<void> backDialog({
    required BuildContext context,
    required BuildContext navigationContext,
  }) async {
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext dialogBuilderContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        backgroundColor: ColorManager.themeSameColor(
          context: dialogBuilderContext,
        ),
        title: Text(
          'WARNING',
          style: TextStyles.font24Bold(context: dialogBuilderContext),
        ),
        content: Text(
          "Are you sure that you want to cancel verifying ?",
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyles.font20Regular(context: dialogBuilderContext),
        ),
        actions: [
          GestureDetector(
            onTap: () {
              Navigator.pop(dialogBuilderContext); // Close the dialog
            },
            child: Text(
              'cancel',
              style: TextStyles.font20Bold(
                context: dialogBuilderContext,
              ).copyWith(color: Colors.green),
            ),
          ),
          SizedBox(width: 5),
          GestureDetector(
            onTap: () {
              Navigator.pop(dialogBuilderContext);
              navigationContext.pop();
            },
            child: Text(
              'yes',
              style: TextStyles.font20Bold(
                context: dialogBuilderContext,
              ).copyWith(color: Colors.green),
            ),
          ),
        ],
      ),
    );
  }
}
