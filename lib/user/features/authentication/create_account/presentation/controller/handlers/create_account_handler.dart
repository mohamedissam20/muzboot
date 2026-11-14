import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/create_account/domain/entities/create_account_result_entity.dart';
import 'package:shopping/user/features/authentication/create_account/domain/use_cases/create_account_use_case.dart';
import 'package:shopping/user/features/authentication/create_account/domain/use_cases/persist_remember_me_preference_use_case.dart';
import '../../../../../../core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import '../../../../../check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';
import '../create_account_cubit.dart';
import '../create_account_states.dart';

class CreateAccountHandler {
  final CreateAccountCubit cubit;
  final CreateAccountUseCase createAccountUseCase;
  final PersistRememberMePreferenceUseCase persistRememberMePreferenceUseCase;

  CancelToken? cancelCreationToken;
  bool isCreatingAccount = false;

  CreateAccountHandler(
    this.cubit, {
    required this.createAccountUseCase,
    required this.persistRememberMePreferenceUseCase,
  });

  Future<void> nextButton({required String email}) async {
    if (cubit.isClosed || cubit.state.startLoading || isCreatingAccount) {
      return;
    }

    if (!validateAccountForm()) return;

    isCreatingAccount = true;
    cubit.emit(cubit.state.copyWith(startLoading: true));
    cancelCreationToken?.cancel();
    cancelCreationToken = CancelToken();

    final UserDataEntity userData = buildUserData(email: email);

    bool cancellationObserved = false;
    try {
      final Either<Failure, CreateAccountResultEntity> createAccountResult =
          await submitAccountCreation(userData: userData);

      if (cubit.isClosed || cancelCreationToken?.isCancelled == true) {
        cancellationObserved = cancelCreationToken?.isCancelled == true;
        return;
      }

      if (createAccountResult.isLeft()) {
        final Failure failure = createAccountResult.swap().getOrElse(
          () => throw Exception(),
        );
        showAccountCreationFailure(failure: failure);
        return;
      }

      final CreateAccountResultEntity createdAccount = createAccountResult
          .getOrElse(() => throw Exception());
      final Either<Failure, Unit> sessionResult =
          await persistCreatedAccountSession(account: createdAccount);

      if (cubit.isClosed || cancelCreationToken?.isCancelled == true) {
        cancellationObserved = cancelCreationToken?.isCancelled == true;
        return;
      }

      if (sessionResult.isLeft()) {
        final Failure failure = sessionResult.swap().getOrElse(
          () => throw Exception(),
        );
        showAccountCreationFailure(failure: failure);
        return;
      }

      AppConstants.accessToken = createdAccount.accessToken;
      AppConstants.refreshToken = createdAccount.refreshToken;
      emitSuccessfulCreation(userData: userData, account: createdAccount);
    } catch (error, stackTrace) {
      if (cubit.isClosed || cancelCreationToken?.isCancelled == true) {
        cancellationObserved = cancelCreationToken?.isCancelled == true;
        return;
      }
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      showAccountCreationFailure(failure: failure);
    } finally {
      if (cancellationObserved && !cubit.isClosed) {
        cubit.emit(cubit.state.copyWith(startLoading: false));
      }
      isCreatingAccount = false;
      cancelCreationToken?.cancel();
      cancelCreationToken = null;
    }
  }

  bool validateAccountForm() {
    bool isValid = true;

    if (cubit.firstNameCubit.formKey.currentState?.validate() != true) {
      cubit.firstNameCubit.onSubmitInvalidForm();
      isValid = false;
    }
    if (cubit.lastNameCubit.formKey.currentState?.validate() != true) {
      cubit.lastNameCubit.onSubmitInvalidForm();
      isValid = false;
    }
    if (cubit.passwordCubit.formKey.currentState?.validate() != true) {
      cubit.passwordCubit.onSubmitInvalidForm();
      isValid = false;
    }
    if (cubit.confirmPasswordCubit.formKey.currentState?.validate() != true) {
      cubit.confirmPasswordCubit.onSubmitInvalidForm();
      isValid = false;
    }
    if (cubit
            .phoneFormFieldWithVerificationButtonCubit
            .state
            .phoneVerificationStatus !=
        PhoneVerificationStatus.verified) {
      cubit.locationAndAddressHandler.submitWithUnVerifiedPhone();
      isValid = false;
    }
    if (cubit.selectedCountry?.trim().isNotEmpty != true) {
      cubit.locationAndAddressHandler.submitWithUnselectedCountry();
      isValid = false;
    }
    if (cubit.selectedCity?.trim().isNotEmpty != true) {
      cubit.locationAndAddressHandler.submitWithUnselectedCity();
      isValid = false;
    }
    if (cubit.userLocation == null &&
        (!cubit.state.isPreferToWriteState ||
            cubit.locationCubit.controller.text.trim().isEmpty)) {
      cubit.locationAndAddressHandler.submitWithUnselectedLocation();
      isValid = false;
    }

    return isValid;
  }

  UserDataEntity buildUserData({required String email}) {
    return UserDataEntity(
      userEntity: UserEntity(
        firstname: cubit.firstNameCubit.controller.text.trim(),
        lastname: cubit.lastNameCubit.controller.text.trim(),
        phone: cubit
            .phoneFormFieldWithVerificationButtonCubit
            .phoneFormFieldCubit
            .theCompletePhoneNumber,
        email: email,
        lat: cubit.userLocation?.latitude,
        lng: cubit.userLocation?.longitude,
        id: null,
        writtenLocation: cubit.userLocation == null
            ? cubit.locationCubit.controller.text.trim()
            : cubit.userLocation!.displayName,
        image: null,
        pin: null,
        countryKey: cubit
            .phoneFormFieldWithVerificationButtonCubit
            .phoneFormFieldCubit
            .state
            .countryKey,
        countryCode: cubit
            .phoneFormFieldWithVerificationButtonCubit
            .phoneFormFieldCubit
            .state
            .countryCode,
        country: cubit.selectedCountry!.trim(),
        city: cubit.selectedCity!.trim(),
      ),
      likes: <ProductAddressHeadersEntity>[],
    );
  }

  Future<Either<Failure, CreateAccountResultEntity>> submitAccountCreation({
    required UserDataEntity userData,
  }) async {
    try {
      return await createAccountUseCase.call(
        user: userData.userEntity,
        password: cubit.passwordCubit.controller.text,
        image: cubit.state.croppedImage,
        cancelToken: cancelCreationToken!,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  Future<Either<Failure, Unit>> persistCreatedAccountSession({
    required CreateAccountResultEntity account,
  }) async {
    try {
      return await persistRememberMePreferenceUseCase.call(
        rememberMe: false,
        refreshToken: account.refreshToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  void showAccountCreationFailure({required Failure failure}) {
    cubit.emit(cubit.state.copyWith(startLoading: false));
    showToast(text: failure.message, state: ToastStates.error);
  }

  void emitSuccessfulCreation({
    required UserDataEntity userData,
    required CreateAccountResultEntity account,
  }) {
    final UserDataEntity completedUserData = userData.copyWith(
      userEntity: userData.userEntity.copyWith(
        id: account.createdId,
        image: account.imageUrl,
      ),
    );
    cubit.emit(
      SuccessCreation(
        previousState: cubit.state,
        userDataEntity: completedUserData,
      ),
    );
  }

  void dispose() {
    cancelCreationToken?.cancel();
  }
}
