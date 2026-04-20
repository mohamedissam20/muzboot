import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/components/start_slide_fade_animation_component.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';

import '../../../../../../core/utils/color_manager.dart';
import '../../../../../../core/utils/text_styles.dart';
import '../../controller/register_states.dart';

class LoginAndSignupTapBar extends StatelessWidget {
  const LoginAndSignupTapBar({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterCubit cubit = context.read<RegisterCubit>();
    return BlocSelector<RegisterCubit, RegisterStates, bool>(
      selector: (RegisterStates state) => state.startLoading,
      builder: (BuildContext tabsContext, bool isLoading) => StartSlideFadeAnimationComponent(
        widgetIndexInAllAnimatedComponents: 3,
        slideVertically: false,
        startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically: true,
        performTheAnimation: cubit.performTheAnimation,
        child: AbsorbPointer(
          absorbing: isLoading,
          child: TabBar(
            onTap: isLoading
                ? null
                : (int selectedIndex) {
              cubit.tapsToggle(selectedIndex: selectedIndex);
            },
            indicatorColor: ColorManager.appMainColor(context: tabsContext),
            indicatorWeight: .1,
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: [
              Tab(
                icon: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.login,
                      color: ColorManager.themeReverseColor(context: tabsContext),
                      size: 24.r,
                    ),
                    Text(" Login", style: TextStyles.font20Medium(context: tabsContext)),
                  ],
                ),
              ),
              Tab(
                icon: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.person_add_alt_1,
                      color: ColorManager.themeReverseColor(context: tabsContext),
                      size: 24.r,
                    ),
                    Text(" Sign up", style: TextStyles.font20Medium(context: tabsContext)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
