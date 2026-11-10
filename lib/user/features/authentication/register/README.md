# Register feature

The public entry point is `register.dart`. It exports the feature's Data, Domain, and Presentation APIs plus `registerRegisterFeatureDependencies`.

Call `registerRegisterFeatureDependencies(serviceLocator: getIt)` after the app has registered these shared dependencies:

- `DioHelper`
- `CacheHelper` and `SecureStorageHelper`
- `AppCubit`
- `GetUserUseCase` and `GetLikesUseCase`
- `EmailFormFieldCubit`, `PasswordFormFieldCubit`, and `EmailFormFieldWithVerificationButtonCubit`

The email verification, create-account, routing, shared form fields, and app session services remain separate integration dependencies. Their APIs and OTP endpoints are not owned by this feature.

## Data-source layout

Remote data sources live under `data/data_source/remote/` as `RemoteDataSourceAbstraction` and `RemoteDataSourceImplementation`; local data sources live under `data/data_source/local/` as `LocalDataSourceAbstraction` and `LocalDataSourceImplementation`. Their files use the same generic names and each abstraction sits beside its implementation. Related operations are grouped as methods on the corresponding source. This feature currently uses its remote source for sign-in and auth-account/storage operations, and its local source for Remember Me persistence.
