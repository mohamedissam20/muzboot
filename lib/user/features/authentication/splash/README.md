# Splash feature

The public entry point is `feature.dart`. Register the feature with
`registerSplashFeatureDependencies(serviceLocator: getIt)` after the host has
registered `CacheHelper`.

Splash reads the startup preferences and chooses the first feature to show. It
does not refresh tokens or load profile data. When the resolved destination is
Home, the Home Layout feature restores its session. When it is Remember Me,
that feature refreshes the session and loads the profile.

The host router creates `SplashCubit`, calls `gettingData()`, and maps the
typed `SplashDestination` to host routes through `SplashScreen.onNavigate`.
Splash owns its video controller from initialization through disposal with its
Cubit lifecycle. The host must include `assets/videos/splash.mp4` in its asset
bundle, or update `SplashHandler.splashVideoAsset` for its chosen asset.

The current startup adapter reads the existing onboarding-complete preference
as an input to route selection. The OnBoarding feature owns writing that
preference; a later integration can replace this read with an OnBoarding-owned
status contract.

An absent onboarding preference means onboarding is incomplete. An absent
session or Remember Me preference means false. Invalid stored values and local
storage failures use the existing cache failures; no Splash-specific failure
type is introduced.
