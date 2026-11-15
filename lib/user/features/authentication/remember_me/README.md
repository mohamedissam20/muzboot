# Remember Me feature

`feature.dart` is the public entry point. Register the owning session and user
data capabilities first, then call
`registerRememberMeFeatureDependencies(serviceLocator: getIt)`. Register
Session Management first so its canonical use cases are available. This
feature also requires `GetUserDataRepositoryAbstraction`; it does not own
session storage or network adapters and therefore has no Data layer of its own.

The feature's `domain/entities/` barrel re-exports the account data entity from
Core user data and the session result entities from session management. Those
features remain the canonical owners, so Remember Me does not duplicate their
entity classes or add a wrapper around `UserDataEntity`.

The host router creates `RememberMeCubit`, calls `getUserData(userData: null)`
when it should refresh the saved account, and presents `RememberMeScreen`. A
preloaded `UserDataEntity` can be passed to the Cubit to avoid another refresh.
The host keeps ownership of route paths, `AppCubit` profile cleanup, toast
presentation, and the shared authentication design system used by the screen.

Loading a saved account calls `refreshRememberedSession` on
`SessionManagementRepositoryAbstraction`, then loads the account profile and
favorites. Those operations are sequential: profile loading depends on the
refreshed access token and user ID. A successful load only prepares the account
summary; pressing Continue calls `ActivateSavedAccountUseCase`, then the host
routes to Home. Use another account only clears `AppConstants` token memory in
`RememberMeCubit`; it leaves the remembered token untouched. Remove saved
account calls `RemoveSavedAccountUseCase`, the user action that deletes the
remembered token. Session action use cases and their dependency registrations
belong to the Session Management package; the Remember Me workflow depends on
the owning repository abstraction directly.

The Core user-data repository treats a missing profile as an orphaned account:
it tries to delete that account's stored images and Firebase Auth identity
before returning `NotFoundFailure`. Network failures and malformed profile data
do not trigger that cleanup. These are separate provider requests and can fail
partway; client code cannot make them atomic. The host must enforce Firebase
Security Rules and owner-scoped Storage policies. Coordinated, atomic cleanup
requires a trusted server.

Missing or invalid credentials and an unavailable profile use the existing
authentication, cache, and network failures. Invalid-session cleanup clears the
active session token and logged-in marker but retains a remembered token, so the
user can retry, switch accounts, or explicitly remove it. These local storage
writes cannot be one atomic transaction; if one fails, the feature keeps the
returned cleanup failure visible and reports whether routing to sign-in is
safe. No new failure hierarchy or provider-specific code is owned by this
feature.
