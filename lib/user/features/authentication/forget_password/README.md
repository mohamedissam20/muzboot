# Forget Password feature

Forget Password is a Presentation-only feature. It does not own provider I/O or independent domain behavior, so it intentionally has no Data or Domain layer. It coordinates the email verification button Cubit owned by the Check Email and Send Verification feature.

## Host integration

Register `registerCheckEmailAndSendVerificationFeatureDependencies` before `registerForgetPasswordFeatureDependencies`. The latter obtains a fresh `UniqueEmailFormFieldWithVerificationButtonCubit` from the owner feature and injects it into `ForgetPasswordCubit`. The Forget Password route creates the Cubit through the host locator.

The shared email verification component checks whether the address exists, owns the verification state, and handles navigation after the user acts. Forget Password reflects its loading state only; a cached verified address does not navigate merely because it was typed. The relied component opens the Check Mail flow after a successful existence check, or opens the reset route when the user presses Continue for a previously verified address. The host supplies `Routes`, `CheckMailCubit`, and the `EmailParametersModel` route integration through the Check Email feature.

## Ownership and lifecycle

The relied Cubit, its field Cubit, verification request, and verification lifecycle remain owned by the Check Email and Send Verification feature. `ForgetPasswordCubit` owns the per-screen relied Cubit instance it receives from the factory and closes its stream subscription and that Cubit when the route is disposed. No duplicate use case, repository, data source, provider endpoint, or Failure type is introduced here.
