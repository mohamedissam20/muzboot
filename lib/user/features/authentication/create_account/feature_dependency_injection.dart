import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/core/text_form_fields/location_form_field/cubit/location_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/create_account/data/data_source/remote/remote_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/create_account/data/repository_implementation/create_account_repo_implementation.dart';
import 'package:shopping/user/features/authentication/create_account/domain/integration/create_account_session_writer.dart';
import 'package:shopping/user/features/authentication/create_account/domain/repository_abstraction/create_account_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/create_account/domain/use_cases/create_account_use_case.dart';
import 'package:shopping/user/features/authentication/create_account/presentation/controller/create_account_cubit.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_cubit.dart';

void registerCreateAccountFeatureDependencies({
  required GetIt serviceLocator,
  required CreateAccountSessionWriter persistSession,
  RemoteDataSourceAbstraction? remoteDataSource,
  CreateAccountRepoAbstraction? repositoryAbstraction,
}) {
  if (repositoryAbstraction != null) {
    serviceLocator.registerSingleton<CreateAccountRepoAbstraction>(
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

    serviceLocator.registerLazySingleton<CreateAccountRepoAbstraction>(
      () => CreateAccountRepoImplementation(
        remoteDataSourceAbstraction:
            serviceLocator<RemoteDataSourceAbstraction>(),
      ),
    );
  }

  serviceLocator.registerLazySingleton<CreateAccountUseCase>(
    () => CreateAccountUseCase(
      repoAbstraction: serviceLocator<CreateAccountRepoAbstraction>(),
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
      persistSession: persistSession,
    ),
  );
}
