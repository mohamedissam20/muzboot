import 'dart:io';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shopping/shared/drop_down_menu_helper/drop_down_menu_helper.dart';
import 'package:shopping/shared/if_text_big_then_slide_helper/dart/if_text_big_then_slide.dart';
import 'package:shopping/user/core/constants.dart';
import 'package:shopping/user/core/routes.dart';
import 'package:shopping/shared/shared_button/shared_button.dart';
import 'package:shopping/shared/text_form_fields/location_form_field/location_form_field.dart';
import 'package:shopping/shared/text_form_fields/name/name_form_field.dart';
import 'package:shopping/shared/text_form_fields/password/password_form_field.dart';
import 'package:shopping/shared/text_form_fields/phone/phone_form_field.dart';
import 'package:shopping/shared/text_form_fields/shake.dart';
import 'package:shopping/user/features/authentication/presentation/create_account/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/presentation/create_account/controller/create_account_states.dart';
import 'package:shopping/user/features/authentication/presentation/widgets.dart';
import 'package:shopping/shared/features/google_maps/presentation/map/screen/map_screen.dart';
import '../../../../../../shared/Themes/color_manager.dart';
import '../../../../../../shared/Themes/text_styles.dart';
import '../../../../../../shared/app_constants.dart';
import '../../../../../../shared/start_animation/custom_slide_fade_in_animation.dart';

class CreateAccountScreen extends StatelessWidget {
  final String email;
  const CreateAccountScreen({super.key, required this.email});

  @override
  Widget build(BuildContext navigationContext) {
    final CreateAccountCubit cubit = navigationContext
        .read<CreateAccountCubit>();

    return BlocListener<CreateAccountCubit, CreateAccountStates>(
      listener:
          (BuildContext listenerContext, CreateAccountStates state) async {
            if (state is AccessDeniedState) {
              cubit.showPermissionDialog(
                context: listenerContext,
                imageSource: state.imageSource,
              );
            } else if (state is VerifyPhoneState) {
              final result = await listenerContext.push(
                Routes.checkPhoneScreen,
                extra: cubit.phoneCubit.theCompletePhoneNumber,
              );

              if (result != null) {
                cubit.successVerifyPhone();
              } else {
                cubit.backFromVerifyingPageWithoutVerifying();
              }
            } else if (state is SuccessCreation) {
              if (Constants.user != null) {
                Routes.resetTo(Routes.paymentPinScreen);
              }
            }
          },
      child: BlocSelector<CreateAccountCubit, CreateAccountStates, bool>(
        selector: (CreateAccountStates state) => state.startLoading,
        builder: (BuildContext blocSelectorContext, bool startLoading) {
          return WillPopScope(
            onWillPop: startLoading
                ? () async {
                    return false;
                  }
                : () async {
                    await cubit.backDialog(
                      context: blocSelectorContext,
                      navigationContext: navigationContext,
                    );
                    return false;
                  },
            child: Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  onPressed: startLoading
                      ? null
                      : () async {
                          await cubit.backDialog(
                            context: blocSelectorContext,
                            navigationContext: navigationContext,
                          );
                        },
                  padding: EdgeInsetsDirectional.zero,
                  icon: Icon(
                    Icons.arrow_back_ios,
                    size: 24.r,
                    color: startLoading
                        ? ColorManager.grey(context: blocSelectorContext)
                        : ColorManager.themeReverseColor(
                            context: blocSelectorContext,
                          ),
                  ),
                ),
                title: Text("Create account"),
              ),
              body: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    ConditionalBuilder(
                      condition: startLoading,
                      builder: (_) => const LinearProgressIndicator(),
                      fallback: (_) => const SizedBox.shrink(),
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.all(8.r),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: CustomSlideFadeInAnimation(
                                  animationDelay: Duration(
                                    milliseconds: 0 * 100,
                                  ),
                                  slideAxis: SlideAxis.x,
                                  slideFromOffset: -0.1,
                                  animate: cubit.performAnimation,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AuthenticationWidgets.title(
                                        context: blocSelectorContext,
                                        text: "Register Form",
                                      ),
                                      Text(
                                        textAlign: TextAlign.start,
                                        "Please fill in this form",
                                        style: TextStyles.font15Regular(
                                          context: blocSelectorContext,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              CustomSlideFadeInAnimation(
                                animationDelay: Duration(milliseconds: 0 * 100),
                                slideAxis: SlideAxis.x,
                                slideFromOffset: 0.1,
                                animate: cubit.performAnimation,
                                child: BlocSelector<CreateAccountCubit, CreateAccountStates, File?>(
                                  selector: (CreateAccountStates state) =>
                                      state.croppedImage,
                                  builder: (BuildContext imageContext, File? croppedImage) {
                                    return Column(
                                      children: [
                                        GestureDetector(
                                          onTap: startLoading
                                              ? null
                                              : () {
                                                  if (croppedImage == null) {
                                                    showModalBottomSheet(
                                                      context: imageContext,
                                                      builder:
                                                          (
                                                            BuildContext
                                                            showModalBottomSheetContext,
                                                          ) => Container(
                                                            height: 50.h,
                                                            color: ColorManager.themeSameColor(
                                                              context:
                                                                  showModalBottomSheetContext,
                                                            ),
                                                            child: Row(
                                                              children: [
                                                                Expanded(
                                                                  child: Material(
                                                                    color: ColorManager.themeSameColor(
                                                                      context:
                                                                          showModalBottomSheetContext,
                                                                    ),
                                                                    child: InkWell(
                                                                      onTap: () {
                                                                        Navigator.pop(
                                                                          showModalBottomSheetContext,
                                                                        );
                                                                        cubit.getImage(
                                                                          imageSource:
                                                                              ImageSource.camera,
                                                                        );
                                                                      },
                                                                      child: Center(
                                                                        child: Text(
                                                                          'Camera',
                                                                          style: TextStyles.font15Regular(
                                                                            context:
                                                                                showModalBottomSheetContext,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                                Expanded(
                                                                  child: Material(
                                                                    color: ColorManager.themeSameColor(
                                                                      context:
                                                                          showModalBottomSheetContext,
                                                                    ),
                                                                    child: InkWell(
                                                                      onTap: () {
                                                                        Navigator.pop(
                                                                          showModalBottomSheetContext,
                                                                        );
                                                                        cubit.getImage(
                                                                          imageSource:
                                                                              ImageSource.gallery,
                                                                        );
                                                                      },
                                                                      child: Center(
                                                                        child: Text(
                                                                          'Gallery',
                                                                          style: TextStyles.font15Regular(
                                                                            context:
                                                                                showModalBottomSheetContext,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                    );
                                                  }
                                                },
                                          child: Container(
                                            width: 70.r,
                                            height: 70.r,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: startLoading
                                                  ? ColorManager.grey(
                                                      context: imageContext,
                                                    )
                                                  : ColorManager.appMainColor(
                                                      context: imageContext,
                                                    ),
                                            ),
                                            clipBehavior:
                                                Clip.antiAliasWithSaveLayer,
                                            child: croppedImage == null
                                                ? Icon(
                                                    Icons.add_a_photo,
                                                    color: Colors.white,
                                                    size: 26.r,
                                                  )
                                                : Image(
                                                    image: FileImage(
                                                      croppedImage,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                        if (croppedImage != null)
                                          Padding(
                                            padding:
                                                const EdgeInsetsDirectional.only(
                                                  top: 8,
                                                ),
                                            child: GestureDetector(
                                              onTap: startLoading
                                                  ? null
                                                  : () {
                                                      showModalBottomSheet(
                                                        context: imageContext,
                                                        builder:
                                                            (
                                                              BuildContext
                                                              showModalBottomSheetContext,
                                                            ) => Container(
                                                              height: 50.h,
                                                              color: ColorManager.themeSameColor(
                                                                context:
                                                                    showModalBottomSheetContext,
                                                              ),
                                                              child: Row(
                                                                children: [
                                                                  Expanded(
                                                                    child: Material(
                                                                      color: ColorManager.themeSameColor(
                                                                        context:
                                                                            showModalBottomSheetContext,
                                                                      ),
                                                                      child: InkWell(
                                                                        onTap: () {
                                                                          Navigator.pop(
                                                                            showModalBottomSheetContext,
                                                                          );
                                                                          cubit.getImage(
                                                                            imageSource:
                                                                                ImageSource.camera,
                                                                          );
                                                                        },
                                                                        child: Center(
                                                                          child: Text(
                                                                            'Camera',
                                                                            style: TextStyles.font15Regular(
                                                                              context: showModalBottomSheetContext,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  Expanded(
                                                                    child: Material(
                                                                      color: ColorManager.themeSameColor(
                                                                        context:
                                                                            showModalBottomSheetContext,
                                                                      ),
                                                                      child: InkWell(
                                                                        onTap: () {
                                                                          Navigator.pop(
                                                                            showModalBottomSheetContext,
                                                                          );
                                                                          cubit.getImage(
                                                                            imageSource:
                                                                                ImageSource.gallery,
                                                                          );
                                                                        },
                                                                        child: Center(
                                                                          child: Text(
                                                                            'Gallery',
                                                                            style: TextStyles.font15Regular(
                                                                              context: showModalBottomSheetContext,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  Expanded(
                                                                    child: Material(
                                                                      color: ColorManager.themeSameColor(
                                                                        context:
                                                                            showModalBottomSheetContext,
                                                                      ),
                                                                      child: InkWell(
                                                                        onTap: () {
                                                                          Navigator.pop(
                                                                            showModalBottomSheetContext,
                                                                          );
                                                                          cubit
                                                                              .deleteImage();
                                                                        },
                                                                        child: Center(
                                                                          child: Text(
                                                                            'Delete',
                                                                            style: TextStyles.font15Regular(
                                                                              context: showModalBottomSheetContext,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                      );
                                                    },
                                              child: Text(
                                                'Edit',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    TextStyles.font17Regular(
                                                      context: imageContext,
                                                    ).copyWith(
                                                      color: startLoading
                                                          ? ColorManager.grey(
                                                              context:
                                                                  imageContext,
                                                            )
                                                          : ColorManager.appMainColor(
                                                              context:
                                                                  imageContext,
                                                            ),
                                                    ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Expanded(
                                child: CustomSlideFadeInAnimation(
                                  animationDelay: Duration(
                                    milliseconds: 1 * 100,
                                  ),
                                  slideAxis: SlideAxis.x,
                                  slideFromOffset: -0.1,
                                  animate: cubit.performAnimation,
                                  child: Column(
                                    children: [
                                      NameFormField(
                                        cubit: cubit.firstNameCubit,
                                        fullPageContextForFocusNodes:
                                            blocSelectorContext,
                                        nextFocus:
                                            cubit.lastNameCubit.focusNode,
                                        isEnabled: !startLoading,
                                        fieldLabel: 'firstname',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: CustomSlideFadeInAnimation(
                                  animationDelay: Duration(
                                    milliseconds: 1 * 100,
                                  ),
                                  slideAxis: SlideAxis.x,
                                  slideFromOffset: 0.1,
                                  animate: cubit.performAnimation,
                                  child: Column(
                                    children: [
                                      NameFormField(
                                        cubit: cubit.lastNameCubit,
                                        fullPageContextForFocusNodes:
                                            blocSelectorContext,
                                        nextFocus:
                                            cubit.passwordCubit.focusNode,
                                        isEnabled: !startLoading,
                                        fieldLabel: "lastname",
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Expanded(
                                child: CustomSlideFadeInAnimation(
                                  animationDelay: Duration(
                                    milliseconds: 2 * 100,
                                  ),
                                  slideAxis: SlideAxis.x,
                                  slideFromOffset: -0.1,
                                  animate: cubit.performAnimation,
                                  child: Column(
                                    children: [
                                      PasswordFormField(
                                        cubit: cubit.passwordCubit,
                                        fullPageContextForFocusNodes:
                                            blocSelectorContext,
                                        nextFocus: cubit
                                            .confirmPasswordCubit
                                            .focusNode,
                                        isEnabled: !startLoading,
                                        isConfirmPassword: false,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: CustomSlideFadeInAnimation(
                                  animationDelay: Duration(
                                    milliseconds: 2 * 100,
                                  ),
                                  slideAxis: SlideAxis.x,
                                  slideFromOffset: 0.1,
                                  animate: cubit.performAnimation,
                                  child: Column(
                                    children: [
                                      PasswordFormField(
                                        cubit: cubit.confirmPasswordCubit,
                                        fullPageContextForFocusNodes:
                                            blocSelectorContext,
                                        nextFocus: cubit.phoneCubit.focusNode,
                                        isEnabled: !startLoading,
                                        isConfirmPassword: true,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          CustomSlideFadeInAnimation(
                            animationDelay: Duration(milliseconds: 3 * 90),
                            slideAxis: SlideAxis.x,
                            slideFromOffset: -0.1,
                            animate: cubit.performAnimation,
                            child:
                                BlocSelector<
                                  CreateAccountCubit,
                                  CreateAccountStates,
                                  bool
                                >(
                                  selector: (CreateAccountStates state) =>
                                      state.isPhoneVerified,
                                  builder:
                                      (
                                        BuildContext verifyPhoneButtonContext,
                                        bool isPhoneVerified,
                                      ) {
                                        return Column(
                                          children: [
                                            PhoneFormField(
                                              cubit: cubit.phoneCubit,
                                              isEnabled: startLoading
                                                  ? false
                                                  : isPhoneVerified
                                                  ? false
                                                  : true,
                                            ),
                                            SizedBox(height: 5.h),
                                            SharedButton(
                                              text: isPhoneVerified
                                                  ? "Verified"
                                                  : "Verify",
                                              func: startLoading
                                                  ? null
                                                  : isPhoneVerified
                                                  ? null
                                                  : () async {
                                                      await cubit.verifyPhone();
                                                    },
                                            ),
                                          ],
                                        );
                                      },
                                ),
                          ),
                          SizedBox(height: 8.h),
                          CustomSlideFadeInAnimation(
                            animationDelay: Duration(milliseconds: 3 * 90),
                            slideAxis: SlideAxis.x,
                            slideFromOffset: 0.1,
                            animate: cubit.performAnimation,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                BlocSelector<
                                  CreateAccountCubit,
                                  CreateAccountStates,
                                  bool
                                >(
                                  selector: (CreateAccountStates state) =>
                                      state.isValidCountry,
                                  builder:
                                      (
                                        BuildContext countryBuilderContext,
                                        bool isValidCountry,
                                      ) {
                                        return Expanded(
                                          child: ShakeWidget(
                                            shake: cubit.countryShake,
                                            child: DropDownMenuHelper(
                                              enable: !startLoading,
                                              context: countryBuilderContext,
                                              dropdownList: cubit.countries,
                                              onSelectedFunction:
                                                  (String selectedOption) {
                                                    cubit.selectCountry(
                                                      country: selectedOption,
                                                    );
                                                  },
                                              initialSelection: null,
                                              label: "Countries",
                                              isFullWidth:
                                                  AppConstants.isPhoneWidth ==
                                                      true
                                                  ? true
                                                  : false,
                                              hasOtherString: false,
                                              successColor: isValidCountry,
                                            ),
                                          ),
                                        );
                                      },
                                ),
                                SizedBox(width: 10.h),
                                BlocSelector<
                                  CreateAccountCubit,
                                  CreateAccountStates,
                                  bool
                                >(
                                  selector: (CreateAccountStates state) =>
                                      state.isValidCity,
                                  builder:
                                      (
                                        BuildContext cityBuilderContext,
                                        bool isValidCity,
                                      ) {
                                        return Expanded(
                                          child: ShakeWidget(
                                            shake: cubit.cityShake,
                                            child: DropDownMenuHelper(
                                              enable: !startLoading,
                                              context: cityBuilderContext,
                                              dropdownList: cubit.cities,
                                              onSelectedFunction:
                                                  (String selectedOption) {
                                                    cubit.selectCity(
                                                      city: selectedOption,
                                                    );
                                                  },
                                              initialSelection: null,
                                              label: "Cities",
                                              isFullWidth:
                                                  AppConstants.isPhoneWidth ==
                                                      true
                                                  ? true
                                                  : false,
                                              hasOtherString: false,
                                              successColor: isValidCity,
                                            ),
                                          ),
                                        );
                                      },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 8.h),
                          CustomSlideFadeInAnimation(
                            animationDelay: Duration(milliseconds: 4 * 90),
                            slideAxis: SlideAxis.y,
                            slideFromOffset: 0.1,
                            animate: cubit.performAnimation,
                            child:
                                BlocSelector<
                                  CreateAccountCubit,
                                  CreateAccountStates,
                                  LocationModel
                                >(
                                  selector: (CreateAccountStates state) =>
                                      LocationModel(
                                        isPreferToWriteState:
                                            state.isPreferToWriteState,
                                        userTextLocation:
                                            state.userTextLocation,
                                        isVerifiedLocation:
                                            state.isVerifiedLocation,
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
                                                    text:
                                                        cubit.userLocation ==
                                                            null
                                                        ? userLocationModel
                                                                  .isPreferToWriteState
                                                              ? 'Set Now'
                                                              : 'Set Now'
                                                        : "Successfully selected",
                                                    func: startLoading
                                                        ? null
                                                        : cubit.userLocation ==
                                                              null
                                                        ? userLocationModel
                                                                  .isPreferToWriteState
                                                              ? null
                                                              : () async {
                                                                  final result = await navigationContext.push(
                                                                    Routes
                                                                        .mapScreen,
                                                                    extra: GoogleMapScreenModel(
                                                                      initialLocation:
                                                                          null,
                                                                      isCreateAccount:
                                                                          true,
                                                                    ),
                                                                  );

                                                                  if (result !=
                                                                          null &&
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
                                            cubit.userLocation == null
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
                                                          onChanged:
                                                              startLoading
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
                                                        decoration:
                                                            const BoxDecoration(
                                                              shape: BoxShape
                                                                  .circle,
                                                            ),
                                                        clipBehavior: Clip
                                                            .antiAliasWithSaveLayer,
                                                        child: MaterialButton(
                                                          minWidth: 0,
                                                          padding:
                                                              EdgeInsets.zero,
                                                          onPressed:
                                                              startLoading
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
                                                          width:
                                                              double.infinity,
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
                                            CustomSlideFadeInAnimation(
                                              animationDelay: Duration(
                                                milliseconds: 4 * 90,
                                              ),
                                              slideAxis: SlideAxis.y,
                                              slideFromOffset: 0.1,
                                              animate: cubit.performAnimation,
                                              child: LocationFormField(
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
                                            ),
                                          ],
                                        );
                                      },
                                ),
                          ),
                          SizedBox(height: 8.h),
                          CustomSlideFadeInAnimation(
                            animationDelay: Duration(milliseconds: 4 * 90),
                            slideAxis: SlideAxis.y,
                            slideFromOffset: 0.1,
                            animate: cubit.performAnimation,
                            onComplete: (_) {
                              cubit.performAnimation = false;
                            },
                            child: SharedButton(
                              text: "Next",
                              func: startLoading
                                  ? null
                                  : () {
                                      cubit.nextButton(email: email);
                                    },
                            ),
                          ),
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

class LocationModel extends Equatable {
  final bool isPreferToWriteState;
  final String? userTextLocation;
  final bool isVerifiedLocation;

  const LocationModel({
    required this.isPreferToWriteState,
    required this.userTextLocation,
    required this.isVerifiedLocation,
  });

  @override
  List<Object?> get props => [
    isPreferToWriteState,
    userTextLocation,
    isVerifiedLocation,
  ];
}
