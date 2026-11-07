import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/authentication_design.dart';

import '../controller/remind_me_cubit.dart';
import '../controller/remind_me_states.dart';

class RemindMeScreen extends StatelessWidget {
  final UserDataEntity? userDataEntity;

  const RemindMeScreen({super.key, required this.userDataEntity});

  @override
  Widget build(BuildContext navigationContext) {
    final cubit = navigationContext.read<RemindMeCubit>();

    return BlocListener<RemindMeCubit, RemindMeStates>(
      listener: (context, state) {
        if (state is FailureState && state.shouldGoToLogin) {
          showToast(text: state.failure.message, state: ToastStates.error);
          navigationContext.go(Routes.registerScreen);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Your account')),
        body: AuthenticationBackdrop(
          child: SafeArea(
            top: false,
            child:
                BlocSelector<
                  RemindMeCubit,
                  RemindMeStates,
                  (bool isLoading, String? failureMessage)
                >(
                  selector: (state) => (
                    state.startLoading,
                    state is FailureState ? state.failure.message : null,
                  ),
                  builder: (context, state) {
                    if (state.$1) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final savedUser =
                        cubit.navigationUserDataEntity?.userEntity;
                    final displayName = cubit.name?.trim().isNotEmpty == true
                        ? cubit.name!.trim()
                        : 'Saved account';
                    final email = savedUser?.email.trim();
                    final hasSavedAccount = savedUser != null;

                    return LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsetsDirectional.fromSTEB(
                          20.w,
                          14.h,
                          20.w,
                          28.h,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: constraints.maxWidth > 540
                                  ? 500
                                  : constraints.maxWidth,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Center(
                                  child: AuthenticationMotionBadge(
                                    lottieName: 'remindMeLottie',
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
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            _SavedAccountCard(
                                              name: displayName,
                                              email: email?.isNotEmpty == true
                                                  ? email!
                                                  : null,
                                              imageUrl: cubit.image,
                                              onRemove: () =>
                                                  _confirmAndRemoveSavedAccount(
                                                    navigationContext,
                                                    cubit,
                                                  ),
                                            ),
                                            SizedBox(height: 20.h),
                                            SharedButton(
                                              text:
                                                  'Continue as ${_firstName(displayName)}',
                                              icon: Icons.arrow_forward_rounded,
                                              func: () =>
                                                  _continueWithSavedAccount(
                                                    context,
                                                    navigationContext,
                                                    cubit,
                                                  ),
                                            ),
                                          ],
                                        )
                                      : _SavedAccountUnavailable(
                                          message:
                                              state.$2 ??
                                              'Unable to load your saved account.',
                                          onRetry: () =>
                                              cubit.getUserData(userData: null),
                                        ),
                                ),
                                SizedBox(height: 16.h),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    AppConstants.appCubit.clearAppData();
                                    navigationContext.go(Routes.registerScreen);
                                  },
                                  icon: const Icon(
                                    Icons.switch_account_outlined,
                                  ),
                                  label: Text(
                                    hasSavedAccount
                                        ? 'Use another account'
                                        : 'Go to sign in',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
          ),
        ),
      ),
    );
  }

  Future<void> _continueWithSavedAccount(
    BuildContext context,
    BuildContext navigationContext,
    RemindMeCubit cubit,
  ) async {
    FocusScope.of(context).unfocus();
    final saveSessionResult = await AppConstants.cacheHelper.saveData(
      key: AppConstants.cacheHelper.isLoggedIn,
      value: true,
    );
    if (saveSessionResult.isLeft()) {
      final failure = saveSessionResult.swap().getOrElse(
        () => throw Exception(),
      );
      showToast(
        text:
            'Login succeeded, but this session could not be saved: ${failure.message}',
        state: ToastStates.warning,
      );
    }
    if (!navigationContext.mounted) return;
    navigationContext.go(
      Routes.homeScreen,
      extra: cubit.navigationUserDataEntity,
    );
  }

  Future<void> _confirmAndRemoveSavedAccount(
    BuildContext context,
    RemindMeCubit cubit,
  ) async {
    final confirmed = await showDialog<bool>(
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

    final result = await cubit.removeSavedAccount();
    if (!result.savedAccountRemoved) {
      showToast(
        text:
            result.savedAccountRemovalFailure?.message ??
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

  static String _firstName(String displayName) {
    final firstName = displayName.split(RegExp(r'\s+')).first;
    return firstName.isEmpty ? 'your account' : firstName;
  }
}

class _SavedAccountCard extends StatelessWidget {
  final String name;
  final String? email;
  final String? imageUrl;
  final VoidCallback onRemove;

  const _SavedAccountCard({
    required this.name,
    required this.email,
    required this.imageUrl,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 6.w, 12.h),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          _AccountAvatar(name: name, imageUrl: imageUrl),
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

class _AccountAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;

  const _AccountAvatar({required this.name, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final initials = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final fallback = CircleAvatar(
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

class _SavedAccountUnavailable extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _SavedAccountUnavailable({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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
      ],
    );
  }
}
