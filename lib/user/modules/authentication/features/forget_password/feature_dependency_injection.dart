import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/modules/authentication/domain/use_cases/send_password_recovery_email_use_case.dart';
import 'package:shopping/user/modules/authentication/features/forget_password/controller/forget_password_cubit.dart';

void registerForgetPasswordPresentationDependencies({
  required GetIt serviceLocator,
}) {
  if (!serviceLocator.isRegistered<ForgetPasswordCubit>()) {
    serviceLocator.registerFactoryParam<ForgetPasswordCubit, String?, void>(
      (String? initialEmail, void secondParameter) => ForgetPasswordCubit(
        emailCubit: serviceLocator<EmailFormFieldCubit>(),
        sendPasswordRecoveryEmailUseCase:
            serviceLocator<SendPasswordRecoveryEmailUseCase>(),
        initialEmail: initialEmail,
      ),
    );
  }
}
