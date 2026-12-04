import 'package:dartz/dartz.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/remember_me/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/authentication_design.dart';
import 'package:shopping/user/features/authentication/remember_me/domain/entities/remove_saved_account_result_entity.dart';

import '../controller/remember_me_cubit.dart';
import '../controller/remember_me_states.dart';

class RememberMeScreen extends StatelessWidget {
  const RememberMeScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    final RememberMeCubit cubit = navigationContext.read<RememberMeCubit>();

    return BlocListener<RememberMeCubit, RememberMeStates>(
      listener: (context, state) {
        if (state is RememberMeFailureState && state.shouldGoToLogin) {
          showToast(text: state.failure.message, state: ToastStates.error);
          navigationContext.go(Routes.registerScreen);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Your account')),
        body:
            BlocSelector<
              RememberMeCubit,
              RememberMeStates,
              (bool isBusy, String? failureMessage, UserDataEntity? userData)
            >(
              selector: (state) => (
                state.startLoading || state.isSessionActionRunning,
                state is RememberMeFailureState ? state.failure.message : null,
                state.userDataEntity,
              ),
              builder: (context, state) {
                if (state.$1) {
                  return AuthenticationBackdrop(
                    child: SafeArea(
                      top: false,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  );
                }

                final UserEntity? savedUser = state.$3?.userEntity;
                final String savedUserName = savedUser == null
                    ? ''
                    : '${savedUser.firstname} ${savedUser.lastname}'.trim();
                final String displayName = savedUserName.isNotEmpty
                    ? savedUserName
                    : 'Saved account';
                final String? email = savedUser?.email.trim();
                final bool hasSavedAccount = savedUser != null;

                return AuthenticationPageContent(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: AuthenticationMotionBadge(
                          lottieName: 'rememberMeLottie',
                        ),
                      ),
                      SizedBox(height: 26.h),
                      AuthenticationIntro(
                        textAlign: TextAlign.center,
                        title: hasSavedAccount
                            ? 'Welcome back'
                            : 'Let’s get you signed in',
                        subtitle: hasSavedAccount
                            ? 'Your saved account is ready whenever you are.'
                            : 'We couldn’t load your saved account. You can try again or sign in with another account.',
                      ),
                      SizedBox(height: 24.h),
                      AuthenticationPanel(
                        padding: EdgeInsets.all(20.r),
                        child: hasSavedAccount
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SavedAccountCard(
                                    name: displayName,
                                    email: email?.isNotEmpty == true
                                        ? email!
                                        : null,
                                    imageUrl: savedUser.image,
                                    onRemove: () =>
                                        confirmAndRemoveSavedAccount(
                                          navigationContext,
                                          cubit,
                                        ),
                                  ),
                                  SizedBox(height: 20.h),
                                  SharedButton(
                                    text:
                                        'Continue as ${firstName(displayName)}',
                                    icon: Icons.arrow_forward_rounded,
                                    func: () => continueWithSavedAccount(
                                      context,
                                      navigationContext,
                                      cubit,
                                    ),
                                  ),
                                ],
                              )
                            : SavedAccountUnavailable(
                                message:
                                    state.$2 ??
                                    'Unable to load your saved account.',
                                onRetry: () =>
                                    cubit.getUserData(userData: null),
                                onRemove: () => confirmAndRemoveSavedAccount(
                                  navigationContext,
                                  cubit,
                                ),
                              ),
                      ),
                      SizedBox(height: 16.h),
                      OutlinedButton.icon(
                        onPressed: () =>
                            prepareForAnotherAccount(navigationContext, cubit),
                        icon: const Icon(Icons.switch_account_outlined),
                        label: Text(
                          hasSavedAccount
                              ? 'Use another account'
                              : 'Go to sign in',
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      ),
    );
  }

  void prepareForAnotherAccount(
    BuildContext navigationContext,
    RememberMeCubit cubit,
  ) {
    if (!navigationContext.mounted) return;
    cubit.prepareForAnotherAccount();
    AppConstants.appCubit.clearAppData();
    navigationContext.go(Routes.registerScreen);
  }

  Future<void> continueWithSavedAccount(
    BuildContext context,
    BuildContext navigationContext,
    RememberMeCubit cubit,
  ) async {
    FocusScope.of(context).unfocus();
    final UserDataEntity? userData = cubit.state.userDataEntity;
    if (userData == null) return;

    final Either<Failure, Unit> saveSessionResult = await cubit
        .activateSavedAccount();
    if (saveSessionResult.isLeft()) {
      final Failure failure = saveSessionResult.swap().getOrElse(
        () => throw StateError('Expected a saved-session failure'),
      );
      showToast(
        text: 'This saved account could not be opened: ${failure.message}',
        state: ToastStates.error,
      );
      return;
    }
    if (!navigationContext.mounted) return;
    navigationContext.go(Routes.homeScreen, extra: userData);
  }

  Future<void> confirmAndRemoveSavedAccount(
    BuildContext context,
    RememberMeCubit cubit,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.person_remove_outlined,
          color: Theme.of(dialogContext).colorScheme.error,
        ),
        title: const Text('Remove saved account?'),
        content: const Text(
          'This account will be removed from this device. You can sign in again later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep account'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final RemoveSavedAccountResultEntity result = await cubit
        .removeSavedAccount();
    if (!result.savedAccountRemoved) {
      showToast(
        text:
            result.savedAccountRemovalFailure?.message ??
            result.sessionCleanupFailure?.message ??
            'Could not remove the saved account.',
        state: ToastStates.error,
      );
      return;
    }

    AppConstants.appCubit.clearAppData();
    if (result.sessionCleanupFailure != null) {
      showToast(
        text:
            'The saved account was removed, but session cleanup failed: ${result.sessionCleanupFailure!.message}',
        state: ToastStates.warning,
      );
    }
    if (!context.mounted) return;
    context.go(Routes.registerScreen);
  }

  static String firstName(String displayName) {
    final String firstName = displayName.split(RegExp(r'\s+')).first;
    return firstName.isEmpty ? 'your account' : firstName;
  }
}

class SavedAccountCard extends StatelessWidget {
  final String name;
  final String? email;
  final String? imageUrl;
  final VoidCallback onRemove;

  const SavedAccountCard({
    super.key,
    required this.name,
    required this.email,
    required this.imageUrl,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 6.w, 12.h),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          AccountAvatar(name: name, imageUrl: imageUrl),
          SizedBox(width: 13.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (email != null) ...[
                  SizedBox(height: 3.h),
                  Text(
                    email!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
                SizedBox(height: 7.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: colors.secondary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_user_rounded,
                        color: colors.secondary,
                        size: 13.r,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        'Saved on this device',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove saved account',
            onPressed: onRemove,
            icon: Icon(Icons.more_vert_rounded, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class AccountAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;

  const AccountAvatar({super.key, required this.name, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String initials = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final CircleAvatar fallback = CircleAvatar(
      radius: 29.r,
      backgroundColor: colors.primaryContainer,
      child: Text(
        initials.isEmpty ? '?' : initials,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: colors.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    if (imageUrl == null || imageUrl!.trim().isEmpty) return fallback;
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: imageUrl!,
        width: 58.r,
        height: 58.r,
        fit: BoxFit.cover,
        placeholder: (context, url) => fallback,
        errorWidget: (context, url, error) => fallback,
      ),
    );
  }
}

class SavedAccountUnavailable extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onRemove;

  const SavedAccountUnavailable({
    super.key,
    required this.message,
    required this.onRetry,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          width: 58.r,
          height: 58.r,
          decoration: BoxDecoration(
            color: colors.error.withValues(alpha: 0.10),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.cloud_off_rounded, color: colors.error),
        ),
        SizedBox(height: 14.h),
        Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
        SizedBox(height: 16.h),
        FilledButton.tonalIcon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Try again'),
        ),
        SizedBox(height: 8.h),
        TextButton.icon(
          onPressed: onRemove,
          icon: const Icon(Icons.person_remove_outlined),
          label: const Text('Remove saved account'),
        ),
      ],
    );
  }
}
