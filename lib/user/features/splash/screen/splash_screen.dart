import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:shopping/user/core/components/custom_slide_fade_in_animation.dart';
import 'package:shopping/user/features/splash/controller/splash_cubit.dart';

import '../../../core/router/routes.dart';
import '../controller/splash_states.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    final SplashCubit cubit = navigationContext.read<SplashCubit>();

    return BlocListener<SplashCubit, SplashStates>(
      listener: (BuildContext listenerContext, SplashStates state) {
        if (state is NavigateTo) {
          // to make logout animation not working because it will make comeFrom != null
          navTracker.toPath = Routes.splashScreen;
          navigationContext.trackedGo(state.route);
        }
      },
      child: Scaffold(
        appBar: AppBar(toolbarHeight: 0, backgroundColor: Colors.transparent),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomSlideFadeInAnimation(
                animationDelay: Duration(milliseconds: 0 * 100),
                slideAxis: SlideAxis.x,
                slideFromOffset: 0,
                animate: cubit.performTheAnimation,
                onComplete: (_) {
                  cubit.performTheAnimation = false;
                },
                child: Lottie.asset(
                  'assets/lotties/splash_lottie.json',
                  fit: BoxFit.cover,
                ),
              ),

              SizedBox(height: 10.h),
              BlocSelector<SplashCubit, SplashStates, bool>(
                selector: (SplashStates state) => state.startIndicator,
                builder: (BuildContext _, bool startIndicator) {
                  return ConditionalBuilder(
                    condition: startIndicator,
                    builder: (_) => CustomSlideFadeInAnimation(
                      animationDelay: Duration(milliseconds: 0 * 100),
                      slideAxis: SlideAxis.y,
                      slideFromOffset: 0.8,
                      animate: cubit.performTheAnimation,
                      onComplete: (_) {
                        cubit.performTheAnimation = false;
                      },
                      child: LinearProgressIndicator(),
                    ),
                    fallback: (_) => SizedBox.shrink(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
