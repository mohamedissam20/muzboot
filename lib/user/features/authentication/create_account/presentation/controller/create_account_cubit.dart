import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/text_form_fields/location_form_field/cubit/location_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/features/authentication/create_account/domain/use_cases/create_account_use_case.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import '../../../../../core/utils/app_constants.dart';
import '../../../register/domain/entities/login_or_sign_up_result_entity.dart';
import '../../../../check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_cubit.dart';
import '../../../../check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';
import 'create_account_states.dart';
import 'package:flutter/material.dart';

class CreateAccountCubit extends Cubit<CreateAccountStates> {
  final CreateAccountUseCase createAccountUseCase;

  CreateAccountCubit({required this.createAccountUseCase})
    : super(CreateAccountStates.initial()) {
    phoneFormFieldWithVerificationButtonCubit.stream.listen(phoneStateListener);
  }

  bool performAnimation = true;

  CancelToken? cancelCreationToken;

  NameFormFieldCubit firstNameCubit = user_di.sl<NameFormFieldCubit>();
  NameFormFieldCubit lastNameCubit = user_di.sl<NameFormFieldCubit>();
  PasswordFormFieldCubit passwordCubit = user_di.sl<PasswordFormFieldCubit>();
  PasswordFormFieldCubit confirmPasswordCubit = user_di
      .sl<PasswordFormFieldCubit>();
  PhoneFormFieldWithVerificationButtonCubit
  phoneFormFieldWithVerificationButtonCubit = user_di
      .sl<PhoneFormFieldWithVerificationButtonCubit>();
  LocationFormFieldCubit locationCubit = user_di.sl<LocationFormFieldCubit>();

  @override
  void emit(CreateAccountStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    cancelCreationToken?.cancel();
    firstNameCubit.close();
    lastNameCubit.close();
    passwordCubit.close();
    confirmPasswordCubit.close();
    phoneFormFieldWithVerificationButtonCubit.close();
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

  bool phoneShake = false;

  LatLng? userLocation;

  void setImage({File? file}) {
    emit(state.copyWith(croppedImage: file));
  }

  void phoneStateListener(
    PhoneFormFieldWithVerificationButtonStates phoneState,
  ) {
    if (phoneState.phoneVerificationStatus ==
        PhoneVerificationStatus.verifying) {
      emit(state.copyWith(startLoading: true,isValidPhone: true));
    } else if (phoneState.phoneVerificationStatus ==
        PhoneVerificationStatus.notVerified) {
      emit(state.copyWith(startLoading: false));
    } else if (phoneState.phoneVerificationStatus ==
        PhoneVerificationStatus.verified) {
      emit(
        state.copyWith(startLoading: false, isValidPhone: true),
      );
    }
  }

  void submitWithUnselectedCountry() {
    if (state.isValidCountry) {
      countryShake = true;
      emit(state.copyWith(isValidCountry: false));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        countryShake = false;
      });
    }
  }

  void submitWithUnVerifiedPhone() {
    phoneShake = true;
    emit(state.copyWith(isValidPhone: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      phoneShake = false;
    });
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
    if (phoneFormFieldWithVerificationButtonCubit
            .state
            .phoneVerificationStatus !=
        PhoneVerificationStatus.verified) {
      submitWithUnVerifiedPhone();
      isAllFieldsValid = false;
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

      UserDataEntity userData = UserDataEntity(
        userEntity: UserEntity(
          firstname: firstNameCubit.controller.text.trim(),
          lastname: lastNameCubit.controller.text.trim(),
          phone: phoneFormFieldWithVerificationButtonCubit
              .phoneFormFieldCubit
              .theCompletePhoneNumber,
          email: email,
          lat: userLocation?.latitude,
          lng: userLocation?.longitude,
          id: null,
          writtenLocation: userLocation == null
              ? locationCubit.controller.text.trim()
              : state.userTextLocation!,
          image: null,
          pin: null,
          countryKey: phoneFormFieldWithVerificationButtonCubit
              .phoneFormFieldCubit
              .state
              .countryKey,
          countryCode: phoneFormFieldWithVerificationButtonCubit
              .phoneFormFieldCubit
              .state
              .countryCode,
        ),
        likes: [],
      );

      final Either<Failure, LoginOrSignUpResultEntity> result =
          await createAccountUseCase.call(
            user: userData.userEntity,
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
          await AppConstants.secureStorageHelper.saveData(
            key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
            value: loginOrSignUpResultEntity.refreshToken,
          );
          await AppConstants.cacheHelper.saveData(
            key: AppConstants.cacheHelper.remindMe,
            value: true,
          );
          await AppConstants.cacheHelper.saveData(
            key: AppConstants.cacheHelper.isLoggedIn,
            value: true,
          );

          AppConstants.accessToken = loginOrSignUpResultEntity.accessToken;
          AppConstants.refreshToken = loginOrSignUpResultEntity.refreshToken;
          userData = userData.copyWith(
            userEntity: userData.userEntity.copyWith(
              id: loginOrSignUpResultEntity.createdId,
              image: loginOrSignUpResultEntity.imageUrl,
            ),
          );
          emit(SuccessCreation(previousState: state,userDataEntity: userData));
        },
      );
    }
  }
}
