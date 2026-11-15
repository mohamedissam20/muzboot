import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/text_form_fields/conditional_email_form_field/controller/conditional_email_form_field_cubit.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/domain/domain.dart';
import 'package:shopping/user/features/authentication/check_email_and_send_verification/feature_dependency_injection.dart';
import 'package:shopping/user/features/authentication/forget_password/feature_dependency_injection.dart';
import 'package:shopping/user/features/authentication/forget_password/presentation/controller/forget_password_cubit.dart';

import 'forget_password_test_fakes.dart';

void main() {
  test(
    'resolves a fresh relied email Cubit for each Forget Password Cubit',
    () async {
      final GetIt serviceLocator = GetIt.asNewInstance();
      final FakeForgetPasswordRepository repository =
          FakeForgetPasswordRepository();

      serviceLocator.registerFactory<ConditionalEmailFormFieldCubit>(
        () => ConditionalEmailFormFieldCubit(
          checkEmailExistenceUseCase:
              serviceLocator<CheckEmailExistenceUseCase>(),
        ),
      );
      registerCheckEmailAndSendVerificationFeatureDependencies(
        serviceLocator: serviceLocator,
        repositoryAbstraction: repository,
      );
      registerForgetPasswordFeatureDependencies(serviceLocator: serviceLocator);

      final ForgetPasswordCubit firstCubit =
          serviceLocator<ForgetPasswordCubit>();
      final ForgetPasswordCubit secondCubit =
          serviceLocator<ForgetPasswordCubit>();

      expect(firstCubit.emailCubit, isNot(same(secondCubit.emailCubit)));
      expect(
        firstCubit.emailCubit.emailFormFieldCubit,
        isA<ConditionalEmailFormFieldCubit>(),
      );
      expect(
        secondCubit.emailCubit.emailFormFieldCubit,
        isA<ConditionalEmailFormFieldCubit>(),
      );

      await firstCubit.close();
      await secondCubit.close();
      await serviceLocator.reset();
    },
  );
}
