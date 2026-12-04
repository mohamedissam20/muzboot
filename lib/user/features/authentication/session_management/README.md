# Session Management

`session_management` owns local authenticated-session state: access-token memory, the active session refresh token, a separate remembered-account refresh token, the logged-in marker, and whether a saved account exists. Active login saves the active token. A new sign-in does not replace an existing remembered account; only the explicit Remove saved account operation deletes it. Logout removes the active token while retaining the remembered account. Session token reads, rotation writes, and legacy token migration stay local here. Remote refresh-token exchange belongs to Core `refresh_tokens`. This feature does not sign in, create an Auth account, create a profile, or upload an avatar.

For upgrades from the previous single-token format, the repository moves the
old token into the remembered-account slot on first access when the saved
Remember Me preference is true. The local data source performs both secure
storage and `CacheHelper` I/O; the repository coordinates the migration and
session decisions without calling either helper directly.

## Integration

Register `registerSessionManagementFeatureDependencies(serviceLocator: getIt)` after the host registers `CacheHelper` and `SecureStorageHelper`. It registers the secure-storage adapter, one repository abstraction/implementation, and the session use cases under this package's `domain/use_cases/`: session persistence, status lookup, saved-account activation/removal, invalid-session cleanup, and logout. Supply `localDataSource` or `repositoryAbstraction` when the host needs to replace those adapters. The refresh use cases in Core coordinate this local contract with Core Refresh Tokens' remote exchange.

Login and Create Account call `persistSession` through this repository only after their own authentication/account-creation steps succeed. Splash and Home Layout read the combined session status through the repository. Refresh workflows read and write refresh tokens through this local repository contract; Core Refresh Tokens owns the remote exchange. The status result contains both `isLoggedIn` and `hasRememberedAccount`, so callers do not read the same preference through separate repository methods.

The host provides secure storage, cache, and the dependency locator. Firebase client REST does not provide a client logout/revocation operation; `logout` clears the local session. Server-side token revocation requires a trusted Admin SDK/backend and is outside this client feature.

`Splash` owns onboarding completion and resolves the route by combining its onboarding repository with this feature's session repository. Core Refresh Tokens exchanges the active or remembered token remotely and uses this feature's local contract to persist any rotation. `RememberMeCubit` clears the in-memory token values when the user chooses another account. `AppCubit` keeps app-profile cleanup and routing/toast behavior.
