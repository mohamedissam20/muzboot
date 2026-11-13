# Check email and send verification feature

`feature.dart` is the public entry point. It exports the Data, Domain, and Presentation APIs plus `registerCheckEmailAndSendVerificationFeatureDependencies`.

## Host integration

Call `registerCheckEmailAndSendVerificationFeatureDependencies(serviceLocator: getIt)` after registering the shared `DioHelper`. To replace transport details, pass a `remoteDataSource`; to replace endpoint-specific request construction or response mapping, pass a `repositoryAbstraction` (it takes precedence if both overrides are supplied). The host also registers `ConditionalEmailFormFieldCubit`, which consumes `CheckEmailExistenceUseCase`; the feature's email verification button Cubit obtains a fresh instance from the host locator and owns its lifecycle.

The host router must provide `CheckMailCubit` to `CheckMailScreen`, pass `EmailParametersModel`, and start the initial send with `sendMessage(email: model.email)`. The email field view also uses the host's `Routes`, shared form field, button, toast, and `VerificationScreenBody` components. `ResetPasswordCubit` is owned by the reset-password feature and can consume this feature's `SendResetPasswordEmailUseCase`.

## Integration boundary

The remote source uses the host's centralized `DioHelper`. Firestore project/collection configuration comes from `ServerEndPoints`; the Firebase password-reset key comes from `SecureApiKeys`. EmailJS template configuration and verification-code creation currently live in the repository implementation. Provider credentials/configuration, router setup, shared UI, and app-level verified-email/rate-limit storage remain host integrations.

There is no local data source. Domain operations return the app's `Either<Failure, T>` contract. Existing network and malformed-response failures are provided by shared infrastructure; this feature does not add a parallel failure hierarchy.

## Current verification limits

For the current local workflow, the client generates the email code, sends it through EmailJS, receives it back for local comparison, and shows it in the success toast in every build mode. The toast is enabled this way for temporary testing. Anyone who can see the screen can read the code, and client-side expiry, attempt, resend, and verified-email state are not authoritative security controls.

Before using email verification as an authorization boundary, move code generation, expiry, attempt limits, resend limits, and verification to a trusted server or managed authentication provider. The Flutter client should receive only the verification result, not the code. The current Firestore existence query is unauthenticated; the deployed Firestore rules must not permit broad public reads, and a trusted endpoint should eventually return only the minimum existence result.
