# Splash feature

The public entry point is `feature.dart`. Register the feature with
`registerSplashFeatureDependencies(serviceLocator: getIt)` after the host has
registered `CacheHelper` and Session Management dependencies. Its resolution
use case composes `SessionManagementRepositoryAbstraction` directly with the
Splash preference repository.

After dependency registration, the host calls
`initializeSplashVideoPlayer(serviceLocator: getIt)` and awaits it before
`runApp`. This loads the first video frame before Flutter draws the Splash
screen, so the paused video remains visible while Splash resolves its route.
The feature keeps the registered `SplashVideoPlayer` for the app lifetime; the
app root calls `disposeSplashVideoPlayer(serviceLocator: getIt)` when it is
removed.

Splash reads the startup preferences and chooses the first feature to show. It
does not refresh tokens or load profile data. When the resolved destination is
Home, the Home Layout feature restores its session. When it is Remember Me,
that feature refreshes the session and loads the profile.

The host router creates `SplashCubit`, calls `gettingData()`, and maps the
typed `SplashDestination` to host routes through `SplashScreen.onNavigate`.
The host must include `assets/videos/splash.mp4` in its asset bundle, or update
`SplashVideoPlayer.splashVideoAsset` for its chosen asset.

The current startup adapter reads the existing onboarding-complete preference
as an input to route selection. The OnBoarding feature owns writing that
preference; a later integration can replace this read with an OnBoarding-owned
status contract.

An absent onboarding preference means onboarding is incomplete. An absent
session or Remember Me preference means false. Invalid stored values and local
storage failures use the existing cache failures; no Splash-specific failure
type is introduced.
