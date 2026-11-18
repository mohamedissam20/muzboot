# Reset Password feature

Reset Password owns the Firebase password-reset email workflow from its use
case through the remote source and repository implementation.

## Host integration

Call `registerResetPasswordFeatureDependencies(serviceLocator: getIt)` after
registering the shared `DioHelper`. To replace transport details, pass a
`remoteDataSource`; to replace request construction or response mapping, pass a
`repositoryAbstraction` (it takes precedence if both overrides are supplied).
The host router passes the email as the route extra, creates a fresh
`ResetPasswordCubit`, and starts the send when the route opens.

The feature uses the host's centralized `DioHelper`, `GetIt` instance, shared
authentication UI components, and `Routes`. A failed send stays on the screen
with the mapped failure message and a retry action. Closing the route cancels
the active request.

## Data and provider boundary

The feature uses the shared `DioHelper`, Firebase project key configuration,
and centralized network failure mapping. The repository validates the
successful Firebase response and returns the existing `InvalidResponseFailure`
for malformed data. Firebase Auth generates and validates the reset action
code and sends the email; the client only requests the send. Host routing and
shared authentication UI remain outside the feature boundary.
