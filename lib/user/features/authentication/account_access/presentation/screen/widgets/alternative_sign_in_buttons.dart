import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class AlternativeSignInButtons extends StatelessWidget {
  const AlternativeSignInButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final AccountAccessCubit cubit = context.read<AccountAccessCubit>();
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isSupabaseConfigured = cubit.configuration.isConfigured;
    return BlocSelector<
      AccountAccessCubit,
      AccountAccessState,
      (bool isPhoneMode, bool isBusy)
    >(
      selector: (AccountAccessState state) => (state.isPhoneMode, state.isBusy),
      builder:
          (BuildContext context, (bool isPhoneMode, bool isBusy) signInState) {
            final bool isPhoneMode = signInState.$1;
            final bool isBusy = signInState.$2;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Divider(color: colors.outlineVariant)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Text(
                        'OR CONTINUE WITH',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: colors.outlineVariant)),
                  ],
                ),
                SizedBox(height: 14.h),
                Row(
                  children: [
                    if (!isPhoneMode) ...[
                      Expanded(
                        child: AlternativeSignInButton(
                          label: 'Phone',
                          mark: Icon(Icons.phone_iphone_rounded, size: 23.r),
                          brandColor: colors.primary,
                          onPressed: isBusy || !isSupabaseConfigured
                              ? null
                              : () => cubit.setPhoneMode(value: true),
                        ),
                      ),
                      SizedBox(width: 8.w),
                    ],
                    Expanded(
                      child: AlternativeSignInButton(
                        label: 'Apple',
                        mark: Icon(Icons.apple, size: 23.r),
                        brandColor: colors.onSurface,
                        onPressed: isBusy || !isSupabaseConfigured
                            ? null
                            : () => cubit.startOAuthSignIn(
                                provider: OAuthProvider.apple,
                              ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: AlternativeSignInButton(
                        label: 'Google',
                        mark: const GoogleBrandMark(),
                        brandColor: const Color(0xFF4285F4),
                        onPressed: isBusy || !isSupabaseConfigured
                            ? null
                            : () => cubit.startOAuthSignIn(
                                provider: OAuthProvider.google,
                              ),
                      ),
                    ),
                  ],
                ),
                BlocSelector<AccountAccessCubit, AccountAccessState, bool>(
                  selector: (AccountAccessState state) =>
                      state.status == AccountAccessStatus.oauthWaiting,
                  builder: (BuildContext context, bool isWaiting) {
                    if (!isWaiting) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(top: 8.h),
                      child: TextButton(
                        onPressed: cubit.cancelOAuthSignIn,
                        child: const Text('Cancel sign-in'),
                      ),
                    );
                  },
                ),
              ],
            );
          },
    );
  }
}

class AlternativeSignInButton extends StatelessWidget {
  final String label;
  final Widget mark;
  final Color brandColor;
  final VoidCallback? onPressed;

  const AlternativeSignInButton({
    super.key,
    required this.label,
    required this.mark,
    required this.brandColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Tooltip(
      message: 'Continue with $label',
      child: SizedBox(
        height: 68.h,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: brandColor,
            disabledForegroundColor: brandColor,
            side: BorderSide(color: colors.outlineVariant),
            padding: EdgeInsets.symmetric(vertical: 7.h, horizontal: 2.w),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14.r),
            ),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              mark,
              SizedBox(height: 4.h),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GoogleBrandMark extends StatelessWidget {
  const GoogleBrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (Rect bounds) => const SweepGradient(
        colors: <Color>[
          Color(0xFF4285F4),
          Color(0xFF34A853),
          Color(0xFFFBBC05),
          Color(0xFFEA4335),
          Color(0xFF4285F4),
        ],
      ).createShader(bounds),
      child: Text(
        'G',
        style: TextStyle(
          color: Colors.white,
          fontSize: 24.r,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
