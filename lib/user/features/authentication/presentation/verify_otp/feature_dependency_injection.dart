import 'package:get_it/get_it.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/resend_email_verification_use_case.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/send_password_recovery_email_use_case.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/verify_email_otp_use_case.dart';
import 'package:shopping/user/features/authentication/domain/use_cases/verify_password_recovery_otp_use_case.dart';
import 'package:shopping/user/features/authentication/presentation/verify_otp/controller/verify_otp_cubit.dart';
import 'package:shopping/user/features/authentication/presentation/verify_otp/controller/verify_otp_states.dart';

void registerVerifyOtpPresentationDependencies({
  required GetIt serviceLocator,
}) {
  if (!serviceLocator.isRegistered<VerifyOtpCubit>()) {
    serviceLocator.registerFactoryParam<VerifyOtpCubit, VerifyOtpFlow, String>(
      (VerifyOtpFlow flow, String email) => VerifyOtpCubit(
        email: email,
        flow: flow,
        verifyEmailOtpUseCase: serviceLocator<VerifyEmailOtpUseCase>(),
        verifyPasswordRecoveryOtpUseCase:
            serviceLocator<VerifyPasswordRecoveryOtpUseCase>(),
        resendEmailVerificationUseCase:
            serviceLocator<ResendEmailVerificationUseCase>(),
        sendPasswordRecoveryEmailUseCase:
            serviceLocator<SendPasswordRecoveryEmailUseCase>(),
      ),
    );
  }
}
