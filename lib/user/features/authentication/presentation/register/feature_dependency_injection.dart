import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/text_form_fields/email/cubit/email_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/sign_in_anonymously_use_case.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/sign_in_with_email_and_password_use_case.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/sign_up_with_email_and_password_use_case.dart';
import 'package:shopping/user/features/authentication/presentation/register/controller/register_cubit.dart';

void registerRegisterPresentationDependencies({required GetIt serviceLocator}) {
  if (!serviceLocator.isRegistered<RegisterCubit>()) {
    serviceLocator.registerFactory<RegisterCubit>(
      () => RegisterCubit(
        emailCubit: serviceLocator<EmailFormFieldCubit>(),
        passwordCubit: serviceLocator<PasswordFormFieldCubit>(),
        signUpEmailCubit: serviceLocator<EmailFormFieldCubit>(),
        signUpPasswordCubit: serviceLocator<PasswordFormFieldCubit>(),
        confirmPasswordCubit: serviceLocator<PasswordFormFieldCubit>(),
        signInWithEmailAndPasswordUseCase:
            serviceLocator<SignInWithEmailAndPasswordUseCase>(),
        signUpWithEmailAndPasswordUseCase:
            serviceLocator<SignUpWithEmailAndPasswordUseCase>(),
        signInAnonymouslyUseCase: serviceLocator<SignInAnonymouslyUseCase>(),
      ),
    );
  }
}
