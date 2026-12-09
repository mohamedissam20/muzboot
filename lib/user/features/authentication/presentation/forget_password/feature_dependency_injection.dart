import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/send_password_recovery_email_use_case.dart';
import 'package:shopping/user/features/authentication/presentation/forget_password/controller/forget_password_cubit.dart';

void registerForgetPasswordPresentationDependencies({
  required GetIt serviceLocator,
}) {
  if (!serviceLocator.isRegistered<ForgetPasswordCubit>()) {
    serviceLocator.registerFactory<ForgetPasswordCubit>(
      () => ForgetPasswordCubit(
        emailCubit: serviceLocator<EmailFormFieldCubit>(),
        sendPasswordRecoveryEmailUseCase:
            serviceLocator<SendPasswordRecoveryEmailUseCase>(),
      ),
    );
  }
}
