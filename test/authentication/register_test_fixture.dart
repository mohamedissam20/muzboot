import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/app_cubit/domain/repository_abstraction/like_and_dislike_repository_abstraction.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/like_use_case.dart';
import 'package:shopping/user/core/app_cubit/domain/use_cases/unlike_use_case.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/domain/repository_abstraction/email_check_and_send_verification_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/domain/use_cases/check_email_existence_use_case.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_cubit.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/remember_me_persistence_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/login_with_email_and_password_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/remember_me_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/cleanup_orphaned_auth_account_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_with_email_and_password_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/persist_remember_me_preference_use_case.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/core/text_form_fields/conditional_email_form_field/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/update_presence_use_case.dart';

typedef RegisterLoginCall =
    Future<Either<Failure, LoginOrSignUpResultEntity>> Function();
typedef RegisterCleanupCall = Future<Either<Failure, Unit>> Function();
typedef RegisterGetUserCall = Future<Either<Failure, UserEntity>> Function();
typedef RegisterGetLikesCall =
    Future<Either<Failure, List<ProductAddressHeadersEntity>>> Function();
typedef RememberMePersistCall =
    Future<RememberMePersistenceEntity> Function({
      required bool rememberMe,
      required String refreshToken,
    });

class RegisterTestFixture {
  final List<StreamSubscription<dynamic>> stateSubscriptions = [];
  late final FakeLoginWithEmailAndPasswordRepository loginRepository;
  late final FakeGetUserDataRepository userRepository;
  late final FakeRememberMeRepository rememberMeRepository;
  late final AppCubit appCubit;
  late final RegisterCubit cubit;

  RegisterTestFixture() {
    loginRepository = FakeLoginWithEmailAndPasswordRepository();
    userRepository = FakeGetUserDataRepository();
    rememberMeRepository = FakeRememberMeRepository();

    appCubit = AppCubit(
      likeUseCase: LikeUseCase(repositoryAbstraction: UnusedLikeRepository()),
      unlikeUseCase: UnlikeUseCase(
        repositoryAbstraction: UnusedLikeRepository(),
      ),
      updatePresenceUseCase: UpdatePresenceUseCase(
        repository: UnusedConversationsRepository(),
      ),
      initialIsDarkTheme: false,
      initialIsPhoneWidth: true,
    );

    final conditionalEmailFormFieldCubit = ConditionalEmailFormFieldCubit(
      checkEmailExistenceUseCase: CheckEmailExistenceUseCase(
        repoAbstraction: UnusedEmailVerificationRepository(),
      ),
    );
    final emailVerificationCubit = EmailFormFieldWithVerificationButtonCubit(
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
      loginWithEmailAndPasswordUseCase: LoginWithEmailAndPasswordUseCase(
        repoAbstraction: loginRepository,
      ),
      getUserUseCase: GetUserUseCase(repoAbstraction: userRepository),
      getLikesUseCase: GetLikesUseCase(repoAbstraction: userRepository),
      cleanupOrphanedAuthAccountUseCase: CleanupOrphanedAuthAccountUseCase(
        repoAbstraction: loginRepository,
      ),
      persistRememberMePreferenceUseCase: PersistRememberMePreferenceUseCase(
        repositoryAbstraction: rememberMeRepository,
      ),
      appCubit: appCubit,
      emailFormFieldCubit: EmailFormFieldCubit(),
      passwordFormFieldCubit: PasswordFormFieldCubit(),
      emailFormFieldWithVerificationButtonCubit: emailVerificationCubit,
    );
  }

  Future<void> close() async {
    if (!cubit.isClosed) await cubit.close();
    for (final subscription in stateSubscriptions) {
      await subscription.cancel();
    }
    stateSubscriptions.clear();
  }
}

class FakeLoginWithEmailAndPasswordRepository
    implements LoginWithEmailAndPasswordRepoAbstraction {
  String? email;
  String? password;
  CancelToken? loginCancelToken;
  CancelToken? cleanupCancelToken;
  String? cleanupAccessToken;
  String? cleanupUserId;
  int loginCalls = 0;
  int cleanupCalls = 0;

  RegisterLoginCall loginCall = () async => const Right(
    LoginOrSignUpResultEntity(
      accessToken: 'test-access-token',
      refreshToken: 'test-refresh-token',
      createdId: 'test-user-id',
    ),
  );
  RegisterCleanupCall cleanupCall = () async => const Right(unit);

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
  Future<Either<Failure, Unit>> cleanupOrphanedAuthAccount({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) {
    cleanupAccessToken = accessToken;
    cleanupUserId = userId;
    cleanupCancelToken = cancelToken;
    cleanupCalls++;
    return cleanupCall();
  }
}

class FakeGetUserDataRepository implements GetUserDataRepositoryAbstraction {
  CancelToken? getUserCancelToken;
  CancelToken? getLikesCancelToken;
  String? getUserAccessToken;
  String? getUserId;
  String? getLikesAccessToken;
  String? getLikesUserId;
  int getUserCalls = 0;
  int getLikesCalls = 0;

  RegisterGetUserCall getUserCall = () async => const Right(
    UserEntity(
      firstname: 'Test',
      lastname: 'User',
      phone: '+201000000000',
      email: 'test@example.test',
      lat: null,
      lng: null,
      id: null,
      writtenLocation: '',
      image: null,
      pin: null,
      countryKey: '+20',
      countryCode: 'EG',
    ),
  );
  RegisterGetLikesCall getLikesCall = () async => const Right([]);

  @override
  Future<Either<Failure, UserEntity>> getUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) {
    getUserAccessToken = accessToken;
    getUserId = userId;
    getUserCancelToken = cancelToken;
    getUserCalls++;
    return getUserCall();
  }

  @override
  Future<Either<Failure, List<ProductAddressHeadersEntity>>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) {
    getLikesAccessToken = accessToken;
    getLikesUserId = userId;
    getLikesCancelToken = cancelToken;
    getLikesCalls++;
    return getLikesCall();
  }
}

class FakeRememberMeRepository implements RememberMeRepositoryAbstraction {
  final List<({bool rememberMe, String refreshToken})> calls = [];
  RememberMePersistCall? persistCall;

  @override
  Future<RememberMePersistenceEntity> persistPreference({
    required bool rememberMe,
    required String refreshToken,
  }) {
    calls.add((rememberMe: rememberMe, refreshToken: refreshToken));
    return persistCall?.call(
          rememberMe: rememberMe,
          refreshToken: refreshToken,
        ) ??
        Future.value(
          RememberMePersistenceEntity(
            refreshTokenStored: rememberMe,
            refreshTokenRemoved: !rememberMe,
            sessionFlagStored: rememberMe,
            sessionFlagCleared: !rememberMe,
            failures: const [],
          ),
        );
  }
}

class UnusedLikeRepository implements LikeAndDislikeRepositoryAbstraction {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class UnusedConversationsRepository
    implements ConversationsRepositoryAbstraction {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class UnusedEmailVerificationRepository
    implements EmailCheckAndSendVerificationRepositoryAbstraction {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
