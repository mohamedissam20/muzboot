import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/domain/repository_abstraction/email_check_and_send_verification_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/domain/use_cases/check_email_existence_use_case.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_cubit.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/register_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/session_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/invalid_session_cleanup_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/remove_saved_account_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_logout_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_refresh_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_status_entity.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/core/text_form_fields/conditional_email_form_field/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';

class RegisterTestFixture {
  final List<StreamSubscription<dynamic>> stateSubscriptions = [];
  late final FakeRegisterRepository repository;
  late final FakeGetUserDataRepository userRepository;
  late final RegisterCubit cubit;

  RegisterTestFixture() {
    repository = FakeRegisterRepository();
    userRepository = FakeGetUserDataRepository();

    final ConditionalEmailFormFieldCubit conditionalEmailFormFieldCubit =
        ConditionalEmailFormFieldCubit(
          checkEmailExistenceUseCase: CheckEmailExistenceUseCase(
            repoAbstraction: UnusedEmailVerificationRepository(),
          ),
        );
    final EmailFormFieldWithVerificationButtonCubit emailVerificationCubit =
        EmailFormFieldWithVerificationButtonCubit(
          emailFormFieldCubit: conditionalEmailFormFieldCubit,
        );

    cubit = createCubit(emailVerificationCubit);

    stateSubscriptions.add(cubit.stream.listen((ignoredValue) {}));
    stateSubscriptions.add(
      cubit.emailFormFieldCubit.stream.listen((ignoredValue) {}),
    );
    stateSubscriptions.add(
      cubit.passwordFormFieldCubit.stream.listen((ignoredValue) {}),
    );
    stateSubscriptions.add(
      cubit.emailFormFieldWithVerificationButtonCubit.stream.listen(
        (ignoredValue) {},
      ),
    );
    stateSubscriptions.add(
      conditionalEmailFormFieldCubit.stream.listen((ignoredValue) {}),
    );
  }

  RegisterCubit createCubit(
    EmailFormFieldWithVerificationButtonCubit emailVerificationCubit,
  ) {
    return RegisterCubit(
      loginUseCase: LoginUseCase(
        repositoryAbstraction: repository,
        getUserDataRepositoryAbstraction: userRepository,
        sessionRepositoryAbstraction: repository,
      ),
      emailFormFieldCubit: EmailFormFieldCubit(),
      passwordFormFieldCubit: PasswordFormFieldCubit(),
      emailFormFieldWithVerificationButtonCubit: emailVerificationCubit,
    );
  }

  Future<void> close() async {
    if (!cubit.isClosed) await cubit.close();
    for (final StreamSubscription<dynamic> subscription in stateSubscriptions) {
      await subscription.cancel();
    }
    stateSubscriptions.clear();
  }
}

class FakeRegisterRepository
    implements
        RegisterRepositoryAbstraction,
        SessionManagementRepositoryAbstraction {
  String? email;
  String? password;
  CancelToken? loginCancelToken;
  int loginCalls = 0;
  final List<({bool rememberMe, String refreshToken})> calls = [];
  Future<Either<Failure, Unit>> Function({
    required bool rememberMe,
    required String refreshToken,
  })?
  persistCall;

  Future<Either<Failure, LoginOrSignUpResultEntity>> Function() loginCall =
      () async => const Right(
        LoginOrSignUpResultEntity(
          accessToken: 'test-access-token',
          refreshToken: 'test-refresh-token',
          createdId: 'test-user-id',
        ),
      );

  @override
  Future<Either<Failure, LoginOrSignUpResultEntity>> loginWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) {
    this.email = email;
    this.password = password;
    loginCancelToken = cancelToken;
    loginCalls++;
    return loginCall();
  }

  @override
  Future<Either<Failure, Unit>> persistSession({
    required bool rememberMe,
    required String refreshToken,
    required String accessToken,
  }) async {
    calls.add((rememberMe: rememberMe, refreshToken: refreshToken));
    final Either<Failure, Unit> result =
        await (persistCall?.call(
              rememberMe: rememberMe,
              refreshToken: refreshToken,
            ) ??
            Future<Either<Failure, Unit>>.value(const Right(unit)));
    if (result.isRight()) {
      AppConstants.accessToken = accessToken;
      AppConstants.refreshToken = refreshToken;
    }
    return result;
  }

  @override
  Future<Either<Failure, SessionRefreshResultEntity>> refreshSession({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async => const Left(UnknownFailure());

  @override
  Future<Either<Failure, SessionRefreshResultEntity>> refreshCurrentSession({
    required CancelToken cancelToken,
  }) async => const Left(UnknownFailure());

  @override
  Future<Either<Failure, String>> getSavedRefreshToken() async =>
      const Left(UnknownFailure());

  @override
  Future<Either<Failure, SessionStatusEntity>> getSessionStatus() async =>
      const Right(SessionStatusEntity(isLoggedIn: false));

  @override
  Future<Either<Failure, bool>> getWasRememberMe() async => const Right(false);

  @override
  Future<Either<Failure, Unit>> activateSavedAccount() async =>
      const Right(unit);

  @override
  Future<Either<Failure, Unit>> prepareForAnotherAccount() async =>
      const Right(unit);

  @override
  Future<RemoveSavedAccountResultEntity> removeSavedAccount() async =>
      const RemoveSavedAccountResultEntity(savedAccountRemoved: false);

  @override
  Future<InvalidSessionCleanupResultEntity> clearInvalidSession() async =>
      const InvalidSessionCleanupResultEntity(shouldGoToLogin: false);

  @override
  Future<Either<Failure, SessionLogoutResultEntity>> logout() async =>
      const Right(SessionLogoutResultEntity(wasRememberMe: false));

  @override
  Future<Either<Failure, String>> refreshAccessTokenForNetworkRetry({
    required CancelToken cancelToken,
  }) async => const Left(UnknownFailure());
}

class FakeGetUserDataRepository implements GetUserDataRepositoryAbstraction {
  CancelToken? getUserDataCancelToken;
  String? accessToken;
  String? userId;
  int getUserDataCalls = 0;

  Future<Either<Failure, UserDataEntity>> Function() getUserDataCall =
      () async => const Right(
        UserDataEntity(
          userEntity: UserEntity(
            firstname: 'Test',
            lastname: 'User',
            phone: '+201000000000',
            email: 'test@example.test',
            lat: null,
            lng: null,
            id: 'test-user-id',
            writtenLocation: '',
            image: null,
            pin: null,
            countryKey: '+20',
            countryCode: 'EG',
          ),
          likes: [],
        ),
      );

  @override
  Future<Either<Failure, UserDataEntity>> getUserData({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) {
    this.accessToken = accessToken;
    this.userId = userId;
    getUserDataCancelToken = cancelToken;
    getUserDataCalls++;
    return getUserDataCall();
  }

  @override
  Future<Either<Failure, UserEntity>> getUserProfile({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    return const Left(UnknownFailure(message: 'Profile-only lookup unused'));
  }
}

class UnusedEmailVerificationRepository
    implements EmailCheckAndSendVerificationRepositoryAbstraction {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
