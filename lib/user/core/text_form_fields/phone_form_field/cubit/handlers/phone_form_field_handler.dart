import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';


import '../../../../../features/check_phone_and_send_verification/presentation/custom_country_picker/cubit/countries.dart';
import '../../../../components/toast.dart';
import '../../../../failures/failure.dart';
import '../../../../utils/is_valid_phone.dart';
import '../phone_form_field_cubit.dart';

class PhoneFormFieldHandler {
  final PhoneFormFieldCubit _cubit;

  PhoneFormFieldHandler(this._cubit);

  void changePhoneCountry({required Country country}) {
    if (_cubit.isClosed) return;
    _cubit.isExistsPhone = false;

    if (_cubit.countriesAndLengths.containsKey(country.code)) {
      if (_cubit.countriesAndLengths[country.code]!.length == 2) {
        if (_cubit.controller.text.length > _cubit.countriesAndLengths[country.code]![1]) {
          _cubit.controller.text = _cubit.controller.text.substring(
            0,
            _cubit.countriesAndLengths[country.code]![1],
          );
        }
      } else {
        if (_cubit.controller.text.length > _cubit.countriesAndLengths[country.code]![0]) {
          _cubit.controller.text = _cubit.controller.text.substring(
            0,
            _cubit.countriesAndLengths[country.code]![0],
          );
        }
      }
    } else if (_cubit.controller.text.length > 10) {
      _cubit.controller.text = _cubit.controller.text.substring(0, 10);
    }

    _cubit.isValidPhoneLength = isValidPhone(
      value: _cubit.controller.text.trim(),
      iSOneLength: _cubit.countriesAndLengths[country.code] == null
          ? true
          : _cubit.countriesAndLengths[country.code]!.length == 1,
      theLength: _cubit.countriesAndLengths[country.code] == null
          ? 10
          : _cubit.countriesAndLengths[country.code]![
              _cubit.countriesAndLengths[country.code]!.length - 1
            ],
      minLength: _cubit.countriesAndLengths[country.code] == null
          ? 10
          : _cubit.countriesAndLengths[country.code]![0],
      maxLength: _cubit.countriesAndLengths[country.code] == null
          ? 10
          : _cubit.countriesAndLengths[country.code]![
              _cubit.countriesAndLengths[country.code]!.length - 1
            ],
    );

    _cubit.theCompletePhoneNumber = country.code == 'EG'
        ? "+${country.dialCode}${_cubit.controller.text}".replaceFirst("0", "")
        : "+${country.dialCode}${_cubit.controller.text}";

    if (!_cubit.isFirstTime) {
      if (_cubit.formKey.currentState != null) {
        if (_cubit.formKey.currentState!.validate()) {
          if (_cubit.countriesAndLengths.containsKey(country.code)) {
            _cubit.emit(
              _cubit.state.copyWith(
                isValidField: true,
                writtenPhoneLength: "${_cubit.controller.text.length}",
                countryKey: "+${country.dialCode}",
                countryCode: country.code,
                finalNumberLength:
                    _cubit.countriesAndLengths[country.code]!.length != 1
                    ? "${_cubit.countriesAndLengths[country.code]![0]} - ${_cubit.countriesAndLengths[country.code]![1]}"
                    : "${_cubit.countriesAndLengths[country.code]![0]}",
              ),
            );
          } else {
            _cubit.emit(
              _cubit.state.copyWith(
                isValidField: true,
                writtenPhoneLength: "${_cubit.controller.text.length}",
                countryKey: "+${country.dialCode}",
                countryCode: country.code,
                finalNumberLength: "10",
              ),
            );
          }
        } else if (_cubit.countriesAndLengths.containsKey(country.code)) {
          _cubit.emit(
            _cubit.state.copyWith(
              isValidField: false,
              writtenPhoneLength: "${_cubit.controller.text.length}",
              countryKey: "+${country.dialCode}",
              countryCode: country.code,
              finalNumberLength:
                  _cubit.countriesAndLengths[country.code]!.length != 1
                  ? "${_cubit.countriesAndLengths[country.code]![0]} - ${_cubit.countriesAndLengths[country.code]![1]}"
                  : "${_cubit.countriesAndLengths[country.code]![0]}",
            ),
          );
        } else {
          _cubit.emit(
            _cubit.state.copyWith(
              isValidField: false,
              writtenPhoneLength: "${_cubit.controller.text.length}",
              countryKey: "+${country.dialCode}",
              countryCode: country.code,
              finalNumberLength: "10",
            ),
          );
        }
      }
    } else if (_cubit.countriesAndLengths.containsKey(country.code)) {
      _cubit.emit(
        _cubit.state.copyWith(
          writtenPhoneLength: "${_cubit.controller.text.length}",
          countryKey: "+${country.dialCode}",
          countryCode: country.code,
          finalNumberLength: _cubit.countriesAndLengths[country.code]!.length != 1
              ? "${_cubit.countriesAndLengths[country.code]![0]} - ${_cubit.countriesAndLengths[country.code]![1]}"
              : "${_cubit.countriesAndLengths[country.code]![0]}",
        ),
      );
    } else {
      _cubit.emit(
        _cubit.state.copyWith(
          writtenPhoneLength: "${_cubit.controller.text.length}",
          countryKey: "+${country.dialCode}",
          countryCode: country.code,
          finalNumberLength: "10",
        ),
      );
    }
  }

  void onChangePhone() {
    if (_cubit.isClosed) return;
    onChangePhoneButDoNotAffectsState();
    if (!_cubit.isFirstTime) {
      if (_cubit.formKey.currentState != null) {
        if (_cubit.formKey.currentState!.validate()) {
          _cubit.emit(
            _cubit.state.copyWith(
              isValidField: true,
              writtenPhoneLength: "${_cubit.controller.text.length}",
            ),
          );
        } else {
          _cubit.emit(
            _cubit.state.copyWith(
              isValidField: false,
              writtenPhoneLength: "${_cubit.controller.text.length}",
            ),
          );
        }
      }
    } else {
      _cubit.emit(_cubit.state.copyWith(writtenPhoneLength: "${_cubit.controller.text.length}"));
    }
  }

  void onChangePhoneButDoNotAffectsState() {
    if (_cubit.isClosed) return;
    _cubit.isExistsPhone = false;
    _cubit.isValidPhoneLength = isValidPhone(
      value: _cubit.controller.text.trim(),
      iSOneLength: _cubit.countriesAndLengths[_cubit.state.countryCode] == null
          ? true
          : _cubit.countriesAndLengths[_cubit.state.countryCode]!.length == 1,
      theLength: _cubit.countriesAndLengths[_cubit.state.countryCode] == null
          ? 10
          : _cubit.countriesAndLengths[_cubit.state.countryCode]![
              _cubit.countriesAndLengths[_cubit.state.countryCode]!.length - 1
            ],
      minLength: _cubit.countriesAndLengths[_cubit.state.countryCode] == null
          ? 10
          : _cubit.countriesAndLengths[_cubit.state.countryCode]![0],
      maxLength: _cubit.countriesAndLengths[_cubit.state.countryCode] == null
          ? 10
          : _cubit.countriesAndLengths[_cubit.state.countryCode]![
              _cubit.countriesAndLengths[_cubit.state.countryCode]!.length - 1
            ],
    );
    _cubit.theCompletePhoneNumber = _cubit.state.countryCode == 'EG'
        ? "${_cubit.state.countryKey}${_cubit.controller.text}".replaceFirst("0", "")
        : "${_cubit.state.countryKey}${_cubit.controller.text}";
  }

  void onSubmitInvalidForm() {
    if (_cubit.isClosed) return;
    if (_cubit.isFirstTime) _cubit.isFirstTime = false;

    _cubit.shake = true;
    _cubit.emit(_cubit.state.copyWith(isValidField: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_cubit.isClosed) return;
      _cubit.shake = false;
    });
  }

  Future<bool> isPhoneExists({required VoidCallback startLoading}) async {
    if (_cubit.isClosed) return false;
    if (_cubit.formKey.currentState != null) {
      if (_cubit.formKey.currentState!.validate()) {
        startLoading();
        final CancelToken token = CancelToken();
        _cubit.cancelCheckingToken = token;

        final Either<Failure, bool> checkResult =
            await _cubit.checkPhoneExistenceUseCase.call(
              fullPhoneNumberWithPlusAndCountryKey: _cubit.theCompletePhoneNumber,
              cancelToken: token,
            );

        if (_cubit.isClosed) return false;

        return checkResult.fold(
          (Failure failure) {
            showToast(text: failure.message, state: ToastStates.error);
            return false;
          },
          (bool isExisted) {
            if (isExisted) {
              _cubit.isExistsPhone = true;
              if (!_cubit.formKey.currentState!.validate()) {
                _cubit.onSubmitInvalidForm();
              }
              return false;
            }
            return true;
          },
        );
      }
      _cubit.onSubmitInvalidForm();
      return false;
    }
    showToast(text: 'something went error', state: ToastStates.error);
    return false;
  }
}
