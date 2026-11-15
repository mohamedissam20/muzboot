# Forget Password feature

Forget Password is a Presentation-only feature. It does not own provider I/O or independent domain behavior, so it intentionally has no Data or Domain layer. It coordinates the email verification button Cubit owned by the Check Email and Send Verification feature.

## Host integration

Register `registerCheckEmailAndSendVerificationFeatureDependencies` before `registerForgetPasswordFeatureDependencies`. The latter obtains a fresh `EmailFormFieldWithVerificationButtonCubit` from the owner feature and injects it into `ForgetPasswordCubit`. The Forget Password route creates the Cubit through the host locator.

The shared email verification component checks whether the address exists and owns the verification state. Forget Password reflects its loading and completed state, then uses the host router to open the Check Mail flow. The host supplies `Routes`, `CheckMailCubit`, and the `EmailParametersModel` route integration through the Check Email feature.

## Ownership and lifecycle

The relied Cubit, its field Cubit, verification request, and verification lifecycle remain owned by the Check Email and Send Verification feature. `ForgetPasswordCubit` owns the per-screen relied Cubit instance it receives from the factory and closes its stream subscription and that Cubit when the route is disposed. No duplicate use case, repository, data source, provider endpoint, or Failure type is introduced here.
