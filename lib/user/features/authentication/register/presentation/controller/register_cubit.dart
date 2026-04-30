import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/firebase_failures/firebase_failures.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/delete_auth_account_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/delete_image_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';
import '../../../../../core/utils/app_constants.dart';
import '../../domain/use_cases/login_with_email_and_password_use_case.dart';
import '../../../../../core/features/email_check_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_cubit.dart';
import '../../../../../core/features/email_check_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_states.dart';
import '../../../../../core/services/remote/server_end_points.dart';
import '../../../../../core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import '../../../../../core/features/user_data/domain/emtities/user_entity.dart';
import '../../../../../core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import '../../../../../core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/injection_container.dart' as user_di;

import '../../../../../core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import '../../../../../core/features/user_data/domain/use_cases/get_user_data_use_case.dart';

class RegisterCubit extends Cubit<RegisterStates> {
  final LoginWithEmailAndPasswordUseCase loginWithEmailAndPasswordUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;
  final DeleteAuthAccountUseCase deleteAuthAccountUseCase;
  final DeleteImageUseCase deleteImageUseCase;

  RegisterCubit({
    required this.loginWithEmailAndPasswordUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
    required this.deleteAuthAccountUseCase,
    required this.deleteImageUseCase,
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
      final Either<AppError, LoginOrSignUpResultEntity> loginResult =
          await loginWithEmailAndPasswordUseCase.call(
            email: emailFormFieldCubit.controller.text.trim(),
            password: passwordFormFieldCubit.controller.text,
            cancelToken: cancelLoginToken!,
          );

      return await loginResult.fold(
        (AppError failure) {
          showToast(text: failure.message, state: ToastStates.error);
          return emit(state.copyWith(startLoading: false));
        },
        (LoginOrSignUpResultEntity loginOrSignUpResultEntity) async {
          final Either<AppError, UserEntity> getUserResult =
              await getUserAfterSuccessLogin(
                loginOrSignUpResultEntity: loginOrSignUpResultEntity,
              );

          return await getUserResult.fold(
            (AppError failure) {
              showToast(text: failure.message, state: ToastStates.error);
              return emit(state.copyWith(startLoading: false));
            },
            (UserEntity user) async {
              AppConstants.user = user;
              AppConstants.accessToken = loginOrSignUpResultEntity.accessToken;
              AppConstants.refreshToken =
                  loginOrSignUpResultEntity.refreshToken;
              AppConstants.user = AppConstants.user!.copyWith(
                id: loginOrSignUpResultEntity.createdId,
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
              return emit(NavigateToHomeScreen(previousState: state));
            },
          );
        },
      );
    }
  }

  bool _isDocumentNotFound(AppError failure) {
    return failure is FirestoreNotFoundFailure || failure is NotFoundFailure;
  }

  Future<Either<AppError, UserEntity>> getUserAfterSuccessLogin({
    required LoginOrSignUpResultEntity loginOrSignUpResultEntity,
  }) async {
    getUserCancelToken?.cancel();
    getUserCancelToken = CancelToken();

    final Either<AppError, UserEntity> getUserResult = await getUserUseCase
        .call(
          userId: loginOrSignUpResultEntity.createdId,
          accessToken: loginOrSignUpResultEntity.accessToken,
          cancelToken: getUserCancelToken!,
        );

    return await getUserResult.fold(
      (AppError failure) async {
        if (_isDocumentNotFound(failure)) {
          final Either<AppError, Unit> deleteFakeAuthAccountResult =
              await deleteFakeAuthAccountIfDocumentNotFound(
                loginOrSignUpResultEntity: loginOrSignUpResultEntity,
              );

          return await deleteFakeAuthAccountResult.fold(
            (AppError failure) async {
              if (_isDocumentNotFound(failure)) {
                final Either<AppError, Unit> deleteFakeImageResult =
                    await deleteFakeImageIfDocumentNotFound(
                      loginOrSignUpResultEntity: loginOrSignUpResultEntity,
                    );
                return await deleteFakeImageResult.fold(
                  (AppError failure) {
                    if (_isDocumentNotFound(failure)) {
                      return Left(
                        AppError(
                          message: "invalid username or password",
                          type: "INVALID_CREDENTIALS_ERROR",
                          errorCategory: ErrorCategory.system,
                        ),
                      );
                    } else {
                      return Left(failure);
                    }
                  },
                  (_) {
                    return Left(
                      AppError(
                        message: "invalid username or password",
                        type: "INVALID_CREDENTIALS_ERROR",
                        errorCategory: ErrorCategory.system,
                      ),
                    );
                  },
                );
              }
              return Left(failure);
            },
            (_) async {
              final Either<AppError, Unit> deleteFakeImageResult =
                  await deleteFakeImageIfDocumentNotFound(
                    loginOrSignUpResultEntity: loginOrSignUpResultEntity,
                  );
              return await deleteFakeImageResult.fold(
                (AppError failure) {
                  if (_isDocumentNotFound(failure)) {
                    return Left(
                      AppError(
                        message: "invalid username or password",
                        type: "INVALID_CREDENTIALS_ERROR",
                        errorCategory: ErrorCategory.system,
                      ),
                    );
                  } else {
                    return Left(failure);
                  }
                },
                (_) {
                  return Left(
                    AppError(
                      message: "invalid username or password",
                      type: "INVALID_CREDENTIALS_ERROR",
                      errorCategory: ErrorCategory.system,
                    ),
                  );
                },
              );
            },
          );
        } else {
          return Left(failure);
        }
      },
      (UserEntity user) async {
        final Either<AppError, List<AddressHeadersAbstractClass>>
        getLikesResult = await getLikes(
          loginOrSignUpResultEntity: loginOrSignUpResultEntity,
        );
        return await getLikesResult.fold(
          (AppError failure) {
            return Left(failure);
          },
          (List<AddressHeadersAbstractClass> likes) {
            AppConstants.appCubit.emit(
              AppConstants.appCubit.state.copyWith(likes: likes),
            );
            return Right(user);
          },
        );
      },
    );
  }

  Future<Either<AppError, Unit>> deleteFakeAuthAccountIfDocumentNotFound({
    required LoginOrSignUpResultEntity loginOrSignUpResultEntity,
  }) async {
    deleteFakeAuthAccountCancelToken?.cancel();
    deleteFakeAuthAccountCancelToken = CancelToken();

    final Either<AppError, Unit> deleteFakeAuthAccountResult =
        await deleteAuthAccountUseCase.call(
          accessToken: loginOrSignUpResultEntity.accessToken,
          cancelToken: deleteFakeAuthAccountCancelToken!,
        );

    return await deleteFakeAuthAccountResult.fold(
      (AppError failure) {
        return Left(failure);
      },
      (_) {
        return Right(unit);
      },
    );
  }

  Future<Either<AppError, Unit>> deleteFakeImageIfDocumentNotFound({
    required LoginOrSignUpResultEntity loginOrSignUpResultEntity,
  }) async {
    deleteFakeImageCancelToken?.cancel();
    deleteFakeImageCancelToken = CancelToken();

    final Either<AppError, Unit>
    deleteFakeImageResult = await deleteImageUseCase.call(
      accessToken: loginOrSignUpResultEntity.accessToken,
      fullPath:
          "${ServerEndPoints.userImageEndPoint}/${loginOrSignUpResultEntity.createdId}/${ServerEndPoints.userImageFolder}",
      cancelToken: deleteFakeAuthAccountCancelToken!,
    );

    return await deleteFakeImageResult.fold(
      (AppError failure) {
        return Left(failure);
      },
      (_) {
        return Right(unit);
      },
    );
  }

  Future<Either<AppError, List<AddressHeadersAbstractClass>>> getLikes({
    required LoginOrSignUpResultEntity loginOrSignUpResultEntity,
  }) async {
    getLikesCancelToken?.cancel();
    getLikesCancelToken = CancelToken();

    final Either<AppError, List<AddressHeadersAbstractClass>> getLikesResult =
        await getLikesUseCase.call(
          accessToken: loginOrSignUpResultEntity.accessToken,
          userId: loginOrSignUpResultEntity.createdId,
          cancelToken: getLikesCancelToken!,
        );

    return await getLikesResult.fold(
      (AppError failure) {
        return Left(failure);
      },
      (List<AddressHeadersAbstractClass> likes) async {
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
