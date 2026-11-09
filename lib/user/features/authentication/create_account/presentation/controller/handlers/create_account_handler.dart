import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/create_account/domain/use_cases/create_account_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import '../../../../../check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';
import '../create_account_cubit.dart';
import '../create_account_states.dart';

class CreateAccountHandler {
  final CreateAccountCubit _cubit;
  final CreateAccountUseCase createAccountUseCase;

  CancelToken? cancelCreationToken;
  bool _isCreatingAccount = false;

  CreateAccountHandler(this._cubit, {required this.createAccountUseCase});

  Future<void> nextButton({required String email}) async {
    if (_cubit.isClosed || _cubit.state.startLoading || _isCreatingAccount) {
      return;
    }

    bool isAllFieldsValid = true;

    if (!_cubit.firstNameCubit.formKey.currentState!.validate()) {
      _cubit.firstNameCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (!_cubit.lastNameCubit.formKey.currentState!.validate()) {
      _cubit.lastNameCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (!_cubit.passwordCubit.formKey.currentState!.validate()) {
      _cubit.passwordCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (!_cubit.confirmPasswordCubit.formKey.currentState!.validate()) {
      _cubit.confirmPasswordCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (_cubit
            .phoneFormFieldWithVerificationButtonCubit
            .state
            .phoneVerificationStatus !=
        PhoneVerificationStatus.verified) {
      _cubit.locationAndAddressHandler.submitWithUnVerifiedPhone();
      isAllFieldsValid = false;
    }
    if (_cubit.selectedCountry == null) {
      _cubit.locationAndAddressHandler.submitWithUnselectedCountry();
      isAllFieldsValid = false;
    }
    if (_cubit.selectedCity == null) {
      _cubit.locationAndAddressHandler.submitWithUnselectedCity();
      isAllFieldsValid = false;
    }
    if (_cubit.userLocation == null &&
        (_cubit.locationCubit.controller.text.isEmpty ||
            _cubit.locationCubit.controller.text.trim().isEmpty)) {
      _cubit.locationAndAddressHandler.submitWithUnselectedLocation();
      isAllFieldsValid = false;
    }

    if (isAllFieldsValid) {
      _isCreatingAccount = true;
      _cubit.emit(_cubit.state.copyWith(startLoading: true));

      final requestToken = CancelToken();
      cancelCreationToken = requestToken;

      UserDataEntity userData = UserDataEntity(
        userEntity: UserEntity(
          firstname: _cubit.firstNameCubit.controller.text.trim(),
          lastname: _cubit.lastNameCubit.controller.text.trim(),
          phone: _cubit
              .phoneFormFieldWithVerificationButtonCubit
              .phoneFormFieldCubit
              .theCompletePhoneNumber,
          email: email,
          lat: _cubit.userLocation?.latitude,
          lng: _cubit.userLocation?.longitude,
          id: null,
          writtenLocation: _cubit.userLocation == null
              ? _cubit.locationCubit.controller.text.trim()
              : _cubit.state.userTextLocation!,
          image: null,
          pin: null,
          countryKey: _cubit
              .phoneFormFieldWithVerificationButtonCubit
              .phoneFormFieldCubit
              .state
              .countryKey,
          countryCode: _cubit
              .phoneFormFieldWithVerificationButtonCubit
              .phoneFormFieldCubit
              .state
              .countryCode,
        ),
        likes: [],
      );

      try {
        final Either<Failure, LoginOrSignUpResultEntity> result =
            await createAccountUseCase.call(
              user: userData.userEntity,
              password: _cubit.passwordCubit.controller.text,
              image: _cubit.state.croppedImage,
              cancelToken: requestToken,
            );

        if (_cubit.isClosed || requestToken.isCancelled) return;

        await result.fold(
          (Failure failure) {
            _cubit.emit(_cubit.state.copyWith(startLoading: false));
            showToast(text: failure.message, state: ToastStates.error);
          },
          (LoginOrSignUpResultEntity loginOrSignUpResultEntity) async {
            await AppConstants.secureStorageHelper.saveData(
              key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
              value: loginOrSignUpResultEntity.refreshToken,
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
            _cubit.emit(
              SuccessCreation(
                previousState: _cubit.state,
                userDataEntity: userData,
              ),
            );
          },
        );
      } catch (error, stackTrace) {
        if (!_cubit.isClosed && !requestToken.isCancelled) {
          final failure = FailureMapper.fromObject(error, stackTrace);
          _cubit.emit(_cubit.state.copyWith(startLoading: false));
          showToast(text: failure.message, state: ToastStates.error);
        }
      } finally {
        _isCreatingAccount = false;
        if (identical(cancelCreationToken, requestToken)) {
          cancelCreationToken = null;
        }
      }
    }
  }

  void dispose() {
    cancelCreationToken?.cancel();
  }
}
