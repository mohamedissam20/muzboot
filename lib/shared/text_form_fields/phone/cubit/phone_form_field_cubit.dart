import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:shopping/user/features/edit_profile/presentation/controller/edit_profile_cubit.dart';
import '../../../utils/is_valid_phone.dart';
import 'phone_form_field_states.dart';

class PhoneFormFieldCubit extends Cubit<PhoneFormFieldStates> {
  PhoneFormFieldCubit() : super(PhoneFormFieldStates.initial());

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

  void start({String? initialValue, String? countryCode, String? countryKey}) {
    if (initialValue != null && countryCode != null && countryKey != null) {
      controller.text = countryCode == 'EG'
          ? initialValue.replaceAll('+2', '')
          : initialValue.replaceAll(countryKey, '');
      theCompletePhoneNumber = countryCode == 'EG'
          ? "$countryKey${controller.text}".replaceFirst("0", "")
          : "$countryKey${controller.text}";

      emit(
        state.copyWith(
          countryCode: countryCode,
          writtenPhoneLength: '${controller.text.length}',
          finalNumberLength: countriesAndLengths[countryCode]!.length != 1
              ? "${countriesAndLengths[countryCode]![0]} - ${countriesAndLengths[countryCode]![1]}"
              : "${countriesAndLengths[countryCode]![0]}",
          countryKey: countryKey,
        ),
      );
    }
  }

  bool isValidPhoneNumber({required String countryCode}) {
    final RegExp regExp = RegExp(r'^(010|011|012|015)[0-9]{8}$');

    if (countryCode == "EG") {
      return regExp.hasMatch(controller.text.trim());
    } else {
      return true;
    }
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
  Future<void> close() {
    controller.dispose();
    focusNode.dispose();
    return super.close();
  }

  void changePhoneCountry({
    required Country country,
    EditProfileCubit? editProfileCubit,
    List<String>? verifiedPhones,
  }) {
    isExistsPhone = false;

    if (countriesAndLengths.containsKey(country.code)) {
      if (countriesAndLengths[country.code]!.length == 2) {
        if (controller.text.length > countriesAndLengths[country.code]![1]) {
          controller.text = controller.text.substring(
            0,
            countriesAndLengths[country.code]![1],
          );
        }
      } else {
        if (controller.text.length > countriesAndLengths[country.code]![0]) {
          controller.text = controller.text.substring(
            0,
            countriesAndLengths[country.code]![0],
          );
        }
      }
    } else {
      if (controller.text.length > 10) {
        controller.text = controller.text.substring(0, 10);
      }
    }

    isValidPhoneLength = isValidPhone(
      value: controller.text.trim(),
      iSOneLength: countriesAndLengths[country.code] == null
          ? true
          : countriesAndLengths[country.code]!.length == 1
          ? true
          : false,
      theLength: countriesAndLengths[country.code] == null
          ? 10
          : countriesAndLengths[country
                .code]![countriesAndLengths[country.code]!.length - 1],
      minLength: countriesAndLengths[country.code] == null
          ? 10
          : countriesAndLengths[country.code]![0],
      maxLength: countriesAndLengths[country.code] == null
          ? 10
          : countriesAndLengths[country
                .code]![countriesAndLengths[country.code]!.length - 1],
    );

    theCompletePhoneNumber = country.code == 'EG'
        ? "+${country.dialCode}${controller.text}".replaceFirst("0", "")
        : "+${country.dialCode}${controller.text}";

    handleSaveAndVerifyIfEditProfileScreen(
      countryKey: country.code,
      editProfileCubit: editProfileCubit,
      verifiedPhones: verifiedPhones,
    );

    if (!isFirstTime) {
      if (formKey.currentState != null) {
        if (formKey.currentState!.validate()) {
          if (countriesAndLengths.containsKey(country.code)) {
            emit(
              state.copyWith(
                isValidField: true,
                writtenPhoneLength: "${controller.text.length}",
                countryKey: "+${country.dialCode}",
                countryCode: country.code,
                finalNumberLength:
                    countriesAndLengths[country.code]!.length != 1
                    ? "${countriesAndLengths[country.code]![0]} - ${countriesAndLengths[country.code]![1]}"
                    : "${countriesAndLengths[country.code]![0]}",
              ),
            );
          } else {
            emit(
              state.copyWith(
                isValidField: true,
                writtenPhoneLength: "${controller.text.length}",
                countryKey: "+${country.dialCode}",
                countryCode: country.code,
                finalNumberLength: "10",
              ),
            );
          }
        } else {
          if (countriesAndLengths.containsKey(country.code)) {
            emit(
              state.copyWith(
                isValidField: false,
                writtenPhoneLength: "${controller.text.length}",
                countryKey: "+${country.dialCode}",
                countryCode: country.code,
                finalNumberLength:
                    countriesAndLengths[country.code]!.length != 1
                    ? "${countriesAndLengths[country.code]![0]} - ${countriesAndLengths[country.code]![1]}"
                    : "${countriesAndLengths[country.code]![0]}",
              ),
            );
          } else {
            emit(
              state.copyWith(
                isValidField: false,
                writtenPhoneLength: "${controller.text.length}",
                countryKey: "+${country.dialCode}",
                countryCode: country.code,
                finalNumberLength: "10",
              ),
            );
          }
        }
      }
    } else {
      if (countriesAndLengths.containsKey(country.code)) {
        emit(
          state.copyWith(
            writtenPhoneLength: "${controller.text.length}",
            countryKey: "+${country.dialCode}",
            countryCode: country.code,
            finalNumberLength: countriesAndLengths[country.code]!.length != 1
                ? "${countriesAndLengths[country.code]![0]} - ${countriesAndLengths[country.code]![1]}"
                : "${countriesAndLengths[country.code]![0]}",
          ),
        );
      } else {
        emit(
          state.copyWith(
            writtenPhoneLength: "${controller.text.length}",
            countryKey: "+${country.dialCode}",
            countryCode: country.code,
            finalNumberLength: "10",
          ),
        );
      }
    }
  }

  void onChangePhone({
    EditProfileCubit? editProfileCubit,
    List<String>? verifiedPhones,
  }) {
    isExistsPhone = false;
    isValidPhoneLength = isValidPhone(
      value: controller.text.trim(),
      iSOneLength: countriesAndLengths[state.countryCode] == null
          ? true
          : countriesAndLengths[state.countryCode]!.length == 1
          ? true
          : false,
      theLength: countriesAndLengths[state.countryCode] == null
          ? 10
          : countriesAndLengths[state
                .countryCode]![countriesAndLengths[state.countryCode]!.length -
                1],
      minLength: countriesAndLengths[state.countryCode] == null
          ? 10
          : countriesAndLengths[state.countryCode]![0],
      maxLength: countriesAndLengths[state.countryCode] == null
          ? 10
          : countriesAndLengths[state
                .countryCode]![countriesAndLengths[state.countryCode]!.length -
                1],
    );
    theCompletePhoneNumber = state.countryCode == 'EG'
        ? "${state.countryKey}${controller.text}".replaceFirst("0", "")
        : "${state.countryKey}${controller.text}";

    handleSaveAndVerifyIfEditProfileScreen(
      countryKey: state.countryKey,
      editProfileCubit: editProfileCubit,
      verifiedPhones: verifiedPhones,
    );

    if (!isFirstTime) {
      if (formKey.currentState != null) {
        if (formKey.currentState!.validate()) {
          emit(
            state.copyWith(
              isValidField: true,
              writtenPhoneLength: "${controller.text.length}",
            ),
          );
        } else {
          emit(
            state.copyWith(
              isValidField: false,
              writtenPhoneLength: "${controller.text.length}",
            ),
          );
        }
      }
    } else {
      emit(state.copyWith(writtenPhoneLength: "${controller.text.length}"));
    }
  }

  void handleSaveAndVerifyIfEditProfileScreen({
    required String countryKey,
    EditProfileCubit? editProfileCubit,
    List<String>? verifiedPhones,
  }) {
    if (verifiedPhones != null && editProfileCubit != null) {
      if (verifiedPhones.contains(theCompletePhoneNumber)) {
        editProfileCubit.setPhoneVerifyingButtonValue(value: true);
        editProfileCubit.setCanSaveValue(
          value: !editProfileCubit.canNotSaveCheck(),
        );
      } else {
        editProfileCubit.setPhoneVerifyingButtonValue(
          value:
              isValidPhoneLength && isValidPhoneNumber(countryCode: countryKey)
              ? false
              : true,
        );
        editProfileCubit.setCanSaveValue(value: false);
      }
    }
  }

  void onSubmitInvalidForm() {
    if (isFirstTime) isFirstTime = false;

    shake = true;
    emit(state.copyWith(isValidField: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      shake = false;
    });
  }

  // void onFieldSubmitted({required FocusNode? nextFocus,required BuildContext context}){
  //
  //   isExistsPhone = false;
  //
  //   if(formKey.currentState != null)
  //   {
  //     if(formKey.currentState!.validate()){
  //       nextFocus == null ?
  //       FocusScope.of(context).unfocus()
  //           :
  //       FocusScope.of(context).requestFocus(nextFocus);
  //     }
  //     else {
  //       onSubmitInvalidForm();
  //     }
  //   }
  // }
}
