import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/text_form_fields/conditional_email_form_field/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/domain/domain.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/presentation.dart';
import 'package:shopping/user/features/authentication/forget_password/presentation/controller/forget_password_cubit.dart';
import 'package:shopping/user/features/authentication/forget_password/presentation/screen/forget_password_screen.dart';

class FakeForgetPasswordRepository
    implements EmailCheckAndSendVerificationRepositoryAbstraction {
  Either<Failure, bool> checkResult = const Right(false);
  Completer<Either<Failure, bool>>? pendingCheck;
  final List<String> checkedEmails = [];
  final List<CancelToken> checkTokens = [];
  int checkCalls = 0;
  int verificationEmailCalls = 0;
  int resetEmailCalls = 0;

  @override
  Future<Either<Failure, bool>> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  }) {
    checkedEmails.add(email);
    checkTokens.add(cancelToken);
    checkCalls++;
    return pendingCheck?.future ??
        Future<Either<Failure, bool>>.value(checkResult);
  }

  @override
  Future<Either<Failure, String>> sendEmailVerification({
    required String email,
    required CancelToken cancelToken,
  }) async {
    verificationEmailCalls++;
    return const Right('fake-code');
  }

  @override
  Future<Either<Failure, Unit>> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  }) async {
    resetEmailCalls++;
    return const Right(unit);
  }
}

ForgetPasswordCubit createForgetPasswordCubit(
  FakeForgetPasswordRepository repository,
) {
  final ConditionalEmailFormFieldCubit emailFieldCubit =
      ConditionalEmailFormFieldCubit(
        checkEmailExistenceUseCase: CheckEmailExistenceUseCase(
          repoAbstraction: repository,
        ),
      );
  final EmailFormFieldWithVerificationButtonCubit emailCubit =
      EmailFormFieldWithVerificationButtonCubit(
        emailFormFieldCubit: emailFieldCubit,
      );
  return ForgetPasswordCubit(emailCubit: emailCubit);
}

GoRouter createForgetPasswordTestRouter({
  required ForgetPasswordCubit cubit,
}) => GoRouter(
  initialLocation: '/forget-password-test',
  routes: [
    GoRoute(
      path: '/forget-password-test',
      builder: (BuildContext context, GoRouterState state) =>
          BlocProvider.value(value: cubit, child: const ForgetPasswordScreen()),
    ),
    GoRoute(
      path: Routes.checkMailScreen,
      builder: (BuildContext context, GoRouterState state) {
        final EmailParametersModel parameters =
            state.extra! as EmailParametersModel;
        return Scaffold(
          body: Text(
            'check-mail:${parameters.email}:${parameters.isComingFromForgetPasswordScreen}',
          ),
        );
      },
    ),
    GoRoute(
      path: Routes.resetPasswordScreen,
      builder: (BuildContext context, GoRouterState state) =>
          Scaffold(body: Text('reset:${state.extra}')),
    ),
  ],
);

Widget buildForgetPasswordTestApp(
  GoRouter router, {
  Brightness brightness = Brightness.light,
}) => ScreenUtilInit(
  designSize: const Size(390, 844),
  builder: (BuildContext context, Widget? child) => MaterialApp.router(
    routerConfig: router,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff4b7555),
        brightness: brightness,
      ),
      useMaterial3: true,
    ),
    builder: (BuildContext context, Widget? child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child ?? const SizedBox.shrink(),
    ),
  ),
);

void resetVerifiedEmailTestState() {
  AppConstants.verifiedEmails.clear();
  AppConstants.verifiedEmailTimes.clear();
}
