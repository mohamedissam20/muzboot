# Register feature

The public entry point is `register.dart`. It exports the feature's Data, Domain, and Presentation APIs plus `registerRegisterFeatureDependencies`.

Call `registerRegisterFeatureDependencies(serviceLocator: getIt)` after the app has registered these shared dependencies:

- `DioHelper`
- `GetUserDataRepositoryAbstraction` from Core
- `SessionManagementRepositoryAbstraction` from `authentication/session_management`
- `EmailFormFieldCubit`, `PasswordFormFieldCubit`, and `EmailFormFieldWithVerificationButtonCubit`

Register those form Cubits as factories. Each `RegisterCubit` receives and closes its own instances, so a shared singleton must not be passed to it.

Register `authentication/session_management` before this feature so `SessionManagementRepositoryAbstraction` is available. The email verification, create-account, routing, and shared form fields remain separate integration dependencies. Their APIs and OTP endpoints are not owned by this feature.

## Sign-in workflow and host requirements

Sign-in is complete only after Firebase Auth returns tokens, Firestore returns the user's profile, the favorites request succeeds, and local session persistence succeeds. Every successful account login saves the refresh token regardless of the Remember Me checkbox; the token restores the authenticated account after the process closes. The separate `wasRememberMe` preference records the checkbox choice and controls what happens after logout. Session writes run sequentially: save the refresh token, save `wasRememberMe`, then mark `isLoggedIn` true. A failure stops the sequence and is returned to the caller; because secure storage and preferences do not share a transaction, already completed writes cannot be rolled back atomically.

After logout, `isLoggedIn` is false. If `wasRememberMe` is true, the token remains and the app opens Remember Me. If it is false, the token is removed and the app opens Register. On cold start, an active session refreshes and loads the account before Home; a logged-out Remember Me session refreshes and loads the account before showing Remember Me. Continue as guest only routes to Home; it does not change the session marker, saved refresh token, or Remember Me choice. Logout and the Remember Me account-switch action establish the logged-out marker before Register exposes the guest action. If `wasRememberMe` is true, the saved token and preference remain available after guest browsing; if it is false, the account-switch flow removes the token.

`AppCubit.clearAppData()` clears in-memory profile data. Session Management owns token memory and the persisted `isLoggedIn` and `wasRememberMe` values; logout and account-switch workflows update that session through its repository contract before routing.

A missing profile is treated as an orphaned Auth account by the Core user-data repository: it attempts to delete that user's stored images and then the Auth identity. Network errors and malformed profile responses do not trigger this destructive cleanup. Register calls `GetUserDataRepositoryAbstraction.getUserData` and receives one `UserDataEntity` containing the profile and favorites.

The current client coordinates Firebase Auth, Firestore, Supabase Storage, and device storage. Those writes cannot be one atomic transaction. Supabase Storage must be configured to accept Firebase ID tokens as external JWTs and enforce owner-only access through its policies; otherwise image cleanup must fail safely. A future trusted-server adapter can coordinate profile/media cleanup behind the repository contract without changing this screen workflow. The host remains responsible for registering the appropriate remote adapter and its public project configuration.

The password is sent over HTTPS to Firebase Auth, which owns password verification and storage. Do not hash it in this client before sending it.

## Repository boundary

The feature has one `RegisterRepositoryAbstraction`, one `RegisterRepositoryImplementation`, and one owned use case: `LoginUseCase`. `LoginUseCase` coordinates three steps in order: Firebase sign-in through Register's repository, profile/favorites loading through Core's repository contract, and session persistence through `SessionManagementRepositoryAbstraction`. It returns one `UserDataEntity` only after all three succeed. Session persistence implementation and DI registration stay in `authentication/session_management`. `RegisterRepositoryImplementation` stays a Firebase adapter and does not depend on another repository or use case.

## Data-source layout

The remote data source lives under `data/data_source/remote/` as `RemoteDataSourceAbstraction` and `RemoteDataSourceImplementation`. Register has no local source because its local session writes belong to the shared session feature. Firebase Auth account and Supabase Storage cleanup are owned by the Core `user_data` repository workflow.
