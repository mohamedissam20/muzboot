import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:shopping/user/core/utils/app_constants.dart';

import '../../country_picker/cubit/countries.dart';
import '../../country_picker/cubit/helpers.dart';
import '../../../../components/toast.dart';
import '../../../../failures/failure.dart';
import '../unique_phone_form_field_cubit.dart';

class UniquePhoneFormFieldHandler {
  final UniquePhoneFormFieldCubit cubit;
  int activeRequestId = 0;

  UniquePhoneFormFieldHandler(this.cubit);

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

    final bool? isCurrentFormValid = validateCurrentPhoneFieldIfNeeded();
    if (isCurrentFormValid != null &&
        isCurrentFormValid != cubit.state.isValidField) {
      cubit.emit(cubit.state.copyWith(isValidField: isCurrentFormValid));
    }
  }

  void onChangePhone() {
    if (cubit.isClosed) return;
    onChangePhoneButDoNotAffectsState();

    final bool? isCurrentFormValid = validateCurrentPhoneFieldIfNeeded();

    cubit.emit(
      cubit.state.copyWith(
        isValidField:
            isCurrentFormValid ??
            (cubit.isFirstTime
                ? cubit.state.isValidField
                : cubit.isValidPhoneNumber(
                    countryCode: cubit.state.countryCode,
                  )),
        writtenPhoneLength: '${cubit.controller.text.length}',
      ),
    );
  }

  bool? validateCurrentPhoneFieldIfNeeded() {
    if (cubit.isFirstTime) return null;

    final FormState? currentFormState = cubit.formKey.currentState;
    if (currentFormState == null) return null;

    return currentFormState.validate();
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
    cubit.emit(
      cubit.state.copyWith(
        isValidField: false,
        shakeRevision: cubit.state.shakeRevision + 1,
      ),
    );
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

    try {
      startLoading();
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
        if (!AppConstants.existedPhones.contains(
          cubit.theCompletePhoneNumber,
        )) {
          AppConstants.existedPhones.add(cubit.theCompletePhoneNumber);
        }
        if (cubit.formKey.currentState == null) return const Right(false);
        cubit.isExistsPhone = true;
        cubit.formKey.currentState!.validate();
        onSubmitInvalidForm();
      }
      return Right(!isExisted);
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
