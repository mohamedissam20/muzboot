import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/features/authentication/create_account/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/create_account/data/data_source/remote/remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/create_account/data/repository_implementation/create_account_repo_implementation.dart';
import 'package:shopping/user/features/authentication/create_account/domain/repository_abstraction/create_account_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/create_account/domain/repository_abstraction/session_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/create_account/domain/use_cases/create_account_use_case.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/relied_cubits.dart';

void registerCreateAccountFeatureDependencies({
  required GetIt serviceLocator,
  RemoteDataSourceAbstraction? remoteDataSource,
  CreateAccountRepositoryAbstraction? repositoryAbstraction,
}) {
  if (repositoryAbstraction != null) {
    serviceLocator.registerSingleton<CreateAccountRepositoryAbstraction>(
      repositoryAbstraction,
    );
  } else {
    serviceLocator.registerLazySingleton<RemoteDataSourceAbstraction>(
      () =>
          remoteDataSource ??
          RemoteDataSourceImplementation(
            dioHelper: serviceLocator<DioHelper>(),
            sharedRepository:
                serviceLocator<SharedRepositoryImplementationMethods>(),
          ),
    );

    serviceLocator.registerLazySingleton<CreateAccountRepositoryAbstraction>(
      () => CreateAccountRepositoryImplementation(
        remoteDataSourceAbstraction:
            serviceLocator<RemoteDataSourceAbstraction>(),
      ),
    );
  }

  serviceLocator.registerLazySingleton<CreateAccountUseCase>(
    () => CreateAccountUseCase(
      createAccountRepositoryAbstraction:
          serviceLocator<CreateAccountRepositoryAbstraction>(),
      sessionManagementRepositoryAbstraction:
          serviceLocator<SessionManagementRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerFactory<CreateAccountCubit>(
    () => CreateAccountCubit(
      createAccountUseCase: serviceLocator<CreateAccountUseCase>(),
      firstNameCubit: serviceLocator<NameFormFieldCubit>(),
      lastNameCubit: serviceLocator<NameFormFieldCubit>(),
      passwordCubit: serviceLocator<PasswordFormFieldCubit>(),
      confirmPasswordCubit: serviceLocator<PasswordFormFieldCubit>(),
      phoneFormFieldWithVerificationButtonCubit:
          serviceLocator<PhoneFormFieldWithVerificationButtonCubit>(),
      locationCubit: serviceLocator<LocationFormFieldCubit>(),
    ),
  );
}
