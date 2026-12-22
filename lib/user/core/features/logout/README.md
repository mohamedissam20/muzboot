# Logout

This Core feature owns logout policy, active-session cleanup, optional remote
session revocation, the repository contract, and `LogoutUseCase`. It uses the
shared Cache and Secure Storage helpers and sends the provider request through
the shared `DioHelper`.

When `revokeRemoteSession` is false, the feature clears only the active local
session. The Token Manager uses this mode after a terminal refresh failure:
the refresh feature has already rejected the stored session, so logout must
clear local state without starting another authenticated request. Normal
logout keeps the prior policy: revoke the remote session only when the active
refresh token is not the token retained for Remember Me.

The host registers the shared helpers and `DioHelper`, then calls
`registerLogoutFeatureDependencies`. At this stage `TokenManagerInterceptor`
is the only consumer of `LogoutUseCase`. The future Application module can
coordinate user-initiated logout through `LogoutRepositoryAbstraction` and
choose its destination from `LogoutResultEntity.wasRememberMe`.
