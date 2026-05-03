import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/title_and_body.dart';

import 'login_button.dart';
import 'login_form.dart';

class SignInView extends StatelessWidget {
  const SignInView({super.key});

  Widget separator() => SizedBox(height: 16.h);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TitleAndBody(titleText: "Welcome back", bodyText: "Login to your account to continue shopping"),
        separator(),
        const LoginForm(),
        separator(),
        const LoginButton(),
      ],
    );
  }
}
