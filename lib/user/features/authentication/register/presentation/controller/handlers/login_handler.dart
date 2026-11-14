import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/get_user_data_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_with_email_and_password_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/persist_remember_me_preference_use_case.dart';
import '../register_cubit.dart';
import '../register_states.dart';

class LoginHandler {
  final RegisterCubit cubit;
  final LoginWithEmailAndPasswordUseCase loginWithEmailAndPasswordUseCase;
  final GetUserDataUseCase getUserDataUseCase;
  final PersistRememberMePreferenceUseCase persistRememberMePreferenceUseCase;

  CancelToken? loginCancelToken;
  CancelToken? getUserDataCancelToken;

  LoginHandler(
    this.cubit, {
    required this.loginWithEmailAndPasswordUseCase,
    required this.getUserDataUseCase,
    required this.persistRememberMePreferenceUseCase,
  });

  Future<void> login() async {
    if (cubit.isClosed || cubit.state.startLoading) return;
    if (!validateLoginForms()) return;

    cubit.emit(cubit.state.copyWith(startLoading: true));

    try {
      final Either<Failure, LoginOrSignUpResultEntity> loginResult =
          await authenticate();
      if (cubit.isClosed) return;

      if (loginResult.isLeft()) {
        final Failure failure = loginResult.swap().getOrElse(
          () => throw StateError('Expected a sign-in failure'),
        );
        showToast(text: failure.message, state: ToastStates.error);
        return;
      }

      final LoginOrSignUpResultEntity loginData = loginResult.getOrElse(
        () => throw StateError('Expected sign-in data'),
      );
      final Either<Failure, UserDataEntity> userDataResult =
          await getUserDataAfterLogin(loginData: loginData);
      if (cubit.isClosed) return;

      if (userDataResult.isLeft()) {
        final Failure failure = userDataResult.swap().getOrElse(
          () => throw StateError('Expected account data loading failure'),
        );
        showToast(text: failure.message, state: ToastStates.error);
        return;
      }

      final UserDataEntity userData = userDataResult.getOrElse(
        () => throw StateError('Expected account data'),
      );
      final Either<Failure, Unit> completionResult =
          await completeSuccessfulLogin(
            loginData: loginData,
            userData: userData,
          );
      if (cubit.isClosed) return;

      if (completionResult.isLeft()) {
        final Failure failure = completionResult.swap().getOrElse(
          () => throw StateError('Expected a login-completion failure'),
        );
        showToast(text: failure.message, state: ToastStates.error);
      }
    } catch (error, stackTrace) {
      if (cubit.isClosed) return;
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      showToast(text: failure.message, state: ToastStates.error);
    } finally {
      if (!cubit.isClosed &&
          cubit.state is! NavigateToHomeScreen &&
          cubit.state.startLoading) {
        cubit.emit(cubit.state.copyWith(startLoading: false));
      }
    }
  }

  Future<Either<Failure, Unit>> completeSuccessfulLogin({
    required LoginOrSignUpResultEntity loginData,
    required UserDataEntity userData,
  }) async {
    final bool rememberMe = cubit.state.remindMe;
    late final Either<Failure, Unit> persistenceResult;
    try {
      persistenceResult = await persistRememberMePreferenceUseCase.call(
        rememberMe: rememberMe,
        refreshToken: loginData.refreshToken,
      );
    } catch (error, stackTrace) {
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      return Left(failure);
    }

    if (cubit.isClosed) {
      return Left(
        CancelledRequestFailure(
          rawError: StateError('Register screen closed while saving session'),
          stackTrace: StackTrace.current,
        ),
      );
    }
    if (persistenceResult.isLeft()) {
      return Left(
        persistenceResult.swap().getOrElse(
          () => throw StateError('Expected a saved-session failure'),
        ),
      );
    }

    AppConstants.accessToken = loginData.accessToken;
    AppConstants.refreshToken = loginData.refreshToken;
    cubit.emit(
      NavigateToHomeScreen(
        previousState: cubit.state,
        userDataEntity: userData,
      ),
    );
    return const Right(unit);
  }

  bool validateLoginForms() {
    final FormState? emailFormState =
        cubit.emailFormFieldCubit.formKey.currentState;
    final FormState? passwordFormState =
        cubit.passwordFormFieldCubit.formKey.currentState;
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
      return await loginWithEmailAndPasswordUseCase.call(
        email: cubit.emailFormFieldCubit.controller.text.trim(),
        password: cubit.passwordFormFieldCubit.controller.text,
        cancelToken: loginCancelToken!,
      );
    } catch (error, stackTrace) {
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      return Left(failure);
    } finally {
      loginCancelToken?.cancel();
      loginCancelToken = null;
    }
  }

  Future<Either<Failure, UserDataEntity>> getUserDataAfterLogin({
    required LoginOrSignUpResultEntity loginData,
  }) async {
    getUserDataCancelToken?.cancel();
    getUserDataCancelToken = CancelToken();

    late final Either<Failure, UserDataEntity> result;
    try {
      result = await getUserDataUseCase.call(
        accessToken: loginData.accessToken,
        userId: loginData.createdId,
        cancelToken: getUserDataCancelToken!,
      );
    } catch (error, stackTrace) {
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      result = Left(failure);
    } finally {
      getUserDataCancelToken?.cancel();
      getUserDataCancelToken = null;
    }

    if (cubit.isClosed) {
      return Left(
        CancelledRequestFailure(
          rawError: StateError(
            'Register screen closed while loading account data',
          ),
          stackTrace: StackTrace.current,
        ),
      );
    }
    return result;
  }

  void cancelActiveRequests() {
    loginCancelToken?.cancel();
    loginCancelToken = null;
    getUserDataCancelToken?.cancel();
    getUserDataCancelToken = null;
  }

  void dispose() => cancelActiveRequests();
}
