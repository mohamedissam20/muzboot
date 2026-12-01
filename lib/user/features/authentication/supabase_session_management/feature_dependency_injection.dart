import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/data.dart'
    as supabase_session_data;
import 'package:shopping/user/features/authentication/supabase_session_management/domain/domain.dart'
    as supabase_session_domain;

void registerSupabaseSessionManagementFeatureDependencies({
  required GetIt serviceLocator,
}) {
  serviceLocator
      .registerLazySingleton<supabase_session_data.LocalDataSourceAbstraction>(
        () => supabase_session_data.LocalDataSourceImplementation(
          secureStorageHelper: serviceLocator<SecureStorageHelper>(),
        ),
      );
  serviceLocator
      .registerLazySingleton<supabase_session_data.RemoteDataSourceAbstraction>(
        () => supabase_session_data.RemoteDataSourceImplementation(
          dioHelper: serviceLocator<DioHelper>(),
          configuration: serviceLocator<SupabaseRestConfiguration>(),
        ),
      );
  serviceLocator.registerLazySingleton<
    supabase_session_domain.SupabaseSessionRepositoryAbstraction
  >(
    () => supabase_session_data.SupabaseSessionRepositoryImplementation(
      localDataSourceAbstraction:
          serviceLocator<supabase_session_data.LocalDataSourceAbstraction>(),
      remoteDataSourceAbstraction:
          serviceLocator<supabase_session_data.RemoteDataSourceAbstraction>(),
    ),
  );
}
