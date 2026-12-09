# Remember Me presentation

This screen is part of the Authentication presentation package. It uses the
Authentication feature's `RefreshRememberedSessionUseCase`,
`ActivateSavedAccountUseCase`, and `RemoveSavedAccountUseCase`.

Opening the screen refreshes the saved session and shows the Authentication
identity's email or phone. It does not load a Firebase or Firestore profile and
does not activate the account until Continue is selected. Switching to another
account leaves the remembered refresh token in place; removing the saved
account explicitly deletes it.

Home still accepts the older `UserDataEntity` entry contract. Its integration
with `AuthenticationUserEntity` is marked as a TODO in the screen listener so a
Supabase session is not sent into the older Firebase-backed profile flow.
