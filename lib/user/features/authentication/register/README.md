# Register feature

The public entry point is `register.dart`. It exports the feature's Data, Domain, and Presentation APIs plus `registerRegisterFeatureDependencies`.

Call `registerRegisterFeatureDependencies(serviceLocator: getIt)` after the app has registered these shared dependencies:

- `DioHelper`
- `CacheHelper` and `SecureStorageHelper`
- `AppCubit`
- `GetUserUseCase` and `GetLikesUseCase`
- `EmailFormFieldCubit`, `PasswordFormFieldCubit`, and `EmailFormFieldWithVerificationButtonCubit`

Register those form Cubits as factories. Each `RegisterCubit` receives and closes its own instances, so a shared singleton must not be passed to it.

The email verification, create-account, routing, shared form fields, and app session services remain separate integration dependencies. Their APIs and OTP endpoints are not owned by this feature.

## Sign-in workflow and host requirements

Sign-in is complete only after Firebase Auth returns tokens, Firestore returns the user's profile, the favorites request succeeds, and the selected remember-me preference is safely persisted. A missing profile is treated as an orphaned Auth account: the feature attempts to delete that user's stored images and then the Auth identity. Network errors and malformed profile responses do not trigger this destructive cleanup.

The current client coordinates Firebase Auth, Firestore, Supabase Storage, and device storage. Those writes cannot be one atomic transaction. Supabase Storage must be configured to accept Firebase ID tokens as external JWTs and enforce owner-only access through its policies; otherwise image cleanup must fail safely. A future trusted-server adapter can coordinate profile/media cleanup behind the repository contract without changing this screen workflow. The host remains responsible for registering the appropriate remote adapter and its public project configuration.

The password is sent over HTTPS to Firebase Auth, which owns password verification and storage. Do not hash it in this client before sending it.

## Data-source layout

Remote data sources live under `data/data_source/remote/` as `RemoteDataSourceAbstraction` and `RemoteDataSourceImplementation`; local data sources live under `data/data_source/local/` as `LocalDataSourceAbstraction` and `LocalDataSourceImplementation`. Their files use the same generic names and each abstraction sits beside its implementation. Related operations are grouped as methods on the corresponding source. This feature currently uses its remote source for sign-in and auth-account/storage operations, and its local source for Remember Me persistence.
