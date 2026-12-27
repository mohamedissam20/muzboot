import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/user/features/edit_profile/domain/use_case/submit_edit_use_case.dart';
import 'package:shopping/user/features/edit_profile/presentation/controller/edit_profile_states.dart';
import 'package:shopping/user/core/dependency_injection/injection_container.dart' as user_di;
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_cubit.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';

import '../../../../core/utils/app_constants.dart';
import 'handlers/edit_profile_handler.dart';

class EditProfileCubit extends Cubit<EditProfileStates> {
  final SubmitEditUseCase submitEditUseCase;

  late final EditProfileHandler editProfileHandler;

  EditProfileCubit({required this.submitEditUseCase})
    : super(EditProfileStates.initial()) {
    editProfileHandler = EditProfileHandler(
      this,
      submitEditUseCase: submitEditUseCase,
    );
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
  Future<void> close() async {
    editProfileHandler.dispose();
    firstnameFormFieldCubit.close();
    lastnameFormFieldCubit.close();
    phoneFormFieldWithVerificationButtonCubit.close();
    await super.close();
  }

  String? image = AppConstants.user!.image;

  bool clearTextForCurrentPin = false;
  bool enableEditCurrentPin = true;
  bool clearTextForNewPin = true;
  String? newPin;

  void start() => editProfileHandler.start();

  bool canNotSaveCheck() => editProfileHandler.canNotSaveCheck();

  void setPhoto(File? file) => editProfileHandler.setPhoto(file);

  void nameListener() => editProfileHandler.nameListener();

  void phoneStateListener(
    PhoneFormFieldWithVerificationButtonStates phoneState,
  ) => editProfileHandler.phoneStateListener(phoneState);

  void checkUserPin(String pin) => editProfileHandler.checkUserPin(pin);

  void checkNewPin(String? pin) => editProfileHandler.checkNewPin(pin);

  void onChangeTheOldPin() => editProfileHandler.onChangeTheOldPin();

  void onChangeTheNewPin() => editProfileHandler.onChangeTheNewPin();

  void submitEdit() => editProfileHandler.submitEdit();
}
