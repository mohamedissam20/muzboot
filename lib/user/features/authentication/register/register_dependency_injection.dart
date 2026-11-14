import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/remote/remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/local/local_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/register/data/repository_implementation/register_repository_implementation.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/register_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/get_user_data_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_with_email_and_password_use_case.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/persist_remember_me_preference_use_case.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/relied_cubits.dart';

void registerRegisterFeatureDependencies({required GetIt serviceLocator}) {
  serviceLocator.registerLazySingleton<LoginWithEmailAndPasswordUseCase>(
    () => LoginWithEmailAndPasswordUseCase(
      repoAbstraction: serviceLocator<RegisterRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<RegisterRepositoryAbstraction>(
    () => RegisterRepositoryImplementation(
      remoteDataSourceAbstraction:
          serviceLocator<RemoteDataSourceAbstraction>(),
      localDataSourceAbstraction: serviceLocator<LocalDataSourceAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<RemoteDataSourceAbstraction>(
    () =>
        RemoteDataSourceImplementation(dioHelper: serviceLocator<DioHelper>()),
  );

  serviceLocator.registerLazySingleton<PersistRememberMePreferenceUseCase>(
    () => PersistRememberMePreferenceUseCase(
      repositoryAbstraction: serviceLocator<RegisterRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<LocalDataSourceAbstraction>(
    () => LocalDataSourceImplementation(
      secureStorageHelper: serviceLocator<SecureStorageHelper>(),
      cacheHelper: serviceLocator<CacheHelper>(),
    ),
  );

  serviceLocator.registerFactory<RegisterCubit>(
    () => RegisterCubit(
      loginWithEmailAndPasswordUseCase:
          serviceLocator<LoginWithEmailAndPasswordUseCase>(),
      getUserDataUseCase: serviceLocator<GetUserDataUseCase>(),
      persistRememberMePreferenceUseCase:
          serviceLocator<PersistRememberMePreferenceUseCase>(),
      emailFormFieldCubit: serviceLocator<EmailFormFieldCubit>(),
      passwordFormFieldCubit: serviceLocator<PasswordFormFieldCubit>(),
      emailFormFieldWithVerificationButtonCubit:
          serviceLocator<EmailFormFieldWithVerificationButtonCubit>(),
    ),
  );
}
