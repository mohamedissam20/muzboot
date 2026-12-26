import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/components/drop_down_menu.dart';
import 'package:shopping/user/core/components/onboarding_account_card.dart';
import 'package:shopping/user/core/components/route_return_listener.dart';
import 'package:shopping/user/core/text_form_fields/age/age_form_field.dart';
import 'package:shopping/user/core/text_form_fields/name/name_form_field.dart';
import 'package:shopping/user/core/text_form_fields/shake.dart';
import 'package:shopping/user/modules/application/core/routes/application_entry.dart';
import 'package:shopping/user/modules/application/core/routes/application_route_paths.dart';
import 'package:shopping/user/core/router/route_session_reset_manager.dart';
import 'package:shopping/user/core/router/app_navigator_observer.dart';
import 'package:shopping/user/core/entities_and_models/gender_type.dart';

import '../controller/basic_info_cubit.dart';
import '../controller/basic_info_states.dart';

class BasicInfoScreen extends StatelessWidget {
  final AppNavigatorObserver? rootNavigatorObserver;

  const BasicInfoScreen({super.key, this.rootNavigatorObserver});

  @override
  Widget build(BuildContext context) {
    final BasicInfoCubit cubit = context.read<BasicInfoCubit>();
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String? email = cubit.authenticationUserEntity.email;
    final bool hasEmail = email != null && email.trim().isNotEmpty;

    final Widget screen = BlocListener<BasicInfoCubit, BasicInfoStates>(
      listener: (BuildContext listenerContext, BasicInfoStates state) {
        if (state is BasicInfoCompleted) {
          final String destination = ApplicationRoutePaths.destinationForUser(
            state.authenticationUserEntity,
          );
          if (destination == ApplicationRoutePaths.atLeastOneLocationScreen) {
            listenerContext.go(
              destination,
              extra: ApplicationEntry.forUser(state.authenticationUserEntity),
            );
            return;
          }
          RouteSessionResetManager.resetTo(
            destination,
            extra: ApplicationEntry.forUser(state.authenticationUserEntity),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('About you')),
        body:
            BlocSelector<
              BasicInfoCubit,
              BasicInfoStates,
              ({
                bool isLoading,
                GenderType? gender,
                int genderShakeRevision,
                String? errorMessage,
              })
            >(
              selector: (BasicInfoStates state) => (
                isLoading: state.isLoading,
                gender: state.gender,
                genderShakeRevision: state.genderShakeRevision,
                errorMessage: state.errorMessage,
              ),
              builder: (BuildContext screenContext, state) {
                return SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: SingleChildScrollView(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          20.w,
                          12.h,
                          20.w,
                          28.h,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99.r),
                              child: LinearProgressIndicator(
                                value: 0.0,
                                minHeight: 5.h,
                                backgroundColor: colors.surfaceContainerHigh,
                              ),
                            ),
                            SizedBox(height: 22.h),
                            OnboardingAccountCard(
                              title: 'Create your Shopping profile',
                              description: hasEmail
                                  ? 'Add your details to set up your profile. You’ll use this email to sign in.'
                                  : 'Add your details to set up your profile and personalize your shopping experience.',
                              email: email,
                            ),
                            SizedBox(height: 24.h),
                            Text(
                              'Basic information',
                              style: Theme.of(screenContext)
                                  .textTheme
                                  .headlineSmall,
                            ),
                            SizedBox(height: 7.h),
                            Text(
                              'Share a few details so we can personalize your shopping experience.',
                              style: Theme.of(screenContext)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                            SizedBox(height: 22.h),
                            NameFormField(
                              cubit: cubit.firstnameCubit,
                              isEnabled: !state.isLoading,
                              fieldLabel: 'First name',
                              nextFocusNode: cubit.lastnameCubit.focusNode,
                            ),
                            SizedBox(height: 14.h),
                            NameFormField(
                              cubit: cubit.lastnameCubit,
                              isEnabled: !state.isLoading,
                              fieldLabel: 'Last name',
                              nextFocusNode: cubit.ageCubit.focusNode,
                            ),
                            SizedBox(height: 14.h),
                            AgeFormField(
                              cubit: cubit.ageCubit,
                              isEnabled: !state.isLoading,
                              nextFocusNode: cubit.genderFocusNode,
                            ),
                            SizedBox(height: 14.h),
                            ShakeWidget(
                              shakeRevision: state.genderShakeRevision,
                              child: Form(
                                key: cubit.genderFormKey,
                                child: DropDownMenuHelper(
                                  enable: !state.isLoading,
                                  focusNode: cubit.genderFocusNode,
                                  dropdownList: GenderType.values
                                      .map(
                                        (GenderType gender) =>
                                            genderLabel(gender),
                                      )
                                      .toList(),
                                  onSelectedFunction: (String value) {
                                    final GenderType selectedGender = GenderType
                                        .values
                                        .firstWhere(
                                          (GenderType gender) =>
                                              genderLabel(gender) == value,
                                        );
                                    cubit.selectGender(selectedGender);
                                  },
                                  initialSelection: state.gender == null
                                      ? null
                                      : genderLabel(state.gender!),
                                  label: 'Gender',
                                  isFullWidth: true,
                                  hasOtherString: false,
                                  successColor: true,
                                  leadingIcon: Icons.wc_outlined,
                                  validator: (String? value) {
                                    if (value == null || value.isEmpty) {
                                      return "Gender can't be empty";
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                            if (state.errorMessage != null) ...[
                              SizedBox(height: 14.h),
                              Container(
                                padding: EdgeInsets.all(13.r),
                                decoration: BoxDecoration(
                                  color: colors.errorContainer,
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: Text(
                                  state.errorMessage!,
                                  style: Theme.of(screenContext)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: colors.onErrorContainer,
                                      ),
                                ),
                              ),
                            ],
                            SizedBox(height: 22.h),
                            SharedButton(
                              text: 'Save and continue',
                              icon: Icons.arrow_forward_rounded,
                              isLoading: state.isLoading,
                              loadingLabel: 'Saving your information',
                              func: cubit.save,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      ),
    );

    final AppNavigatorObserver? routeObserver = rootNavigatorObserver;
    if (routeObserver == null) return screen;

    return RouteReturnListener(
      routeObserver: routeObserver,
      onRouteReturn: cubit.stopLoading,
      child: screen,
    );
  }

  String genderLabel(GenderType gender) {
    final String name = gender.name;
    return '${name[0].toUpperCase()}${name.substring(1)}';
  }
}
