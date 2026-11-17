import 'package:get_it/get_it.dart';

import 'presentation/controller/forget_password_cubit.dart';
import 'presentation/controller/relied_cubits.dart';

void registerForgetPasswordFeatureDependencies({
  required GetIt serviceLocator,
}) {
  serviceLocator.registerFactory<ForgetPasswordCubit>(
    () => ForgetPasswordCubit(
      emailCubit: serviceLocator<UniqueEmailFormFieldWithVerificationButtonCubit>(),
    ),
  );
}
