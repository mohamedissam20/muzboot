import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/features/authentication/create_account/domain/entities/create_account_result_entity.dart';
import 'package:shopping/user/features/authentication/create_account/domain/integration/create_account_session_writer.dart';
import 'package:shopping/user/features/authentication/create_account/domain/use_cases/create_account_use_case.dart';
import '../../../../../check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';
import '../create_account_cubit.dart';
import '../create_account_states.dart';

class CreateAccountHandler {
  final CreateAccountCubit _cubit;
  final CreateAccountUseCase createAccountUseCase;
  final CreateAccountSessionWriter persistSession;

  CancelToken? cancelCreationToken;
  bool _isCreatingAccount = false;

  CreateAccountHandler(
    this._cubit, {
    required this.createAccountUseCase,
    required this.persistSession,
  });

  Future<void> nextButton({required String email}) async {
    if (_cubit.isClosed || _cubit.state.startLoading || _isCreatingAccount) {
      return;
    }

    bool isAllFieldsValid = true;

    if (_cubit.firstNameCubit.formKey.currentState?.validate() != true) {
      _cubit.firstNameCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (_cubit.lastNameCubit.formKey.currentState?.validate() != true) {
      _cubit.lastNameCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (_cubit.passwordCubit.formKey.currentState?.validate() != true) {
      _cubit.passwordCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (_cubit.confirmPasswordCubit.formKey.currentState?.validate() != true) {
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
    if (_cubit.selectedCountry?.trim().isNotEmpty != true) {
      _cubit.locationAndAddressHandler.submitWithUnselectedCountry();
      isAllFieldsValid = false;
    }
    if (_cubit.selectedCity?.trim().isNotEmpty != true) {
      _cubit.locationAndAddressHandler.submitWithUnselectedCity();
      isAllFieldsValid = false;
    }
    if (_cubit.userLocation == null) {
      if (!_cubit.state.isPreferToWriteState ||
          _cubit.locationCubit.controller.text.trim().isEmpty) {
        _cubit.locationAndAddressHandler.submitWithUnselectedLocation();
        isAllFieldsValid = false;
      }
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
              : _cubit.userLocation!.displayName,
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
          country: _cubit.selectedCountry!.trim(),
          city: _cubit.selectedCity!.trim(),
        ),
        likes: [],
      );

      try {
        final Either<Failure, CreateAccountResultEntity> result =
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
          (CreateAccountResultEntity result) async {
            Either<Failure, Unit> sessionResult;
            try {
              sessionResult = await persistSession(result);
            } catch (error, stackTrace) {
              sessionResult = Left(FailureMapper.fromObject(error, stackTrace));
            }
            sessionResult.fold(
              (Failure failure) => showToast(
                text:
                    'Account created, but the login session could not be saved. '
                    'You may need to sign in again after restarting the app. '
                    '${failure.message}',
                state: ToastStates.error,
              ),
              (_) {},
            );
            userData = userData.copyWith(
              userEntity: userData.userEntity.copyWith(
                id: result.createdId,
                image: result.imageUrl,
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
