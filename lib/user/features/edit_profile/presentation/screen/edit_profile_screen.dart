import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/back_screen.dart';
import 'package:shopping/user/core/components/loading_screen.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/handle_back.dart';
import 'package:shopping/user/core/utils/pick_image.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/text_form_fields/name/name_form_field.dart';
import 'package:shopping/user/features/edit_profile/presentation/controller/edit_profile_cubit.dart';

import '../../../../core/features/phone_check_and_send_verification/presentation/phone_form_field_with_verification_button/views/phone_form_field_with_verification_button.dart';
import '../controller/edit_profile_states.dart';

class HomeLayoutValuesModel {
  final String firstname;
  final String lastname;
  final String? image;
  HomeLayoutValuesModel({
    required this.firstname,
    required this.lastname,
    required this.image,
  });
}

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    EditProfileCubit cubit = navigationContext.read<EditProfileCubit>();

    return BlocListener<EditProfileCubit, EditProfileStates>(
      listener: (BuildContext listenerContext, EditProfileStates state) async {
        if (state is SuccessEdit) {
          listenerContext.pop(state.homeLayoutValuesModel);
        }
      },
      child: BlocSelector<EditProfileCubit, EditProfileStates, ({bool startLoading, bool canSave})>(
        selector: (EditProfileStates state) =>
            (startLoading: state.startLoading, canSave: state.canSave),
        builder: (BuildContext blocSelectorContext, ({bool startLoading, bool canSave}) state) {
          return BackScreen(
            showBackDialog: state.canSave,
            blockBackWhileLoading: state.startLoading,
            child: LoadingScreen(
              startLoading: state.startLoading,
              child: Scaffold(
                appBar: AppBar(
                  leading: IconButton(
                    onPressed: () async {
                      await handleBack(
                        navigationContext: navigationContext,
                        showBackDialog: state.canSave,
                      );
                    },
                    padding: EdgeInsetsDirectional.zero,
                    icon: Icon(
                      Icons.arrow_back_ios,
                      size: 24.r,
                      color: ColorManager.themeReverseColor(
                        context: blocSelectorContext,
                      ),
                    ),
                  ),
                  title: Text("Edit profile"),
                ),
                body: Stack(
                  children: [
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
                                          onTap: () {
                                            showImagePickerOptions(
                                              context1:
                                                  imageButtonBuilderContext,
                                              onGetImage: (File file) {
                                                cubit.setPhoto(file);
                                              },
                                              isCover: false,
                                              showDeleteOption:
                                                  cubit.image != null,
                                              onDelete: () {
                                                cubit.image = null;
                                                cubit.setPhoto(null);
                                              },
                                            );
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
                                                      color: ColorManager.themeReverseColor(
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
                                                      color: ColorManager.themeReverseColor(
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
                                                    color: ColorManager.themeReverseColor(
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
                                            imageUrl:
                                                "${AppConstants.user!.image}",
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) => Center(
                                              child: Platform.isIOS
                                                  ? CupertinoActivityIndicator()
                                                  : CircularProgressIndicator(),
                                            ),
                                            errorWidget:
                                                (context, url, error) => Center(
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
                                        isEnabled: true,
                                        fieldLabel: "firstname",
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
                                        isEnabled: true,
                                        fieldLabel: "lastname",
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
                            PhoneFormFieldWithVerificationButton(
                              cubit: cubit
                                  .phoneFormFieldWithVerificationButtonCubit,
                                  startLoading: state.startLoading,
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
                                  AppConstants.user!.pin == null
                                      ? "Set"
                                      : "Reset Payments Pin",
                                  style: TextStyles.font20Bold(
                                    context: blocSelectorContext,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 3.h),
                            AppConstants.user!.pin == null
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
                                        enabled: true,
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
                                        borderRadius: BorderRadius.circular(
                                          10.r,
                                        ),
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
                                                                  fontSize:
                                                                      16.r,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400,
                                                                  color: Colors
                                                                      .red,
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
                                            ? true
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
                                        borderRadius: BorderRadius.circular(
                                          10.r,
                                        ),
                                        textStyle: TextStyles.font14Regular(
                                          context: blocSelectorContext,
                                        ),
                                        showFieldAsBox: true,
                                        inputFormatters: [],
                                        onCodeChanged: (value) {
                                          if (cubit.clearTextForCurrentPin) {
                                            cubit.clearTextForCurrentPin =
                                                false;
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
                                                        enabled: true,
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
                                                          cubit.checkNewPin(
                                                            code,
                                                          );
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
                                                            ) => state
                                                                .wrongNewPin,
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
                                                                              fontSize: 16.r,
                                                                              fontWeight: FontWeight.w400,
                                                                              color: Colors.red,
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
                                                                      width:
                                                                          10.w,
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
                              condition: state.canSave,
                              builder: (_) => SharedButton(
                                text: "Save",
                                func: () {
                                  cubit.submitEdit();
                                },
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
            ),
          );
        },
      ),
    );
  }
}
