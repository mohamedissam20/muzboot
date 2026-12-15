import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/text_form_fields/age/cubit/age_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';

import 'data/data.dart';
import 'domain/domain.dart';
import 'presentation/controller/basic_info_cubit.dart';

void registerBasicInfoFeatureDependencies({required GetIt serviceLocator}) {
  if (!serviceLocator.isRegistered<RemoteDataSourceAbstraction>()) {
    serviceLocator.registerLazySingleton<RemoteDataSourceAbstraction>(
      () => RemoteDataSourceImplementation(
        dioHelper: serviceLocator<DioHelper>(),
      ),
    );
  }
  if (!serviceLocator.isRegistered<BasicInfoRepositoryAbstraction>()) {
    serviceLocator.registerLazySingleton<BasicInfoRepositoryAbstraction>(
      () => BasicInfoRepositoryImplementation(
        remoteDataSourceAbstraction:
            serviceLocator<RemoteDataSourceAbstraction>(),
      ),
    );
  }
  if (!serviceLocator.isRegistered<SaveBasicInfoUseCase>()) {
    serviceLocator.registerLazySingleton<SaveBasicInfoUseCase>(
      () => SaveBasicInfoUseCase(
        basicInfoRepositoryAbstraction:
            serviceLocator<BasicInfoRepositoryAbstraction>(),
      ),
    );
  }
  if (!serviceLocator.isRegistered<BasicInfoCubit>()) {
    serviceLocator
        .registerFactoryParam<BasicInfoCubit, AuthenticationUserEntity, void>(
          (AuthenticationUserEntity authenticationUserEntity, _) =>
              BasicInfoCubit(
                authenticationUserEntity: authenticationUserEntity,
                firstnameCubit: serviceLocator<NameFormFieldCubit>(),
                lastnameCubit: serviceLocator<NameFormFieldCubit>(),
                ageCubit: serviceLocator<AgeFormFieldCubit>(),
                saveBasicInfoUseCase: serviceLocator<SaveBasicInfoUseCase>(),
              ),
        );
  }
}
