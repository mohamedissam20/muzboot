import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_cubit.dart';
import 'package:shopping/shared/features/phone_check_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';
import 'package:shopping/user/core/constants.dart';
import 'package:shopping/user/features/edit_profile/network/submit_edit_helper.dart';
import 'package:shopping/shared/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/user/features/edit_profile/domain/entity/edit_profile_entity.dart';
import 'package:shopping/user/features/edit_profile/domain/use_case/submit_edit_use_case.dart';
import 'package:shopping/user/features/edit_profile/presentation/controller/edit_profile_states.dart';
import 'package:shopping/user/features/edit_profile/presentation/screen/edit_profile_screen.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import '../../../../../shared/app_constants.dart';
import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/components/toast.dart';

class EditProfileCubit extends Cubit<EditProfileStates> {
  final SubmitEditUseCase submitEditUseCase;
  EditProfileCubit({required this.submitEditUseCase})
    : super(EditProfileStates.initial()) {
    firstnameFormFieldCubit.controller.addListener(nameListener);
    lastnameFormFieldCubit.controller.addListener(nameListener);
    phoneFormFieldWithVerificationButtonCubit.stream.listen(phoneStateListener);
  }

  NameFormFieldCubit firstnameFormFieldCubit = user_di.sl<NameFormFieldCubit>();
  NameFormFieldCubit lastnameFormFieldCubit = user_di.sl<NameFormFieldCubit>();
  PhoneFormFieldWithVerificationButtonCubit
  phoneFormFieldWithVerificationButtonCubit = user_di
      .sl<PhoneFormFieldWithVerificationButtonCubit>();

  CancelToken? submitEditCancelToken;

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
    phoneFormFieldWithVerificationButtonCubit.close();
    return super.close();
  }

  String? image = Constants.user!.image;

  bool clearTextForCurrentPin = false;
  bool enableEditCurrentPin = true;
  bool clearTextForNewPin = true;
  String? newPin;

  void start() {
    firstnameFormFieldCubit.controller.text = Constants.user!.firstname;
    lastnameFormFieldCubit.controller.text = Constants.user!.lastname;
    phoneFormFieldWithVerificationButtonCubit
        .phoneFormFieldCubit
        .controller
        .text = Constants.user!.countryCode == 'EG'
        ? Constants.user!.phone.replaceAll('+2', '')
        : Constants.user!.phone.replaceAll(Constants.user!.countryKey, '');
    phoneFormFieldWithVerificationButtonCubit
        .phoneFormFieldCubit
        .theCompletePhoneNumber = Constants.user!.countryCode == 'EG'
        ? "${Constants.user!.countryKey}${phoneFormFieldWithVerificationButtonCubit.phoneFormFieldCubit.controller.text}"
              .replaceFirst("0", "")
        : "${Constants.user!.countryKey}${phoneFormFieldWithVerificationButtonCubit.phoneFormFieldCubit.controller.text}";

    phoneFormFieldWithVerificationButtonCubit
            .phoneFormFieldCubit
            .isValidPhoneLength =
        true;

    phoneFormFieldWithVerificationButtonCubit.verifiedPhones = [
      Constants.user!.phone,
    ];

    phoneFormFieldWithVerificationButtonCubit.phoneFormFieldCubit.emit(
      phoneFormFieldWithVerificationButtonCubit.phoneFormFieldCubit.state.copyWith(
        countryCode: Constants.user!.countryCode,
        writtenPhoneLength:
            '${phoneFormFieldWithVerificationButtonCubit.phoneFormFieldCubit.controller.text.length}',
        finalNumberLength:
            phoneFormFieldWithVerificationButtonCubit
                    .phoneFormFieldCubit
                    .countriesAndLengths[Constants.user!.countryCode]!
                    .length !=
                1
            ? "${phoneFormFieldWithVerificationButtonCubit.phoneFormFieldCubit.countriesAndLengths[Constants.user!.countryCode]![0]} - ${phoneFormFieldWithVerificationButtonCubit.phoneFormFieldCubit.countriesAndLengths[Constants.user!.countryCode]![1]}"
            : "${phoneFormFieldWithVerificationButtonCubit.phoneFormFieldCubit.countriesAndLengths[Constants.user!.countryCode]![0]}",
        countryKey: Constants.user!.countryKey,
      ),
    );
  }

  bool canNotSaveCheck() {
    bool x = true;
    if (firstnameFormFieldCubit.controller.text.trim() !=
        Constants.user!.firstname) {
      print(
        "firstnameFormFieldCubit.controller.text.trim() != Constants.user!.firstname",
      );
      x = false;
    }
    if (lastnameFormFieldCubit.controller.text.trim() !=
        Constants.user!.lastname) {
      print(
        "lastnameFormFieldCubit.controller.text.trim() != Constants.user!.lastname",
      );
      x = false;
    }
    if (phoneFormFieldWithVerificationButtonCubit
            .phoneFormFieldCubit
            .theCompletePhoneNumber !=
        Constants.user!.phone) {
      print(
        "phoneFormFieldCubit.theCompletePhoneNumber != Constants.user!.phone",
      );
      x = false;
    }
    if (newPin != null) {
      print("newPin != null");
      x = false;
    }
    if (state.croppedImage != null) {
      print("state.croppedImage != null");
      x = false;
    }
    if (image != Constants.user!.image) {
      print("image != Constants.user!.image");
      x = false;
    }
    return x;
  }

  void setPhoto(File? file) {
    emit(state.copyWith(croppedImage: file, canSave: true));
  }

  void nameListener() {
    emit(state.copyWith(canSave: !canNotSaveCheck()));
  }

  void phoneStateListener(
    PhoneFormFieldWithVerificationButtonStates phoneState,
  ) {
    if (phoneState.phoneVerificationStatus ==
        PhoneVerificationStatus.verifying) {
      emit(state.copyWith(startLoading: true));
    } else if (phoneState.phoneVerificationStatus ==
        PhoneVerificationStatus.notVerified) {
      emit(state.copyWith(canSave: false, startLoading: false));
    } else if (phoneState.phoneVerificationStatus ==
        PhoneVerificationStatus.verified) {
      emit(state.copyWith(canSave: !canNotSaveCheck(), startLoading: false));
    }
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

    if (phoneFormFieldWithVerificationButtonCubit
            .state
            .disablePhoneVerificationButton ==
        false) {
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
          countryCode: phoneFormFieldWithVerificationButtonCubit
              .phoneFormFieldCubit
              .state
              .countryCode,
          countryKey: phoneFormFieldWithVerificationButtonCubit
              .phoneFormFieldCubit
              .state
              .countryKey,
          phone: phoneFormFieldWithVerificationButtonCubit
              .phoneFormFieldCubit
              .theCompletePhoneNumber,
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
            countryCode: phoneFormFieldWithVerificationButtonCubit
                .phoneFormFieldCubit
                .state
                .countryCode,
            countryKey: phoneFormFieldWithVerificationButtonCubit
                .phoneFormFieldCubit
                .state
                .countryKey,
            phone: phoneFormFieldWithVerificationButtonCubit
                .phoneFormFieldCubit
                .theCompletePhoneNumber,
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
