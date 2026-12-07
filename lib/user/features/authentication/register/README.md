# Register feature

The public entry point is `register.dart`. It exports the feature's Data, Domain, and Presentation APIs plus `registerRegisterFeatureDependencies`.

Call `registerRegisterFeatureDependencies(serviceLocator: getIt)` after the app has registered these shared dependencies:

- `DioHelper`
- `GetUserDataRepositoryAbstraction` from Core
- `SessionManagementRepositoryAbstraction` from `authentication/session_management`
- `EmailFormFieldCubit`, `UniqueEmailFormFieldWithVerificationButtonCubit`, and three `PasswordFormFieldCubit` instances for sign-in, sign-up, and confirm-password fields
- `UniquePhoneFormFieldCubit` from Core for the phone entry route

Register those form Cubits as factories. Each `RegisterCubit` receives and closes its own instances, so a shared singleton must not be passed to it. Login, sign-up, and confirm-password fields use separate password Cubits because both views stay mounted in the authentication screen; the confirmation field compares against the sign-up password controller.

The registration screen uses email and password for Sign in, and email, password, and confirm password for Create account. Sign in also offers a separate phone entry page; sign-up offers Phone, Apple, and Google alternatives, plus Continue as a guest. The phone entry page validates and closes with a complete international phone number as its route result. Sending or verifying an OTP and completing phone authentication are not connected by this presentation-only setup.

Register `authentication/session_management` before this feature so `SessionManagementRepositoryAbstraction` is available. The email verification, create-account, routing, and shared form fields remain separate integration dependencies. Their APIs and OTP endpoints are not owned by this feature.

## Sign-in workflow and host requirements

Sign-in is complete only after Firebase Auth returns tokens, Firestore returns the user's profile, the favorites request succeeds, and local session persistence succeeds. Session Management stores the active session's refresh token separately from the remembered account's refresh token. A successful login always writes the active token. When Remember Me is selected and no account is already saved, it also saves this account as the remembered account. An existing remembered account is preserved until the user removes it explicitly; a second login cannot replace it. The `wasRememberMe` preference indicates that a remembered account exists. Session writes run sequentially, and a failure is returned to the caller; secure storage and preferences do not share a transaction, so earlier successful writes cannot be rolled back atomically.

After logout, `isLoggedIn` is false and the active session token is removed. The remembered account token is retained and the app opens Remember Me when one exists; it is removed only by the explicit Remove saved account action. On cold start, an active session refreshes from its active token before Home; a logged-out Remember Me session refreshes from the remembered token before showing Remember Me. Continue as guest only routes to Home. Use another account clears the in-memory tokens in `RememberMeCubit`; it does not modify the remembered token or session preferences. If another person signs in on the device, their active token is stored separately, so their logout does not replace the remembered account.

`AppCubit.clearAppData()` clears in-memory profile data. Session Management owns the active and remembered refresh-token stores, the in-memory access token, plus the persisted `isLoggedIn` and `wasRememberMe` values. Remember Me's account-switch action clears the Authentication session store's access token before routing.

A missing profile is treated as an orphaned Auth account by the Core user-data repository: it attempts to delete that user's stored images and then the Auth identity. Network errors and malformed profile responses do not trigger this destructive cleanup. Register calls `GetUserDataRepositoryAbstraction.getUserData` and receives one `UserDataEntity` containing the profile and favorites.

The current client coordinates Firebase Auth, Firestore, Supabase Storage, and device storage. Those writes cannot be one atomic transaction. Supabase Storage must be configured to accept Firebase ID tokens as external JWTs and enforce owner-only access through its policies; otherwise image cleanup must fail safely. A future trusted-server adapter can coordinate profile/media cleanup behind the repository contract without changing this screen workflow. The host remains responsible for registering the appropriate remote adapter and its public project configuration.

The password is sent over HTTPS to Firebase Auth, which owns password verification and storage. Do not hash it in this client before sending it.

## Repository boundary

The feature has one `RegisterRepositoryAbstraction`, one `RegisterRepositoryImplementation`, and one owned use case: `LoginUseCase`. `LoginUseCase` coordinates three steps in order: Firebase sign-in through Register's repository, profile/favorites loading through Core's repository contract, and session persistence through `SessionManagementRepositoryAbstraction`. It returns one `UserDataEntity` only after all three succeed. Session persistence implementation and DI registration stay in the Session Management package. `RegisterRepositoryImplementation` stays a Firebase adapter and does not depend on another repository or use case.

## Data-source layout

The remote data source lives under `data/data_source/remote/` as `RemoteDataSourceAbstraction` and `RemoteDataSourceImplementation`. Register has no local source because its local session writes belong to the shared session feature. Firebase Auth account and Supabase Storage cleanup are owned by the Core `user_data` repository workflow.
