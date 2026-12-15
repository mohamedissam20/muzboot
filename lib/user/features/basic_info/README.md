# Basic Info feature

This feature owns the required post-authentication basic-information step.
Presentation validates first name, last name, age, and gender, then calls the
feature's `SaveBasicInfoUseCase`. Its repository sends the write through the
host's `DioHelper` and validates the response. Shared `GenderType` and aggregate
profile data remain owned by Core's `user_profile` capability.

Register it with `registerBasicInfoFeatureDependencies` after the host registers
`DioHelper`. The host supplies the authenticated user to the route's Cubit and
keeps ownership of route transitions. The remote save uses the existing
`user-profile` Edge Function; no endpoint or server-side behavior is configured
inside this feature.
