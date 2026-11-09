import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/components/if_text_big_then_slide.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/text_form_fields/location_form_field/location_form_field.dart';
import 'package:shopping/user/core/text_form_fields/shake.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_states.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/screen/widgets/create_account_widget_builder.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';

class LocationButtonAndFormField extends StatelessWidget {
  const LocationButtonAndFormField({super.key});

  @override
  Widget build(BuildContext context) {
    final CreateAccountCubit cubit = context.read<CreateAccountCubit>();
    return CreateAccountWidgetBuilder(
      widgetIndexInAllAnimatedComponents: 10,
      slideVertically: false,
      startAnimationFromLeftSideIfSlideHorizontallyOrFromBottomIfSlideVertically:
          true,
      child: (startLoading) =>
          BlocSelector<
            CreateAccountCubit,
            CreateAccountStates,
            (
              bool isPreferToWriteState,
              String? userTextLocation,
              bool isVerifiedLocation,
            )
          >(
            selector: (CreateAccountStates state) => (
              state.isPreferToWriteState,
              state.userTextLocation,
              state.isVerifiedLocation,
            ),
            builder:
                (
                  BuildContext locationBuilderContext,
                  (
                    bool isPreferToWriteState,
                    String? userTextLocation,
                    bool isVerifiedLocation,
                  )
                  tuple,
                ) {
                  final bool isPreferToWriteState = tuple.$1;
                  final String? userTextLocation = tuple.$2;
                  final bool isVerifiedLocation = tuple.$3;
                  return Column(
                    children: [
                      ShakeWidget(
                        shake: cubit.locationShake,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              'Location',
                              style: Theme.of(locationBuilderContext)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    color: isVerifiedLocation || startLoading
                                        ? ColorManager.themeReverseColor(
                                            context: locationBuilderContext,
                                          )
                                        : ColorManager.error(
                                            context: locationBuilderContext,
                                          ),
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Row(
                        children: [
                          Expanded(
                            child: SharedButton(
                              text: cubit.userLocation == null
                                  ? isPreferToWriteState
                                        ? 'Using written address'
                                        : 'Choose on map'
                                  : 'Location selected',
                              icon: cubit.userLocation == null
                                  ? Icons.location_on_outlined
                                  : Icons.check_circle_outline_rounded,
                              func: startLoading
                                  ? null
                                  : cubit.userLocation == null
                                  ? isPreferToWriteState
                                        ? null
                                        : () async {
                                            final result = await context.push(
                                              Routes.mapScreen,
                                              extra: {"initialLocation": null},
                                            );

                                            if (result != null &&
                                                result
                                                    is LocationLatLngAndDisplayNameEntity) {
                                              cubit.selectLocation(
                                                selectedLocation: LatLng(
                                                  result.lat as double,
                                                  result.lon as double,
                                                ),
                                                selectedTextLocation:
                                                    result.displayName,
                                              );
                                            }
                                          }
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      cubit.userLocation == null
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                SizedBox(
                                  height: 30.r,
                                  width: 30.r,
                                  child: Checkbox(
                                    value: isPreferToWriteState,
                                    activeColor: ColorManager.appMainColor(
                                      context: locationBuilderContext,
                                    ),
                                    onChanged: startLoading
                                        ? null
                                        : (value) {
                                            cubit.togglePreferToRight();
                                          },
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  "Prefer to write",
                                  style: Theme.of(
                                    locationBuilderContext,
                                  ).textTheme.bodyMedium,
                                ),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Container(
                                  height: 27.r,
                                  width: 27.r,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                  ),
                                  clipBehavior: Clip.antiAliasWithSaveLayer,
                                  child: MaterialButton(
                                    minWidth: 0,
                                    padding: EdgeInsets.zero,
                                    onPressed: startLoading
                                        ? null
                                        : () {
                                            cubit.cancelSelectedLocation();
                                          },
                                    child: Icon(
                                      Icons.close,
                                      color: ColorManager.grey(
                                        context: locationBuilderContext,
                                      ),
                                      size: 24.r,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                Expanded(
                                  child: SizedBox(
                                    height: 40.h,
                                    width: double.infinity,
                                    child: IfTextBigThenSlide(
                                      text: userTextLocation!,
                                      textStyle: TextStyles.font18Regular(
                                        context: locationBuilderContext,
                                      ),
                                      ifTextIsNotBig:
                                          TextPositionIfNotSliding.center,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                      SizedBox(height: 8.h),
                      LocationFormField(
                        cubit: cubit.locationCubit,
                        isEnabled: startLoading
                            ? false
                            : isPreferToWriteState == false
                            ? false
                            : true,
                      ),
                    ],
                  );
                },
          ),
    );
  }
}
