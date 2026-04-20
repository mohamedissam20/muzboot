import 'package:flutter/material.dart' hide Title;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/cancel_button_if_guest_mode.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/continue_as_guest_button.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/login_and_signup_tap_bar.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/login_button.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/login_form.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/logo.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/app_bar_title.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/signup_button.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/title_and_body.dart';
import '../../../../../core/utils/app_constants.dart';

class RegisterScreen extends StatelessWidget {
  final bool? guestMode;

  const RegisterScreen({super.key, this.guestMode});

  @override
  Widget build(BuildContext navigationContext) {
    final bool isGuestMode = guestMode != null;

    Widget separator() => SizedBox(height: 16.h);

    return BlocListener<RegisterCubit, RegisterStates>(
      listener: (BuildContext listenerContext, RegisterStates state) {
        if (state is NavigateToHomeScreen) {
          if (AppConstants.user != null) {
            Routes.resetTo(Routes.homeScreen);
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: SizedBox.shrink(),
          title: const AppBarTitle(),
          actions: cancelButtonIfGuestMode(isGuestMode: isGuestMode, navigationContext: navigationContext),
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
                  const Logo(),
                  separator(),
                  const LoginAndSignupTapBar(),
                  separator(),
                  BlocSelector<RegisterCubit, RegisterStates, int>(
                    selector: (RegisterStates state) => state.selectedIndex,
                    builder: (context, selectedIndex) {
                      final List<Widget> tabSections = [
                        Column(
                          children: [
                            const TitleAndBody(titleText: "Welcome back", bodyText: "Login to your account to continue shopping"),
                            separator(),
                            const LoginForm(),
                            separator(),
                            const LoginButton(),
                          ],
                        ),
                        Column(
                          children: [
                            const TitleAndBody(titleText: "Create an account", bodyText: "Create your account, it takes less than a minute."),
                            separator(),
                            const SignupButton(),
                            SizedBox(height: 5.h),
                            if (!isGuestMode) const ContinueAsGuestButton(),
                          ],
                        ),
                      ];
                      return IndexedStack(index: selectedIndex, children: tabSections);
                    },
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
