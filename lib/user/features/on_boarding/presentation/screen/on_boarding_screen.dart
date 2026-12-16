import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/features/on_boarding/presentation/controller/on_boarding_cubit.dart';
import 'package:shopping/user/features/on_boarding/presentation/controller/on_boarding_states.dart';

import 'widgets/on_boarding_page.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final OnBoardingCubit onBoardingCubit = context.read<OnBoardingCubit>();

    return BlocListener<OnBoardingCubit, OnBoardingStates>(
      listener: (BuildContext listenerContext, OnBoardingStates state) {
        if (state is NavigateToRegisterScreen) {
          listenerContext.go(AuthenticationRoutePaths.registerScreen);
        }
      },
      child: BlocSelector<OnBoardingCubit, OnBoardingStates, (int, bool)>(
        selector: (OnBoardingStates state) =>
            (state.currentPage, state.startLoading),
        builder: (BuildContext screenContext, (int, bool) screenState) {
          final int currentPage = screenState.$1;
          final bool startLoading = screenState.$2;
          final bool isLastPage = currentPage == OnBoardingCubit.pageCount - 1;
          final ColorScheme colors = Theme.of(screenContext).colorScheme;

          return Scaffold(
            body: SafeArea(
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(24.w, 18.h, 24.w, 24.h),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38.r,
                          height: 38.r,
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(13.r),
                          ),
                          child: Icon(
                            Icons.shopping_bag_rounded,
                            size: 21.r,
                            color: colors.primary,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          'Muzboot',
                          style: Theme.of(screenContext).textTheme.titleLarge,
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    Expanded(
                      child: PageView(
                        controller: onBoardingCubit.pageController,
                        onPageChanged: onBoardingCubit.onPageChanged,
                        physics: startLoading
                            ? const NeverScrollableScrollPhysics()
                            : const BouncingScrollPhysics(),
                        children: const [
                          OnBoardingPage(
                            icon: Icons.search_rounded,
                            title: 'Find things you’ll love',
                            description: 'Browse products and categories, and explore at your own pace.',
                          ),
                          OnBoardingPage(
                            icon: Icons.favorite_border_rounded,
                            title: 'Keep your favorites close',
                            description: 'Save products you like and come back to them whenever you’re ready.',
                          ),
                          OnBoardingPage(
                            icon: Icons.shopping_bag_outlined,
                            title: 'Start exploring',
                            description: 'Create an account or continue as a guest when you’re ready.',
                          ),
                        ],
                      ),
                    ),
                    Semantics(
                      label:
                          'Page ${currentPage + 1} of ${OnBoardingCubit.pageCount}',
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List<Widget>.generate(
                          OnBoardingCubit.pageCount,
                          (int pageIndex) => AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            width: currentPage == pageIndex ? 24.w : 8.r,
                            height: 8.r,
                            margin: EdgeInsets.symmetric(horizontal: 4.w),
                            decoration: BoxDecoration(
                              color: currentPage == pageIndex
                                  ? colors.primary
                                  : colors.outlineVariant,
                              borderRadius: BorderRadius.circular(99.r),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 22.h),
                    SizedBox(
                      width: double.infinity,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: SharedButton(
                          key: ValueKey(isLastPage),
                          text: isLastPage ? 'Get started' : 'Next',
                          icon: isLastPage
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                          isLoading: startLoading,
                          func: startLoading
                              ? null
                              : isLastPage
                              ? onBoardingCubit.completeOnBoarding
                              : onBoardingCubit.nextPage,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
