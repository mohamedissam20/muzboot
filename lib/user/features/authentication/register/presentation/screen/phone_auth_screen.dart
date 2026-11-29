import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/text_form_fields/unique_phone_form_field/cubit/unique_phone_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/unique_phone_form_field/unique_phone_form_field.dart';
import 'package:shopping/user/features/authentication/authentication_design.dart';

enum PhoneAuthMode { signIn, signUp }

class PhoneAuthScreen extends StatelessWidget {
  final PhoneAuthMode mode;

  const PhoneAuthScreen({super.key, required this.mode});

  @override
  Widget build(BuildContext context) {
    final UniquePhoneFormFieldCubit cubit = context
        .read<UniquePhoneFormFieldCubit>();
    final bool isSignIn = mode == PhoneAuthMode.signIn;
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isSignIn ? 'Sign in with phone' : 'Sign up with phone'),
      ),
      body: AuthenticationPageContent(
        padding: EdgeInsetsDirectional.fromSTEB(20.w, 22.h, 20.w, 32.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 52.r,
              height: 52.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(18.r),
              ),
              child: Icon(
                Icons.phone_iphone_rounded,
                color: colors.primary,
                size: 25.r,
              ),
            ),
            SizedBox(height: 18.h),
            AuthenticationIntro(
              title: isSignIn
                  ? 'Enter your phone number'
                  : 'Create account with phone',
              subtitle: 'Choose your country and enter the phone number you want to use.',
            ),
            SizedBox(height: 20.h),
            AuthenticationPanel(
              padding: EdgeInsets.all(18.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  UniquePhoneFormField(
                    cubit: cubit,
                    isEnabled: true,
                    isPhoneMustBeUnique: false,
                    labelText: 'Phone number',
                  ),
                  SizedBox(height: 16.h),
                  SharedButton(
                    text: 'Continue',
                    icon: Icons.arrow_forward_rounded,
                    func: () {
                      final FormState? formState = cubit.formKey.currentState;
                      if (formState?.validate() != true) {
                        cubit.onSubmitInvalidForm();
                        return;
                      }

                      cubit.onChangePhoneButDoNotAffectsState();
                      context.pop<String>(cubit.theCompletePhoneNumber);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
