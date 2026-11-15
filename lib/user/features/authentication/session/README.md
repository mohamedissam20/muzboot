# Authentication session feature

This shared feature owns local persistence for the authenticated session and the Remember Me preference. It exposes `SessionRepositoryAbstraction` for workflows that compose session persistence as one step, and `PersistRememberMePreferenceUseCase` for workflows that use the persistence operation directly.

Use the public entry point `feature.dart`. Register `registerSessionFeatureDependencies(serviceLocator: getIt)` after the host registers `CacheHelper` and `SecureStorageHelper`. It registers the local data source, one `SessionRepositoryAbstraction` implementation, and the use case. The feature has no UI or routing responsibility.

The repository writes the refresh token first, then the Remember Me choice, then `isLoggedIn: true`. It stops at the first returned or thrown failure and preserves the original failure. Secure storage and shared preferences do not provide one joint transaction, so earlier writes can remain if a later write fails. The calling workflow must report the failure and avoid reporting successful login or account creation.

Register's `LoginUseCase` and Create Account's `CreateAccountUseCase` call `SessionRepositoryAbstraction.persistPreference` as one step in their larger workflows. Data code does not call a use case or reach into this feature's local data source. The standalone `PersistRememberMePreferenceUseCase` remains owned and exported by the session feature for callers that need that complete operation by itself; it accepts an optional access token and lets the repository update in-memory access and refresh tokens only after all persistent writes succeed.
