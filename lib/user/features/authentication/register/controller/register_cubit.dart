import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/shared/failures/dio_failures.dart';
import 'package:shopping/shared/failures/unknown_failure.dart';
import 'package:shopping/shared/components/toast.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/domain/use_cases/delete_auth_account_use_case.dart';
import 'package:shopping/shared/methods/authentication_methods/deletes/domain/use_cases/delete_image_use_case.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/features/authentication/register/controller/register_states.dart';
import '../../../../../shared/app_constants.dart';
import '../../../../../shared/methods/authentication_methods/login_with_email_and_password/domain/use_cases/login_with_email_and_password_use_case.dart';
import '../../../../core/features/email_check_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_cubit.dart';
import '../../../../core/features/email_check_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_states.dart';
import '../../../../core/utils/constants.dart';
import '../../../../../shared/network_services/server_end_points.dart';
import '../../../../core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import '../../../../core/features/get_user_data/domain/emtities/user_entity.dart';
import '../../../../../shared/text_form_fields/email/cubit/email_form_field_cubit.dart';
import '../../../../../shared/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'package:shopping/shared/failures/failure_abstract_class.dart';

import '../../../../core/features/get_user_data/domain/use_cases/get_likes_use_case.dart';
import '../../../../core/features/get_user_data/domain/use_cases/get_user_data_use_case.dart';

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
  }) : super(RegisterStates.initial()){
    emailFormFieldWithVerificationButtonCubit.stream.listen(emailStateListener);
  }

  final EmailFormFieldCubit emailFormFieldCubit = user_di
      .sl<EmailFormFieldCubit>();
  final PasswordFormFieldCubit passwordFormFieldCubit = user_di
      .sl<PasswordFormFieldCubit>();
  final EmailFormFieldWithVerificationButtonCubit emailFormFieldWithVerificationButtonCubit = user_di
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
          final Either<Failure, UserEntity> getUserResult =
              await getUserAfterSuccessLogin(
                loginOrSignUpResultEntity: loginOrSignUpResultEntity,
              );

          return await getUserResult.fold(
            (Failure failure) {
              showToast(text: failure.message, state: ToastStates.error);
              return emit(state.copyWith(startLoading: false));
            },
            (UserEntity user) async {
              Constants.user = user;
              AppConstants.accessToken = loginOrSignUpResultEntity.accessToken;
              AppConstants.refreshToken =
                  loginOrSignUpResultEntity.refreshToken;
              Constants.user = Constants.user!.copyWith(
                id: loginOrSignUpResultEntity.createdId,
              );

              if (state.remindMe) {
                await Constants.cacheHelper.saveData(
                  key: Constants.cacheHelper.remindMe,
                  value: true,
                );
              } else {
                await Constants.cacheHelper.removeData(
                  key: Constants.cacheHelper.remindMe,
                );
              }
              await Constants.cacheHelper.saveData(
                key: Constants.cacheHelper.isLoggedIn,
                value: true,
              );
              return emit(NavigateToHomeScreen(previousState: state));
            },
          );
        },
      );
    }
  }

  Future<Either<Failure, UserEntity>> getUserAfterSuccessLogin({
    required LoginOrSignUpResultEntity loginOrSignUpResultEntity,
  }) async {
    getUserCancelToken?.cancel();
    getUserCancelToken = CancelToken();

    final Either<Failure, UserEntity> getUserResult = await getUserUseCase.call(
      userId: loginOrSignUpResultEntity.createdId,
      accessToken: loginOrSignUpResultEntity.accessToken,
      cancelToken: getUserCancelToken!,
    );

    return await getUserResult.fold(
      (Failure failure) async {
        if (failure is DocumentNotFoundFailure) {
          final Either<Failure, Unit> deleteFakeAuthAccountResult =
              await deleteFakeAuthAccountIfDocumentNotFound(
                loginOrSignUpResultEntity: loginOrSignUpResultEntity,
              );

          return await deleteFakeAuthAccountResult.fold(
            (Failure failure) async {
              if (failure is DocumentNotFoundFailure) {
                final Either<Failure, Unit> deleteFakeImageResult =
                    await deleteFakeImageIfDocumentNotFound(
                      loginOrSignUpResultEntity: loginOrSignUpResultEntity,
                    );
                return await deleteFakeImageResult.fold(
                  (Failure failure) {
                    if (failure is DocumentNotFoundFailure) {
                      return Left(
                        UnknownFailure("invalid username or password"),
                      );
                    } else {
                      return Left(failure);
                    }
                  },
                  (_) {
                    return Left(UnknownFailure("invalid username or password"));
                  },
                );
              }
              return Left(failure);
            },
            (_) async {
              final Either<Failure, Unit> deleteFakeImageResult =
                  await deleteFakeImageIfDocumentNotFound(
                    loginOrSignUpResultEntity: loginOrSignUpResultEntity,
                  );
              return await deleteFakeImageResult.fold(
                (Failure failure) {
                  if (failure is DocumentNotFoundFailure) {
                    return Left(UnknownFailure("invalid username or password"));
                  } else {
                    return Left(failure);
                  }
                },
                (_) {
                  return Left(UnknownFailure("invalid username or password"));
                },
              );
            },
          );
        } else {
          return Left(failure);
        }
      },
      (UserEntity user) async {
        final Either<Failure, List<AddressHeadersAbstractClass>>
        getLikesResult = await getLikes(
          loginOrSignUpResultEntity: loginOrSignUpResultEntity,
        );
        return await getLikesResult.fold(
          (Failure failure) {
            return Left(failure);
          },
          (List<AddressHeadersAbstractClass> likes) {
            Constants.appCubit.emit(
              Constants.appCubit.state.copyWith(likes: likes),
            );
            return Right(user);
          },
        );
      },
    );
  }

  Future<Either<Failure, Unit>> deleteFakeAuthAccountIfDocumentNotFound({
    required LoginOrSignUpResultEntity loginOrSignUpResultEntity,
  }) async {
    deleteFakeAuthAccountCancelToken?.cancel();
    deleteFakeAuthAccountCancelToken = CancelToken();

    final Either<Failure, Unit> deleteFakeAuthAccountResult =
        await deleteAuthAccountUseCase.call(
          accessToken: loginOrSignUpResultEntity.accessToken,
          cancelToken: deleteFakeAuthAccountCancelToken!,
        );

    return await deleteFakeAuthAccountResult.fold(
      (Failure failure) {
        return Left(failure);
      },
      (_) {
        return Right(unit);
      },
    );
  }

  Future<Either<Failure, Unit>> deleteFakeImageIfDocumentNotFound({
    required LoginOrSignUpResultEntity loginOrSignUpResultEntity,
  }) async {
    deleteFakeImageCancelToken?.cancel();
    deleteFakeImageCancelToken = CancelToken();

    final Either<Failure, Unit>
    deleteFakeImageResult = await deleteImageUseCase.call(
      accessToken: loginOrSignUpResultEntity.accessToken,
      fullPath:
          "${ServerEndPoints.userImageEndPoint}/${loginOrSignUpResultEntity.createdId}/${ServerEndPoints.userImageFolder}",
      cancelToken: deleteFakeAuthAccountCancelToken!,
    );

    return await deleteFakeImageResult.fold(
      (Failure failure) {
        return Left(failure);
      },
      (_) {
        return Right(unit);
      },
    );
  }

  Future<Either<Failure, List<AddressHeadersAbstractClass>>> getLikes({
    required LoginOrSignUpResultEntity loginOrSignUpResultEntity,
  }) async {
    getLikesCancelToken?.cancel();
    getLikesCancelToken = CancelToken();

    final Either<Failure, List<AddressHeadersAbstractClass>> getLikesResult =
        await getLikesUseCase.call(
          accessToken: loginOrSignUpResultEntity.accessToken,
          userId: loginOrSignUpResultEntity.createdId,
          cancelToken: getLikesCancelToken!,
        );

    return await getLikesResult.fold(
      (Failure failure) {
        return Left(failure);
      },
      (List<AddressHeadersAbstractClass> likes) async {
        await Constants.secureStorageHelper.saveData(
          key: Constants.secureStorageHelper.refreshTokenEndPoint,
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
      emit(state.copyWith( startLoading: false));
    }
  }
}
