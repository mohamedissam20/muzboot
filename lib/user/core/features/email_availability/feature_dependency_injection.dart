import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/features/email_availability/data/data.dart'
    as email_availability_data;
import 'package:shopping/user/core/features/email_availability/domain/domain.dart'
    as email_availability_domain;
import 'package:shopping/user/core/services/remote/dio_helper.dart';

void registerEmailAvailabilityFeatureDependencies({
  required GetIt serviceLocator,
}) {
  serviceLocator
      .registerLazySingleton<
        email_availability_data.RemoteDataSourceAbstraction
      >(
        () => email_availability_data.RemoteDataSourceImplementation(
          dioHelper: serviceLocator<DioHelper>(),
        ),
      );
  serviceLocator.registerLazySingleton<
    email_availability_domain.EmailAvailabilityRepositoryAbstraction
  >(
    () => email_availability_data.EmailAvailabilityRepositoryImplementation(
      remoteDataSourceAbstraction:
          serviceLocator<
            email_availability_data.RemoteDataSourceAbstraction
          >(),
    ),
  );
  serviceLocator.registerLazySingleton<
    email_availability_domain.CheckEmailExistenceUseCase
  >(
    () => email_availability_domain.CheckEmailExistenceUseCase(
      emailAvailabilityRepositoryAbstraction:
          serviceLocator<
            email_availability_domain.EmailAvailabilityRepositoryAbstraction
          >(),
    ),
  );
}
