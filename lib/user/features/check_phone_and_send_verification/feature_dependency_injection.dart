import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/data/data_source/remote/remote_data_source_implementation.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/data/repository_implementation/phone_check_and_send_verification_repository_implementation.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/repository_abstraction/phone_check_and_send_verification_repository_abstraction.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/use_cases/check_phone_existence_use_case.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/domain/use_cases/send_phone_verification_use_case.dart';
import 'package:shopping/user/features/check_phone_and_send_verification/presentation/check_phone/controller/check_phone_cubit.dart';

void registerCheckPhoneAndSendVerificationFeatureDependencies({
  required GetIt serviceLocator,
  RemoteDataSourceAbstraction? remoteDataSource,
  PhoneCheckAndSendVerificationRepositoryAbstraction? repositoryAbstraction,
}) {
  if (repositoryAbstraction != null) {
    serviceLocator
        .registerSingleton<PhoneCheckAndSendVerificationRepositoryAbstraction>(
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
      PhoneCheckAndSendVerificationRepositoryAbstraction
    >(
      () => PhoneCheckAndSendVerificationRepositoryImplementation(
        remoteDataSourceAbstraction:
            serviceLocator<RemoteDataSourceAbstraction>(),
      ),
    );
  }

  serviceLocator.registerLazySingleton<CheckPhoneExistenceUseCase>(
    () => CheckPhoneExistenceUseCase(
      repoAbstraction:
          serviceLocator<PhoneCheckAndSendVerificationRepositoryAbstraction>(),
    ),
  );
  serviceLocator.registerLazySingleton<SendPhoneVerificationUseCase>(
    () => SendPhoneVerificationUseCase(
      repoAbstraction:
          serviceLocator<PhoneCheckAndSendVerificationRepositoryAbstraction>(),
    ),
  );
  serviceLocator.registerFactory<CheckPhoneCubit>(
    () => CheckPhoneCubit(
      sendWhatsappVerificationUseCase:
          serviceLocator<SendPhoneVerificationUseCase>(),
    ),
  );
}
