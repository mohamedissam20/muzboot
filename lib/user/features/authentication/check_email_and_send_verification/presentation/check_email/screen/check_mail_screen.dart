import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/handle_back.dart';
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
          AppConstants.appCubit.emit(
            AppConstants.appCubit.state.copyWith(
              verifiedEmails: List<String>.from(AppConstants.appCubit.state.verifiedEmails)..add(emailParametersModel.email),
            ),
          );
          if (emailParametersModel.isComingFromForgetPasswordScreen) {
            navigationContext.go(
              Routes.resetPasswordScreen,
              extra: emailParametersModel.email,
            );
          } else {
            navigationContext.replace(
              Routes.createAccountScreen,
              extra: emailParametersModel.email,
            );
          }
        }
      },
      child:
          BlocSelector<
            CheckMailCubit,
            CheckMailStates,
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
                lottieName: 'emailVerificationLottie',
                title: 'Verify your email',
                bodyText:
                    'Enter the 6-digit code sent to ${emailParametersModel.email}.',
                changeText: 'Change email',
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
                onResendTap: () =>
                    cubit.sendMessage(email: emailParametersModel.email),
              );
            },
          ),
    );
  }
}
