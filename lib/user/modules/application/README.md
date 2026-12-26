# Application module

Application owns logout policy, its repository/use case, local session cleanup,
and optional remote revocation. The remote data source returns Dio's raw
`Response`; the Application repository validates its status and composes the
logout domain result after coordinating local cleanup. A failed optional
remote revocation is carried as a warning when local cleanup succeeds, so it
cannot strand the user in Application after the active session has been
removed.

`TokenManagerInterceptor` publishes terminal session or account-access failures
through Core's `SessionExpirationEventChannel`. Its account classifier uses
explicit server error codes on requests authenticated with the stored session;
it does not infer logout from every `403` or `404`. `ApplicationCubit`
subscribes while the Application shell is alive and emits a typed state.
`ApplicationMain` displays the dialog. OK runs logout with remote revocation
disabled, clears the active local session, then resets the router to Remember
Me or Register. Manual Application logout keeps remote revocation enabled.
Logout failures are shown by `ApplicationCubit`, which does not need a
`BuildContext` for the toast.

For ordinary authenticated requests, the server should return explicit terminal
codes such as `AUTH_USER_DELETED`, `AUTH_USER_BANNED`, `AUTH_USER_DISABLED`, or
`SESSION_REVOKED`. Generic resource codes such as `NOT_FOUND` are deliberately
not treated as a deleted signed-in account.

`ApplicationRoutes` owns the Application `ShellRoute` and its nested
`StatefulShellRoute`. The Home Layout is the first branch and its Home route is
the default starting page. The Application shell owns `ApplicationCubit`; the
Home Layout owns its screen-scoped `HomeLayoutCubit`.

The Application `ShellRoute` owns the transition into and out of the module.
Its nested `StatefulShellRoute` stays still, and the initial Home route skips
its own transition so entering Application does not animate twice. Other
Application pages use `RouteAnimationManager` for real route changes. Rebuilding
the shell while child-route extras change does not restart the shell transition.

The first route into Application supplies an `ApplicationEntry` as its
extra. Use `GuestApplicationEntry` for guest mode,
`AuthenticatedApplicationEntry(user: user)` for a signed-in user, or
`SessionRecoveryApplicationEntry` when Splash could not refresh the active
session because of a connection failure or network timeout. The shell creates
one ApplicationCubit from this entry. Subsequent child-route extras do not
replace the shell's entry.

For a signed-in entry, Application loads the user profile before revealing
the home shell. Guest entry skips the profile request. Recovery entry retries
the current session refresh and shows a dedicated loading or failure message.
A successful retry resets navigation to the appropriate profile step or Home
with a signed-in entry. A terminal authentication failure uses the existing
session-expired dialog and local logout. A failed retry allows another attempt
or local logout without remote revocation.

Basic Info and At Least One Location are Application features under
`features/`. Application owns their routes and dependency registration.
Basic Info is required. Location may be skipped, which counts as completion.
Each step receives the authenticated user through its route entry and resets
to the next destination with the updated user.

`UserProfileEntity`, `GenderType`, and `LocationEntity` are shared Core value
types.

The Application profile request invokes the Supabase `user-profile` Edge
Function with the `get_profile` action, the stored user JWT, and the configured
API key. The repository validates the response and maps the profile, locations,
and liked product IDs to `UserProfileEntity`, validating that the profile and
returned authentication user match the active session ID. A failed or invalid
response keeps the loading gate on its error and retry path. Guest entry does not make this
request. The host must configure `SUPABASE_URL` and `API_KEY` and deploy the
Edge Function and migrations described in `supabase/README.md`.
`UserProfileModel` owns the profile JSON parsing and uses
`AuthenticationUserModel` and the shared `LocationModel` for nested data.

Splash handles startup routing and Authentication handles Remember Me. Only a
transient active-session refresh failure is handed to Application for recovery.

```text
application/
  core/
    components/
    controller/
    dependency_injection/
    main/
    routes/
    styles/
  data/
    data_source/
      local/
      remote/
    repository_implementation/
  domain/
    entities/
    repository_abstraction/
    use_cases/
  features/
    basic_info/
    at_least_one_location/
    home_layout/
      controller/
      screen/
      feature_dependency_injection.dart
```

Application-wide components belong in Core when multiple Application features
share them. Styles stay in this module only when Application owns them.
