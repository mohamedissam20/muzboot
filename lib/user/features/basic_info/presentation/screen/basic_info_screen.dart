import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/text_form_fields/name/name_form_field.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/gender_type.dart';

import '../controller/basic_info_cubit.dart';
import '../controller/basic_info_states.dart';

class BasicInfoScreen extends StatelessWidget {
  const BasicInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final BasicInfoCubit cubit = context.read<BasicInfoCubit>();
    final ColorScheme colors = Theme.of(context).colorScheme;

    return BlocListener<BasicInfoCubit, BasicInfoStates>(
      listener: (BuildContext listenerContext, BasicInfoStates state) {
        if (state is BasicInfoCompleted) {
          Routes.resetTo(
            Routes.authenticatedDestination(state.authenticationUserEntity),
            extra: state.authenticationUserEntity,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('About you')),
        body:
            BlocSelector<
              BasicInfoCubit,
              BasicInfoStates,
              ({bool isLoading, GenderType? gender, String? errorMessage})
            >(
              selector: (BasicInfoStates state) => (
                isLoading: state.isLoading,
                gender: state.gender,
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
                                value: 0.5,
                                minHeight: 5.h,
                                backgroundColor: colors.surfaceContainerHigh,
                              ),
                            ),
                            SizedBox(height: 22.h),
                            Container(
                              padding: EdgeInsets.all(18.r),
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius: BorderRadius.circular(22.r),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.person_outline_rounded,
                                    size: 30.r,
                                    color: colors.onPrimaryContainer,
                                  ),
                                  SizedBox(width: 14.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'A little about you',
                                          style: Theme.of(screenContext)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                color:
                                                    colors.onPrimaryContainer,
                                              ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          'This helps us personalize your shopping experience.',
                                          style: Theme.of(screenContext)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color:
                                                    colors.onPrimaryContainer,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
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
                              'You can skip this step and add it later.',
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
                            ),
                            SizedBox(height: 14.h),
                            NameFormField(
                              cubit: cubit.lastnameCubit,
                              isEnabled: !state.isLoading,
                              fieldLabel: 'Last name',
                            ),
                            SizedBox(height: 14.h),
                            Form(
                              key: cubit.ageFormKey,
                              child: TextFormField(
                                controller: cubit.ageController,
                                enabled: !state.isLoading,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                inputFormatters: <TextInputFormatter>[
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Age',
                                  prefixIcon: Icon(Icons.cake_outlined),
                                ),
                                validator: (String? value) {
                                  final int? age = int.tryParse(
                                    value?.trim() ?? '',
                                  );
                                  if (age == null || age < 1 || age > 120) {
                                    return 'Enter an age between 1 and 120.';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            SizedBox(height: 14.h),
                            DropdownButtonFormField<GenderType>(
                              initialValue: state.gender,
                              decoration: const InputDecoration(
                                labelText: 'Gender',
                                prefixIcon: Icon(Icons.wc_outlined),
                              ),
                              items: GenderType.values.map((GenderType gender) {
                                return DropdownMenuItem<GenderType>(
                                  value: gender,
                                  child: Text(
                                    gender.name[0].toUpperCase() +
                                        gender.name.substring(1),
                                  ),
                                );
                              }).toList(),
                              onChanged: state.isLoading
                                  ? null
                                  : cubit.selectGender,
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
                            SizedBox(height: 8.h),
                            TextButton(
                              onPressed: state.isLoading ? null : cubit.skip,
                              child: const Text('Skip for now'),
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
  }
}
