# Session Management

`session_management` owns the local authenticated-session state: access-token memory, the active session refresh token, a separate remembered-account refresh token, the logged-in marker, and whether a saved account exists. Active login and token refresh update the active token. Remember Me refreshes update the remembered token. A new sign-in does not replace an existing remembered account; only the explicit Remove saved account operation deletes it. Logout removes the active token while retaining the remembered account. The repository also owns refresh-token exchange and cleanup of the active session. It does not sign in, create an Auth account, create a profile, or upload an avatar.

For upgrades from the previous single-token format, the repository moves the
old token into the remembered-account slot on first access when the saved
Remember Me preference is true. The local data source only reads and writes the
two secure-storage keys; it does not coordinate the migration.

## Integration

Register `registerSessionManagementFeatureDependencies(serviceLocator: getIt)` after the host registers `CacheHelper`, `SecureStorageHelper`, and `DioHelper`. The feature registers one local source, one remote source, one repository abstraction/implementation, and its session use cases. Supply `localDataSource`, `remoteDataSource`, or `repositoryAbstraction` when the host needs to replace those adapters. Consumers that compose session work into a larger workflow call `SessionManagementRepositoryAbstraction` from their own use case. Login and Create Account keep their authentication/account creation operations and call `persistSession` only after those operations succeed.

The host provides the centralized Dio wrapper, Firebase client API key configuration, secure storage, cache, and dependency locator. Refresh uses Firebase Secure Token REST API through the feature remote source. Firebase client REST does not provide a client logout/revocation operation; `logout` clears the local session. Server-side token revocation requires a trusted Admin SDK/backend and is outside this client feature.

`Splash` owns onboarding completion and resolves the route by combining its onboarding repository with this feature's session repository. `Remember Me` and `HomeLayout` own their user-data loading workflows and use this session contract to refresh the remembered account and active session, respectively. `RememberMeCubit` clears the in-memory token values when the user chooses another account. `AppCubit` keeps app-profile cleanup and routing/toast behavior.
