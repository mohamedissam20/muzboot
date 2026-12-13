import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/text_form_fields/age/cubit/age_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/save_basic_info_use_case.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/skip_basic_info_use_case.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';

import 'presentation/controller/basic_info_cubit.dart';

void registerBasicInfoFeatureDependencies({required GetIt serviceLocator}) {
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
                skipBasicInfoUseCase: serviceLocator<SkipBasicInfoUseCase>(),
              ),
        );
  }
}
