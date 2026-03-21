import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shopping/user/core/constants.dart';
import 'package:shopping/shared/network_services/submit_edit_helper.dart';
import 'package:shopping/shared/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/phone/cubit/phone_form_field_cubit.dart';
import 'package:shopping/user/features/edit_profile/domain/entity/edit_profile_entity.dart';
import 'package:shopping/user/features/edit_profile/domain/use_case/submit_edit_use_case.dart';
import 'package:shopping/user/features/edit_profile/presentation/controller/edit_profile_states.dart';
import 'package:shopping/user/features/edit_profile/presentation/screen/edit_profile_screen.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'package:permission_handler/permission_handler.dart' as app_settings;

import '../../../../../shared/Themes/color_manager.dart';
import '../../../../../shared/Themes/text_styles.dart';
import '../../../../../shared/app_constants.dart';
import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/image_failure.dart';
import '../../../../../shared/failures/permission_failures.dart';
import '../../../../../shared/services/get_images_helper.dart';
import '../../../../../shared/components/toast.dart';
import '../../domain/use_case/check_phone_existing_use_case.dart';

class EditProfileCubit extends Cubit<EditProfileStates> {
  final SubmitEditUseCase submitEditUseCase;
  final EditProfileCheckPhoneExistingUseCase
  editProfileCheckPhoneExistingUseCase;
  EditProfileCubit({
    required this.submitEditUseCase,
    required this.editProfileCheckPhoneExistingUseCase,
  }) : super(EditProfileStates.initial());

  NameFormFieldCubit firstnameFormFieldCubit = user_di.sl<NameFormFieldCubit>()
    ..start(initialValue: Constants.user!.firstname);
  NameFormFieldCubit lastnameFormFieldCubit = user_di.sl<NameFormFieldCubit>()
    ..start(initialValue: Constants.user!.lastname);
  PhoneFormFieldCubit phoneFormFieldCubit = user_di.sl<PhoneFormFieldCubit>()
    ..start(
      initialValue: Constants.user!.phone,
      countryCode: Constants.user!.countryCode,
      countryKey: Constants.user!.countryKey,
    );

  CancelToken? submitEditCancelToken;
  CancelToken? checkPhoneExistingUseCaseCancelToken;

  @override
  void emit(EditProfileStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    submitEditCancelToken?.cancel();
    firstnameFormFieldCubit.close();
    lastnameFormFieldCubit.close();
    phoneFormFieldCubit.close();
    return super.close();
  }

  String? image = Constants.user!.image;
  List<String> verifiedPhones = [Constants.user!.phone];

  bool clearTextForCurrentPin = false;
  bool enableEditCurrentPin = true;
  bool clearTextForNewPin = true;
  String? newPin;

  bool canNotSaveCheck() {
    return firstnameFormFieldCubit.controller.text.trim() ==
            Constants.user!.firstname &&
        lastnameFormFieldCubit.controller.text.trim() ==
            Constants.user!.lastname &&
        state.isPhoneVerifyingDisabled &&
        phoneFormFieldCubit.theCompletePhoneNumber == Constants.user!.phone &&
        newPin == null &&
        state.croppedImage == null &&
        image == Constants.user!.image;
  }

  Future<void> backDialog({
    required BuildContext context,
    required BuildContext navigationContext,
  }) async {
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext dialogBuilderContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        backgroundColor: ColorManager.themeSameColor(
          context: dialogBuilderContext,
        ),
        title: Text(
          'WARNING',
          style: TextStyles.font24Bold(context: dialogBuilderContext),
        ),
        content: Text(
          "Are you sure that you want to cancel this form ?",
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyles.font20Regular(context: dialogBuilderContext),
        ),
        actions: [
          GestureDetector(
            onTap: () {
              Navigator.pop(dialogBuilderContext); // Close the dialog
            },
            child: Text(
              'cancel',
              style: TextStyles.font20Bold(
                context: dialogBuilderContext,
              ).copyWith(color: Colors.green),
            ),
          ),
          SizedBox(width: 5),
          GestureDetector(
            onTap: () {
              Navigator.pop(dialogBuilderContext);
              navigationContext.pop();
            },
            child: Text(
              'yes',
              style: TextStyles.font20Bold(
                context: dialogBuilderContext,
              ).copyWith(color: Colors.green),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> getImage({required ImageSource imageSource}) async {
    final GetImagesHelper getImagesHelper = user_di.sl<GetImagesHelper>();
    final Either<Failure, File> result = await getImagesHelper.getImage(
      imageSource: imageSource,
    );

    return result.fold((Failure failure) {
      if (failure is CancelImageFailure) {
        return;
      } else if (failure is CameraPermissionFailure) {
        emit(
          AccessDeniedState(
            previousState: state,
            imageSource: ImageSource.camera,
          ),
        );
      } else if (failure is GalleryPermissionFailure) {
        emit(
          AccessDeniedState(
            previousState: state,
            imageSource: ImageSource.gallery,
          ),
        );
      } else {
        return showToast(text: failure.message, state: ToastStates.error);
      }
    }, (File file) => emit(state.copyWith(croppedImage: file, canSave: true)));
  }

  void showPermissionDialog({
    required BuildContext context,
    required ImageSource imageSource,
  }) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          imageSource == ImageSource.camera
              ? "Camera Permission Required"
              : "Gallery Permission Required",
        ),
        content: Text(
          imageSource == ImageSource.camera
              ? "Please enable camera access from settings."
              : "Please enable gallery access from settings.",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              app_settings.openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  Future deletePhoto() async {
    image = null;
    if (image != Constants.user!.image) {
      emit(state.copyWith(croppedImage: null, canSave: true));
    } else {
      emit(state.copyWith(croppedImage: null));

      WidgetsBinding.instance.addPostFrameCallback((_) {
        emit(state.copyWith(canSave: !canNotSaveCheck()));
      });
    }
  }

  Future<bool> checkPhone() async {
    if (phoneFormFieldCubit.formKey.currentState != null) {
      if (phoneFormFieldCubit.formKey.currentState!.validate()) {
        emit(state.copyWith(startLoading: true));
        checkPhoneExistingUseCaseCancelToken?.cancel();
        checkPhoneExistingUseCaseCancelToken = CancelToken();

        final Either<Failure, bool> checkResult =
            await editProfileCheckPhoneExistingUseCase.call(
              fullPhoneNumberWithPlusAndCountryKey:
                  phoneFormFieldCubit.theCompletePhoneNumber,
              cancelToken: checkPhoneExistingUseCaseCancelToken!,
            );

        return checkResult.fold(
          (Failure failure) {
            showToast(text: failure.message, state: ToastStates.error);
            return false;
          },
          (bool isExisted) {
            if (isExisted) {
              phoneFormFieldCubit.isExistsPhone = true;
              if (!phoneFormFieldCubit.formKey.currentState!.validate()) {
                phoneFormFieldCubit.onSubmitInvalidForm();
              }
              return false;
            } else {
              return true;
            }
          },
        );
      } else {
        phoneFormFieldCubit.onSubmitInvalidForm();
        return false;
      }
    } else {
      showToast(text: 'something went error', state: ToastStates.error);
      return false;
    }
  }

  Future<void> verifyPhone() async {
    if (!await checkPhone()) {
      emit(state.copyWith(startLoading: false));
    } else {
      emit(VerifyPhoneState(previousState: state));
    }
  }

  void backFromVerifyingPageWithoutVerifying() =>
      emit(state.copyWith(startLoading: false));

  void successVerifyPhone() {
    verifiedPhones.add(phoneFormFieldCubit.theCompletePhoneNumber);
    emit(
      state.copyWith(
        isPhoneVerifiedIndexForUi: true,
        startLoading: false,
        isPhoneVerifyingDisabled: true,
        canSave: true,
      ),
    );
  }

  void setCanSaveValue({required bool value}) {
    emit(state.copyWith(canSave: value));
  }

  void setPhoneVerifyingButtonValue({required bool value}) {
    emit(
      state.copyWith(
        isPhoneVerifyingDisabled: value,
        isPhoneVerifiedIndexForUi: value == false
            ? false
            : (phoneFormFieldCubit.theCompletePhoneNumber ==
                      Constants.user!.phone ||
                  verifiedPhones.contains(
                    phoneFormFieldCubit.theCompletePhoneNumber,
                  ))
            ? true
            : false,
      ),
    );
  }

  void checkUserPin(String pin) {
    if (Constants.user!.pin != pin) {
      clearTextForCurrentPin = true;
      emit(state.copyWith(wrongPin: true));
    } else {
      enableEditCurrentPin = false;
      emit(state.copyWith(wrongPin: false));
    }
  }

  void checkNewPin(String? pin) {
    if (Constants.user!.pin == pin) {
      clearTextForNewPin = true;
      emit(state.copyWith(wrongNewPin: true, canSave: !canNotSaveCheck()));
    } else {
      newPin = pin;
      emit(state.copyWith(wrongNewPin: false, canSave: true));
    }
  }

  void onChangeTheOldPin() {
    emit(state.copyWith(wrongPin: null));
  }

  void onChangeTheNewPin() {
    newPin = null;
    emit(state.copyWith(wrongNewPin: null, canSave: !canNotSaveCheck()));
  }

  void submitEdit() async {
    bool isAllFieldsValid = true;
    if (!firstnameFormFieldCubit.formKey.currentState!.validate()) {
      firstnameFormFieldCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (!lastnameFormFieldCubit.formKey.currentState!.validate()) {
      lastnameFormFieldCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }

    if (state.isPhoneVerifyingDisabled == false) {
      showToast(text: "Please, verify whatsapp", state: ToastStates.error);
      isAllFieldsValid = false;
    }

    if (isAllFieldsValid) {
      emit(state.copyWith(startLoading: true));

      submitEditCancelToken = CancelToken();
      final Either<Failure, String?> result = await submitEditUseCase.call(
        accessToken: AppConstants.accessToken!,
        editProfileEntity: EditProfileEntity(
          firstname: firstnameFormFieldCubit.controller.text.trim(),
          lastname: lastnameFormFieldCubit.controller.text.trim(),
          countryCode: phoneFormFieldCubit.state.countryCode,
          countryKey: phoneFormFieldCubit.state.countryKey,
          phone: phoneFormFieldCubit.theCompletePhoneNumber,
          pin: newPin ?? Constants.user!.pin,
          id: Constants.user!.id!,
        ),
        image: state.croppedImage != null
            ? NewImage(croppedImage: state.croppedImage!)
            : image == null
            ? RemoveImage()
            : OldImage(oldImage: Constants.user!.image!),
        cancelToken: submitEditCancelToken!,
      );

      result.fold(
        (Failure failure) {
          emit(state.copyWith(startLoading: false));
          showToast(text: failure.message, state: ToastStates.error);
        },
        (String? imageUrl) {
          Constants.user = Constants.user!.copyWith(
            firstname: firstnameFormFieldCubit.controller.text.trim(),
            lastname: lastnameFormFieldCubit.controller.text.trim(),
            countryCode: phoneFormFieldCubit.state.countryCode,
            countryKey: phoneFormFieldCubit.state.countryKey,
            phone: phoneFormFieldCubit.theCompletePhoneNumber,
            pin: newPin ?? Constants.user!.pin,
            image: imageUrl,
          );
          emit(
            SuccessEdit(
              previousState: state,
              homeLayoutValuesModel: HomeLayoutValuesModel(
                firstname: firstnameFormFieldCubit.controller.text.trim(),
                lastname: lastnameFormFieldCubit.controller.text.trim(),
                image: imageUrl,
              ),
            ),
          );
        },
      );
    }
  }
}
