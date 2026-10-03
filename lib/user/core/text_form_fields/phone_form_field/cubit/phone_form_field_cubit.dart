import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/use_cases/check_phone_existence_use_case.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/custom_country_picker/cubit/countries.dart';

import 'handlers/phone_form_field_handler.dart';
import 'phone_form_field_states.dart';

class PhoneFormFieldCubit extends Cubit<PhoneFormFieldStates> {
  final CheckPhoneExistenceUseCase checkPhoneExistenceUseCase;
  late final PhoneFormFieldHandler phoneFormFieldHandler;

  PhoneFormFieldCubit({required this.checkPhoneExistenceUseCase})
    : super(PhoneFormFieldStates.initial()) {
    phoneFormFieldHandler = PhoneFormFieldHandler(this);
  }

  CancelToken? cancelCheckingToken;

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController controller = TextEditingController();
  FocusNode focusNode = FocusNode();
  bool shake = false;

  bool isFirstTime = true;

  bool? isExistsPhone;
  String theCompletePhoneNumber = "";
  bool isValidPhoneLength = false;

  @override
  void emit(PhoneFormFieldStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  bool isValidPhoneNumber({required String countryCode}) {
    final RegExp regExp = RegExp(r'^(010|011|012|015)[0-9]{8}$');

    if (countryCode == "EG") {
      return regExp.hasMatch(controller.text.trim());
    }
    return true;
  }

  Map<String, List<int>> countriesAndLengths = {
    "EG": [11],
    "SE": [7, 9],
    "LR": [7],
    "LB": [7, 8],
    "GA": [7],
    "SB": [7],
    "MV": [7],
    "BZ": [7],
    "FM": [7],
    "AW": [7],
    "MH": [7],
    "PW": [7],
    "TZ": [6, 9],
    "PF": [6],
    "NC": [6],
    "GL": [6],
    "WS": [3, 7],
    "FO": [3, 6],
    "CK": [3, 6],
    "NU": [3, 4],
  };

  @override
  Future<void> close() async {
    controller.dispose();
    focusNode.dispose();
    cancelCheckingToken?.cancel();
    await super.close();
  }

  void changePhoneCountry({required Country country}) =>
      phoneFormFieldHandler.changePhoneCountry(country: country);

  void onChangePhone() => phoneFormFieldHandler.onChangePhone();

  void onChangePhoneButDoNotAffectsState() =>
      phoneFormFieldHandler.onChangePhoneButDoNotAffectsState();

  void onSubmitInvalidForm() => phoneFormFieldHandler.onSubmitInvalidForm();

  Future<bool> isPhoneExists({required VoidCallback startLoading}) =>
      phoneFormFieldHandler.isPhoneExists(startLoading: startLoading);
}
