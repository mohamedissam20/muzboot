import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/text_form_fields/unique_email_form_field/controller/unique_email_form_field_cubit.dart';

import 'data/data_source/remote/remote_data_source_abstraction.dart';
import 'data/data_source/remote/remote_data_source_implementation.dart';
import 'data/repository_implementation/email_check_and_send_verification_repository_implementation.dart';
import 'domain/repository_abstraction/email_check_and_send_verification_repository_abstraction.dart';
import 'domain/use_cases/check_email_existence_use_case.dart';
import 'domain/use_cases/send_email_verification_use_case.dart';
import 'domain/use_cases/send_reset_password_email_use_case.dart';
import 'presentation/check_email/controller/check_email_cubit.dart';
import 'presentation/unique_email_form_field_with_verification_button/controller/unique_email_form_field_with_verification_button_cubit.dart';

void registerCheckEmailAndSendVerificationFeatureDependencies({
  required GetIt serviceLocator,
  RemoteDataSourceAbstraction? remoteDataSource,
  EmailCheckAndSendVerificationRepositoryAbstraction? repositoryAbstraction,
}) {
  if (repositoryAbstraction != null) {
    serviceLocator
        .registerSingleton<EmailCheckAndSendVerificationRepositoryAbstraction>(
          repositoryAbstraction,
        );
  } else {
    serviceLocator.registerLazySingleton<RemoteDataSourceAbstraction>(
      () =>
          remoteDataSource ??
          RemoteDataSourceImplementation(
            dioHelper: serviceLocator<DioHelper>(),
          ),
    );

    serviceLocator.registerLazySingleton<
      EmailCheckAndSendVerificationRepositoryAbstraction
    >(
      () => EmailCheckAndSendVerificationRepositoryImplementation(
        remoteDataSourceAbstraction:
            serviceLocator<RemoteDataSourceAbstraction>(),
      ),
    );
  }

  serviceLocator.registerLazySingleton<CheckEmailExistenceUseCase>(
    () => CheckEmailExistenceUseCase(
      repoAbstraction:
          serviceLocator<EmailCheckAndSendVerificationRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<SendEmailVerificationUseCase>(
    () => SendEmailVerificationUseCase(
      repoAbstraction:
          serviceLocator<EmailCheckAndSendVerificationRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerLazySingleton<SendResetPasswordEmailUseCase>(
    () => SendResetPasswordEmailUseCase(
      repoAbstraction:
          serviceLocator<EmailCheckAndSendVerificationRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerFactory<CheckMailCubit>(
    () => CheckMailCubit(
      sendEmailVerificationUseCase:
          serviceLocator<SendEmailVerificationUseCase>(),
    ),
  );

  serviceLocator.registerFactory<UniqueEmailFormFieldWithVerificationButtonCubit>(
    () => UniqueEmailFormFieldWithVerificationButtonCubit(
      uniqueEmailFormFieldCubit: serviceLocator<UniqueEmailFormFieldCubit>(),
    ),
  );
}
