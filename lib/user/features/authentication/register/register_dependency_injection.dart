import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/remote/remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/register/data/repository_implementation/register_repository_implementation.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/register_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/session_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/use_cases/login_use_case.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_cubit.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/relied_cubits.dart';

void registerRegisterFeatureDependencies({required GetIt serviceLocator}) {
  serviceLocator.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(
      registerRepositoryAbstraction:
          serviceLocator<RegisterRepositoryAbstraction>(),
      getUserDataRepositoryAbstraction:
          serviceLocator<GetUserDataRepositoryAbstraction>(),
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<RegisterRepositoryAbstraction>(
    () => RegisterRepositoryImplementation(
      remoteDataSourceAbstraction:
          serviceLocator<RemoteDataSourceAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<RemoteDataSourceAbstraction>(
    () =>
        RemoteDataSourceImplementation(dioHelper: serviceLocator<DioHelper>()),
  );

  serviceLocator.registerFactory<RegisterCubit>(
    () => RegisterCubit(
      loginUseCase: serviceLocator<LoginUseCase>(),
      uniqueEmailFormFieldCubit: serviceLocator<EmailFormFieldCubit>(),
      passwordFormFieldCubit: serviceLocator<PasswordFormFieldCubit>(),
      signUpPasswordFormFieldCubit: serviceLocator<PasswordFormFieldCubit>(),
      firstNameCubit: serviceLocator<NameFormFieldCubit>(),
      lastNameCubit: serviceLocator<NameFormFieldCubit>(),
      phoneFormFieldWithVerificationButtonCubit:
          serviceLocator<PhoneFormFieldWithVerificationButtonCubit>(),
      signUpPhoneFormFieldWithVerificationButtonCubit:
          serviceLocator<PhoneFormFieldWithVerificationButtonCubit>(),
      uniqueEmailFormFieldWithVerificationButtonCubit:
          serviceLocator<UniqueEmailFormFieldWithVerificationButtonCubit>(),
    ),
  );
}
