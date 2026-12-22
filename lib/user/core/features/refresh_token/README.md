# Refresh Token

This Core feature owns the reusable current-session and remembered-session
refresh operations, their remote refresh request, token rotation, and session
token persistence. Splash and Authentication consume the repository methods
from their own workflow use cases. `RefreshCurrentSessionUseCase` remains for
the Dio interceptor, which needs a standalone operation. Splash owns startup
resolution and its destination choices.

The remote data source owns the provider-specific refresh endpoint and response
failure classification. It sends the request through the shared `DioHelper`.
The repository implementation owns both refresh workflows, including active
token rotation and cleanup when a saved session is no longer usable. The Core
feature does not decide startup destinations.

`SessionEntity`, `SessionModel`, and the user entity/model live in
`core/entities_and_models` because authentication and refresh both consume
them. Refresh-specific failures and response mapping stay inside this feature.
Logout and remote session revocation belong to the separate
`core/features/logout` feature.

The host registers the shared cache, secure-storage, and Dio helpers, then
calls `registerRefreshTokenFeatureDependencies` before registering Authentication
and Splash. That function registers the remote and local data sources, the
repository, and `RefreshCurrentSessionUseCase`.
