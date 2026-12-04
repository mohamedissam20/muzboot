import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/screen/widgets/account_access_form.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/screen/widgets/alternative_sign_in_buttons.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/screen/widgets/phone_access_form.dart';
import 'package:shopping/user/features/authentication/authentication_design.dart';

class AccountAccessScreen extends StatefulWidget {
  final bool guestMode;
  final VoidCallback? onContinueAsGuest;

  const AccountAccessScreen({
    this.guestMode = false,
    this.onContinueAsGuest,
    super.key,
  });

  @override
  State<AccountAccessScreen> createState() => AccountAccessScreenState();
}

class AccountAccessScreenState extends State<AccountAccessScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<AccountAccessCubit>().loadRememberedEmail());
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final AccountAccessCubit cubit = context.read<AccountAccessCubit>();
    final bool isSupabaseConfigured = cubit.configuration.isConfigured;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 20.w,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.shopping_bag_rounded,
                size: 20.r,
                color: colors.primary,
              ),
            ),
            SizedBox(width: 10.w),
            Text('Muzboot', style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
        actions: widget.guestMode
            ? [
                BlocSelector<AccountAccessCubit, AccountAccessState, bool>(
                  selector: (AccountAccessState state) => state.isBusy,
                  builder: (BuildContext context, bool isBusy) {
                    return IconButton(
                      tooltip: 'Return to guest mode',
                      onPressed: isBusy ? null : () => context.pop(),
                      padding: EdgeInsetsDirectional.zero,
                      icon: Icon(
                        Icons.cancel_outlined,
                        size: 24.r,
                        color: isBusy
                            ? colors.onSurfaceVariant
                            : colors.primary,
                      ),
                    );
                  },
                ),
              ]
            : null,
      ),
      body: AuthenticationPageContent(
        padding: EdgeInsetsDirectional.fromSTEB(20.w, 12.h, 20.w, 32.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: AuthenticationMotionBadge(lottieName: 'signUpLottie'),
            ),
            SizedBox(height: 17.h),
            Text(
              'SHOPPING, MADE SIMPLE',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.35,
              ),
            ),
            SizedBox(height: 23.h),
            BlocSelector<AccountAccessCubit, AccountAccessState, bool>(
              selector: (AccountAccessState state) => state.isCreatingAccount,
              builder: (BuildContext context, bool isCreatingAccount) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.06),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                  child: AuthenticationIntro(
                    key: ValueKey<bool>(isCreatingAccount),
                    title: isCreatingAccount
                        ? 'Create your account'
                        : 'Welcome back',
                    subtitle: isCreatingAccount
                        ? 'Create an account with your email and password.'
                        : 'Sign in with your email and password.',
                    textAlign: TextAlign.center,
                  ),
                );
              },
            ),
            if (!isSupabaseConfigured) ...[
              SizedBox(height: 18.h),
              Container(
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Text(
                  'This build needs SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY. Pass them with --dart-define before signing in.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onErrorContainer),
                ),
              ),
            ],
            SizedBox(height: 20.h),
            AuthenticationPanel(
              padding: EdgeInsets.all(20.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BlocSelector<AccountAccessCubit, AccountAccessState, bool>(
                    selector: (AccountAccessState state) => state.isPhoneMode,
                    builder: (BuildContext context, bool isPhoneMode) {
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        child: isPhoneMode
                            ? PhoneAccessForm(
                                key: const ValueKey<String>('phone-access'),
                                isSupabaseConfigured: isSupabaseConfigured,
                              )
                            : AccountAccessForm(
                                key: const ValueKey<String>('email-access'),
                                isSupabaseConfigured: isSupabaseConfigured,
                              ),
                      );
                    },
                  ),
                  SizedBox(height: 22.h),
                  const AlternativeSignInButtons(),
                  if (!widget.guestMode &&
                      widget.onContinueAsGuest != null) ...[
                    BlocSelector<
                      AccountAccessCubit,
                      AccountAccessState,
                      (bool isCreatingAccount, bool isBusy)
                    >(
                      selector: (AccountAccessState state) =>
                          (state.isCreatingAccount, state.isBusy),
                      builder:
                          (
                            BuildContext context,
                            (bool isCreatingAccount, bool isBusy) guestState,
                          ) {
                            if (!guestState.$1) return const SizedBox.shrink();
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(height: 16.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Divider(
                                        color: colors.outlineVariant,
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                      ),
                                      child: Text(
                                        'OR',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 1.1,
                                            ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(
                                        color: colors.outlineVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16.h),
                                ContinueAsGuestButton(
                                  isBusy: guestState.$2,
                                  onPressed: widget.onContinueAsGuest!,
                                ),
                              ],
                            );
                          },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ContinueAsGuestButton extends StatelessWidget {
  final bool isBusy;
  final VoidCallback onPressed;

  const ContinueAsGuestButton({
    required this.isBusy,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: isBusy ? null : onPressed,
            icon: const Icon(Icons.explore_outlined),
            label: const Text('Continue as guest'),
          ),
        ),
      ],
    );
  }
}
