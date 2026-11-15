import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shopping/user/core/components/toast.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_use_case.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

class LoginHandler {
  final RegisterCubit cubit;
  final LoginUseCase loginUseCase;

  CancelToken? loginCancelToken;

  LoginHandler(this.cubit, {required this.loginUseCase});

  Future<void> login() async {
    if (cubit.isClosed || cubit.state.startLoading) return;
    if (!validateLoginForms()) return;

    cubit.emit(cubit.state.copyWith(startLoading: true));
    loginCancelToken?.cancel();
    loginCancelToken = CancelToken();

    late final Either<Failure, UserDataEntity> result;
    try {
      result = await loginUseCase.call(
        email: cubit.emailFormFieldCubit.controller.text.trim(),
        password: cubit.passwordFormFieldCubit.controller.text,
        rememberMe: cubit.state.remindMe,
        cancelToken: loginCancelToken!,
      );
    } catch (error, stackTrace) {
      result = Left(FailureMapper.fromObject(error, stackTrace));
    } finally {
      loginCancelToken?.cancel();
      loginCancelToken = null;
    }

    if (cubit.isClosed) return;

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a sign-in failure'),
      );
      cubit.emit(cubit.state.copyWith(startLoading: false));
      showToast(text: failure.message, state: ToastStates.error);
      return;
    }

    final UserDataEntity userData = result.getOrElse(
      () => throw StateError('Expected signed-in user data'),
    );
    cubit.emit(
      NavigateToHomeScreen(
        previousState: cubit.state,
        userDataEntity: userData,
      ),
    );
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

  void dispose() {
    loginCancelToken?.cancel();
    loginCancelToken = null;
  }
}
