import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/modules/authentication/features/register/controller/register_cubit.dart';
import 'package:shopping/user/modules/authentication/features/register/controller/register_states.dart';

class RegisterContinueAsGuestButton extends StatelessWidget {
  const RegisterContinueAsGuestButton({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit registerCubit = context.read<RegisterCubit>();
    final ColorScheme colors = Theme.of(context).colorScheme;

    return BlocSelector<
      RegisterCubit,
      RegisterStates,
      ({
        bool isContinuingAsGuest,
        bool isAnyActionLoading,
        int selectedIndex,
        bool shouldAnimateRegister,
      })
    >(
      selector: (RegisterStates state) => (
        isContinuingAsGuest: state.isContinuingAsGuest,
        isAnyActionLoading: state.isAnyActionLoading,
        selectedIndex: state.selectedIndex,
        shouldAnimateRegister: state.shouldAnimateRegister,
      ),
      builder:
          (
            BuildContext buttonContext,
            ({
              bool isContinuingAsGuest,
              bool isAnyActionLoading,
              int selectedIndex,
              bool shouldAnimateRegister,
            })
            state,
          ) => Column(
            children: [
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(child: Divider(color: colors.outlineVariant)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: Text(
                      'OR',
                      style: Theme.of(buttonContext).textTheme.labelSmall
                          ?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                          ),
                    ),
                  ),
                  Expanded(child: Divider(color: colors.outlineVariant)),
                ],
              ),
              SizedBox(height: 12.h),
              StartSlideFadeAnimationComponent(
                key: ValueKey(
                  'register-continue-as-guest-${state.selectedIndex}',
                ),
                widgetIndexInAllAnimatedComponents: 9,
                slideVertically: true,
                startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
                    true,
                performTheAnimation: state.shouldAnimateRegister,
                onLastComponentBuilt:
                    registerCubit.stopRegisterAnimationAfterLastComponentBuilt,
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: /*state.isAnyActionLoading ? null : registerCubit.continueAsGuest*/
                        () => context.go(Routes.basicInfoScreen),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.onSurface,
                      side: BorderSide(color: colors.outline),
                      minimumSize: Size.fromHeight(54.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 12.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    icon: state.isContinuingAsGuest
                        ? SizedBox.square(
                            dimension: 18.r,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.primary,
                            ),
                          )
                        : Icon(Icons.visibility_outlined, size: 19.r),
                    label: Text(
                      state.isContinuingAsGuest
                          ? 'Please wait...'
                          : 'Continue as a guest',
                      textAlign: TextAlign.center,
                      style: Theme.of(buttonContext).textTheme.labelLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          ),
    );
  }
}
