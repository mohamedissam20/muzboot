import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

import '../../country_picker/cubit/countries.dart';
import '../../country_picker/cubit/helpers.dart';
import '../../../../components/toast.dart';
import '../../../../failures/failure.dart';
import '../../../../failures/failure_mapper.dart';
import '../phone_form_field_cubit.dart';

class PhoneFormFieldHandler {
  final PhoneFormFieldCubit cubit;
  int activeRequestId = 0;

  PhoneFormFieldHandler(this.cubit);

  void changePhoneCountry({required Country country}) {
    if (cubit.isClosed) return;
    cancelPendingCheck('Phone country changed');
    cubit.isExistsPhone = false;
    updateCanonicalPhone(country.code);

    final List<int> lengthRange = cubit.numberLengthRangeForCountry(
      country.code,
    );

    cubit.emit(
      cubit.state.copyWith(
        isValidField: cubit.isFirstTime
            ? cubit.state.isValidField
            : cubit.isValidPhoneNumber(countryCode: country.code),
        writtenPhoneLength: '${cubit.controller.text.length}',
        finalNumberLength: lengthRange.length == 1
            ? '${lengthRange.first}'
            : '${lengthRange.first} - ${lengthRange.last}',
        countryKey: '+${country.phoneCallingCode}',
        countryCode: country.code,
      ),
    );
  }

  void onChangePhone() {
    if (cubit.isClosed) return;
    onChangePhoneButDoNotAffectsState();

    cubit.emit(
      cubit.state.copyWith(
        isValidField: cubit.isFirstTime
            ? cubit.state.isValidField
            : cubit.isValidPhoneNumber(countryCode: cubit.state.countryCode),
        writtenPhoneLength: '${cubit.controller.text.length}',
      ),
    );
  }

  void onChangePhoneButDoNotAffectsState() {
    if (cubit.isClosed) return;
    cancelPendingCheck('Phone number changed');
    cubit.isExistsPhone = false;
    updateCanonicalPhone(cubit.state.countryCode);
  }

  void updateCanonicalPhone(String countryCode) {
    final PhoneNumber? parsedNumber = cubit.parsedPhoneNumber(
      countryCode: countryCode,
    );
    cubit.isValidPhoneLength = parsedNumber != null;
    cubit.theCompletePhoneNumber = parsedNumber?.international ?? '';
  }

  void onSubmitInvalidForm() {
    if (cubit.isClosed) return;
    cubit.isFirstTime = false;
    cubit.shake = true;
    cubit.emit(cubit.state.copyWith(isValidField: false));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (cubit.isClosed) return;
      cubit.shake = false;
    });
  }

  Future<Either<Failure, bool>> isPhoneAvailable({
    required VoidCallback startLoading,
  }) async {
    if (cubit.isClosed ||
        (cubit.cancelCheckingToken != null &&
            !cubit.cancelCheckingToken!.isCancelled)) {
      return const Right(false);
    }

    if (cubit.formKey.currentState == null) {
      showToast(text: 'Phone field is unavailable', state: ToastStates.error);
      return const Right(false);
    }

    updateCanonicalPhone(cubit.state.countryCode);
    if (!cubit.formKey.currentState!.validate()) {
      onSubmitInvalidForm();
      return const Right(false);
    }

    final int requestId = ++activeRequestId;
    cubit.cancelCheckingToken?.cancel('Replacing previous phone check');
    cubit.cancelCheckingToken = CancelToken();
    startLoading();

    try {
      final Either<Failure, bool> result = await cubit.checkPhoneAvailability(
        fullPhoneNumberWithPlusAndCountryKey: cubit.theCompletePhoneNumber,
        cancelToken: cubit.cancelCheckingToken!,
      );

      if (cubit.isClosed ||
          requestId != activeRequestId ||
          cubit.cancelCheckingToken == null ||
          cubit.cancelCheckingToken!.isCancelled) {
        return const Right(false);
      }

      if (result.isLeft()) {
        final Failure failure = result.swap().getOrElse(
          () => throw Exception(),
        );
        return Left(failure);
      }

      final bool isExisted = result.getOrElse(() => throw Exception());
      if (isExisted) {
        if (cubit.formKey.currentState == null) return const Right(false);
        cubit.isExistsPhone = true;
        cubit.formKey.currentState!.validate();
        onSubmitInvalidForm();
      }
      return Right(!isExisted);
    } catch (error, stackTrace) {
      if (cubit.isClosed ||
          requestId != activeRequestId ||
          cubit.cancelCheckingToken == null ||
          cubit.cancelCheckingToken!.isCancelled) {
        return const Right(false);
      }
      return Left(FailureMapper.fromObject(error, stackTrace));
    } finally {
      if (requestId == activeRequestId) {
        cubit.cancelCheckingToken?.cancel('Phone availability check completed');
        cubit.cancelCheckingToken = null;
      }
    }
  }

  void cancelPendingCheck(String reason) {
    if (cubit.cancelCheckingToken != null) {
      cubit.cancelCheckingToken!.cancel(reason);
      activeRequestId++;
    }
  }
}
