import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shopping/shared/Themes/color_manager.dart';
import 'package:shopping/shared/Themes/text_styles.dart';
import 'package:shopping/user/core/constants.dart';
import 'package:shopping/shared/components/shared_button.dart';
import 'package:shopping/shared/text_form_fields/name/name_form_field.dart';
import 'package:shopping/shared/text_form_fields/phone/phone_form_field.dart';
import 'package:shopping/user/features/edit_profile/presentation/controller/edit_profile_cubit.dart';

import '../../../../core/routes.dart';
import '../controller/edit_profile_states.dart';

class BackModel extends Equatable {
  final bool startLoading;
  final bool canSave;
  final bool isPhoneVerified;

  const BackModel({
    required this.startLoading,
    required this.canSave,
    required this.isPhoneVerified,
  });

  @override
  List<Object?> get props => [startLoading, canSave, isPhoneVerified];
}

class HomeLayoutValuesModel extends Equatable {
  final String firstname;
  final String lastname;
  final String? image;

  const HomeLayoutValuesModel({
    required this.firstname,
    required this.lastname,
    required this.image,
  });

  @override
  List<Object?> get props => [firstname, lastname, image];
}

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    EditProfileCubit cubit = navigationContext.read<EditProfileCubit>();

    return BlocListener<EditProfileCubit, EditProfileStates>(
      listener: (BuildContext listenerContext, EditProfileStates state) async {
        if (state is AccessDeniedState) {
          cubit.showPermissionDialog(
            context: listenerContext,
            imageSource: state.imageSource,
          );
        } else if (state is VerifyPhoneState) {
          final result = await listenerContext.push(
            Routes.checkPhoneScreen,
            extra: cubit.phoneFormFieldCubit.theCompletePhoneNumber,
          );

          if (result != null) {
            cubit.successVerifyPhone();
          } else {
            cubit.backFromVerifyingPageWithoutVerifying();
          }
        } else if (state is SuccessEdit) {
          listenerContext.pop(state.homeLayoutValuesModel);
        }
      },
      child: BlocSelector<EditProfileCubit, EditProfileStates, BackModel>(
        selector: (EditProfileStates state) => BackModel(
          startLoading: state.startLoading,
          canSave: state.canSave,
          isPhoneVerified: state.isPhoneVerifyingDisabled,
        ),
        builder: (BuildContext blocSelectorContext, BackModel backModel) {
          return WillPopScope(
            onWillPop: backModel.startLoading
                ? () async {
                    return false;
                  }
                : () async {
                    if (backModel.canSave ||
                        backModel.isPhoneVerified == false) {
                      await cubit.backDialog(
                        context: blocSelectorContext,
                        navigationContext: navigationContext,
                      );
                    } else {
                      navigationContext.pop();
                    }
                    return false;
                  },
            child: Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  onPressed: backModel.startLoading
                      ? null
                      : () async {
                          if (backModel.canSave ||
                              backModel.isPhoneVerified == false) {
                            await cubit.backDialog(
                              context: blocSelectorContext,
                              navigationContext: navigationContext,
                            );
                          } else {
                            navigationContext.pop();
                          }
                        },
                  padding: EdgeInsetsDirectional.zero,
                  icon: Icon(
                    Icons.arrow_back_ios,
                    size: 24.r,
                    color: backModel.startLoading
                        ? ColorManager.grey(context: blocSelectorContext)
                        : ColorManager.themeReverseColor(
                            context: blocSelectorContext,
                          ),
                  ),
                ),
                title: Text("Edit profile"),
              ),
              body: Stack(
                children: [
                  ConditionalBuilder(
                    condition: backModel.startLoading,
                    builder: (_) => const LinearProgressIndicator(),
                    fallback: (_) => const SizedBox.shrink(),
                  ),
                  SingleChildScrollView(
                    physics: BouncingScrollPhysics(),
                    child: Padding(
                      padding: EdgeInsets.all(8.0.r),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                'Profile Image',
                                style: TextStyles.font20Bold(
                                  context: blocSelectorContext,
                                ),
                              ),
                              Spacer(),
                              BlocSelector<
                                EditProfileCubit,
                                EditProfileStates,
                                File?
                              >(
                                selector: (EditProfileStates state) =>
                                    state.croppedImage,
                                builder:
                                    (
                                      BuildContext imageButtonBuilderContext,
                                      File? croppedImage,
                                    ) {
                                      return GestureDetector(
                                        onTap: backModel.startLoading
                                            ? null
                                            : () {
                                                if (croppedImage == null) {
                                                  if (cubit.image == null) {
                                                    showModalBottomSheet(
                                                      context:
                                                          imageButtonBuilderContext,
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
                                                  } else {
                                                    showModalBottomSheet(
                                                      context:
                                                          imageButtonBuilderContext,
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
                                                                            .deletePhoto();
                                                                      },
                                                                      child: Center(
                                                                        child: Text(
                                                                          'Delete',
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
                                                } else {
                                                  showModalBottomSheet(
                                                    context:
                                                        imageButtonBuilderContext,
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
                                                                          .deletePhoto();
                                                                    },
                                                                    child: Center(
                                                                      child: Text(
                                                                        'Delete',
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
                                        child: ConditionalBuilder(
                                          condition: croppedImage == null,
                                          builder: (_) => ConditionalBuilder(
                                            condition: cubit.image == null,
                                            builder: (_) => Text(
                                              'Add',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style:
                                                  TextStyles.font20Bold(
                                                    context:
                                                        imageButtonBuilderContext,
                                                  ).copyWith(
                                                    color:
                                                        backModel.startLoading
                                                        ? ColorManager.grey(
                                                            context:
                                                                imageButtonBuilderContext,
                                                          )
                                                        : ColorManager.themeReverseColor(
                                                            context:
                                                                imageButtonBuilderContext,
                                                          ),
                                                  ),
                                            ),
                                            fallback: (_) => Text(
                                              'Edit',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style:
                                                  TextStyles.font20Bold(
                                                    context:
                                                        imageButtonBuilderContext,
                                                  ).copyWith(
                                                    color:
                                                        backModel.startLoading
                                                        ? ColorManager.grey(
                                                            context:
                                                                imageButtonBuilderContext,
                                                          )
                                                        : ColorManager.themeReverseColor(
                                                            context:
                                                                imageButtonBuilderContext,
                                                          ),
                                                  ),
                                            ),
                                          ),
                                          fallback: (_) => Text(
                                            'Edit',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style:
                                                TextStyles.font20Bold(
                                                  context:
                                                      imageButtonBuilderContext,
                                                ).copyWith(
                                                  color: backModel.startLoading
                                                      ? ColorManager.grey(
                                                          context:
                                                              imageButtonBuilderContext,
                                                        )
                                                      : ColorManager.themeReverseColor(
                                                          context:
                                                              imageButtonBuilderContext,
                                                        ),
                                                ),
                                          ),
                                        ),
                                      );
                                    },
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          BlocSelector<
                            EditProfileCubit,
                            EditProfileStates,
                            File?
                          >(
                            selector: (EditProfileStates state) =>
                                state.croppedImage,
                            builder:
                                (
                                  BuildContext imageBuilderContext,
                                  File? croppedImage,
                                ) {
                                  return Container(
                                    height: 140.h,
                                    width: 140.h,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                    ),
                                    clipBehavior: Clip.antiAliasWithSaveLayer,
                                    child: ConditionalBuilder(
                                      condition: croppedImage == null,
                                      builder: (_) => ConditionalBuilder(
                                        condition: cubit.image == null,
                                        builder: (_) => Image(
                                          image: AssetImage(
                                            "assets/images/profile.jpg",
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                        fallback: (_) => CachedNetworkImage(
                                          imageUrl: "${Constants.user!.image}",
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) => Center(
                                            child: Platform.isIOS
                                                ? CupertinoActivityIndicator()
                                                : CircularProgressIndicator(),
                                          ),
                                          errorWidget: (context, url, error) =>
                                              Center(
                                                child: Icon(
                                                  Icons.broken_image,
                                                  size: 25.r,
                                                  color: ColorManager.grey(
                                                    context:
                                                        imageBuilderContext,
                                                  ),
                                                ),
                                              ),
                                        ),
                                      ),
                                      fallback: (_) => Image(
                                        image: FileImage(croppedImage!),
                                      ),
                                    ),
                                  );
                                },
                          ),
                          SizedBox(height: 12.h),
                          Container(
                            height: 1.h,
                            color: ColorManager.grey(
                              context: blocSelectorContext,
                            ),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  children: [
                                    SizedBox(height: 8.h),
                                    NameFormField(
                                      cubit: cubit.firstnameFormFieldCubit,
                                      fullPageContextForFocusNodes:
                                          blocSelectorContext,
                                      nextFocus: cubit
                                          .lastnameFormFieldCubit
                                          .focusNode,
                                      isEnabled: !backModel.startLoading,
                                      fieldLabel: "firstname",
                                      editProfileCubit: cubit,
                                      userActualValue:
                                          Constants.user!.firstname,
                                    ),
                                    SizedBox(height: 8.h),
                                  ],
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  children: [
                                    SizedBox(height: 8.h),
                                    NameFormField(
                                      cubit: cubit.lastnameFormFieldCubit,
                                      fullPageContextForFocusNodes:
                                          blocSelectorContext,
                                      nextFocus:
                                          cubit.phoneFormFieldCubit.focusNode,
                                      isEnabled: !backModel.startLoading,
                                      fieldLabel: "lastname",
                                      editProfileCubit: cubit,
                                      userActualValue: Constants.user!.lastname,
                                    ),
                                    SizedBox(height: 8.h),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Container(
                            height: 1.h,
                            color: ColorManager.grey(
                              context: blocSelectorContext,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  children: [
                                    PhoneFormField(
                                      cubit: cubit.phoneFormFieldCubit,
                                      isEnabled: !backModel.startLoading,
                                      editProfileCubit: cubit,
                                      verifiedPhones: cubit.verifiedPhones,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 5.h),
                          BlocSelector<
                            EditProfileCubit,
                            EditProfileStates,
                            bool
                          >(
                            selector: (EditProfileStates state) =>
                                state.isPhoneVerifiedIndexForUi,
                            builder:
                                (
                                  BuildContext _,
                                  bool isPhoneVerifiedIndexForUi,
                                ) {
                                  return ConditionalBuilder(
                                    condition:
                                        backModel.startLoading &&
                                        !backModel.isPhoneVerified,
                                    builder: (_) => Platform.isIOS
                                        ? CupertinoActivityIndicator()
                                        : CircularProgressIndicator(),
                                    fallback: (_) => SharedButton(
                                      text: backModel.isPhoneVerified
                                          ? isPhoneVerifiedIndexForUi
                                                ? "Verified"
                                                : "Verify"
                                          : "Verify",
                                      func:
                                          backModel.startLoading ||
                                              backModel.isPhoneVerified
                                          ? null
                                          : () async {
                                              FocusScope.of(
                                                blocSelectorContext,
                                              ).unfocus();
                                              await cubit.verifyPhone();
                                            },
                                    ),
                                  );
                                },
                          ),
                          SizedBox(height: 12.h),
                          Container(
                            height: 1.h,
                            color: ColorManager.grey(
                              context: blocSelectorContext,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                Constants.user!.pin == null
                                    ? "Set"
                                    : "Reset Payments Pin",
                                style: TextStyles.font20Bold(
                                  context: blocSelectorContext,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 3.h),
                          Constants.user!.pin == null
                              ? Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        SizedBox(width: 6.w),
                                        Text(
                                          'New Pin',
                                          style: TextStyles.font20Bold(
                                            context: blocSelectorContext,
                                          ),
                                        ),
                                      ],
                                    ),
                                    OtpTextField(
                                      clearText: cubit.clearTextForNewPin,
                                      enabled: !backModel.startLoading,
                                      numberOfFields: 6,
                                      borderColor: ColorManager.grey(
                                        context: blocSelectorContext,
                                      ),
                                      disabledBorderColor: ColorManager.grey(
                                        context: blocSelectorContext,
                                      ),
                                      enabledBorderColor: ColorManager.grey(
                                        context: blocSelectorContext,
                                      ),
                                      focusedBorderColor:
                                          ColorManager.appMainColor(
                                            context: blocSelectorContext,
                                          ),
                                      borderWidth: 1,
                                      fieldWidth: 46.r,
                                      fieldHeight: 50.r,
                                      borderRadius: BorderRadius.circular(10.r),
                                      textStyle: TextStyles.font14Regular(
                                        context: blocSelectorContext,
                                      ),
                                      showFieldAsBox: true,
                                      inputFormatters: [],
                                      onCodeChanged: (value) {
                                        if (cubit.clearTextForNewPin) {
                                          cubit.clearTextForNewPin = false;
                                        }

                                        cubit.onChangeTheNewPin();
                                      },
                                      onSubmit: (code) {
                                        FocusScope.of(
                                          blocSelectorContext,
                                        ).unfocus();
                                        cubit.checkNewPin(code);
                                      },
                                    ),
                                    BlocSelector<
                                      EditProfileCubit,
                                      EditProfileStates,
                                      bool?
                                    >(
                                      selector: (EditProfileStates state) =>
                                          state.wrongNewPin,
                                      builder:
                                          (
                                            BuildContext
                                            checkLengthTextBuilderContext,
                                            bool? wrongNewPin,
                                          ) {
                                            return ConditionalBuilder(
                                              condition: wrongNewPin != null,
                                              builder: (_) => ConditionalBuilder(
                                                condition: wrongNewPin!,
                                                builder: (_) => Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    SizedBox(width: 10.w),
                                                    Text(
                                                      "can not be the same pin",
                                                      style:
                                                          Theme.of(
                                                                checkLengthTextBuilderContext,
                                                              )
                                                              .textTheme
                                                              .bodyMedium!
                                                              .copyWith(
                                                                fontSize: 16.r,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                                color:
                                                                    Colors.red,
                                                              ),
                                                    ),
                                                  ],
                                                ),
                                                fallback: (_) =>
                                                    SizedBox.shrink(),
                                              ),
                                              fallback: (_) => Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                children: [
                                                  SizedBox(width: 10.w),
                                                  Text(
                                                    'If length is not 6 , will not be saved',
                                                    style:
                                                        Theme.of(
                                                              checkLengthTextBuilderContext,
                                                            )
                                                            .textTheme
                                                            .bodyMedium!
                                                            .copyWith(
                                                              fontSize: 16.r,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                              color: Colors.red,
                                                            ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                    ),
                                  ],
                                )
                              : Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        SizedBox(width: 6.w),
                                        Text(
                                          'Current Pin',
                                          style: TextStyles.font20Bold(
                                            context: blocSelectorContext,
                                          ),
                                        ),
                                      ],
                                    ),
                                    OtpTextField(
                                      clearText: cubit.clearTextForCurrentPin,
                                      enabled: cubit.enableEditCurrentPin
                                          ? !backModel.startLoading
                                          : false,
                                      numberOfFields: 6,
                                      borderColor: ColorManager.grey(
                                        context: blocSelectorContext,
                                      ),
                                      disabledBorderColor: ColorManager.grey(
                                        context: blocSelectorContext,
                                      ),
                                      enabledBorderColor: ColorManager.grey(
                                        context: blocSelectorContext,
                                      ),
                                      focusedBorderColor:
                                          ColorManager.appMainColor(
                                            context: blocSelectorContext,
                                          ),
                                      borderWidth: 1,
                                      fieldWidth: 46.r,
                                      fieldHeight: 50.r,
                                      borderRadius: BorderRadius.circular(10.r),
                                      textStyle: TextStyles.font14Regular(
                                        context: blocSelectorContext,
                                      ),
                                      showFieldAsBox: true,
                                      inputFormatters: [],
                                      onCodeChanged: (value) {
                                        if (cubit.clearTextForCurrentPin) {
                                          cubit.clearTextForCurrentPin = false;
                                        }
                                        cubit.onChangeTheOldPin();
                                      },
                                      onSubmit: (code) {
                                        FocusScope.of(
                                          blocSelectorContext,
                                        ).unfocus();
                                        cubit.checkUserPin(code);
                                      },
                                    ),
                                    BlocSelector<
                                      EditProfileCubit,
                                      EditProfileStates,
                                      bool?
                                    >(
                                      selector: (EditProfileStates state) =>
                                          state.wrongPin,
                                      builder:
                                          (
                                            BuildContext newPinBuilderContext,
                                            bool? wrongPin,
                                          ) {
                                            return ConditionalBuilder(
                                              condition: wrongPin != null,
                                              builder: (_) => ConditionalBuilder(
                                                condition: wrongPin!,
                                                builder: (_) => Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    SizedBox(width: 10.w),
                                                    Text(
                                                      'Wrong Pin',
                                                      style:
                                                          TextStyles.font16SemiBold(
                                                            context:
                                                                blocSelectorContext,
                                                          ).copyWith(
                                                            color: Colors.red,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                                fallback: (_) => Column(
                                                  children: [
                                                    SizedBox(height: 3.h),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        SizedBox(width: 6.w),
                                                        Text(
                                                          'New Pin',
                                                          style: TextStyles.font20Bold(
                                                            context:
                                                                blocSelectorContext,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    OtpTextField(
                                                      clearText: cubit
                                                          .clearTextForNewPin,
                                                      enabled: !backModel
                                                          .startLoading,
                                                      numberOfFields: 6,
                                                      borderColor:
                                                          ColorManager.grey(
                                                            context:
                                                                blocSelectorContext,
                                                          ),
                                                      disabledBorderColor:
                                                          ColorManager.grey(
                                                            context:
                                                                blocSelectorContext,
                                                          ),
                                                      enabledBorderColor:
                                                          ColorManager.grey(
                                                            context:
                                                                blocSelectorContext,
                                                          ),
                                                      focusedBorderColor:
                                                          ColorManager.appMainColor(
                                                            context:
                                                                blocSelectorContext,
                                                          ),
                                                      borderWidth: 1,
                                                      fieldWidth: 46.r,
                                                      fieldHeight: 50.r,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10.r,
                                                          ),
                                                      textStyle:
                                                          TextStyles.font14Regular(
                                                            context:
                                                                blocSelectorContext,
                                                          ),
                                                      showFieldAsBox: true,
                                                      inputFormatters: [],
                                                      onCodeChanged: (value) {
                                                        if (cubit
                                                            .clearTextForNewPin) {
                                                          cubit.clearTextForNewPin =
                                                              false;
                                                        }

                                                        cubit
                                                            .onChangeTheNewPin();
                                                      },
                                                      onSubmit: (code) {
                                                        FocusScope.of(
                                                          blocSelectorContext,
                                                        ).unfocus();
                                                        cubit.checkNewPin(code);
                                                      },
                                                    ),
                                                    BlocSelector<
                                                      EditProfileCubit,
                                                      EditProfileStates,
                                                      bool?
                                                    >(
                                                      selector:
                                                          (
                                                            EditProfileStates
                                                            state,
                                                          ) =>
                                                              state.wrongNewPin,
                                                      builder:
                                                          (
                                                            BuildContext
                                                            checkLengthTextBuilderContext,
                                                            bool? wrongNewPin,
                                                          ) {
                                                            return ConditionalBuilder(
                                                              condition:
                                                                  wrongNewPin !=
                                                                  null,
                                                              builder: (_) => ConditionalBuilder(
                                                                condition:
                                                                    wrongNewPin!,
                                                                builder: (_) => Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    SizedBox(
                                                                      width:
                                                                          10.w,
                                                                    ),
                                                                    Text(
                                                                      "can not be the same pin",
                                                                      style:
                                                                          Theme.of(
                                                                            checkLengthTextBuilderContext,
                                                                          ).textTheme.bodyMedium!.copyWith(
                                                                            fontSize:
                                                                                16.r,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                            color:
                                                                                Colors.red,
                                                                          ),
                                                                    ),
                                                                  ],
                                                                ),
                                                                fallback: (_) =>
                                                                    SizedBox.shrink(),
                                                              ),
                                                              fallback: (_) => Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  SizedBox(
                                                                    width: 10.w,
                                                                  ),
                                                                  Text(
                                                                    'If length is not 6 , will not be saved',
                                                                    style:
                                                                        Theme.of(
                                                                          checkLengthTextBuilderContext,
                                                                        ).textTheme.bodyMedium!.copyWith(
                                                                          fontSize:
                                                                              16.r,
                                                                          fontWeight:
                                                                              FontWeight.w400,
                                                                          color:
                                                                              Colors.red,
                                                                        ),
                                                                  ),
                                                                ],
                                                              ),
                                                            );
                                                          },
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              fallback: (_) => Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                children: [
                                                  SizedBox(width: 10.w),
                                                  Text(
                                                    'Enter current pin to reset',
                                                    style:
                                                        TextStyles.font16SemiBold(
                                                          context:
                                                              blocSelectorContext,
                                                        ).copyWith(
                                                          color: ColorManager.themeReverseColor(
                                                            context:
                                                                blocSelectorContext,
                                                          ),
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                    ),
                                  ],
                                ),
                          SizedBox(height: 10.h),
                          ConditionalBuilder(
                            condition: backModel.canSave,
                            builder: (_) => ConditionalBuilder(
                              condition:
                                  backModel.startLoading &&
                                  backModel.isPhoneVerified,
                              builder: (_) => Platform.isIOS
                                  ? CupertinoActivityIndicator()
                                  : CircularProgressIndicator(),
                              fallback: (_) => SharedButton(
                                text: "Save",
                                func: () {
                                  cubit.submitEdit();
                                },
                              ),
                            ),
                            fallback: (_) =>
                                SharedButton(text: "Save", func: null),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
