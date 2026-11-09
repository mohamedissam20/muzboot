import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../../../features/check_phone_and_send_verification/presentation/custom_country_picker/cubit/countries.dart';
import '../../../../../features/check_phone_and_send_verification/presentation/custom_country_picker/cubit/helpers.dart';
import '../../../../components/toast.dart';
import '../../../../failures/failure.dart';
import '../../../../failures/failure_mapper.dart';
import '../phone_form_field_cubit.dart';

class PhoneFormFieldHandler {
  final PhoneFormFieldCubit _cubit;

  PhoneFormFieldHandler(this._cubit);

  void changePhoneCountry({required Country country}) {
    if (_cubit.isClosed) return;
    _cancelPendingCheck('Phone country changed');
    _cubit.isExistsPhone = false;
    _updateCanonicalPhone(country.code);

    final lengthRange = _cubit.numberLengthRangeForCountry(country.code);
    final lengthLabel = lengthRange.length == 1
        ? '${lengthRange.first}'
        : '${lengthRange.first} - ${lengthRange.last}';
    final isValid = _cubit.isValidPhoneNumber(countryCode: country.code);

    _cubit.emit(
      _cubit.state.copyWith(
        isValidField: _cubit.isFirstTime ? _cubit.state.isValidField : isValid,
        writtenPhoneLength: '${_cubit.controller.text.length}',
        finalNumberLength: lengthLabel,
        countryKey: '+${country.phoneCallingCode}',
        countryCode: country.code,
      ),
    );
  }

  void onChangePhone() {
    if (_cubit.isClosed) return;
    onChangePhoneButDoNotAffectsState();

    final isValid = _cubit.isValidPhoneNumber(
      countryCode: _cubit.state.countryCode,
    );
    _cubit.emit(
      _cubit.state.copyWith(
        isValidField: _cubit.isFirstTime ? _cubit.state.isValidField : isValid,
        writtenPhoneLength: '${_cubit.controller.text.length}',
      ),
    );
  }

  void onChangePhoneButDoNotAffectsState() {
    if (_cubit.isClosed) return;
    _cancelPendingCheck('Phone number changed');
    _cubit.isExistsPhone = false;
    _updateCanonicalPhone(_cubit.state.countryCode);
  }

  void _updateCanonicalPhone(String countryCode) {
    final parsedNumber = _cubit.parsedPhoneNumber(countryCode: countryCode);
    _cubit.isValidPhoneLength = parsedNumber != null;
    _cubit.theCompletePhoneNumber = parsedNumber?.international ?? '';
  }

  void onSubmitInvalidForm() {
    if (_cubit.isClosed) return;
    _cubit.isFirstTime = false;
    _cubit.shake = true;
    _cubit.emit(_cubit.state.copyWith(isValidField: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_cubit.isClosed) return;
      _cubit.shake = false;
    });
  }

  Future<bool> isPhoneAvailable({required VoidCallback startLoading}) async {
    if (_cubit.isClosed) return false;

    final formState = _cubit.formKey.currentState;
    if (formState == null) {
      showToast(text: 'Phone field is unavailable', state: ToastStates.error);
      return false;
    }

    _updateCanonicalPhone(_cubit.state.countryCode);
    if (!formState.validate()) {
      onSubmitInvalidForm();
      return false;
    }

    _cancelPendingCheck('Replacing previous phone check');
    final token = CancelToken();
    _cubit.cancelCheckingToken = token;
    startLoading();

    try {
      final Either<Failure, bool> result = await _cubit
          .checkPhoneExistenceUseCase
          .call(
            fullPhoneNumberWithPlusAndCountryKey: _cubit.theCompletePhoneNumber,
            cancelToken: token,
          );

      if (_cubit.isClosed || token.isCancelled) return false;

      return result.fold(
        (failure) {
          showToast(text: failure.message, state: ToastStates.error);
          return false;
        },
        (isExisted) {
          if (!isExisted) return true;

          _cubit.isExistsPhone = true;
          formState.validate();
          onSubmitInvalidForm();
          return false;
        },
      );
    } catch (error, stackTrace) {
      if (!_cubit.isClosed && !token.isCancelled) {
        final failure = FailureMapper.fromObject(error, stackTrace);
        showToast(text: failure.message, state: ToastStates.error);
      }
      return false;
    } finally {
      if (identical(_cubit.cancelCheckingToken, token)) {
        _cubit.cancelCheckingToken = null;
      }
    }
  }

  void _cancelPendingCheck(String reason) {
    final token = _cubit.cancelCheckingToken;
    if (token != null && !token.isCancelled) token.cancel(reason);
    _cubit.cancelCheckingToken = null;
  }
}
