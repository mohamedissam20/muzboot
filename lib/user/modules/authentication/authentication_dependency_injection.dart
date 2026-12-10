import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/modules/authentication/controller/authentication_cubit.dart';
import 'package:shopping/user/modules/authentication/data/data_source/local/authentication_local_data_source_abstraction.dart';
import 'package:shopping/user/modules/authentication/data/data_source/local/authentication_local_data_source_implementation.dart';
import 'package:shopping/user/modules/authentication/data/data_source/remote/authentication_remote_data_source_abstraction.dart';
import 'package:shopping/user/modules/authentication/data/data_source/remote/authentication_remote_data_source_implementation.dart';
import 'package:shopping/user/modules/authentication/data/repository_implementation/authentication_repository_implementation.dart';
import 'package:shopping/user/modules/authentication/domain/repository_abstraction/authentication_repository_abstraction.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/activate_saved_account_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/get_access_token_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/get_authentication_startup_resolution_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/logout_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/refresh_current_session_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/resend_email_verification_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/reset_password_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/refresh_remembered_session_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/remove_saved_account_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/send_password_recovery_email_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/sign_in_anonymously_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/sign_in_with_email_and_password_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/sign_up_with_email_and_password_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/verify_email_otp_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/verify_password_recovery_otp_use_case.dart';
import 'package:shopping/user/modules/authentication/features/forget_password/feature_dependency_injection.dart';
import 'package:shopping/user/modules/authentication/features/register/feature_dependency_injection.dart';
import 'package:shopping/user/modules/authentication/features/remember_me/feature_dependency_injection.dart';
import 'package:shopping/user/modules/authentication/features/reset_password/feature_dependency_injection.dart';
import 'package:shopping/user/modules/authentication/features/splash/feature_dependency_injection.dart';
import 'package:shopping/user/modules/authentication/features/verify_otp/feature_dependency_injection.dart';

void registerAuthenticationFeatureDependencies({
  required GetIt serviceLocator,
}) {
  if (!serviceLocator.isRegistered<AuthenticationCubit>()) {
    serviceLocator.registerFactory<AuthenticationCubit>(
      AuthenticationCubit.new,
    );
  }

  if (!serviceLocator
      .isRegistered<AuthenticationLocalDataSourceAbstraction>()) {
    serviceLocator
        .registerLazySingleton<AuthenticationLocalDataSourceAbstraction>(
          () => AuthenticationLocalDataSourceImplementation(
            cacheHelper: serviceLocator<CacheHelper>(),
            secureStorageHelper: serviceLocator<SecureStorageHelper>(),
          ),
        );
  }

  if (!serviceLocator
      .isRegistered<AuthenticationRemoteDataSourceAbstraction>()) {
    serviceLocator
        .registerLazySingleton<AuthenticationRemoteDataSourceAbstraction>(
          () => AuthenticationRemoteDataSourceImplementation(
            dioHelper: serviceLocator<DioHelper>(),
          ),
        );
  }

  if (!serviceLocator.isRegistered<AuthenticationRepositoryAbstraction>()) {
    serviceLocator.registerLazySingleton<AuthenticationRepositoryAbstraction>(
      () => AuthenticationRepositoryImplementation(
        localDataSourceAbstraction:
            serviceLocator<AuthenticationLocalDataSourceAbstraction>(),
        remoteDataSourceAbstraction:
            serviceLocator<AuthenticationRemoteDataSourceAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<GetAccessTokenUseCase>()) {
    serviceLocator.registerLazySingleton<GetAccessTokenUseCase>(
      () => GetAccessTokenUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<LogoutUseCase>()) {
    serviceLocator.registerLazySingleton<LogoutUseCase>(
      () => LogoutUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator
      .isRegistered<GetAuthenticationStartupResolutionUseCase>()) {
    serviceLocator
        .registerLazySingleton<GetAuthenticationStartupResolutionUseCase>(
          () => GetAuthenticationStartupResolutionUseCase(
            authenticationRepositoryAbstraction:
                serviceLocator<AuthenticationRepositoryAbstraction>(),
          ),
        );
  }

  if (!serviceLocator.isRegistered<RefreshCurrentSessionUseCase>()) {
    serviceLocator.registerLazySingleton<RefreshCurrentSessionUseCase>(
      () => RefreshCurrentSessionUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<RefreshRememberedSessionUseCase>()) {
    serviceLocator.registerLazySingleton<RefreshRememberedSessionUseCase>(
      () => RefreshRememberedSessionUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<ActivateSavedAccountUseCase>()) {
    serviceLocator.registerLazySingleton<ActivateSavedAccountUseCase>(
      () => ActivateSavedAccountUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<RemoveSavedAccountUseCase>()) {
    serviceLocator.registerLazySingleton<RemoveSavedAccountUseCase>(
      () => RemoveSavedAccountUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<SendPasswordRecoveryEmailUseCase>()) {
    serviceLocator.registerLazySingleton<SendPasswordRecoveryEmailUseCase>(
      () => SendPasswordRecoveryEmailUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<SignInWithEmailAndPasswordUseCase>()) {
    serviceLocator.registerLazySingleton<SignInWithEmailAndPasswordUseCase>(
      () => SignInWithEmailAndPasswordUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<SignUpWithEmailAndPasswordUseCase>()) {
    serviceLocator.registerLazySingleton<SignUpWithEmailAndPasswordUseCase>(
      () => SignUpWithEmailAndPasswordUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<SignInAnonymouslyUseCase>()) {
    serviceLocator.registerLazySingleton<SignInAnonymouslyUseCase>(
      () => SignInAnonymouslyUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<VerifyEmailOtpUseCase>()) {
    serviceLocator.registerLazySingleton<VerifyEmailOtpUseCase>(
      () => VerifyEmailOtpUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<VerifyPasswordRecoveryOtpUseCase>()) {
    serviceLocator.registerLazySingleton<VerifyPasswordRecoveryOtpUseCase>(
      () => VerifyPasswordRecoveryOtpUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<ResendEmailVerificationUseCase>()) {
    serviceLocator.registerLazySingleton<ResendEmailVerificationUseCase>(
      () => ResendEmailVerificationUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  if (!serviceLocator.isRegistered<ResetPasswordUseCase>()) {
    serviceLocator.registerLazySingleton<ResetPasswordUseCase>(
      () => ResetPasswordUseCase(
        authenticationRepositoryAbstraction:
            serviceLocator<AuthenticationRepositoryAbstraction>(),
      ),
    );
  }

  registerForgetPasswordPresentationDependencies(
    serviceLocator: serviceLocator,
  );
  registerRegisterPresentationDependencies(serviceLocator: serviceLocator);
  registerRememberMePresentationDependencies(serviceLocator: serviceLocator);
  registerResetPasswordPresentationDependencies(serviceLocator: serviceLocator);
  registerSplashPresentationDependencies(serviceLocator: serviceLocator);
  registerVerifyOtpPresentationDependencies(serviceLocator: serviceLocator);
}
