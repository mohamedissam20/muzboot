import 'package:go_router/go_router.dart';
import 'package:shopping/user/features/splash/presentation/controller/splash_cubit.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../shared/start_animation/custom_slide_fade_in_animation.dart';
import '../controller/splash_states.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    final SplashCubit cubit = navigationContext.read<SplashCubit>();

    return BlocListener<SplashCubit, SplashStates>(
      listener: (BuildContext listenerContext, SplashStates state) {
        if (state is NavigateTo) {
          navigationContext.go(state.route);
        }
      },
      child: Scaffold(
        appBar: AppBar(toolbarHeight: 0, backgroundColor: Colors.transparent),
        body: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomSlideFadeInAnimation(
                animationDelay: Duration(milliseconds: 0 * 100),
                slideAxis: SlideAxis.x,
                slideFromOffset: -0.1,
                animate: cubit.performTheAnimation,
                // onComplete: (_){
                //   cubit.performTheAnimation = false;
                // },
                child: Column(
                  children: [
                    Image(
                      image: AssetImage(
                        Theme.of(navigationContext).brightness ==
                                Brightness.dark
                            ? "assets/images/my_splash_header_dark.jpg"
                            : "assets/images/my_splash_header.jpg",
                      ),
                      fit: BoxFit.cover,
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0.r),
                      child: Divider(
                        height: 0,
                        color:
                            Theme.of(navigationContext).brightness ==
                                Brightness.dark
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              CustomSlideFadeInAnimation(
                animationDelay: Duration(milliseconds: 2 * 100),
                slideAxis: SlideAxis.y,
                slideFromOffset: 0.1,
                animate: cubit.performTheAnimation,
                child: Padding(
                  padding: EdgeInsets.all(20.r),
                  child: Column(
                    children: [
                      Stack(
                        alignment: AlignmentGeometry.directional(
                          0,
                          0,
                        ), // AlignmentGeometry.center
                        children: [
                          Opacity(
                            opacity: 0.2,
                            child: Image(
                              image: AssetImage("assets/images/gmail_icon.png"),
                              fit: BoxFit.cover,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image(
                                image: AssetImage(
                                  Theme.of(navigationContext).brightness ==
                                          Brightness.dark
                                      ? "assets/images/my_splash_body_dark.png"
                                      : "assets/images/my_splash_body.png",
                                ),
                                fit: BoxFit.cover,
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                "منصة النائب أيمن الصفتي الإلكترونية",
                                style: Theme.of(navigationContext)
                                    .textTheme
                                    .labelLarge!
                                    .copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 22.r,
                                    ),
                              ),
                              Text(
                                "هنا يتم الرد علي طلبات تخص الصالح العام او الخاص أو اي شكاوي اخري تخص محافظة الفيوم",
                                style: Theme.of(navigationContext)
                                    .textTheme
                                    .bodyLarge!
                                    .copyWith(fontWeight: FontWeight.w200),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ],
                      ),
                      BlocSelector<SplashCubit, SplashStates, bool>(
                        selector: (SplashStates state) => state.startIndicator,
                        builder: (BuildContext _, bool startIndicator) {
                          return ConditionalBuilder(
                            condition: startIndicator,
                            builder: (_) => Column(
                              children: [
                                SizedBox(height: 40.h),
                                CustomSlideFadeInAnimation(
                                  animationDelay: Duration(
                                    milliseconds: 0 * 100,
                                  ),
                                  slideAxis: SlideAxis.y,
                                  slideFromOffset: 0.9,
                                  animate: cubit.performTheAnimation,
                                  onComplete: (_) {
                                    cubit.performTheAnimation = false;
                                  },
                                  child: LinearProgressIndicator(),
                                ),
                              ],
                            ),
                            fallback: (_) => SizedBox.shrink(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              CustomSlideFadeInAnimation(
                animationDelay: Duration(milliseconds: 0 * 100),
                slideAxis: SlideAxis.x,
                slideFromOffset: 0.1,
                animate: cubit.performTheAnimation,
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0.r),
                      child: Divider(
                        height: 0,
                        color:
                            Theme.of(navigationContext).brightness ==
                                Brightness.dark
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                    Image(
                      image: AssetImage(
                        Theme.of(navigationContext).brightness ==
                                Brightness.dark
                            ? "assets/images/my_splash_footer_dark.jpg"
                            : "assets/images/my_splash_footer.jpg",
                      ),
                      fit: BoxFit.cover,
                    ),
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
