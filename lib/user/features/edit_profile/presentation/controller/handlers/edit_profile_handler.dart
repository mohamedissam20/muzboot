import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/edit_profile/data/repository_implementation/edit_profile_repository_implementation.dart';
import 'package:shopping/user/features/edit_profile/domain/entity/edit_profile_entity.dart';
import 'package:shopping/user/features/edit_profile/domain/use_case/submit_edit_use_case.dart';
import 'package:shopping/user/features/edit_profile/presentation/controller/edit_profile_states.dart';
import 'package:shopping/user/features/edit_profile/presentation/screen/edit_profile_screen.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';
import 'package:shopping/user/core/text_form_fields/phone_form_field/country_picker/cubit/helpers.dart';

import '../edit_profile_cubit.dart';

class EditProfileHandler {
  final EditProfileCubit _cubit;
  final SubmitEditUseCase submitEditUseCase;

  CancelToken? submitEditCancelToken;

  EditProfileHandler(this._cubit, {required this.submitEditUseCase});

  void start() {
    if (_cubit.isClosed) return;

    _cubit.firstnameFormFieldCubit.controller.text =
        AppConstants.user!.firstname;
    _cubit.lastnameFormFieldCubit.controller.text = AppConstants.user!.lastname;
    final user = AppConstants.user!;
    final phoneCubit =
        _cubit.phoneFormFieldWithVerificationButtonCubit.phoneFormFieldCubit;
    final lengthRange = phoneCubit.numberLengthRangeForCountry(
      user.countryCode,
    );
    final lengthLabel = lengthRange.length == 1
        ? '${lengthRange.first}'
        : '${lengthRange.first} - ${lengthRange.last}';
    final supportedCountries = countriesWithPhoneMetadata
        .where((country) => country.code == user.countryCode)
        .toList();
    final selectedCountry = supportedCountries.isEmpty
        ? null
        : supportedCountries.first;
    final dialDigits =
        selectedCountry?.phoneCallingCode ??
        user.countryKey.replaceAll(RegExp(r'\D'), '');
    final phoneDigits = user.phone.replaceAll(RegExp(r'\D'), '');
    final nationalNumber = phoneDigits.startsWith(dialDigits)
        ? phoneDigits.substring(dialDigits.length)
        : phoneDigits;

    phoneCubit.emit(
      phoneCubit.state.copyWith(
        countryCode: user.countryCode,
        countryKey: selectedCountry == null ? user.countryKey : '+$dialDigits',
        writtenPhoneLength: '${nationalNumber.length}',
        finalNumberLength: lengthLabel,
      ),
    );
    phoneCubit.controller.text = nationalNumber;
    phoneCubit.theCompletePhoneNumber =
        phoneCubit
            .parsedPhoneNumber(countryCode: user.countryCode)
            ?.international ??
        user.phone;
    phoneCubit.isValidPhoneLength = true;
    AppConstants.appCubit.emit(
      AppConstants.appCubit.state.copyWith(
        verifiedPhones: List<String>.from(
          AppConstants.appCubit.state.verifiedPhones,
        )..add(phoneCubit.theCompletePhoneNumber),
      ),
    );
    _cubit.phoneFormFieldWithVerificationButtonCubit.phoneListener();
  }

  bool canNotSaveCheck() {
    bool x = true;
    if (_cubit.firstnameFormFieldCubit.controller.text.trim() !=
        AppConstants.user!.firstname) {
      x = false;
    }
    if (_cubit.lastnameFormFieldCubit.controller.text.trim() !=
        AppConstants.user!.lastname) {
      x = false;
    }
    if (_cubit
            .phoneFormFieldWithVerificationButtonCubit
            .phoneFormFieldCubit
            .theCompletePhoneNumber !=
        AppConstants.user!.phone) {
      x = false;
    }
    if (_cubit.newPin != null) {
      x = false;
    }
    if (_cubit.state.croppedImage != null) {
      x = false;
    }
    if (_cubit.image != AppConstants.user!.image) {
      x = false;
    }
    return x;
  }

  void setPhoto(File? file) {
    if (_cubit.isClosed) return;
    _cubit.emit(_cubit.state.copyWith(croppedImage: file, canSave: true));
  }

  void nameListener() {
    if (_cubit.isClosed) return;
    _cubit.emit(_cubit.state.copyWith(canSave: !canNotSaveCheck()));
  }

  void phoneStateListener(
    PhoneFormFieldWithVerificationButtonStates phoneState,
  ) {
    if (_cubit.isClosed) return;

    if (phoneState.phoneVerificationStatus ==
        PhoneVerificationStatus.verifying) {
      _cubit.emit(_cubit.state.copyWith(startLoading: true));
    } else if (phoneState.phoneVerificationStatus ==
        PhoneVerificationStatus.notVerified) {
      _cubit.emit(_cubit.state.copyWith(canSave: false, startLoading: false));
    } else if (phoneState.phoneVerificationStatus ==
        PhoneVerificationStatus.verified) {
      _cubit.emit(
        _cubit.state.copyWith(canSave: !canNotSaveCheck(), startLoading: false),
      );
    }
  }

  void checkUserPin(String pin) {
    if (_cubit.isClosed) return;

    if (AppConstants.user!.pin != pin) {
      _cubit.clearTextForCurrentPin = true;
      _cubit.emit(_cubit.state.copyWith(wrongPin: true));
    } else {
      _cubit.enableEditCurrentPin = false;
      _cubit.emit(_cubit.state.copyWith(wrongPin: false));
    }
  }

  void checkNewPin(String? pin) {
    if (_cubit.isClosed) return;

    if (AppConstants.user!.pin == pin) {
      _cubit.clearTextForNewPin = true;
      _cubit.emit(
        _cubit.state.copyWith(wrongNewPin: true, canSave: !canNotSaveCheck()),
      );
    } else {
      _cubit.newPin = pin;
      _cubit.emit(_cubit.state.copyWith(wrongNewPin: false, canSave: true));
    }
  }

  void onChangeTheOldPin() {
    if (_cubit.isClosed) return;
    _cubit.emit(_cubit.state.copyWith(wrongPin: null));
  }

  void onChangeTheNewPin() {
    if (_cubit.isClosed) return;
    _cubit.newPin = null;
    _cubit.emit(
      _cubit.state.copyWith(wrongNewPin: null, canSave: !canNotSaveCheck()),
    );
  }

  Future<void> submitEdit() async {
    if (_cubit.isClosed) return;

    bool isAllFieldsValid = true;
    if (!_cubit.firstnameFormFieldCubit.formKey.currentState!.validate()) {
      _cubit.firstnameFormFieldCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (!_cubit.lastnameFormFieldCubit.formKey.currentState!.validate()) {
      _cubit.lastnameFormFieldCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }

    if (_cubit
            .phoneFormFieldWithVerificationButtonCubit
            .state
            .disablePhoneVerificationButton ==
        false) {
      showToast(text: 'Please, verify whatsapp', state: ToastStates.error);
      isAllFieldsValid = false;
    }

    if (!isAllFieldsValid) return;

    _cubit.emit(_cubit.state.copyWith(startLoading: true));

    submitEditCancelToken = CancelToken();
    final Either<Failure, String?> result = await submitEditUseCase.call(
      editProfileEntity: EditProfileEntity(
        firstname: _cubit.firstnameFormFieldCubit.controller.text.trim(),
        lastname: _cubit.lastnameFormFieldCubit.controller.text.trim(),
        countryCode: _cubit
            .phoneFormFieldWithVerificationButtonCubit
            .phoneFormFieldCubit
            .state
            .countryCode,
        countryKey: _cubit
            .phoneFormFieldWithVerificationButtonCubit
            .phoneFormFieldCubit
            .state
            .countryKey,
        phone: _cubit
            .phoneFormFieldWithVerificationButtonCubit
            .phoneFormFieldCubit
            .theCompletePhoneNumber,
        pin: _cubit.newPin ?? AppConstants.user!.pin,
        id: AppConstants.user!.id!,
      ),
      image: _cubit.state.croppedImage != null
          ? NewImage(croppedImage: _cubit.state.croppedImage!)
          : _cubit.image == null
          ? RemoveImage()
          : OldImage(oldImage: AppConstants.user!.image!),
      cancelToken: submitEditCancelToken!,
    );

    if (_cubit.isClosed) return;

    result.fold(
      (Failure failure) {
        _cubit.emit(_cubit.state.copyWith(startLoading: false));
        showToast(text: failure.message, state: ToastStates.error);
      },
      (String? imageUrl) {
        AppConstants.user = AppConstants.user!.copyWith(
          firstname: _cubit.firstnameFormFieldCubit.controller.text.trim(),
          lastname: _cubit.lastnameFormFieldCubit.controller.text.trim(),
          countryCode: _cubit
              .phoneFormFieldWithVerificationButtonCubit
              .phoneFormFieldCubit
              .state
              .countryCode,
          countryKey: _cubit
              .phoneFormFieldWithVerificationButtonCubit
              .phoneFormFieldCubit
              .state
              .countryKey,
          phone: _cubit
              .phoneFormFieldWithVerificationButtonCubit
              .phoneFormFieldCubit
              .theCompletePhoneNumber,
          pin: _cubit.newPin ?? AppConstants.user!.pin,
          image: imageUrl,
        );
        _cubit.emit(
          SuccessEdit(
            previousState: _cubit.state,
            homeLayoutValuesModel: HomeLayoutValuesModel(
              firstname: _cubit.firstnameFormFieldCubit.controller.text.trim(),
              lastname: _cubit.lastnameFormFieldCubit.controller.text.trim(),
              image: imageUrl,
            ),
          ),
        );
      },
    );
  }

  void dispose() {
    submitEditCancelToken?.cancel();
  }
}
