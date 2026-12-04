import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/loading_dialog.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/authentication/authentication_design.dart';

import '../controller/reset_password_cubit.dart';
import '../controller/reset_password_states.dart';

class ResetPasswordScreen extends StatelessWidget {
  final String email;

  const ResetPasswordScreen({super.key, required this.email});

  @override
  Widget build(BuildContext navigationContext) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: const Text('Reset password'),
          ),
          body: AuthenticationPageContent(
            child:
                BlocSelector<
                  ResetPasswordCubit,
                  ResetPasswordStates,
                  ResetPasswordStates
                >(
                  selector: (state) => state,
                  builder: (context, state) {
                    final bool isSending = state.startLoading;
                    final bool emailSent = state.emailSent;
                    final String title = isSending
                        ? 'Sending password reset email'
                        : emailSent
                        ? 'Check your email'
                        : 'We could not send the email';
                    final String subtitle = isSending
                        ? 'Please wait while we send instructions to $email.'
                        : emailSent
                        ? 'We sent password reset instructions to $email.'
                        : state.errorMessage ?? 'Please try again.';

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(
                          child: AuthenticationMotionBadge(
                            lottieName: 'resetPasswordLottie',
                          ),
                        ),
                        SizedBox(height: 22.h),
                        AuthenticationIntro(title: title, subtitle: subtitle),
                        SizedBox(height: 20.h),
                        AuthenticationPanel(
                          padding: EdgeInsets.all(20.r),
                          child: Column(
                            children: [
                              if (!emailSent && !isSending) ...[
                                SharedButton(
                                  text: 'Try again',
                                  icon: Icons.refresh_rounded,
                                  func: () => context
                                      .read<ResetPasswordCubit>()
                                      .sendResetPasswordMessage(email: email),
                                ),
                                SizedBox(height: 12.h),
                              ],
                              SharedButton(
                                text: 'Back to sign in',
                                icon: Icons.arrow_back_rounded,
                                func: () =>
                                    navigationContext.go(Routes.registerScreen),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
          ),
        ),
        BlocSelector<ResetPasswordCubit, ResetPasswordStates, bool>(
          selector: (state) => state.startLoading,
          builder: (context, startLoading) {
            if (!startLoading) return const SizedBox.shrink();
            final ColorScheme colors = Theme.of(context).colorScheme;
            return Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(
                  color: colors.scrim.withValues(alpha: 0.55),
                  child: const LoadingDialog(),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
