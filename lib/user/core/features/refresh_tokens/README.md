# Refresh Tokens

`refresh_tokens` owns the remote refresh-token exchange and response mapping.
Its `RefreshCurrentSessionUseCase` and `RefreshRememberedSessionUseCase`
coordinate that exchange with the local token operations owned by
Authentication Session Management. The remote feature itself reads or writes no
local storage.

## Integration

Register `registerRefreshTokensFeatureDependencies(serviceLocator: getIt)`
after `registerSessionManagementFeatureDependencies` and after the host
registers `DioHelper`. The host provides the Firebase client API key
configuration. This feature uses Firebase Secure Token REST API through its
remote data source and returns the existing shared `Failure` types. It does not
own token storage, login, logout, session status, saved-account activation, or
removal; those operations remain with Authentication Session Management.

The host interceptor uses `RefreshCurrentSessionUseCase` to renew an expired
active access token. Remember Me and Home Layout use the matching current or
remembered refresh use case before loading account data.
