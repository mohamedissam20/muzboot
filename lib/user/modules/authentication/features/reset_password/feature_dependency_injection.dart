import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/reset_password_use_case.dart';
import 'package:shopping/user/modules/authentication/features/reset_password/controller/reset_password_cubit.dart';

void registerResetPasswordPresentationDependencies({
  required GetIt serviceLocator,
}) {
  if (!serviceLocator.isRegistered<ResetPasswordCubit>()) {
    serviceLocator.registerFactoryParam<ResetPasswordCubit, String, void>(
      (String accessToken, void unusedParameter) => ResetPasswordCubit(
        accessToken: accessToken,
        resetPasswordUseCase: serviceLocator<ResetPasswordUseCase>(),
        newPasswordCubit: serviceLocator<PasswordFormFieldCubit>(),
        confirmNewPasswordCubit: serviceLocator<PasswordFormFieldCubit>(),
      ),
    );
  }
}
