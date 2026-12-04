import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/router/animations/route_animation_manager.dart';
import 'package:shopping/user/core/text_form_fields/password/password_form_field.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => VerificationScreenState();
}

class VerificationScreenState extends State<VerificationScreen> {
  final GlobalKey<FormState> codeFormKey = GlobalKey<FormState>();
  final TextEditingController codeController = TextEditingController();

  VerificationChallengeEntity get challenge {
    final AccountAccessState state = context.read<AccountAccessCubit>().state;
    if (state.challenge != null &&
        (state.status == AccountAccessStatus.verificationRequired ||
            state.status == AccountAccessStatus.failure ||
            state.status == AccountAccessStatus.working)) {
      return state.challenge!;
    }
    throw StateError('Verification screen opened without a challenge');
  }

  Future<void> submitCode() async {
    if (codeFormKey.currentState?.validate() != true) return;
    final AccountAccessCubit cubit = context.read<AccountAccessCubit>();
    final VerificationChallengeEntity currentChallenge = challenge;
    if (currentChallenge.purpose == VerificationPurpose.passwordRecovery &&
        cubit.recoveryPasswordFormFieldCubit.formKey.currentState?.validate() !=
            true) {
      cubit.recoveryPasswordFormFieldCubit.onSubmitInvalidForm();
      return;
    }
    if (currentChallenge.purpose == VerificationPurpose.passwordRecovery) {
      await cubit.completePasswordRecovery(
        challenge: currentChallenge,
        code: codeController.text.trim(),
        newPassword: cubit.recoveryPasswordFormFieldCubit.controller.text,
      );
      return;
    }
    await cubit.verifyCode(
      challenge: currentChallenge,
      code: codeController.text.trim(),
    );
  }

  Future<void> resendCode() async {
    final AccountAccessCubit cubit = context.read<AccountAccessCubit>();
    if (cubit.state.resendSeconds > 0 || cubit.state.isBusy) return;
    await cubit.resendCode(challenge: challenge);
  }

  void leaveVerification() {
    final AccountAccessCubit cubit = context.read<AccountAccessCubit>();
    if (cubit.state.challenge?.purpose ==
        VerificationPurpose.passwordRecovery) {
      RouteAnimationManager.preparePasswordRecoveryReturnTransition();
    }
    cubit.leaveVerification();
  }

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final VerificationChallengeEntity currentChallenge = challenge;
    final bool recovery =
        currentChallenge.purpose == VerificationPurpose.passwordRecovery;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to sign in',
          onPressed: leaveVerification,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(recovery ? 'Reset password' : 'Verify your account'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(22.w, 24.h, 22.w, 32.h),
              children: [
                Icon(
                  recovery
                      ? Icons.lock_reset_rounded
                      : Icons.mark_email_read_outlined,
                  size: 46.r,
                  color: colors.primary,
                ),
                SizedBox(height: 18.h),
                Text(
                  recovery ? 'Choose a new password' : 'Enter your code',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 8.h),
                Text(
                  'We sent a verification code to ${currentChallenge.recipient}.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                SizedBox(height: 24.h),
                Form(
                  key: codeFormKey,
                  child: TextFormField(
                    controller: codeController,
                    keyboardType: TextInputType.number,
                    textInputAction: recovery
                        ? TextInputAction.next
                        : TextInputAction.done,
                    autofillHints: const <String>[AutofillHints.oneTimeCode],
                    maxLength: 10,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(letterSpacing: 6),
                    decoration: const InputDecoration(
                      labelText: 'Verification code',
                      hintText: 'Enter the code',
                      counterText: '',
                    ),
                    validator: (String? value) {
                      if (!RegExp(r'^\d{4,10}$')
                          .hasMatch(value?.trim() ?? '')) {
                        return 'Enter the code from your message.';
                      }
                      return null;
                    },
                    onFieldSubmitted: (String submittedValue) {
                      codeController.text = submittedValue;
                      if (!recovery) submitCode();
                    },
                  ),
                ),
                if (recovery) ...[
                  SizedBox(height: 14.h),
                  BlocSelector<AccountAccessCubit, AccountAccessState, bool>(
                    selector: (AccountAccessState state) => state.isBusy,
                    builder: (BuildContext context, bool isBusy) {
                      final AccountAccessCubit cubit = context
                          .read<AccountAccessCubit>();
                      return PasswordFormField(
                        cubit: cubit.recoveryPasswordFormFieldCubit,
                        isEnabled: !isBusy,
                        isConfirmPassword: false,
                        hasLabel: true,
                        minimumLength: 8,
                        minimumLengthErrorText: 'Use at least 8 characters.',
                        textInputAction: TextInputAction.done,
                        autofillHints: const <String>[
                          AutofillHints.newPassword,
                        ],
                        onFieldSubmitted: (String submittedValue) {
                          cubit.recoveryPasswordFormFieldCubit.controller.text =
                              submittedValue;
                          submitCode();
                        },
                      );
                    },
                  ),
                ],
                SizedBox(height: 22.h),
                BlocSelector<AccountAccessCubit, AccountAccessState, bool>(
                  selector: (AccountAccessState state) => state.isBusy,
                  builder: (BuildContext context, bool isBusy) {
                    return SharedButton(
                      text: recovery ? 'Update password' : 'Verify code',
                      icon: recovery
                          ? Icons.lock_reset_rounded
                          : Icons.verified_user_outlined,
                      isLoading: isBusy,
                      func: isBusy ? null : submitCode,
                    );
                  },
                ),
                SizedBox(height: 10.h),
                BlocSelector<AccountAccessCubit, AccountAccessState, int>(
                  selector: (AccountAccessState state) => state.resendSeconds,
                  builder: (BuildContext context, int resendSeconds) {
                    return BlocSelector<
                      AccountAccessCubit,
                      AccountAccessState,
                      bool
                    >(
                      selector: (AccountAccessState state) => state.isBusy,
                      builder: (BuildContext context, bool isBusy) {
                        return TextButton(
                          onPressed: isBusy || resendSeconds > 0
                              ? null
                              : resendCode,
                          child: Text(
                            resendSeconds > 0
                                ? 'Resend code in ${resendSeconds}s'
                                : 'Resend code',
                          ),
                        );
                      },
                    );
                  },
                ),
                Padding(
                  padding: EdgeInsets.only(top: 10.h),
                  child: Text(
                    'If the code does not arrive, check your contact details and try again later.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
