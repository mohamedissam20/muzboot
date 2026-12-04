import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/features/user_profile/data/data.dart'
    as user_profile_data;
import 'package:shopping/user/core/features/user_profile/domain/domain.dart'
    as user_profile_domain;
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/core/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/user/core/features/user_profile/presentation/presentation.dart'
    as user_profile_presentation;
import 'package:shopping/user/features/authentication/supabase_session_management/domain/repository_abstraction/supabase_session_repository_abstraction.dart';

void registerUserProfileFeatureDependencies({required GetIt serviceLocator}) {
  serviceLocator
      .registerLazySingleton<user_profile_data.LocalDataSourceAbstraction>(
        () => user_profile_data.LocalDataSourceImplementation(),
      );
  serviceLocator
      .registerLazySingleton<user_profile_data.RemoteDataSourceAbstraction>(
        () => user_profile_data.RemoteDataSourceImplementation(
          dioHelper: serviceLocator<DioHelper>(),
          configuration: serviceLocator<SupabaseRestConfiguration>(),
        ),
      );
  serviceLocator.registerLazySingleton<
    user_profile_domain.UserProfileRepositoryAbstraction
  >(
    () => user_profile_data.UserProfileRepositoryImplementation(
      remoteDataSourceAbstraction:
          serviceLocator<user_profile_data.RemoteDataSourceAbstraction>(),
      localDataSourceAbstraction:
          serviceLocator<user_profile_data.LocalDataSourceAbstraction>(),
    ),
  );
  serviceLocator.registerLazySingleton<user_profile_domain.GetMyProfileUseCase>(
    () => user_profile_domain.GetMyProfileUseCase(
      userProfileRepositoryAbstraction:
          serviceLocator<
            user_profile_domain.UserProfileRepositoryAbstraction
          >(),
    ),
  );
  serviceLocator
      .registerLazySingleton<user_profile_domain.CompleteMyProfileUseCase>(
        () => user_profile_domain.CompleteMyProfileUseCase(
          userProfileRepositoryAbstraction:
              serviceLocator<
                user_profile_domain.UserProfileRepositoryAbstraction
              >(),
          supabaseSessionRepositoryAbstraction:
              serviceLocator<SupabaseSessionRepositoryAbstraction>(),
        ),
      );
  serviceLocator.registerFactory<user_profile_presentation.ProfileSetupCubit>(
    () => user_profile_presentation.ProfileSetupCubit(
      completeMyProfileUseCase:
          serviceLocator<user_profile_domain.CompleteMyProfileUseCase>(),
      nameFormFieldCubit: serviceLocator<NameFormFieldCubit>(),
    ),
  );
}
