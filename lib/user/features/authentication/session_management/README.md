# Session Management

`session_management` owns the local authenticated-session state: access-token memory, the active session refresh token, a separate remembered-account refresh token, the logged-in marker, and whether a saved account exists. Active login and token refresh update the active token. Remember Me refreshes update the remembered token. A new sign-in does not replace an existing remembered account; only the explicit Remove saved account operation deletes it. Logout removes the active token while retaining the remembered account. The repository also owns refresh-token exchange and cleanup of the active session. It does not sign in, create an Auth account, create a profile, or upload an avatar.

For upgrades from the previous single-token format, the repository moves the
old token into the remembered-account slot on first access when the saved
Remember Me preference is true. Cache preferences are read and written through
`CacheHelper` directly by the repository; the local data source is only the
secure-storage adapter and does not wrap cache calls or coordinate migration.

## Integration

Register `registerSessionManagementFeatureDependencies(serviceLocator: getIt)` after the host registers `CacheHelper`, `SecureStorageHelper`, and `DioHelper`. It registers the secure-storage adapter, remote refresh adapter, one repository abstraction/implementation, and the session use cases under this package's `domain/use_cases/`: session persistence, status lookup, current and remembered refresh, saved-account activation/removal, invalid-session cleanup, and logout. Supply `localDataSource`, `remoteDataSource`, or `repositoryAbstraction` when the host needs to replace those adapters. A larger feature workflow depends on this repository abstraction directly; one use case never calls another use case. Low-level token reads and the generic refresh exchange stay inside the repository implementation.

Login and Create Account call `persistSession` through this repository only after their own authentication/account-creation steps succeed. Splash and Home Layout read the combined session status through the repository; Remember Me refreshes the saved session through it before loading profile data. The status result contains both `isLoggedIn` and `hasRememberedAccount`, so callers do not read the same preference through separate repository methods.

The host provides the centralized Dio wrapper, Firebase client API key configuration, secure storage, cache, and dependency locator. Refresh uses Firebase Secure Token REST API through the feature remote source. Firebase client REST does not provide a client logout/revocation operation; `logout` clears the local session. Server-side token revocation requires a trusted Admin SDK/backend and is outside this client feature.

`Splash` owns onboarding completion and resolves the route by combining its onboarding repository with this feature's session repository. `Remember Me` and `HomeLayout` own their user-data loading workflows and use this session contract to refresh the remembered account and active session, respectively. `RememberMeCubit` clears the in-memory token values when the user chooses another account. `AppCubit` keeps app-profile cleanup and routing/toast behavior.
