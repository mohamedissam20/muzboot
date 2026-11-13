import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/cleanup_orphaned_auth_account_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/get_likes_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/get_user_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_with_email_and_password_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/persist_remember_me_preference_use_case.dart';
import '../register_cubit.dart';
import '../register_states.dart';

class LoginHandler {
  final RegisterCubit cubit;
  final LoginWithEmailAndPasswordUseCase loginWithEmailAndPasswordUseCase;
  final GetUserUseCase getUserUseCase;
  final GetLikesUseCase getLikesUseCase;
  final CleanupOrphanedAuthAccountUseCase cleanupOrphanedAuthAccountUseCase;
  final PersistRememberMePreferenceUseCase persistRememberMePreferenceUseCase;

  CancelToken? loginCancelToken;
  CancelToken? getUserCancelToken;
  CancelToken? getLikesCancelToken;
  CancelToken? cleanupAuthAccountCancelToken;

  LoginHandler(this.cubit, {required this.loginWithEmailAndPasswordUseCase, required this.getUserUseCase, required this.getLikesUseCase, required this.cleanupOrphanedAuthAccountUseCase, required this.persistRememberMePreferenceUseCase});

  Future<void> login() async {
    if (cubit.isClosed || cubit.state.startLoading) return;

    if (!validateLoginForms()) return;

    cubit.emit(cubit.state.copyWith(startLoading: true));

    try {
      final Either<Failure, LoginOrSignUpResultEntity> loginResult = await authenticate();

      if (cubit.isClosed) return;

      if (loginResult.isLeft()) {
        final Failure failure = loginResult.swap().getOrElse(() => throw StateError('Expected a sign-in failure'));
        showToast(text: failure.message, state: ToastStates.error);
        return;
      }

      final LoginOrSignUpResultEntity loginData = loginResult.getOrElse(() => throw StateError('Expected sign-in data'));
      final Either<Failure, UserEntity> userResult = await getUserAfterLogin(loginData: loginData);
      if (cubit.isClosed) return;

      if (userResult.isLeft()) {
        final Failure failure = userResult.swap().getOrElse(() => throw StateError('Expected a profile loading failure'));
        showToast(text: failure.message, state: ToastStates.error);
        return;
      }

      final UserEntity user = userResult.getOrElse(() => throw StateError('Expected a user profile'));

      final Either<Failure, List<ProductAddressHeadersEntity>> likesResult = await getLikesAfterLogin(loginData: loginData);

      if (cubit.isClosed) return;

      if (likesResult.isLeft()) {
        final Failure failure = likesResult.swap().getOrElse(() => throw StateError('Expected a favorites loading failure'));
        showToast(text: failure.message, state: ToastStates.error);
        return;
      }

      final List<ProductAddressHeadersEntity> likes = likesResult.getOrElse(() => throw StateError('Expected favorite data'));

      final Either<Failure, Unit> completionResult = await completeSuccessfulLogin(loginData: loginData, user: user, likes: likes);

      if (cubit.isClosed) return;

      if (completionResult.isLeft()) {
        final Failure failure = completionResult.swap().getOrElse(() => throw StateError('Expected a login-completion failure'));
        showToast(text: failure.message, state: ToastStates.error);
        return;
      }
    } catch (error, stackTrace) {
      if (cubit.isClosed) return;
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      showToast(text: failure.message, state: ToastStates.error);
    } finally {
      if (!cubit.isClosed && cubit.state is! NavigateToHomeScreen && cubit.state.startLoading) {
        cubit.emit(cubit.state.copyWith(startLoading: false));
      }
    }
  }

  Future<Either<Failure, Unit>> completeSuccessfulLogin({required LoginOrSignUpResultEntity loginData, required UserEntity user, required List<ProductAddressHeadersEntity> likes}) async {
    final UserDataEntity userData = UserDataEntity(
      userEntity: user.copyWith(id: loginData.createdId),
      likes: likes,
    );
    final bool rememberMe = cubit.state.remindMe;
    final Either<Failure, Unit> persistenceResult = await persistRememberMePreferenceUseCase.call(rememberMe: rememberMe, refreshToken: loginData.refreshToken);

    if (cubit.isClosed) {
      return Left(CancelledRequestFailure(rawError: StateError('Register screen closed while saving session'), stackTrace: StackTrace.current));
    }

    if (persistenceResult.isLeft()) {
      final Failure failure = persistenceResult.swap().getOrElse(() => throw StateError('Expected a saved-session failure'));
      return Left(failure);
    }

    AppConstants.accessToken = loginData.accessToken;
    AppConstants.refreshToken = loginData.refreshToken;
    cubit.emit(NavigateToHomeScreen(previousState: cubit.state, userDataEntity: userData));

    return const Right(unit);
  }

  bool validateLoginForms() {
    final FormState? emailFormState = cubit.emailFormFieldCubit.formKey.currentState;
    final FormState? passwordFormState = cubit.passwordFormFieldCubit.formKey.currentState;
    if (emailFormState == null || passwordFormState == null) return false;

    bool areAllFieldsValid = true;
    if (!emailFormState.validate()) {
      cubit.emailFormFieldCubit.onSubmitInvalidForm();
      areAllFieldsValid = false;
    }
    if (!passwordFormState.validate()) {
      cubit.passwordFormFieldCubit.onSubmitInvalidForm();
      areAllFieldsValid = false;
    }

    return areAllFieldsValid && !cubit.isClosed;
  }

  Future<Either<Failure, LoginOrSignUpResultEntity>> authenticate() async {
    loginCancelToken?.cancel();
    loginCancelToken = CancelToken();

    try {
      return await loginWithEmailAndPasswordUseCase.call(email: cubit.emailFormFieldCubit.controller.text.trim(), password: cubit.passwordFormFieldCubit.controller.text, cancelToken: loginCancelToken!);
    } finally {
      loginCancelToken?.cancel();
      loginCancelToken = null;
    }
  }

  Future<Either<Failure, List<ProductAddressHeadersEntity>>> getLikesAfterLogin({required LoginOrSignUpResultEntity loginData}) async {
    getLikesCancelToken?.cancel();
    getLikesCancelToken = CancelToken();

    try {
      return await getLikesUseCase.call(accessToken: loginData.accessToken, userId: loginData.createdId, cancelToken: getLikesCancelToken!);
    } finally {
      getLikesCancelToken?.cancel();
      getLikesCancelToken = null;
    }
  }

  Future<Either<Failure, UserEntity>> getUserAfterLogin({required LoginOrSignUpResultEntity loginData}) async {
    getUserCancelToken?.cancel();
    getUserCancelToken = CancelToken();
    final Either<Failure, UserEntity> userResult;
    try {
      userResult = await getUserUseCase.call(userId: loginData.createdId, accessToken: loginData.accessToken, cancelToken: getUserCancelToken!);
    } finally {
      getUserCancelToken?.cancel();
      getUserCancelToken = null;
    }

    if (cubit.isClosed) {
      return Left(CancelledRequestFailure(rawError: StateError('Register screen closed while loading profile'), stackTrace: StackTrace.current));
    }

    if (userResult.isLeft()) {
      final Failure failure = userResult.swap().getOrElse(() => throw StateError('Expected a profile loading failure'));
      if (failure is! NotFoundFailure) return Left(failure);

      cleanupAuthAccountCancelToken?.cancel();
      cleanupAuthAccountCancelToken = CancelToken();
      final Either<Failure, Unit> cleanupResult;
      try {
        cleanupResult = await cleanupOrphanedAuthAccountUseCase.call(accessToken: loginData.accessToken, userId: loginData.createdId, cancelToken: cleanupAuthAccountCancelToken!);
      } finally {
        cleanupAuthAccountCancelToken?.cancel();
        cleanupAuthAccountCancelToken = null;
      }

      if (cubit.isClosed) {
        return Left(CancelledRequestFailure(rawError: StateError('Register screen closed during account cleanup'), stackTrace: StackTrace.current));
      }

      if (cleanupResult.isLeft()) {
        return Left(cleanupResult.swap().getOrElse(() => throw StateError('Expected an account cleanup failure')));
      }

      return Left(NotFoundFailure(message: 'This account has no profile and was cleaned up. Please create a new account.', rawError: failure.rawError, stackTrace: failure.stackTrace ?? StackTrace.current));
    }

    final UserEntity user = userResult.getOrElse(() => throw StateError('Expected a user profile'));
    return Right(user);
  }

  void cancelActiveRequests() {
    loginCancelToken?.cancel();
    loginCancelToken = null;
    getUserCancelToken?.cancel();
    getUserCancelToken = null;
    getLikesCancelToken?.cancel();
    getLikesCancelToken = null;
    cleanupAuthAccountCancelToken?.cancel();
    cleanupAuthAccountCancelToken = null;
  }

  void dispose() => cancelActiveRequests();
}
