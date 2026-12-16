import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/modules/authentication/features/register/controller/register_cubit.dart';
import 'package:shopping/user/modules/authentication/features/register/controller/register_states.dart';

class RegisterToggle extends StatelessWidget {
  const RegisterToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit registerCubit = context.read<RegisterCubit>();
    final ColorScheme colors = Theme.of(context).colorScheme;

    return BlocSelector<RegisterCubit, RegisterStates, (int, bool)>(
      selector: (RegisterStates state) =>
          (state.selectedIndex, state.isAnyActionLoading),
      builder: (BuildContext toggleContext, (int, bool) toggleState) {
        final int selectedIndex = toggleState.$1;
        final bool isAnyActionLoading = toggleState.$2;

        return StartSlideFadeAnimationComponent(
          key: ValueKey('register-toggle-$selectedIndex'),
          widgetIndexInAllAnimatedComponents: 3,
          slideVertically: true,
          startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
              true,
          performTheAnimation: registerCubit.shouldAnimateSelectedFlow,
          child: Semantics(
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
                  RegisterToggleOption(
                    label: 'Log in',
                    icon: Icons.login_rounded,
                    selected: selectedIndex == RegisterCubit.signInIndex,
                    enabled: !isAnyActionLoading,
                    onTap: () => registerCubit.tapsToggle(
                      selectedIndex: RegisterCubit.signInIndex,
                    ),
                  ),
                  RegisterToggleOption(
                    label: 'Create account',
                    icon: Icons.person_add_alt_1_rounded,
                    selected: selectedIndex == RegisterCubit.signUpIndex,
                    enabled: !isAnyActionLoading,
                    onTap: () => registerCubit.tapsToggle(
                      selectedIndex: RegisterCubit.signUpIndex,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class RegisterToggleOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const RegisterToggleOption({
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
