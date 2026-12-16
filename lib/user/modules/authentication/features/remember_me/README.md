# Remember Me presentation

This screen is part of the Authentication presentation package. It uses the
Authentication feature's `RefreshRememberedSessionUseCase`,
`ActivateSavedAccountUseCase`, and `RemoveSavedAccountUseCase`.

Opening the screen refreshes the saved session and shows the Authentication
identity's email or phone. It does not activate the account until Continue is
selected. Switching to another account preserves the saved refresh token;
removing the saved account deletes it and then attempts active-session cleanup.
If that cleanup fails after the saved account was removed, the screen returns
to sign-in without showing a warning; a failure to remove the saved account is
still reported.

After activation, the screen checks the returned remote-preference flags and
resets to the app-owned Basic Info screen, the app-owned location screen, or the
temporary Authentication test-result screen. It passes the returned
`AuthenticationUserEntity` as the route extra. Replace the temporary result
destination when the application destination is integrated; the onboarding
screens remain outside this module.
