# Basic Info feature

This feature owns the required post-authentication basic-information step.
Presentation validates first name, last name, age, and gender, then calls the
feature's `SaveBasicInfoUseCase`. Its repository sends the write through the
host's `DioHelper` and validates the response. Core's `entities_and_models`
owns the shared `GenderType`, `LocationEntity`, and `UserProfileEntity` value
types used across profile and Application flows.

Register it with `registerBasicInfoFeatureDependencies` after the host registers
`DioHelper`. The host supplies the authenticated user to the route's Cubit and
keeps ownership of route transitions. The remote save uses the existing
`user-profile` Edge Function; no endpoint or server-side behavior is configured
inside this feature.
