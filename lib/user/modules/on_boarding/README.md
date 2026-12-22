# OnBoarding module

This standalone module owns the welcome carousel, its local completion flag,
and its route. It has one screen, so its Data, Domain, and Presentation layers
are directly under the module rather than nested beneath a `features/` folder.

```text
on_boarding/
  core/
    dependency_injection/
    main/
    routes/
  data/
  domain/
  presentation/
```

The final page persists completion through the module repository and use case.
On failure it stays on the final page and reports the failure. On success the
screen calls the host-provided navigation callback; the module does not import
or depend on Authentication routes. The host maps that callback to Register
and owns the route-transition flag for that navigation.

Register the module with `registerOnBoardingFeatureDependencies` after the
shared `CacheHelper` is available. Add `OnBoardingRoutes.route` to the host
router and provide its Register navigation callback. The module owns
`OnBoardingRoutePaths` and applies the shared route transition page.
