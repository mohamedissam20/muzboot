import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_likes_use_case.dart';
import 'package:shopping/user/core/features/user_data/domain/use_cases/get_user_data_use_case.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/presentation/email_form_field_with_verification_button/controller/email_form_field_with_verification_button_cubit.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/login_with_email_and_password_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/login_with_email_and_password_remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/remember_me_local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/remember_me_local_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/register/data/repository_implementation/login_with_email_and_password_repo_implementation.dart';
import 'package:shopping/user/features/authentication/register/data/repository_implementation/remember_me_repository_implementation.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/login_with_email_and_password_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/remember_me_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/cleanup_orphaned_auth_account_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_with_email_and_password_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/persist_remember_me_preference_use_case.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';

void registerRegisterFeatureDependencies({required GetIt serviceLocator}) {
  serviceLocator.registerLazySingleton<LoginWithEmailAndPasswordUseCase>(
    () => LoginWithEmailAndPasswordUseCase(
      repoAbstraction:
          serviceLocator<LoginWithEmailAndPasswordRepoAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<CleanupOrphanedAuthAccountUseCase>(
    () => CleanupOrphanedAuthAccountUseCase(
      repoAbstraction:
          serviceLocator<LoginWithEmailAndPasswordRepoAbstraction>(),
    ),
  );

  serviceLocator
      .registerLazySingleton<LoginWithEmailAndPasswordRepoAbstraction>(
        () => LoginWithEmailAndPasswordRepoImplementation(
          remoteDataSourceAbstraction:
              serviceLocator<
                LoginWithEmailAndPasswordRemoteDataSourceAbstraction
              >(),
        ),
      );

  serviceLocator.registerLazySingleton<
    LoginWithEmailAndPasswordRemoteDataSourceAbstraction
  >(
    () => LoginWithEmailAndPasswordRemoteDataSourceImplementation(
      dioHelper: serviceLocator<DioHelper>(),
    ),
  );

  serviceLocator.registerLazySingleton<PersistRememberMePreferenceUseCase>(
    () => PersistRememberMePreferenceUseCase(
      repositoryAbstraction: serviceLocator<RememberMeRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<RememberMeRepositoryAbstraction>(
    () => RememberMeRepositoryImplementation(
      localDataSourceAbstraction:
          serviceLocator<RememberMeLocalDataSourceAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<RememberMeLocalDataSourceAbstraction>(
    () => RememberMeLocalDataSourceImplementation(
      secureStorageHelper: serviceLocator<SecureStorageHelper>(),
      cacheHelper: serviceLocator<CacheHelper>(),
    ),
  );

  serviceLocator.registerFactory<RegisterCubit>(
    () => RegisterCubit(
      loginWithEmailAndPasswordUseCase:
          serviceLocator<LoginWithEmailAndPasswordUseCase>(),
      getUserUseCase: serviceLocator<GetUserUseCase>(),
      getLikesUseCase: serviceLocator<GetLikesUseCase>(),
      cleanupOrphanedAuthAccountUseCase:
          serviceLocator<CleanupOrphanedAuthAccountUseCase>(),
      persistRememberMePreferenceUseCase:
          serviceLocator<PersistRememberMePreferenceUseCase>(),
      appCubit: serviceLocator<AppCubit>(),
      emailFormFieldCubit: serviceLocator<EmailFormFieldCubit>(),
      passwordFormFieldCubit: serviceLocator<PasswordFormFieldCubit>(),
      emailFormFieldWithVerificationButtonCubit:
          serviceLocator<EmailFormFieldWithVerificationButtonCubit>(),
    ),
  );
}
