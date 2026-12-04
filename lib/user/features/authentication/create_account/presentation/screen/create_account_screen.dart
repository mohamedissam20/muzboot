import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/features/authentication/authentication_design.dart';
import 'package:shopping/user/features/authentication/create_account/domain/entities/create_account_location_entity.dart';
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
import '../../../../../core/components/start_slide_fade_animation_component.dart';
import '../controller/create_account_cubit.dart';
import '../controller/create_account_states.dart';

class CreateAccountScreen extends StatelessWidget {
  final String email;
  final Future<CreateAccountLocationEntity?> Function(BuildContext context)
  onSelectLocation;
  final void Function(UserDataEntity userDataEntity) onSuccess;

  const CreateAccountScreen({
    super.key,
    required this.email,
    required this.onSelectLocation,
    required this.onSuccess,
  });

  Widget separator() => SizedBox(height: 8.h);

  @override
  Widget build(BuildContext navigationContext) {
    return BlocListener<CreateAccountCubit, CreateAccountStates>(
      listener: (BuildContext listenerContext, CreateAccountStates state) {
        if (state is SuccessCreation) {
          onSuccess(state.userDataEntity);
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
              body: AuthenticationPageContent(
                padding: EdgeInsetsDirectional.fromSTEB(20.w, 14.h, 20.w, 28.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const LogoAndTitleAndBody(),
                    SizedBox(height: 22.h),
                    VerifiedEmailCard(email: email),
                    SizedBox(height: 15.h),
                    AuthenticationPanel(
                      padding: EdgeInsets.all(20.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const FirstNameFormField(),
                          separator(),
                          const LastNameFormField(),
                          separator(),
                          const PasswordFormFieldWidget(),
                          separator(),
                          const ConfirmPasswordFormField(),
                          separator(),
                          const PhoneFormFieldAndVerifyButton(),
                          separator(),
                          const CountriesDropDown(),
                          separator(),
                          const CityDropDown(),
                          separator(),
                          LocationButtonAndFormField(
                            onSelectLocation: onSelectLocation,
                          ),
                          SizedBox(height: 20.h),
                          NextButton(email: email),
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

class VerifiedEmailCard extends StatelessWidget {
  final String email;

  const VerifiedEmailCard({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    final CreateAccountCubit cubit = context.read<CreateAccountCubit>();
    final ColorScheme colors = Theme.of(context).colorScheme;
    return StartSlideFadeAnimationComponent(
      widgetIndexInAllAnimatedComponents: 1,
      slideVertically: true,
      startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
      false,
      performTheAnimation: cubit.performAnimation,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: colors.secondaryContainer.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(17.r),
          border: Border.all(color: colors.secondary.withValues(alpha: 0.20)),
        ),
        child: Row(
          children: [
            Icon(Icons.mark_email_read_rounded, color: colors.secondary),
            SizedBox(width: 11.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Email verified',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colors.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 6.w),
            Icon(Icons.check_circle_rounded, color: colors.secondary, size: 20.r),
          ],
        ),
      ),
    );
  }
}
