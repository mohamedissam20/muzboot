# Splash

The module follows the same layer layout as Authentication without creating a
one-item `features/` directory:

```text
splash/
  core/dependency_injection/ Splash dependency registration
  core/main/       SplashMain route wrapper
  core/routes/     Splash route factory
  data/            Splash-local data source and repository implementation
  domain/          Startup resolution and repository contract
  presentation/    Splash controller, state, video player, and screen
```

Splash owns startup resolution: onboarding, the logged-in preference, active
session fallback, Remember Me checks, and destination selection.
`GetSplashStartupResolutionUseCase` coordinates the Splash repository with
Core's `RefreshTokenRepositoryAbstraction`. It calls the repository's current
and remembered session methods directly; the Splash Cubit only calls this
startup use case.

When startup finds the user logged out and Remember Me is enabled, Splash
refreshes and stores the rotated remembered token through Core, then opens the
Remembered Account screen with the refreshed session. It does not activate that
session; the user chooses Continue on the Remembered Account screen. The screen
skips a second refresh when it receives that session from Splash. If the screen
is opened through another route, Authentication's remembered-session use case
calls the Core repository method to load the saved session there.

Startup destinations are onboarding, registration, remembered account, Basic
Info, location, or Home. A regular restored session follows the returned
profile flags: Basic Info is required, location is optional and a skip counts
as completion. A restored anonymous session goes directly to Home.

The host registers Core first, then calls
`registerSplashFeatureDependencies`. The host router creates Splash through
`SplashRoutes.route` and supplies an `onNavigate` callback that maps the
Splash-owned destination to application route paths. Splash does not import or
own Authentication routes.
