# Session Management

`session_management` owns the local authenticated-session state: access and refresh token memory, secure refresh-token persistence, the logged-in marker, and the Remember Me preference. Its repository also owns refresh-token exchange and the state changes for logout, saved-account selection/removal, and invalid-session cleanup. It does not sign in, create an Auth account, create a profile, or upload an avatar.

## Integration

Register `registerSessionManagementFeatureDependencies(serviceLocator: getIt)` after the host registers `CacheHelper`, `SecureStorageHelper`, and `DioHelper`. The feature registers one local source, one remote source, one repository abstraction/implementation, and its session use cases. Supply `localDataSource`, `remoteDataSource`, or `repositoryAbstraction` when the host needs to replace those adapters. Consumers that compose session work into a larger workflow call `SessionManagementRepositoryAbstraction` from their own use case. Login and Create Account keep their authentication/account creation operations and call `persistSession` only after those operations succeed.

The host provides the centralized Dio wrapper, Firebase client API key configuration, secure storage, cache, and dependency locator. Refresh uses Firebase Secure Token REST API through the feature remote source. Firebase client REST does not provide a client logout/revocation operation; `logout` clears the local session. Server-side token revocation requires a trusted Admin SDK/backend and is outside this client feature.

`Splash` owns onboarding completion and resolves the route by combining its onboarding repository with this feature's session repository. `Remember Me` and `HomeLayout` own their user-data loading workflows and use this session contract for refresh and saved-session state. `AppCubit` keeps app-profile cleanup and routing/toast behavior while this feature handles session storage and token memory.
