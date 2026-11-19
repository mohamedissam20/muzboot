import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/verification_screen_body.dart';
import 'package:shopping/user/core/utils/handle_back.dart';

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
        }
      },
      child:
          BlocSelector<
            CheckPhoneCubit,
            CheckPhoneStates,
            ({
              bool startLoading,
              int seconds,
              bool activeContinueButton,
              String? errorMessage,
            })
          >(
            selector: (state) => (
              startLoading: state.startLoading,
              seconds: state.seconds,
              activeContinueButton: state.activeContinueButton,
              errorMessage: state.errorMessage,
            ),
            builder: (context, data) {
              return VerificationScreenBody(
                navigationContext: navigationContext,
                startLoading: data.startLoading,
                seconds: data.seconds,
                activeContinueButton: data.activeContinueButton,
                errorMessage: data.errorMessage,
                clearText: cubit.clearText,
                lottieName: 'phoneVerificationLottie',
                title: 'Verify your phone',
                bodyText: 'Enter the 6-digit code sent to $phone.',
                changeText: 'Change phone',
                onChangeTap: () => handleBack(
                  showBackDialog: true,
                  navigationContext: navigationContext,
                ),
                onCodeChanged: (_) => cubit.handleCodeChanged(),
                onCodeComplete: cubit.handleCodeComplete,
                onContinueTap: () {
                  final code = cubit.myCode;
                  if (code != null) cubit.submitCode(code);
                },
                onResendTap: () => cubit.sendMessage(phone: phone),
              );
            },
          ),
    );
  }
}
