import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_tab_view/scrollable_tab_view.dart';
import 'package:shopping/shared/Themes/color_manager.dart';
import 'package:shopping/shared/Themes/text_styles.dart';
import 'package:shopping/user/core/app_cubit/presentation/controller/app_states.dart';
import 'package:shopping/user/core/constants.dart';
import 'package:shopping/user/core/routes.dart';
import 'package:shopping/shared/components/shared_button.dart';
import 'package:shopping/user/features/authentication/presentation/register/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/presentation/register/controller/register_states.dart';
import '../../../../../../shared/app_constants.dart';
import '../../../../../../shared/components/custom_slide_fade_in_animation.dart';
import '../../../../../../shared/text_form_fields/create_account_email/create_account_email_form_field.dart';
import '../../../../../../shared/text_form_fields/email/email_form_field.dart';
import '../../../../../../shared/text_form_fields/password/password_form_field.dart';
import '../../check_email/screen/check_mail_screen.dart';
import '../../widgets.dart';

class RegisterScreen extends StatelessWidget {
  final bool? guestMode;
  const RegisterScreen({super.key, this.guestMode});

  @override
  Widget build(BuildContext navigationContext) {
    final RegisterCubit cubit = navigationContext.read<RegisterCubit>();

    return BlocListener<RegisterCubit, RegisterStates>(
      listener: (BuildContext listenerContext, RegisterStates state) {
        if (state is NavigateToHomeScreen) {
          if (Constants.user != null) {
            Routes.resetTo(Routes.homeScreen);
          }
        } else if (state is NavigateToSendEmailScreen) {
          navigationContext
              .push(
                Routes.checkMailScreen,
                extra: EmailParametersModel(
                  email: state.email,
                  isComingFromForgetPasswordScreen: false,
                ),
              )
              .then((_) {
                cubit.handleReturnToRegisterPage();
              });
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: SizedBox.shrink(),
          title: BlocSelector<RegisterCubit, RegisterStates, int>(
            selector: (RegisterStates state) => state.selectedIndex,
            builder: (BuildContext appBarContext, int selectedIndex) {
              return CustomSlideFadeInAnimation(
                animationDelay: Duration(milliseconds: 0 * 100),
                slideAxis: SlideAxis.x,
                slideFromOffset: -0.1,
                animate: cubit.performTheAnimation,
                child: Text(selectedIndex == 0 ? "Login" : "Sign Up"),
              );
            },
          ),
          actions: guestMode != true
              ? null
              : [
                  BlocSelector<RegisterCubit, RegisterStates, bool>(
                    selector: (RegisterStates state) => state.startLoading,
                    builder: (_, bool isLoading) => IconButton(
                      onPressed: isLoading
                          ? null
                          : () {
                              navigationContext.pop();
                            },
                      padding: EdgeInsetsDirectional.zero,
                      icon: Icon(
                        Icons.cancel_outlined,
                        size: 24.r,
                        color: isLoading
                            ? ColorManager.grey(context: navigationContext)
                            : ColorManager.appMainColor(
                                context: navigationContext,
                              ),
                      ),
                    ),
                  ),
                ],
        ),
        body: DefaultTabController(
          initialIndex: 0,
          length: 2,
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsetsDirectional.all(8.r),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      BlocSelector<RegisterCubit, RegisterStates, bool>(
                        selector: (state) => state.startLoading,
                        builder: (_, bool isLoading) {
                          return ConditionalBuilder(
                            condition: isLoading,
                            builder: (_) => const LinearProgressIndicator(),
                            fallback: (_) => const SizedBox.shrink(),
                          );
                        },
                      ),
                      CustomSlideFadeInAnimation(
                        animationDelay: Duration(milliseconds: 1 * 100),
                        slideAxis: SlideAxis.x,
                        slideFromOffset: 0.1,
                        animate: cubit.performTheAnimation,
                        child: AuthenticationWidgets.logo(
                          lottieName: 'signUpLottie',
                        ),
                      ),
                      SizedBox(height: 16.h),
                      BlocSelector<RegisterCubit, RegisterStates, bool>(
                        selector: (RegisterStates state) => state.startLoading,
                        builder: (BuildContext tabsContext, bool isLoading) =>
                            CustomSlideFadeInAnimation(
                              animationDelay: Duration(milliseconds: 2 * 100),
                              slideAxis: SlideAxis.x,
                              slideFromOffset: 0.1,
                              animate: cubit.performTheAnimation,
                              child: AbsorbPointer(
                                absorbing: isLoading,
                                child: TabBar(
                                  onTap: isLoading
                                      ? null
                                      : (int selectedIndex) {
                                          cubit.tapsToggle(
                                            selectedIndex: selectedIndex,
                                          );
                                        },
                                  indicatorColor: ColorManager.appMainColor(
                                    context: tabsContext,
                                  ),
                                  indicatorWeight: .1,
                                  indicatorSize: TabBarIndicatorSize.tab,
                                  tabs: [
                                    Tab(
                                      icon: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.login,
                                            color:
                                                ColorManager.themeReverseColor(
                                                  context: tabsContext,
                                                ),
                                            size: 24.r,
                                          ),
                                          Text(
                                            " Login",
                                            style: TextStyles.font20Medium(
                                              context: tabsContext,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Tab(
                                      icon: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.person_add_alt_1,
                                            color:
                                                ColorManager.themeReverseColor(
                                                  context: tabsContext,
                                                ),
                                            size: 24.r,
                                          ),
                                          Text(
                                            " Sign up",
                                            style: TextStyles.font20Medium(
                                              context: tabsContext,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                      ),
                      SizedBox(height: 16.h),
                      BlocSelector<
                        RegisterCubit,
                        RegisterStates,
                        FormBlocSelectorModel
                      >(
                        selector: (RegisterStates state) =>
                            FormBlocSelectorModel(
                              startLoading: state.startLoading,
                              selectedIndex: state.selectedIndex,
                            ),
                        builder:
                            (
                              BuildContext tabBarViewContext,
                              FormBlocSelectorModel formBlocSelectorModel,
                            ) => ScrollableTabView(
                              selectedIndex:
                                  formBlocSelectorModel.selectedIndex,
                              children: [
                                Column(
                                  children: [
                                    CustomSlideFadeInAnimation(
                                      animationDelay: Duration(
                                        milliseconds: 3 * 100,
                                      ),
                                      slideAxis: SlideAxis.x,
                                      slideFromOffset: 0.1,
                                      animate: cubit.performTheAnimation,
                                      child: AuthenticationWidgets.title(
                                        context: tabBarViewContext,
                                        text: "Welcome back!",
                                      ),
                                    ),
                                    CustomSlideFadeInAnimation(
                                      animationDelay: Duration(
                                        milliseconds: 3 * 100,
                                      ),
                                      slideAxis: SlideAxis.x,
                                      slideFromOffset: 0.1,
                                      animate: cubit.performTheAnimation,
                                      child: AuthenticationWidgets.body(
                                        context: tabBarViewContext,
                                        text:
                                            "We are happy to see you again, Enter your email and password",
                                      ),
                                    ),
                                    SizedBox(height: 16.h),
                                    CustomSlideFadeInAnimation(
                                      animationDelay: Duration(
                                        milliseconds: 4 * 100,
                                      ),
                                      slideAxis: SlideAxis.x,
                                      slideFromOffset: 0.1,
                                      animate: cubit.performTheAnimation,
                                      child: EmailFormField(
                                        cubit: cubit.emailFormFieldCubit,
                                        fullPageContextForFocusNodes:
                                            tabBarViewContext,
                                        nextFocus: cubit
                                            .passwordFormFieldCubit
                                            .focusNode,
                                        isEnabled:
                                            !formBlocSelectorModel.startLoading,
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    CustomSlideFadeInAnimation(
                                      animationDelay: Duration(
                                        milliseconds: 4 * 100,
                                      ),
                                      slideAxis: SlideAxis.x,
                                      slideFromOffset: -0.1,
                                      animate: cubit.performTheAnimation,
                                      child: PasswordFormField(
                                        cubit: cubit.passwordFormFieldCubit,
                                        fullPageContextForFocusNodes:
                                            tabBarViewContext,
                                        nextFocus: null,
                                        isEnabled:
                                            !formBlocSelectorModel.startLoading,
                                        isConfirmPassword: false,
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    CustomSlideFadeInAnimation(
                                      animationDelay: Duration(
                                        milliseconds: 4 * 100,
                                      ),
                                      slideAxis: SlideAxis.x,
                                      slideFromOffset: 0.1,
                                      animate: cubit.performTheAnimation,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              BlocSelector<
                                                RegisterCubit,
                                                RegisterStates,
                                                RemindMeModel
                                              >(
                                                selector: (state) =>
                                                    RemindMeModel(
                                                      remindMe: state.remindMe,
                                                      startLoading:
                                                          state.startLoading,
                                                    ),
                                                builder:
                                                    (
                                                      BuildContext theContext,
                                                      RemindMeModel
                                                      remindMeModel,
                                                    ) {
                                                      return SizedBox(
                                                        height: 20.r,
                                                        width: 20.r,
                                                        child: Checkbox(
                                                          value: remindMeModel
                                                              .remindMe,
                                                          activeColor:
                                                              Colors.blue,
                                                          onChanged:
                                                              remindMeModel
                                                                  .startLoading
                                                              ? null
                                                              : (value) {
                                                                  cubit
                                                                      .remindMeLater(
                                                                        value,
                                                                      );
                                                                },
                                                        ),
                                                      );
                                                    },
                                              ),
                                              SizedBox(width: 5.w),
                                              Text(
                                                "Remember Me",
                                                style: TextStyles.font15Regular(
                                                  context: tabBarViewContext,
                                                ),
                                              ),
                                            ],
                                          ),
                                          CustomSlideFadeInAnimation(
                                            animationDelay: Duration(
                                              milliseconds: 4 * 100,
                                            ),
                                            slideAxis: SlideAxis.x,
                                            slideFromOffset: -0.1,
                                            animate: cubit.performTheAnimation,
                                            child: GestureDetector(
                                              onTap:
                                                  formBlocSelectorModel
                                                      .startLoading
                                                  ? null
                                                  : () {
                                                      navigationContext.push(
                                                        Routes
                                                            .forgetPasswordScreen,
                                                      );
                                                    },
                                              child: Text(
                                                "Forgot Password ?",
                                                style:
                                                    TextStyles.font15Regular(
                                                      context:
                                                          tabBarViewContext,
                                                    ).copyWith(
                                                      color:
                                                          formBlocSelectorModel
                                                              .startLoading
                                                          ? ColorManager.grey(
                                                              context:
                                                                  tabBarViewContext,
                                                            )
                                                          : ColorManager.appMainColor(
                                                              context:
                                                                  tabBarViewContext,
                                                            ),
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 16.h),
                                    CustomSlideFadeInAnimation(
                                      animationDelay: Duration(
                                        milliseconds: 5 * 100,
                                      ),
                                      slideAxis: SlideAxis.y,
                                      slideFromOffset: 0.1,
                                      animate: cubit.performTheAnimation,
                                      onComplete: (_) {
                                        cubit.performTheAnimation = false;
                                      },
                                      child: SharedButton(
                                        text: "Login",
                                        func: formBlocSelectorModel.startLoading
                                            ? null
                                            : cubit.login,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  children: [
                                    CustomSlideFadeInAnimation(
                                      animationDelay: Duration(
                                        milliseconds: 3 * 100,
                                      ),
                                      slideAxis: SlideAxis.x,
                                      slideFromOffset: 0.1,
                                      animate: cubit.performTheAnimation,
                                      child: AuthenticationWidgets.title(
                                        context: tabBarViewContext,
                                        text: "Create an account",
                                      ),
                                    ),
                                    CustomSlideFadeInAnimation(
                                      animationDelay: Duration(
                                        milliseconds: 3 * 100,
                                      ),
                                      slideAxis: SlideAxis.x,
                                      slideFromOffset: 0.1,
                                      animate: cubit.performTheAnimation,
                                      child: AuthenticationWidgets.body(
                                        context: tabBarViewContext,
                                        text:
                                            "Create your account, it takes less than a minute.",
                                      ),
                                    ),
                                    SizedBox(height: 16.h),
                                    CustomSlideFadeInAnimation(
                                      animationDelay: Duration(
                                        milliseconds: 5 * 100,
                                      ),
                                      slideAxis: SlideAxis.x,
                                      slideFromOffset: 0.1,
                                      animate: cubit.performTheAnimation,
                                      child: CreateAccountEmailFormField(
                                        cubit: cubit.createAccountEmailCubit,
                                        isEnabled:
                                            !formBlocSelectorModel.startLoading,
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                    CustomSlideFadeInAnimation(
                                      animationDelay: Duration(
                                        milliseconds: 5 * 100,
                                      ),
                                      slideAxis: SlideAxis.y,
                                      slideFromOffset: 0.1,
                                      animate: cubit.performTheAnimation,
                                      onComplete: (_) {
                                        cubit.performTheAnimation = false;
                                      },
                                      child: SharedButton(
                                        text: "Next",
                                        func: formBlocSelectorModel.startLoading
                                            ? null
                                            : () {
                                                cubit.signUp();
                                              },
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    if (guestMode != true)
                                      CustomSlideFadeInAnimation(
                                        animationDelay: Duration(
                                          milliseconds: 5 * 100,
                                        ),
                                        slideAxis: SlideAxis.y,
                                        slideFromOffset: -0.1,
                                        animate: cubit.performTheAnimation,
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: ElevatedButton(
                                                onPressed:
                                                    formBlocSelectorModel
                                                        .startLoading
                                                    ? null
                                                    : () {
                                                        navigationContext.go(
                                                          Routes.homeScreen,
                                                          extra: true,
                                                        );
                                                      },
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      ColorManager.themeSameColor(
                                                        context:
                                                            tabBarViewContext,
                                                      ),
                                                  disabledBackgroundColor:
                                                      ColorManager.grey(
                                                        context:
                                                            tabBarViewContext,
                                                      ),
                                                  minimumSize: Size.fromHeight(
                                                    AppConstants
                                                        .formFieldsAndButtonsHeight,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          10.r,
                                                        ),
                                                    side: BorderSide(
                                                      color:
                                                          ColorManager.themeReverseColor(
                                                            context:
                                                                tabBarViewContext,
                                                          ),
                                                      width: 1,
                                                    ),
                                                  ),
                                                  elevation: 3,
                                                ),
                                                child: Text(
                                                  "Continue as guest",
                                                  style:
                                                      TextStyles.font14Bold(
                                                        context:
                                                            tabBarViewContext,
                                                      ).copyWith(
                                                        color:
                                                            formBlocSelectorModel
                                                                .startLoading
                                                            ? Colors.black
                                                            : ColorManager.themeReverseColor(
                                                                context:
                                                                    tabBarViewContext,
                                                              ),
                                                      ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FormBlocSelectorModel extends Equatable {
  final bool startLoading;
  final int selectedIndex;

  const FormBlocSelectorModel({
    required this.startLoading,
    required this.selectedIndex,
  });

  @override
  List<Object?> get props => [startLoading, selectedIndex];
}

class RemindMeModel extends Equatable {
  final bool remindMe;
  final bool startLoading;

  const RemindMeModel({required this.remindMe, required this.startLoading});

  @override
  List<Object?> get props => [remindMe, startLoading];
}
