# Splash Stage 2 test matrix

| Area | Scenario | Coverage |
| --- | --- | --- |
| Local data | Missing onboarding preference defaults to incomplete | Automated fake SharedPreferences test |
| Local data | Valid boolean preference is read | Automated fake SharedPreferences test |
| Local data | Wrong stored type becomes `CacheCorruptedFailure` | Automated fake SharedPreferences test |
| Local data | A thrown storage read is mapped by `CacheHelper` and forwarded | Automated throwing SharedPreferences fake |
| Repository | Local source result is forwarded, including its original failure | Automated fake data source test |
| Resolution | Incomplete onboarding routes to OnBoarding and skips session reads | Automated fake repositories |
| Resolution | Onboarding read failure routes to OnBoarding with warning | Automated fake repositories |
| Resolution | Active session routes to Home and skips Remember Me | Automated fake repositories |
| Resolution | Logged-out user with Remember Me routes to Remember Me | Automated fake repositories |
| Resolution | Logged-out user without Remember Me routes to Register | Automated fake repositories |
| Resolution | Session status failure routes to Register with warning | Automated fake repositories |
| Resolution | Remember Me read failure routes to Register with warning | Automated fake repositories |
| Presentation | Startup resolves once, leaves the preloaded video paused during route resolution, then plays it | Automated Cubit test with a fake plugin platform |
| Presentation | Cubit closed before the startup delay performs no preference reads | Automated Cubit lifecycle test |
| Presentation | Delayed session result after close does not emit navigation | Automated Cubit lifecycle test |
| Presentation and UI | Preloaded video appears paused in the original blue, centered aspect-ratio layout | Automated widget test with a fake plugin platform |
| Presentation and UI | Video initialization failure displays the original Arabic error text | Automated widget test with a fake plugin platform |
| Presentation and UI | Screen handles typed navigation on a narrow viewport under dark theme | Automated widget test at 320×568 logical pixels |
| Dependency injection | Feature registrations resolve using host-provided cache and session services | Automated GetIt test |
| Retry, network, permissions | Splash has no retry action, network request, or permission flow | Not applicable to current Splash workflow |
| Concurrency | Session status and Remember Me reads are dependent and run sequentially | Automated call-count and short-circuit assertions |
| Real provider/device | Live storage/provider behavior and physical-device playback | Not run in Stage 2 |
