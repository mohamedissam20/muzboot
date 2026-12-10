# Legacy Splash reference

This standalone feature is retained as a reference to the previous Splash
implementation. The app no longer registers or routes through this feature.

The active screen, Cubit, and paused video startup now live under
`authentication/presentation/splash/`. That implementation uses the shared
Authentication startup use case and keeps this screen's appearance and route
transition behavior. The Home route still has a TODO because its current
bootstrap accepts the legacy `UserDataEntity`, while Authentication now
provides `AuthenticationUserEntity`.
