import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => VerificationScreenState();
}

class VerificationScreenState extends State<VerificationScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  Timer? resendTimer;
  int resendSeconds = 60;

  VerificationChallengeEntity get challenge {
    final AccountAccessStates state = context.read<AccountAccessCubit>().state;
    if (state is AccountAccessVerificationRequired) return state.challenge;
    if (state is AccountAccessFailure && state.challenge != null) {
      return state.challenge!;
    }
    if (state is AccountAccessWorking && state.challenge != null) {
      return state.challenge!;
    }
    throw StateError('Verification screen opened without a challenge');
  }

  bool get isPasswordRecovery =>
      challenge.purpose == VerificationPurpose.passwordRecovery;

  @override
  void initState() {
    super.initState();
    startResendCooldown();
  }

  void startResendCooldown() {
    resendTimer?.cancel();
    setState(() {
      resendSeconds = 60;
    });
    resendTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (resendSeconds <= 1) {
        timer.cancel();
        setState(() {
          resendSeconds = 0;
        });
        return;
      }
      setState(() {
        resendSeconds--;
      });
    });
  }

  Future<void> submitCode() async {
    if (formKey.currentState?.validate() != true) return;
    final AccountAccessCubit cubit = context.read<AccountAccessCubit>();
    final VerificationChallengeEntity currentChallenge = challenge;
    if (isPasswordRecovery) {
      await cubit.completePasswordRecovery(
        challenge: currentChallenge,
        code: codeController.text,
        newPassword: newPasswordController.text,
      );
      return;
    }
    await cubit.verifyCode(
      challenge: currentChallenge,
      code: codeController.text,
    );
  }

  Future<void> resendCode() async {
    if (resendSeconds > 0) return;
    startResendCooldown();
    await context.read<AccountAccessCubit>().resendCode(challenge: challenge);
  }

  @override
  void dispose() {
    resendTimer?.cancel();
    codeController.dispose();
    newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final VerificationChallengeEntity currentChallenge = challenge;
    final bool recovery =
        currentChallenge.purpose == VerificationPurpose.passwordRecovery;
    final String destination = currentChallenge.recipient;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to sign in',
          onPressed: context.read<AccountAccessCubit>().leaveVerification,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Verify your account'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(22.w, 20.h, 22.w, 32.h),
              children: [
                Icon(
                  recovery
                      ? Icons.lock_reset_rounded
                      : Icons.mark_email_read_outlined,
                  size: 42.r,
                  color: colors.primary,
                ),
                SizedBox(height: 18.h),
                Text(
                  recovery ? 'Reset your password' : 'Enter your code',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                SizedBox(height: 8.h),
                Text(
                  'We sent a verification code to $destination.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                SizedBox(height: 26.h),
                Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: codeController,
                        keyboardType: TextInputType.number,
                        textInputAction: recovery
                            ? TextInputAction.next
                            : TextInputAction.done,
                        autofillHints: const [AutofillHints.oneTimeCode],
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
                        onFieldSubmitted: (String value) {
                          if (!recovery) submitCode();
                        },
                      ),
                      if (recovery) ...[
                        SizedBox(height: 14.h),
                        TextFormField(
                          controller: newPasswordController,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.newPassword],
                          decoration: const InputDecoration(
                            labelText: 'New password',
                            prefixIcon: Icon(Icons.lock_outline_rounded),
                          ),
                          validator: (String? value) {
                            if ((value ?? '').length < 8) {
                              return 'Use at least 8 characters.';
                            }
                            return null;
                          },
                          onFieldSubmitted: (String value) => submitCode(),
                        ),
                      ],
                    ],
                  ),
                ),
                BlocSelector<AccountAccessCubit, AccountAccessStates, String?>(
                  selector: (AccountAccessStates state) =>
                      state is AccountAccessFailure ? state.message : null,
                  builder: (BuildContext context, String? errorMessage) {
                    if (errorMessage == null) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(top: 14.h),
                      child: Text(
                        errorMessage,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.error),
                      ),
                    );
                  },
                ),
                SizedBox(height: 20.h),
                BlocSelector<AccountAccessCubit, AccountAccessStates, bool>(
                  selector: (AccountAccessStates state) =>
                      state is AccountAccessWorking,
                  builder: (BuildContext context, bool isWorking) {
                    return FilledButton(
                      onPressed: isWorking ? null : submitCode,
                      child: isWorking
                          ? const CircularProgressIndicator()
                          : Text(recovery ? 'Update password' : 'Verify code'),
                    );
                  },
                ),
                SizedBox(height: 10.h),
                TextButton(
                  onPressed: resendSeconds > 0 ? null : resendCode,
                  child: Text(
                    resendSeconds > 0
                        ? 'Resend code in ${resendSeconds}s'
                        : 'Resend code',
                  ),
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
