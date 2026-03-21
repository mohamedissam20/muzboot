import 'dart:io';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shopping/shared/failures/image_failure.dart';
import 'package:shopping/shared/failures/permission_failures.dart';
import 'package:shopping/shared/services/get_images_helper.dart';
import 'package:shopping/shared/text_form_fields/location_form_field/cubit/location_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/shared/text_form_fields/phone/cubit/phone_form_field_cubit.dart';
import 'package:shopping/shared/components/toast.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_entity.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import '../../../../../../shared/Themes/color_manager.dart';
import '../../../../../../shared/Themes/text_styles.dart';
import '../../../../../../shared/app_constants.dart';
import '../../../../../../shared/features/authentication/domain/use_cases/check_phone_existing_use_case.dart';
import '../../../../../../shared/features/authentication/domain/use_cases/create_account_use_case.dart';
import '../../../../../core/constants.dart';
import '../../../../../../shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_entity.dart';
import 'create_account_states.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart' as app_settings;

class CreateAccountCubit extends Cubit<CreateAccountStates> {
  final CheckPhoneExistingUseCase checkPhoneExistingUseCase;
  final CreateAccountUseCase createAccountUseCase;

  CreateAccountCubit({
    required this.checkPhoneExistingUseCase,
    required this.createAccountUseCase,
  }) : super(CreateAccountStates.initial());

  bool performAnimation = true;

  CancelToken? cancelCreationToken;
  CancelToken? cancelCheckingToken;

  NameFormFieldCubit firstNameCubit = user_di.sl<NameFormFieldCubit>();
  NameFormFieldCubit lastNameCubit = user_di.sl<NameFormFieldCubit>();
  PasswordFormFieldCubit passwordCubit = user_di.sl<PasswordFormFieldCubit>();
  PasswordFormFieldCubit confirmPasswordCubit = user_di
      .sl<PasswordFormFieldCubit>();
  PhoneFormFieldCubit phoneCubit = user_di.sl<PhoneFormFieldCubit>();
  LocationFormFieldCubit locationCubit = user_di.sl<LocationFormFieldCubit>();

  @override
  void emit(CreateAccountStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    cancelCheckingToken?.cancel();
    cancelCreationToken?.cancel();
    firstNameCubit.close();
    lastNameCubit.close();
    passwordCubit.close();
    confirmPasswordCubit.close();
    phoneCubit.close();
    locationCubit.close();
    return super.close();
  }

  bool locationShake = false;

  List<String> countries = ["Egypt"];
  String? selectedCountry;
  bool countryShake = false;
  List<String> cities = ["Fayoum"];
  String? selectedCity;
  bool cityShake = false;

  LatLng? userLocation;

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
    }, (File file) => emit(state.copyWith(croppedImage: file)));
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

  void deleteImage() => emit(state.copyWith(croppedImage: null));

  void submitWithUnselectedCountry() {
    if (state.isValidCountry) {
      countryShake = true;
      emit(state.copyWith(isValidCountry: false));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        countryShake = false;
      });
    }
  }

  void selectCountry({required String country}) {
    selectedCountry = country;
    emit(state.copyWith(isValidCountry: true));
  }

  void submitWithUnselectedCity() {
    if (state.isValidCity) {
      cityShake = true;
      emit(state.copyWith(isValidCity: false));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        cityShake = false;
      });
    }
  }

  void selectCity({required String city}) {
    selectedCity = city;
    emit(state.copyWith(isValidCity: true));
  }

  void submitWithUnselectedLocation() {
    if (!state.isPreferToWriteState) {
      locationShake = true;
      emit(state.copyWith(isVerifiedLocation: false));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        locationShake = false;
      });
    } else {
      locationCubit.onSubmitInvalidForm();
    }
  }

  void selectLocation({
    required LatLng selectedLocation,
    required String selectedTextLocation,
  }) {
    userLocation = selectedLocation;
    emit(
      state.copyWith(
        isVerifiedLocation: true,
        userTextLocation: selectedTextLocation,
      ),
    );
  }

  void cancelSelectedLocation() {
    userLocation = null;
    emit(state.copyWith(userTextLocation: null));
  }

  void togglePreferToRight() {
    if (userLocation != null) userLocation = null;
    emit(
      state.copyWith(
        isPreferToWriteState: !state.isPreferToWriteState,
        userTextLocation: null,
        isVerifiedLocation: true,
      ),
    );
    locationCubit.correctFormFieldColor();
  }

  Future<bool> checkPhone() async {
    if (phoneCubit.formKey.currentState != null) {
      if (phoneCubit.formKey.currentState!.validate()) {
        emit(state.copyWith(startLoading: true));
        cancelCheckingToken = CancelToken();

        final Either<Failure, bool> checkResult =
            await checkPhoneExistingUseCase.call(
              fullPhoneNumberWithPlusAndCountryKey:
                  phoneCubit.theCompletePhoneNumber,
              cancelToken: cancelCheckingToken!,
            );

        return checkResult.fold(
          (Failure failure) {
            showToast(text: failure.message, state: ToastStates.error);
            return false;
          },
          (bool isExisted) {
            if (isExisted) {
              phoneCubit.isExistsPhone = true;
              if (!phoneCubit.formKey.currentState!.validate()) {
                phoneCubit.onSubmitInvalidForm();
              }
              return false;
            } else {
              return true;
            }
          },
        );
      } else {
        phoneCubit.onSubmitInvalidForm();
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
    emit(state.copyWith(startLoading: false, isPhoneVerified: true));
  }

  Future<void> nextButton({required String email}) async {
    bool isAllFieldsValid = true;
    if (!firstNameCubit.formKey.currentState!.validate()) {
      firstNameCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (!lastNameCubit.formKey.currentState!.validate()) {
      lastNameCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (!passwordCubit.formKey.currentState!.validate()) {
      passwordCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (!confirmPasswordCubit.formKey.currentState!.validate()) {
      confirmPasswordCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (passwordCubit.controller.text != confirmPasswordCubit.controller.text) {
      showToast(
        text: "password and confirm password must be the same",
        state: ToastStates.error,
      );
      isAllFieldsValid = false;
    }
    if (!phoneCubit.formKey.currentState!.validate()) {
      phoneCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    } else {
      if (state.isPhoneVerified == false) {
        showToast(text: "you must verify phone", state: ToastStates.error);
        isAllFieldsValid = false;
      }
    }
    if (selectedCountry == null) {
      submitWithUnselectedCountry();
      isAllFieldsValid = false;
    }
    if (selectedCity == null) {
      submitWithUnselectedCity();
      isAllFieldsValid = false;
    }
    if (userLocation == null &&
        (locationCubit.controller.text.isEmpty ||
            locationCubit.controller.text.trim().isEmpty)) {
      submitWithUnselectedLocation();
      isAllFieldsValid = false;
    }

    if (isAllFieldsValid) {
      emit(state.copyWith(startLoading: true));

      cancelCreationToken = CancelToken();

      Constants.user = UserEntity(
        firstname: firstNameCubit.controller.text.trim(),
        lastname: lastNameCubit.controller.text.trim(),
        phone: phoneCubit.theCompletePhoneNumber,
        email: email,
        lat: userLocation?.latitude,
        lng: userLocation?.longitude,
        id: null,
        writtenLocation: userLocation == null
            ? locationCubit.controller.text.trim()
            : state.userTextLocation!,
        image: null,
        pin: null,
        countryKey: phoneCubit.state.countryKey,
        countryCode: phoneCubit.state.countryCode,
      );

      final Either<Failure, LoginOrSignUpResultEntity> result =
          await createAccountUseCase.call(
            user: Constants.user!,
            password: passwordCubit.controller.text,
            image: state.croppedImage,
            cancelToken: cancelCreationToken!,
          );

      await result.fold(
        (Failure failure) {
          emit(state.copyWith(startLoading: false));
          showToast(text: failure.message, state: ToastStates.error);
        },
        (LoginOrSignUpResultEntity loginOrSignUpResultEntity) async {
          await Constants.secureStorageHelper.saveData(
            key: Constants.secureStorageHelper.refreshTokenEndPoint,
            value: loginOrSignUpResultEntity.refreshToken,
          );
          await Constants.cacheHelper.saveData(
            key: Constants.cacheHelper.remindMe,
            value: true,
          );
          await Constants.cacheHelper.saveData(
            key: Constants.cacheHelper.isLoggedIn,
            value: true,
          );

          AppConstants.accessToken = loginOrSignUpResultEntity.accessToken;
          AppConstants.refreshToken = loginOrSignUpResultEntity.refreshToken;
          Constants.user = Constants.user!.copyWith(
            id: loginOrSignUpResultEntity.createdId,
          );

          emit(SuccessCreation(previousState: state));
        },
      );
    }
  }
}
