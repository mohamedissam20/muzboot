import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/modules/application/core/routes/application_entry.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/modules/authentication/core/components/authentication_visual_components.dart';
import 'package:shopping/user/modules/authentication/core/controller/authentication_cubit.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';

import '../../../../../core/features/refresh_token/domain/failures/refresh_token_failures.dart';
import '../../../../../core/router/route_session_reset_manager.dart';
import '../controller/remember_me_cubit.dart';
import '../controller/remember_me_states.dart';

class RememberMeScreen extends StatelessWidget {
  const RememberMeScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    final AuthenticationCubit authenticationCubit = navigationContext.read<AuthenticationCubit>();
    return BlocListener<RememberMeCubit, RememberMeStates>(
      listener: (BuildContext listenerContext, RememberMeStates state) {
        if (state is RememberMeFailureState && state.shouldGoToSignIn) {
          if (state.failure is RememberedAccountSessionRemovedFailure) {
            showToast(text: state.failure.message, state: ToastStates.warning);
          }
          listenerContext.go(AuthenticationRoutePaths.registerScreen);
        } else if (state is NavigateToHomeAfterSavedAccountActivated) {
          final String destination = authenticationCubit.successLoginDestinationFromRememberMeOfFromRegister(user: state.authenticationUserEntity);
          RouteSessionResetManager.resetTo(destination, extra: ApplicationEntry.forUser(state.authenticationUserEntity));
        } else if (state is NavigateToSignInAfterSavedAccountRemoved) {
          listenerContext.go(AuthenticationRoutePaths.registerScreen);
        }
      },
      child: BlocSelector<RememberMeCubit, RememberMeStates, ({bool isLoadingSavedAccount, bool isActivatingSavedAccount, bool isRemovingSavedAccount, bool isAnyActionLoading, bool accountActivated, bool accountRemoved, String? failureMessage, SessionEntity? sessionEntity})>(
        selector: (RememberMeStates state) => (isLoadingSavedAccount: state.isLoadingSavedAccount, isActivatingSavedAccount: state.isActivatingSavedAccount, isRemovingSavedAccount: state.isRemovingSavedAccount, isAnyActionLoading: state.isAnyActionLoading, accountActivated: state is NavigateToHomeAfterSavedAccountActivated, accountRemoved: state is NavigateToSignInAfterSavedAccountRemoved, failureMessage: state is RememberMeFailureState ? state.failure.message : null, sessionEntity: state.sessionEntity),
        builder: (BuildContext screenContext, ({bool isLoadingSavedAccount, bool isActivatingSavedAccount, bool isRemovingSavedAccount, bool isAnyActionLoading, bool accountActivated, bool accountRemoved, String? failureMessage, SessionEntity? sessionEntity}) state) {
          final RememberMeCubit cubit = screenContext.read<RememberMeCubit>();
          final ColorScheme colors = Theme.of(screenContext).colorScheme;
          final AuthenticationUserEntity? savedUser = state.sessionEntity?.user;
          final String accountLabel = savedUser == null ? 'Saved account' : accountIdentifier(savedUser);

          return Scaffold(
            appBar: AppBar(
              title: StartSlideFadeAnimationComponent(widgetIndexInAllAnimatedComponents: 1, slideVertically: false, startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically: true, child: Text(state.accountRemoved ? 'Account removed' : 'Remember me')),
            ),
            body: AuthenticationPageContent(
              padding: EdgeInsetsDirectional.fromSTEB(20.w, 14.h, 20.w, 30.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.accountRemoved) ...[
                    SizedBox(height: 56.h),
                    AuthenticationPanel(
                      padding: EdgeInsets.all(24.r),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 68.r,
                            height: 68.r,
                            decoration: BoxDecoration(color: colors.primaryContainer, shape: BoxShape.circle),
                            child: Icon(Icons.check_circle_outline_rounded, color: colors.onPrimaryContainer, size: 36.r),
                          ),
                          SizedBox(height: 18.h),
                          Text(
                            'Saved account removed',
                            textAlign: TextAlign.center,
                            style: Theme.of(screenContext).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'This device is ready for another account.',
                            textAlign: TextAlign.center,
                            style: Theme.of(screenContext).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                  if (state.isLoadingSavedAccount) ...[ClipRRect(borderRadius: BorderRadius.circular(99.r), child: const LinearProgressIndicator(minHeight: 3)), SizedBox(height: 14.h)],
                  StartSlideFadeAnimationComponent(
                    widgetIndexInAllAnimatedComponents: 2,
                    slideVertically: false,
                    startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically: false,
                    child: const Center(child: AuthenticationMotionBadge(lottieName: 'rememberMeLottie')),
                  ),
                  SizedBox(height: 22.h),
                  StartSlideFadeAnimationComponent(
                    widgetIndexInAllAnimatedComponents: 3,
                    slideVertically: false,
                    startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically: true,
                    child: Column(
                      children: [
                        Text(
                          'YOUR SAVED ACCOUNT',
                          textAlign: TextAlign.center,
                          style: Theme.of(screenContext).textTheme.labelMedium?.copyWith(color: colors.primary, fontWeight: FontWeight.w800, letterSpacing: 1.25),
                        ),
                        SizedBox(height: 9.h),
                        AuthenticationIntro(textAlign: TextAlign.center, title: savedUser == null ? 'Let’s get you signed in' : 'Welcome back', subtitle: savedUser == null ? 'Your saved account could not be loaded. You can retry or sign in with another account.' : 'Continue with the account saved on this device.'),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.h),
                  AuthenticationPanel(
                    padding: EdgeInsets.all(20.r),
                    child: state.isLoadingSavedAccount && savedUser == null
                        ? Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 18.h),
                              child: CircularProgressIndicator(color: colors.primary),
                            ),
                          )
                        : savedUser == null
                        ? SavedAccountUnavailable(message: state.failureMessage ?? 'Unable to load the saved account.', isEnabled: !state.isAnyActionLoading, isRemoving: state.isRemovingSavedAccount, onRetry: cubit.loadSavedAccount, onRemove: () => confirmAndRemoveSavedAccount(screenContext, cubit))
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SavedAccountCard(accountLabel: accountLabel, isAnonymous: savedUser.isAnonymous, isRemoving: state.isRemovingSavedAccount, onRemove: state.isAnyActionLoading ? null : () => confirmAndRemoveSavedAccount(screenContext, cubit)),
                              SizedBox(height: 20.h),
                              StartSlideFadeAnimationComponent(
                                widgetIndexInAllAnimatedComponents: 4,
                                slideVertically: true,
                                startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically: true,
                                child: SharedButton(text: state.accountActivated ? 'Account activated' : 'Continue with saved account', icon: state.accountActivated ? Icons.check_circle_outline_rounded : Icons.arrow_forward_rounded, isLoading: state.isActivatingSavedAccount, func: state.isAnyActionLoading || state.accountActivated ? null : cubit.activateSavedAccount),
                              ),
                            ],
                          ),
                  ),
                  SizedBox(height: 16.h),
                  OutlinedButton.icon(onPressed: state.isAnyActionLoading ? null : () => navigationContext.go(AuthenticationRoutePaths.registerScreen), icon: const Icon(Icons.switch_account_outlined), label: Text(savedUser == null ? 'Go to sign in' : 'Use another account')),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> confirmAndRemoveSavedAccount(BuildContext context, RememberMeCubit cubit) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        icon: Icon(Icons.person_remove_outlined, color: Theme.of(dialogContext).colorScheme.error),
        title: const Text('Remove saved account?'),
        content: const Text('This account will be removed from this device. You can sign in again later.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Keep account')),
          FilledButton.tonal(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Remove')),
        ],
      ),
    );
    if (confirmed != true) return;
    await cubit.removeSavedAccount();
  }

  static String accountIdentifier(AuthenticationUserEntity user) {
    final String? email = user.email?.trim();
    if (email != null && email.isNotEmpty) return email;

    final String? phone = user.phone?.trim();
    if (phone != null && phone.isNotEmpty) return phone;

    return 'Saved account';
  }
}

class SavedAccountCard extends StatelessWidget {
  final String accountLabel;
  final bool isAnonymous;
  final bool isRemoving;
  final VoidCallback? onRemove;

  const SavedAccountCard({super.key, required this.accountLabel, required this.isAnonymous, required this.isRemoving, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String initial = accountLabel == 'Saved account' ? '?' : accountLabel.substring(0, 1).toUpperCase();

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 6.w, 12.h),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 29.r,
            backgroundColor: colors.primaryContainer,
            child: Text(
              initial,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: colors.onPrimaryContainer, fontWeight: FontWeight.w700),
            ),
          ),
          SizedBox(width: 13.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(accountLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
                SizedBox(height: 7.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
                  decoration: BoxDecoration(color: colors.secondary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20.r)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(isAnonymous ? Icons.visibility_outlined : Icons.verified_user_rounded, color: colors.secondary, size: 13.r),
                      SizedBox(width: 4.w),
                      Text(
                        isAnonymous ? 'Temporary account' : 'Saved on this device',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.secondary, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          isRemoving
              ? SizedBox(width: 48.r, height: 48.r, child: Padding(padding: EdgeInsets.all(15.r), child: CircularProgressIndicator(strokeWidth: 2.r, color: colors.primary, semanticsLabel: 'Removing saved account')))
              : IconButton(
                  tooltip: 'Remove saved account',
                  onPressed: onRemove,
                  icon: Icon(Icons.more_vert_rounded, color: colors.onSurfaceVariant),
                ),
        ],
      ),
    );
  }
}

class SavedAccountUnavailable extends StatelessWidget {
  final String message;
  final bool isEnabled;
  final bool isRemoving;
  final VoidCallback onRetry;
  final VoidCallback onRemove;

  const SavedAccountUnavailable({super.key, required this.message, required this.isEnabled, required this.isRemoving, required this.onRetry, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          width: 58.r,
          height: 58.r,
          decoration: BoxDecoration(color: colors.error.withValues(alpha: 0.10), shape: BoxShape.circle),
          child: Icon(Icons.cloud_off_rounded, color: colors.error),
        ),
        SizedBox(height: 14.h),
        Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
        SizedBox(height: 16.h),
        FilledButton.tonalIcon(onPressed: isEnabled ? onRetry : null, icon: const Icon(Icons.refresh_rounded), label: const Text('Try again')),
        SizedBox(height: 8.h),
        TextButton.icon(onPressed: isEnabled ? onRemove : null, icon: isRemoving ? SizedBox(width: 16.r, height: 16.r, child: CircularProgressIndicator(strokeWidth: 2.r, color: colors.primary, semanticsLabel: 'Removing saved account')) : const Icon(Icons.person_remove_outlined), label: Text(isRemoving ? 'Removing saved account' : 'Remove saved account')),
      ],
    );
  }
}
