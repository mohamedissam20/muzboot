# Register feature

The public entry point is `register.dart`. It exports the feature's Data, Domain, and Presentation APIs plus `registerRegisterFeatureDependencies`.

Call `registerRegisterFeatureDependencies(serviceLocator: getIt)` after the app has registered these shared dependencies:

- `DioHelper`
- `CacheHelper` and `SecureStorageHelper`
- `GetUserDataUseCase`
- `EmailFormFieldCubit`, `PasswordFormFieldCubit`, and `EmailFormFieldWithVerificationButtonCubit`

Register those form Cubits as factories. Each `RegisterCubit` receives and closes its own instances, so a shared singleton must not be passed to it.

The email verification, create-account, routing, shared form fields, and app session services remain separate integration dependencies. Their APIs and OTP endpoints are not owned by this feature.

## Sign-in workflow and host requirements

Sign-in is complete only after Firebase Auth returns tokens, Firestore returns the user's profile, the favorites request succeeds, and local session persistence succeeds. Every successful account login saves the refresh token regardless of the Remember Me checkbox; the token restores the authenticated account after the process closes. The separate `wasRememberMe` preference records the checkbox choice and controls what happens after logout. Session writes run sequentially: save the refresh token, save `wasRememberMe`, then mark `isLoggedIn` true. A failure stops the sequence and is returned to the caller; because secure storage and preferences do not share a transaction, already completed writes cannot be rolled back atomically.

After logout, `isLoggedIn` is false. If `wasRememberMe` is true, the token remains and the app opens Remember Me. If it is false, the token is removed and the app opens Register. On cold start, an active session refreshes and loads the account before Home; a logged-out Remember Me session refreshes and loads the account before showing Remember Me. Continue as guest only routes to Home; it does not change the session marker, saved refresh token, or Remember Me choice. Logout and the Remind Me account-switch action establish the logged-out marker before Register exposes the guest action. If `wasRememberMe` is true, the saved token and preference remain available after guest browsing; if it is false, the account-switch flow removes the token.

`AppCubit.clearAppData()` clears in-memory account data and tokens; it does not persist `isLoggedIn` or `wasRememberMe`. The logout and account-switch flows write those persistent values separately before routing.

A missing profile is treated as an orphaned Auth account by the shared `GetUserDataUseCase`: its repository attempts to delete that user's stored images and then the Auth identity. Network errors and malformed profile responses do not trigger this destructive cleanup. Register calls the combined use case once and receives one `UserDataEntity` containing the profile and favorites.

The current client coordinates Firebase Auth, Firestore, Supabase Storage, and device storage. Those writes cannot be one atomic transaction. Supabase Storage must be configured to accept Firebase ID tokens as external JWTs and enforce owner-only access through its policies; otherwise image cleanup must fail safely. A future trusted-server adapter can coordinate profile/media cleanup behind the repository contract without changing this screen workflow. The host remains responsible for registering the appropriate remote adapter and its public project configuration.

The password is sent over HTTPS to Firebase Auth, which owns password verification and storage. Do not hash it in this client before sending it.

## Repository boundary

The feature has one `RegisterRepositoryAbstraction` and one `RegisterRepositoryImplementation`. The contract groups sign-in and Remember Me persistence. The implementation receives the feature's separate remote and local data-source abstractions: the remote source handles sign-in, while the local source handles device persistence. The shared `user_data` repository owns profile loading, favorites, and orphaned-account recovery as one current-user workflow. Register depends on its `GetUserDataUseCase` at the integration seam.

## Data-source layout

Remote data sources live under `data/data_source/remote/` as `RemoteDataSourceAbstraction` and `RemoteDataSourceImplementation`; local data sources live under `data/data_source/local/` as `LocalDataSourceAbstraction` and `LocalDataSourceImplementation`. Their files use the same generic names and each abstraction sits beside its implementation. Related operations are grouped as methods on the corresponding source. This feature currently uses its remote source for sign-in and its local source for Remember Me persistence. Firebase Auth account and Supabase Storage cleanup are owned by the shared `user_data` remote source and repository workflow.
