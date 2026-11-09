import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_with_email_and_password_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/cleanup_orphaned_auth_account_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/persist_remember_me_preference_use_case.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import '../register_cubit.dart';
import '../register_states.dart';

class LoginHandler {
  final RegisterCubit _cubit;
  final LoginWithEmailAndPasswordUseCase loginWithEmailAndPasswordUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;
  final CleanupOrphanedAuthAccountUseCase cleanupOrphanedAuthAccountUseCase;
  final PersistRememberMePreferenceUseCase persistRememberMePreferenceUseCase;

  CancelToken? cancelLoginToken;
  CancelToken? getUserCancelToken;
  CancelToken? getLikesCancelToken;
  CancelToken? cleanupAuthAccountCancelToken;

  LoginHandler(
    this._cubit, {
    required this.loginWithEmailAndPasswordUseCase,
    required this.getUserUseCase,
    required this.getLikesUseCase,
    required this.cleanupOrphanedAuthAccountUseCase,
    required this.persistRememberMePreferenceUseCase,
  });

  Future<void> login() async {
    if (_cubit.isClosed || _cubit.state.startLoading) return;

    final emailFormState = _cubit.emailFormFieldCubit.formKey.currentState;
    final passwordFormState =
        _cubit.passwordFormFieldCubit.formKey.currentState;
    if (emailFormState == null || passwordFormState == null) return;

    bool isAllFieldsValid = true;
    if (!emailFormState.validate()) {
      _cubit.emailFormFieldCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (!passwordFormState.validate()) {
      _cubit.passwordFormFieldCubit.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }
    if (!isAllFieldsValid || _cubit.isClosed) return;

    _cubit.emit(_cubit.state.copyWith(startLoading: true));

    cancelLoginToken = CancelToken();
    final Either<Failure, LoginOrSignUpResultEntity> loginResult =
        await loginWithEmailAndPasswordUseCase.call(
          email: _cubit.emailFormFieldCubit.controller.text.trim(),
          password: _cubit.passwordFormFieldCubit.controller.text,
          cancelToken: cancelLoginToken!,
        );

    if (_cubit.isClosed) return;

    return await loginResult.fold(
      (Failure failure) {
        showToast(text: failure.message, state: ToastStates.error);
        return _cubit.emit(_cubit.state.copyWith(startLoading: false));
      },
      (LoginOrSignUpResultEntity loginOrSignUpResultEntity) async {
        final Either<Failure, UserDataEntity> getUserResult =
            await _getUserAfterSuccessLogin(
              loginOrSignUpResultEntity: loginOrSignUpResultEntity,
            );

        if (_cubit.isClosed) return;

        return await getUserResult.fold(
          (Failure failure) {
            showToast(text: failure.message, state: ToastStates.error);
            return _cubit.emit(_cubit.state.copyWith(startLoading: false));
          },
          (UserDataEntity userData) async {
            userData = userData.copyWith(
              userEntity: userData.userEntity.copyWith(
                id: loginOrSignUpResultEntity.createdId,
              ),
            );

            final bool rememberMe = _cubit.state.remindMe;
            final persistenceResult = await persistRememberMePreferenceUseCase
                .call(
                  rememberMe: rememberMe,
                  refreshToken: loginOrSignUpResultEntity.refreshToken,
                );
            if (_cubit.isClosed) {
              await persistRememberMePreferenceUseCase.call(
                rememberMe: false,
                refreshToken: '',
              );
              return;
            }

            AppConstants.accessToken = loginOrSignUpResultEntity.accessToken;
            AppConstants.refreshToken = loginOrSignUpResultEntity.refreshToken;
            if (persistenceResult.failures.isNotEmpty) {
              showToast(
                text: rememberMe
                    ? 'Login succeeded, but automatic login could not be fully saved. You can still use the app.'
                    : 'Login succeeded, but saved-account cleanup did not fully complete.',
                state: ToastStates.warning,
              );
            }
            if (_cubit.isClosed) return;
            return _cubit.emit(
              NavigateToHomeScreen(
                previousState: _cubit.state,
                userDataEntity: userData,
              ),
            );
          },
        );
      },
    );
  }

  Future<Either<Failure, UserDataEntity>> _getUserAfterSuccessLogin({
    required LoginOrSignUpResultEntity loginOrSignUpResultEntity,
  }) async {
    getUserCancelToken?.cancel();
    getUserCancelToken = CancelToken();

    final Either<Failure, UserEntity> getUserResult = await getUserUseCase.call(
      userId: loginOrSignUpResultEntity.createdId,
      accessToken: loginOrSignUpResultEntity.accessToken,
      cancelToken: getUserCancelToken!,
    );

    if (_cubit.isClosed) {
      return Left(
        CancelledRequestFailure(
          rawError: StateError('Register screen was closed during sign-in'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    return await getUserResult.fold(
      (Failure failure) async {
        if (failure is NotFoundFailure) {
          if (_cubit.isClosed) {
            return Left(
              CancelledRequestFailure(
                rawError: StateError(
                  'Register screen was closed before account cleanup',
                ),
                stackTrace: StackTrace.current,
              ),
            );
          }

          cleanupAuthAccountCancelToken?.cancel();
          cleanupAuthAccountCancelToken = CancelToken();
          final Either<Failure, Unit> cleanupResult =
              await cleanupOrphanedAuthAccountUseCase.call(
                accessToken: loginOrSignUpResultEntity.accessToken,
                userId: loginOrSignUpResultEntity.createdId,
                cancelToken: cleanupAuthAccountCancelToken!,
              );

          if (_cubit.isClosed) {
            return Left(
              CancelledRequestFailure(
                rawError: StateError(
                  'Register screen was closed during account cleanup',
                ),
                stackTrace: StackTrace.current,
              ),
            );
          }

          return await cleanupResult.fold(
            (Failure failure) => Left(failure),
            (_) => Left(
              InvalidCredentialFailure(
                rawError: failure.rawError,
                stackTrace: failure.stackTrace,
              ),
            ),
          );
        } else {
          return Left(failure);
        }
      },
      (UserEntity user) async {
        final Either<Failure, List<ProductAddressHeadersEntity>>
        getLikesResult = await _getLikes(
          loginOrSignUpResultEntity: loginOrSignUpResultEntity,
        );
        return await getLikesResult.fold(
          (Failure failure) => Left(failure),
          (List<ProductAddressHeadersEntity> likes) =>
              Right(UserDataEntity(userEntity: user, likes: likes)),
        );
      },
    );
  }

  Future<Either<Failure, List<ProductAddressHeadersEntity>>> _getLikes({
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

    return await getLikesResult.fold((Failure failure) => Left(failure), (
      List<ProductAddressHeadersEntity> likes,
    ) async {
      return Right(likes);
    });
  }

  void dispose() {
    cancelLoginToken?.cancel();
    getUserCancelToken?.cancel();
    getLikesCancelToken?.cancel();
    cleanupAuthAccountCancelToken?.cancel();
  }
}
