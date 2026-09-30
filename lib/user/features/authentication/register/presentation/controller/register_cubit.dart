import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_without_document_use_case.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';
import '../../../../../core/failures/network_failures/network_failures.dart';
import '../../../../../core/features/user_data/domain/entities/user_data_entity.dart';
import '../../../../../core/utils/app_constants.dart';
import '../../domain/use_cases/login_with_email_and_password_use_case.dart';
import '../../../check_email_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_cubit.dart';
import '../../../check_email_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_states.dart';
import '../../../../../core/features/user_data/domain/entities/user_entity.dart';
import '../../../../../core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import '../../../../../core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/injection_container.dart' as user_di;

import '../../../../../core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import '../../../../../core/features/user_data/domain/use_cases/get_user_data_use_case.dart';

class RegisterCubit extends Cubit<RegisterStates> {
  final LoginWithEmailAndPasswordUseCase loginWithEmailAndPasswordUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;
  final LoginWithoutDocumentUseCase loginWithoutDocumentUseCase;
  RegisterCubit({
    required this.loginWithEmailAndPasswordUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
    required this.loginWithoutDocumentUseCase,
  }) : super(RegisterStates.initial()) {
    emailFormFieldWithVerificationButtonCubit.stream.listen(emailStateListener);
  }

  final EmailFormFieldCubit emailFormFieldCubit = user_di
      .sl<EmailFormFieldCubit>();
  final PasswordFormFieldCubit passwordFormFieldCubit = user_di
      .sl<PasswordFormFieldCubit>();
  final EmailFormFieldWithVerificationButtonCubit
  emailFormFieldWithVerificationButtonCubit = user_di
      .sl<EmailFormFieldWithVerificationButtonCubit>();

  CancelToken? cancelLoginToken;
  CancelToken? getUserCancelToken;
  CancelToken? getLikesCancelToken;
  CancelToken? deleteFakeAuthAccountCancelToken;
  CancelToken? deleteFakeImageCancelToken;
  bool performTheAnimation = true;

  @override
  void emit(RegisterStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    cancelLoginToken?.cancel();
    emailFormFieldCubit.close();
    passwordFormFieldCubit.close();
    emailFormFieldWithVerificationButtonCubit.close();
    getUserCancelToken?.cancel();
    getLikesCancelToken?.cancel();
    deleteFakeAuthAccountCancelToken?.cancel();
    deleteFakeImageCancelToken?.cancel();
    return super.close();
  }

  void tapsToggle({required int selectedIndex}) {
    performTheAnimation = false;
    emit(state.copyWith(selectedIndex: selectedIndex));
  }

  void remindMeLater(value) {
    emit(state.copyWith(remindMe: value));
  }

  Future<void> login() async {
    bool isAllFieldsValid = true;
    if (!emailFormFieldCubit.formKey.currentState!.validate()) {
      emailFormFieldCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (!passwordFormFieldCubit.formKey.currentState!.validate()) {
      passwordFormFieldCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (isAllFieldsValid) {
      emit(state.copyWith(startLoading: true));

      cancelLoginToken = CancelToken();
      final Either<Failure, LoginOrSignUpResultEntity> loginResult =
          await loginWithEmailAndPasswordUseCase.call(
            email: emailFormFieldCubit.controller.text.trim(),
            password: passwordFormFieldCubit.controller.text,
            cancelToken: cancelLoginToken!,
          );

      return await loginResult.fold(
        (Failure failure) {
          showToast(text: failure.message, state: ToastStates.error);
          return emit(state.copyWith(startLoading: false));
        },
        (LoginOrSignUpResultEntity loginOrSignUpResultEntity) async {
          final Either<Failure, UserDataEntity> getUserResult =
              await getUserAfterSuccessLogin(
                loginOrSignUpResultEntity: loginOrSignUpResultEntity,
              );

          return await getUserResult.fold(
            (Failure failure) {
              showToast(text: failure.message, state: ToastStates.error);
              return emit(state.copyWith(startLoading: false));
            },
            (UserDataEntity userData) async {
              AppConstants.accessToken = loginOrSignUpResultEntity.accessToken;
              AppConstants.refreshToken = loginOrSignUpResultEntity.refreshToken;
              userData = userData.copyWith(
                userEntity: userData.userEntity.copyWith(
                  id: loginOrSignUpResultEntity.createdId,
                ),
              );

              if (state.remindMe) {
                await AppConstants.cacheHelper.saveData(
                  key: AppConstants.cacheHelper.remindMe,
                  value: true,
                );
              } else {
                await AppConstants.cacheHelper.removeData(
                  key: AppConstants.cacheHelper.remindMe,
                );
              }
              await AppConstants.cacheHelper.saveData(
                key: AppConstants.cacheHelper.isLoggedIn,
                value: true,
              );
              return emit(NavigateToHomeScreen(previousState: state,userDataEntity: userData));
            },
          );
        },
      );
    }
  }

  Future<Either<Failure, UserDataEntity>> getUserAfterSuccessLogin({
    required LoginOrSignUpResultEntity loginOrSignUpResultEntity,
  }) async {
    getUserCancelToken?.cancel();
    getUserCancelToken = CancelToken();

    final Either<Failure, UserEntity> getUserResult = await getUserUseCase
        .call(
          userId: loginOrSignUpResultEntity.createdId,
          accessToken: loginOrSignUpResultEntity.accessToken,
          cancelToken: getUserCancelToken!,
        );

    return await getUserResult.fold(
      (Failure failure) async {
        if (failure is NotFoundFailure) {
          final Either<Failure, Unit> loginWithoutDocumentResult =
              await loginWithoutDocumentUseCase.call(
                accessToken: loginOrSignUpResultEntity.accessToken,
                userId: loginOrSignUpResultEntity.createdId,
                cancelToken: getUserCancelToken!,
              );

          return await loginWithoutDocumentResult.fold(
            (Failure failure) {
              return Left(failure);
            },
            (_) {
              return Left(
                InvalidCredentialFailure(rawError: failure.rawError, stackTrace: failure.stackTrace),
              );
            },
          );
        } else {
          return Left(failure);
        }
      },
      (UserEntity user) async {
        final Either<Failure, List<ProductAddressHeadersEntity>>
        getLikesResult = await getLikes(
          loginOrSignUpResultEntity: loginOrSignUpResultEntity,
        );
        return await getLikesResult.fold(
          (Failure failure) {
            return Left(failure);
          },
          (List<ProductAddressHeadersEntity> likes) {
            return Right(
              UserDataEntity(
                userEntity: user,
                likes: likes,
              ),
            );
          },
        );
      },
    );
  }

  Future<Either<Failure, List<ProductAddressHeadersEntity>>> getLikes({
    required LoginOrSignUpResultEntity loginOrSignUpResultEntity,
  }) async {
    getLikesCancelToken?.cancel();
    getLikesCancelToken = CancelToken();

    final Either<Failure, List<ProductAddressHeadersEntity>> getLikesResult =
        await getLikesUseCase.call(
          accessToken: loginOrSignUpResultEntity.accessToken,
          userId: loginOrSignUpResultEntity.createdId,
          cancelToken: getLikesCancelToken!,
        );

    return await getLikesResult.fold(
      (Failure failure) {
        return Left(failure);
      },
      (List<ProductAddressHeadersEntity> likes) async {
        await AppConstants.secureStorageHelper.saveData(
          key: AppConstants.secureStorageHelper.refreshTokenEndPoint,
          value: loginOrSignUpResultEntity.refreshToken,
        );
        return Right(likes);
      },
    );
  }

  void emailStateListener(
    EmailFormFieldWithVerificationButtonStates emailState,
  ) {
    if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.verifying) {
      emit(state.copyWith(startLoading: true));
    } else if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.notVerified) {
      emit(state.copyWith(startLoading: false));
    } else if (emailState.emailVerificationStatus ==
        EmailVerificationStatus.verified) {
      emit(state.copyWith(startLoading: false));
    }
  }
}
