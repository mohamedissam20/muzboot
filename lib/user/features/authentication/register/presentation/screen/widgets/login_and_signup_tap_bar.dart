import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

class LoginAndSignupTapBar extends StatelessWidget {
  const LoginAndSignupTapBar({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();
    final ColorScheme colors = Theme.of(context).colorScheme;

    return BlocSelector<
      RegisterCubit,
      RegisterStates,
      (int selectedIndex, bool isLoading)
    >(
      selector: (state) => (state.selectedIndex, state.startLoading),
      builder: (context, state) {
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
                RegisterTabOption(
                  label: 'Sign in',
                  icon: Icons.login_rounded,
                  selected: state.$1 == 0,
                  enabled: !state.$2,
                  onTap: () => cubit.tapsToggle(selectedIndex: 0),
                ),
                RegisterTabOption(
                  label: 'Create account',
                  icon: Icons.person_add_alt_1_rounded,
                  selected: state.$1 == 1,
                  enabled: !state.$2,
                  onTap: () => cubit.tapsToggle(selectedIndex: 1),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class RegisterTabOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const RegisterTabOption({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        enabled: enabled,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: selected
                ? colors.surfaceContainerLowest
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: selected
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
              onTap: enabled ? onTap : null,
              borderRadius: BorderRadius.circular(14.r),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 13.h, horizontal: 8.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 18.r,
                      color: selected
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
                          color: selected
                              ? colors.onSurface
                              : colors.onSurfaceVariant,
                          fontWeight: selected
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
