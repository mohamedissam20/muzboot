# Register feature

The public entry point is `register.dart`. It exports the feature's Data, Domain, and Presentation APIs plus `registerRegisterFeatureDependencies`.

Call `registerRegisterFeatureDependencies(serviceLocator: getIt)` after the app has registered these shared dependencies:

- `DioHelper`
- `CacheHelper` and `SecureStorageHelper`
- `AppCubit`
- `GetUserUseCase` and `GetLikesUseCase`
- `EmailFormFieldCubit`, `PasswordFormFieldCubit`, and `EmailFormFieldWithVerificationButtonCubit`

The email verification, create-account, routing, shared form fields, and app session services remain separate integration dependencies. Their APIs and OTP endpoints are not owned by this feature.
