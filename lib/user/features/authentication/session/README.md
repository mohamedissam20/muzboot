# Authentication session feature

This shared feature owns local persistence for the authenticated session and the Remember Me preference. Its public operation is `PersistRememberMePreferenceUseCase`; Register and Create Account can use the same implementation without either feature owning another feature's storage code.

Use the public entry point `feature.dart`. Register `registerSessionFeatureDependencies(serviceLocator: getIt)` after the host registers `CacheHelper` and `SecureStorageHelper`. It registers the local data source, one `SessionRepositoryAbstraction` implementation, and the use case. The feature has no UI or routing responsibility.

The repository writes the refresh token first, then the Remember Me choice, then `isLoggedIn: true`. It stops at the first returned or thrown failure and preserves the original failure. Secure storage and shared preferences do not provide one joint transaction, so earlier writes can remain if a later write fails. The calling workflow must report the failure and avoid reporting successful login or account creation.

Register's `LoginUseCase` and Create Account's presentation workflow both call `PersistRememberMePreferenceUseCase`. Data code does not call a use case or reach into this feature's local data source. The use case accepts an optional access token; when a login or account-creation workflow provides it, the repository updates the in-memory access and refresh tokens only after all persistent writes succeed.
