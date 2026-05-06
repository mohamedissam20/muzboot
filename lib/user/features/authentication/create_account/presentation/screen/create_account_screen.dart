import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/city_drop_down.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/confirm_password_form_field.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/countries_drop_down.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/create_account_app_bar.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/first_name_form_field.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/last_name_form_field.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/location_button_and_form_field.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/logo_and_title_and_body.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/next_button.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/password_form_field.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/phone_form_field_and_verify_button.dart';
import '../../../../../core/utils/app_constants.dart';
import '../controller/create_account_cubit.dart';
import '../controller/create_account_states.dart';

class CreateAccountScreen extends StatelessWidget {
  final String email;

  const CreateAccountScreen({super.key, required this.email});

  Widget _separator() => SizedBox(height: 8.h);

  @override
  Widget build(BuildContext navigationContext) {
    return BlocListener<CreateAccountCubit, CreateAccountStates>(
      listener:
          (BuildContext listenerContext, CreateAccountStates state) async {
            if (state is SuccessCreation) {
              if (AppConstants.user != null) {
                Routes.resetTo(
                  Routes.paymentPinScreen,
                  comingFrom: Routes.createAccountScreen,
                );
              }
            }
          },
      child: BlocSelector<CreateAccountCubit, CreateAccountStates, bool>(
        selector: (CreateAccountStates state) => state.startLoading,
        builder: (BuildContext blocSelectorContext, bool startLoading) {
          return BackScreen(
            showBackDialog: true,
            blockBackWhileLoading: startLoading,
            child: Scaffold(
              appBar: createAccountAppBar(
                startLoading: startLoading,
                context: blocSelectorContext,
              ),
              body: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsetsDirectional.all(8.r),
                      child: Column(
                        children: [
                          const LogoAndTitleAndBody(),
                          SizedBox(height: 16.h),
                          const FirstNameFormField(),
                          _separator(),
                          const LastNameFormField(),
                          _separator(),
                          const PasswordFormFieldWidget(),
                          _separator(),
                          const ConfirmPasswordFormField(),
                          _separator(),
                          const PhoneFormFieldAndVerifyButton(),
                          _separator(),
                          const CountriesDropDown(),
                          _separator(),
                          const CityDropDown(),
                          _separator(),
                          const LocationButtonAndFormField(),
                          _separator(),
                          NextButton(email: email),
                          SizedBox(height: 16.h),
                        ],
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
