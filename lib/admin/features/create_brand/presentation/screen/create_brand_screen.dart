import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/admin/core/routes.dart';
import 'package:shopping/admin/features/create_brand/presentation/controller/create_brand_cubit.dart';
import 'package:shopping/admin/features/create_brand/presentation/controller/create_brand_states.dart';
import 'package:shopping/shared/Themes/color_manager.dart';
import 'package:shopping/shared/after_loading_custom_widget/after_loading_custom_widget.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/if_text_big_then_slide_helper/dart/if_text_big_then_slide.dart';
import 'package:shopping/shared/loading_dialog/loading_dialog.dart';
import 'package:shopping/shared/shared_button/shared_button.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_entity.dart';
import 'package:shopping/shared/text_form_fields/conditional_name/conditional_name_form_field.dart';
import 'package:shopping/shared/text_form_fields/email/email_form_field.dart';
import 'package:shopping/shared/text_form_fields/location_form_field/location_form_field.dart';
import 'package:shopping/shared/text_form_fields/notes_or_description_text_field.dart';
import 'package:shopping/shared/text_form_fields/phone/phone_form_field.dart';
import 'package:shopping/shared/text_form_fields/shake.dart';
import 'package:shopping/shared/themes/text_styles.dart';
import 'package:shopping/user/features/authentication/presentation/create_account/screen/create_account_screen.dart';
import 'package:shopping/shared/features/google_maps/presentation/map/screen/map_screen.dart';

class CreateBrandScreen extends StatelessWidget {
  final PartitionEntity partitionEntity;
  const CreateBrandScreen({super.key, required this.partitionEntity});

  @override
  Widget build(BuildContext navigateContext) {
    CreateBrandCubit cubit = navigateContext.read<CreateBrandCubit>();

    return BlocSelector<CreateBrandCubit, CreateBrandStates, bool>(
      selector: (CreateBrandStates state) => state.startLoading is Loading,
      builder: (BuildContext willPopContext, bool startLoading) => WillPopScope(
        onWillPop: startLoading
            ? () async => false
            : () async {
                await cubit.backDialog(
                  context: willPopContext,
                  navigationContext: navigateContext,
                );
                return false;
              },
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 56.h,
            leading: IconButton(
              onPressed: startLoading
                  ? null
                  : () async {
                      await cubit.backDialog(
                        context: willPopContext,
                        navigationContext: navigateContext,
                      );
                    },
              padding: EdgeInsetsDirectional.zero,
              icon: Icon(
                Icons.arrow_back_ios,
                size: 24.r,
                color: startLoading
                    ? ColorManager.grey(context: willPopContext)
                    : ColorManager.themeReverseColor(context: willPopContext),
              ),
            ),
            title: Text("create brand"),
            centerTitle: true,
          ),
          body: AfterLoadingCustomWidget<CreateBrandCubit, CreateBrandStates>(
            selector: (CreateBrandStates state) => state.startLoading,
            refreshFunction: () async {
              cubit.start(partitionEntity: partitionEntity);
            },
            builder: (_) => Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomLeft,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 153.6.w + 50.r,
                            child: Column(
                              children: [
                                Container(
                                  height: 153.6.w,
                                  decoration: BoxDecoration(
                                    color: ColorManager.appMainColor(
                                      context: willPopContext,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(10.r),
                            child: CircleAvatar(
                              radius: 55.r,
                              backgroundColor: Colors.white,
                              child: CircleAvatar(
                                radius: 50.r,
                                backgroundColor: Colors.blue,
                                child: Icon(
                                  Icons.add,
                                  size: 50.r,
                                  color: ColorManager.appMainColor(
                                    context: willPopContext,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: ConditionalNameFormField(
                                cubit: cubit.brandNameCubit,
                                fieldLabel: "Brand Name",
                                isEnabled: !startLoading,
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: EmailFormField(
                                cubit: cubit.brandEmailCubit,
                                fullPageContextForFocusNodes: willPopContext,
                                labelText: "Brand Email",
                                nextFocus: cubit.brandEmailCubit.focusNode,
                                isEnabled: !startLoading,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: PhoneFormField(
                                cubit: cubit.brandPhoneCubit,
                                labelText: "Brand Phone",
                                isEnabled: !startLoading,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: NotesOrDescriptionTextField(
                          controller: cubit.brandDescriptionController,
                          enable: !startLoading,
                          label: 'Brand description...',
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: BlocSelector<CreateBrandCubit, CreateBrandStates, LocationModel>(
                          selector: (CreateBrandStates state) => LocationModel(
                            isPreferToWriteState: state.isPreferToWriteState,
                            userTextLocation: state.userTextLocation,
                            isVerifiedLocation: state.isVerifiedLocation,
                          ),
                          builder:
                              (
                                BuildContext locationBuilderContext,
                                LocationModel userLocationModel,
                              ) {
                                return Column(
                                  children: [
                                    ShakeWidget(
                                      shake: cubit.locationShake,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Location',
                                            style:
                                                TextStyles.font17Regular(
                                                  context:
                                                      locationBuilderContext,
                                                ).copyWith(
                                                  color:
                                                      userLocationModel
                                                          .isVerifiedLocation
                                                      ? ColorManager.themeReverseColor(
                                                          context:
                                                              locationBuilderContext,
                                                        )
                                                      : startLoading
                                                      ? ColorManager.themeReverseColor(
                                                          context:
                                                              locationBuilderContext,
                                                        )
                                                      : ColorManager.error(
                                                          context:
                                                              locationBuilderContext,
                                                        ),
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
                                            text: cubit.brandLocation == null
                                                ? userLocationModel
                                                          .isPreferToWriteState
                                                      ? 'Set Now'
                                                      : 'Set Now'
                                                : "Successfully selected",
                                            func: startLoading
                                                ? null
                                                : cubit.brandLocation == null
                                                ? userLocationModel
                                                          .isPreferToWriteState
                                                      ? null
                                                      : () async {
                                                          final result =
                                                              await navigateContext.push(
                                                                Routes
                                                                    .mapScreen,
                                                                extra: GoogleMapScreenModel(
                                                                  initialLocation:
                                                                      null,
                                                                  isCreateAccount:
                                                                      true,
                                                                ),
                                                              );

                                                          if (result != null &&
                                                              result
                                                                  is SetModel) {
                                                            cubit.selectLocation(
                                                              selectedLocation:
                                                                  result
                                                                      .userLocation,
                                                              selectedTextLocation:
                                                                  result
                                                                      .userTextLocation,
                                                            );
                                                          }
                                                        }
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),
                                    cubit.brandLocation == null
                                        ? Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              SizedBox(
                                                height: 30.r,
                                                width: 30.r,
                                                child: Checkbox(
                                                  value: userLocationModel
                                                      .isPreferToWriteState,
                                                  activeColor:
                                                      ColorManager.appMainColor(
                                                        context:
                                                            locationBuilderContext,
                                                      ),
                                                  onChanged: startLoading
                                                      ? null
                                                      : (value) {
                                                          cubit
                                                              .togglePreferToRight();
                                                        },
                                                ),
                                              ),
                                              SizedBox(width: 2),
                                              Text(
                                                "Prefer to write",
                                                style: TextStyles.font18Regular(
                                                  context:
                                                      locationBuilderContext,
                                                ),
                                              ),
                                            ],
                                          )
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Container(
                                                height: 27.r,
                                                width: 27.r,
                                                decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                ),
                                                clipBehavior:
                                                    Clip.antiAliasWithSaveLayer,
                                                child: MaterialButton(
                                                  minWidth: 0,
                                                  padding: EdgeInsets.zero,
                                                  onPressed: startLoading
                                                      ? null
                                                      : () {
                                                          cubit
                                                              .cancelSelectedLocation();
                                                        },
                                                  child: Icon(
                                                    Icons.close,
                                                    color: ColorManager.grey(
                                                      context:
                                                          locationBuilderContext,
                                                    ),
                                                    size: 24.r,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 2),
                                              Expanded(
                                                child: SizedBox(
                                                  height: 40.h,
                                                  width: double.infinity,
                                                  child: IfTextBigThenSlide(
                                                    text: userLocationModel
                                                        .userTextLocation!,
                                                    textStyle:
                                                        TextStyles.font18Regular(
                                                          context:
                                                              locationBuilderContext,
                                                        ),
                                                    ifTextIsNotBig:
                                                        TextPositionIfNotSliding
                                                            .center,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                    SizedBox(height: 8.h),
                                    LocationFormField(
                                      cubit: cubit.locationCubit,
                                      fullPageContextForFocusNodes:
                                          locationBuilderContext,
                                      nextFocus: null,
                                      isEnabled: startLoading
                                          ? false
                                          : userLocationModel
                                                    .isPreferToWriteState ==
                                                false
                                          ? false
                                          : true,
                                    ),
                                  ],
                                );
                              },
                        ),
                      ),
                    ],
                  ),
                ),
                // BlocSelector<CreateBrandCubit, CreateBrandStates, bool>(
                //   selector: (CreateBrandStates state) => state.submitting,
                //   builder: (_, bool submitting) {
                //     return ConditionalBuilder(
                //       condition: submitting,
                //       builder: (_) => Container(
                //         width: double.infinity,
                //         height: double.infinity,
                //         color: Colors.black45,
                //         child: LoadingDialog(
                //           title: "Please wait...",
                //           message: "Submitting product",
                //         ),
                //       ),
                //       fallback: (_) => SizedBox.shrink(),
                //     );
                //   },
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
