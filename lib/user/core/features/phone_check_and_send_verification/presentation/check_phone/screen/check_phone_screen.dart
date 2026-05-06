import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/verification_screen_body.dart';

import '../controller/check_phone_cubit.dart';
import '../controller/check_phone_states.dart';

class CheckPhoneScreen extends StatelessWidget {
  final String phone;

  const CheckPhoneScreen({super.key, required this.phone});

  @override
  Widget build(BuildContext navigationContext) {
    final CheckPhoneCubit cubit = navigationContext.read<CheckPhoneCubit>();

    return BlocListener<CheckPhoneCubit, CheckPhoneStates>(
      listener: (BuildContext listenerContext, CheckPhoneStates state) {
        if (state is SuccessfulState) {
          navigationContext.pop(true);
        } else if (state is FailToSendPhone) {
          navigationContext.pop();
        }
      },
      child: BlocSelector<CheckPhoneCubit, CheckPhoneStates,
          ({bool startLoading, int seconds, bool activeContinueButton})>(
        selector: (state) => (
          startLoading: state.startLoading,
          seconds: state.seconds,
          activeContinueButton: state.activeContinueButton,
        ),
        builder: (context, data) {
          return VerificationScreenBody(
            navigationContext: navigationContext,
            startLoading: data.startLoading,
            seconds: data.seconds,
            activeContinueButton: data.activeContinueButton,
            clearText: cubit.clearText,
            lottieName: 'phoneVerificationLottie',
            title: "Check Phone",
            bodyText: "We have sent code verification to $phone",
            changeText: "Change Phone ?",
            onCodeChanged: (value) {
              if (cubit.clearText) cubit.clearText = false;
              if (value.isEmpty) {
                cubit.myCode = null;
                cubit.enableOrDisableContinueButton(false);
              }
            },
            onCodeComplete: (code) {
              cubit.myCode = code;
              cubit.enableOrDisableContinueButton(true);
            },
            onContinueTap: () => cubit.submitCode(cubit.myCode!),
            onResendTap: () => cubit.sendMessage(phone: phone),
          );
        },
      ),
    );
  }
}
