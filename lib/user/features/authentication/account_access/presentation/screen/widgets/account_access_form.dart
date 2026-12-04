import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/text_form_fields/email/email_form_field.dart';
import 'package:shopping/user/core/text_form_fields/password/password_form_field.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class AccountAccessForm extends StatelessWidget {
  final bool isSupabaseConfigured;

  const AccountAccessForm({super.key, required this.isSupabaseConfigured});

  @override
  Widget build(BuildContext context) {
    final AccountAccessCubit cubit = context.read<AccountAccessCubit>();
    return BlocSelector<
      AccountAccessCubit,
      AccountAccessState,
      (bool isCreatingAccount, bool isBusy)
    >(
      selector: (AccountAccessState state) =>
          (state.isCreatingAccount, state.isBusy),
      builder:
          (
            BuildContext context,
            (bool isCreatingAccount, bool isBusy) formState,
          ) {
            final bool isCreatingAccount = formState.$1;
            final bool isBusy = formState.$2;
            return Column(
              key: const ValueKey<String>('account-access-form'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AccountModeToggle(
                  isCreatingAccount: isCreatingAccount,
                  isEnabled: !isBusy,
                  onChanged: (bool value) =>
                      cubit.setCreatingAccount(value: value),
                ),
                SizedBox(height: 22.h),
                EmailFormField(
                  cubit: cubit.emailFormFieldCubit,
                  isEnabled: !isBusy,
                  labelText: 'Email address',
                  autofillHints: const <String>[AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  onChanged: (String value) =>
                      cubit.markEmailEdited(email: value),
                ),
                SizedBox(height: 14.h),
                PasswordFormField(
                  cubit: cubit.passwordFormFieldCubit,
                  isEnabled: !isBusy,
                  isConfirmPassword: false,
                  hasLabel: true,
                  minimumLength: isCreatingAccount ? 8 : 1,
                  minimumLengthErrorText: isCreatingAccount
                      ? 'Use at least 8 characters.'
                      : 'Enter your password.',
                  textInputAction: isCreatingAccount
                      ? TextInputAction.next
                      : TextInputAction.done,
                  autofillHints: isCreatingAccount
                      ? const <String>[AutofillHints.newPassword]
                      : const <String>[AutofillHints.password],
                  onFieldSubmitted: isCreatingAccount
                      ? null
                      : (String submittedValue) {
                          cubit.passwordFormFieldCubit.controller.text =
                              submittedValue;
                          cubit.submitEmail();
                        },
                ),
                if (isCreatingAccount) ...[
                  SizedBox(height: 14.h),
                  PasswordFormField(
                    cubit: cubit.confirmPasswordFormFieldCubit,
                    isEnabled: !isBusy,
                    isConfirmPassword: true,
                    hasLabel: true,
                    matchWithController:
                        cubit.passwordFormFieldCubit.controller,
                    minimumLength: 8,
                    minimumLengthErrorText: 'Use at least 8 characters.',
                    mismatchErrorText: 'Passwords do not match.',
                    textInputAction: TextInputAction.done,
                    autofillHints: const <String>[AutofillHints.newPassword],
                    onFieldSubmitted: (String submittedValue) {
                      cubit.confirmPasswordFormFieldCubit.controller.text =
                          submittedValue;
                      cubit.submitEmail();
                    },
                  ),
                ],
                if (!isCreatingAccount) ...[
                  SizedBox(height: 8.h),
                  RememberEmailAndRecoveryRow(
                    isSupabaseConfigured: isSupabaseConfigured,
                  ),
                ],
                SizedBox(height: 14.h),
                SharedButton(
                  text: isCreatingAccount ? 'Create account' : 'Sign in',
                  icon: isCreatingAccount
                      ? Icons.person_add_alt_1_rounded
                      : Icons.login_rounded,
                  isLoading: isBusy,
                  func: isBusy || !isSupabaseConfigured
                      ? null
                      : cubit.submitEmail,
                ),
              ],
            );
          },
    );
  }
}

class AccountModeToggle extends StatelessWidget {
  final bool isCreatingAccount;
  final bool isEnabled;
  final ValueChanged<bool> onChanged;

  const AccountModeToggle({
    super.key,
    required this.isCreatingAccount,
    required this.isEnabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Authentication method',
      child: Container(
        padding: EdgeInsets.all(4.r),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Row(
          children: [
            AccountModeToggleButton(
              label: 'Sign in',
              icon: Icons.login_rounded,
              isSelected: !isCreatingAccount,
              isEnabled: isEnabled,
              onTap: () => onChanged(false),
            ),
            AccountModeToggleButton(
              label: 'Create account',
              icon: Icons.person_add_alt_1_rounded,
              isSelected: isCreatingAccount,
              isEnabled: isEnabled,
              onTap: () => onChanged(true),
            ),
          ],
        ),
      ),
    );
  }
}

class AccountModeToggleButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback onTap;

  const AccountModeToggleButton({
    super.key,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.isEnabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        enabled: isEnabled,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: isSelected
                ? colors.surfaceContainerLowest
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: colors.shadow.withValues(alpha: 0.08),
                      blurRadius: 10.r,
                      offset: Offset(0, 3.r),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isEnabled ? onTap : null,
              borderRadius: BorderRadius.circular(14.r),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 13.h, horizontal: 8.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 18.r,
                      color: isSelected
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    ),
                    SizedBox(width: 7.w),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: isSelected
                              ? colors.onSurface
                              : colors.onSurfaceVariant,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RememberEmailAndRecoveryRow extends StatelessWidget {
  final bool isSupabaseConfigured;

  const RememberEmailAndRecoveryRow({
    super.key,
    required this.isSupabaseConfigured,
  });

  @override
  Widget build(BuildContext context) {
    final AccountAccessCubit cubit = context.read<AccountAccessCubit>();
    return BlocSelector<
      AccountAccessCubit,
      AccountAccessState,
      (bool isRememberingEmail, bool isBusy)
    >(
      selector: (AccountAccessState state) =>
          (state.isRememberingEmail, state.isBusy),
      builder:
          (
            BuildContext context,
            (bool isRememberingEmail, bool isBusy) preferencesState,
          ) {
            final bool isRememberingEmail = preferencesState.$1;
            final bool isBusy = preferencesState.$2;
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.only(end: 12.w),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: isRememberingEmail,
                        onChanged: isBusy
                            ? null
                            : (bool? value) {
                                cubit.setRememberingEmail(
                                  value: value ?? false,
                                );
                              },
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(8.r),
                        onTap: isBusy
                            ? null
                            : () => cubit.setRememberingEmail(
                                value: !isRememberingEmail,
                              ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text('Remember email'),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: isBusy || !isSupabaseConfigured
                      ? null
                      : cubit.requestPasswordRecoveryFromEmailField,
                  child: const Text('Forgot password?'),
                ),
              ],
            );
          },
    );
  }
}
