import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/components/verification_screen_body.dart';

import '../../../../../../core/router/routes.dart';
import '../controller/check_email_cubit.dart';
import '../controller/check_email_states.dart';

class EmailParametersModel extends Equatable {
  final String email;
  final bool isComingFromForgetPasswordScreen;

  const EmailParametersModel({
    required this.email,
    required this.isComingFromForgetPasswordScreen,
  });

  @override
  List<Object?> get props => [email, isComingFromForgetPasswordScreen];
}

class CheckMailScreen extends StatelessWidget {
  final EmailParametersModel emailParametersModel;

  const CheckMailScreen({super.key, required this.emailParametersModel});

  @override
  Widget build(BuildContext navigationContext) {
    final CheckMailCubit cubit = navigationContext.read<CheckMailCubit>();

    return BlocListener<CheckMailCubit, CheckMailStates>(
      listener: (BuildContext listenerContext, CheckMailStates state) {
        if (state is SuccessfulState) {
          AppConstants.verifiedEmails.add(emailParametersModel.email);
          if (emailParametersModel.isComingFromForgetPasswordScreen) {
            navigationContext.trackedGo(
              Routes.resetPasswordScreen,
              extra: emailParametersModel.email,
            );
          } else {
            navigationContext.trackedReplace(
              Routes.createAccountScreen,
              extra: emailParametersModel.email,
            );
          }
        } else if (state is FailToSendEmail) {
          print("i am fail to send email");
          navigationContext.pop();
        }
      },
      child: BlocSelector<CheckMailCubit, CheckMailStates,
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
            lottieName: 'emailVerificationLottie',
            title: "Check Mail",
            bodyText:
                "We have sent code verification to ${emailParametersModel.email}",
            changeText: "Change Email ?",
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
            onResendTap: () => cubit.sendMessage(email: emailParametersModel.email),
          );
        },
      ),
    );
  }
}
