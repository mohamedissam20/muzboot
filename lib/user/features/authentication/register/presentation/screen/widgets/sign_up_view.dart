import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/signup_button.dart';
import 'package:shopping/user/features/authentication/register/presentation/screen/widgets/title_and_body.dart';

import 'continue_as_guest_button.dart';

class SignUpView extends StatelessWidget {
  final bool isGuestMode;
  const SignUpView({super.key, required this.isGuestMode});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TitleAndBody(titleText: "Create an account", bodyText: "Create your account, it takes less than a minute."),
        SizedBox(height: 16.h),
        const SignupFieldAndButton(),
        SizedBox(height: 5.h),
        if (!isGuestMode) const ContinueAsGuestButton(),
      ],
    );
  }
}
