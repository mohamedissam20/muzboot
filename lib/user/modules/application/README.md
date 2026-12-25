# Application module

Application owns logout policy, its repository/use case, local session cleanup,
and optional remote revocation. The remote data source returns Dio's raw
`Response`; the Application repository validates its status and composes the
logout domain result after coordinating local cleanup. A failed optional
remote revocation is carried as a warning when local cleanup succeeds, so it
cannot strand the user in Application after the active session has been
removed.

`TokenManagerInterceptor` publishes a terminal session-expired failure through
Core's `SessionExpirationEventChannel`. `ApplicationCubit` subscribes while the
Application shell is alive and emits a typed state. `ApplicationMain` displays
the dialog. OK runs logout with remote revocation disabled, clears the active
local session, then resets the router to Remember Me or Register. Manual
Application logout keeps remote revocation enabled. Logout failures are shown
by `ApplicationCubit`, which does not need a `BuildContext` for the toast.

`ApplicationRoutes` owns the Application `ShellRoute` and its nested
`StatefulShellRoute`. The Home Layout is the first branch and its Home route is
the default starting page. The Application shell owns `ApplicationCubit`; the
Home Layout owns its screen-scoped `HomeLayoutCubit`.

The first route into Application passes either an authenticated
`AuthenticationUserEntity` or the guest marker. Application routes normalize
that one-time navigation payload into immutable `ApplicationRouteParameters`
and inject the authentication identity into `ApplicationCubit`. The Cubit
loads `UserProfileEntity` before `ApplicationMain` reveals its child routes.
The guest marker skips this request, so a null profile means guest only after
the loading gate has completed. Application child routes can then use their
own `extra` values without replacing the session identity held by the Cubit.
`UserProfileEntity`, `GenderType`, and `LocationEntity` are shared Core value
types.

The Application profile request is wired through its remote data source,
repository, and `GetApplicationUserProfileUseCase`. Its endpoint is currently
empty, and the response-to-`UserProfileEntity` mapping is pending the endpoint
and response contract. Until those are supplied, authenticated Application
entry shows the explicit configuration failure and retry action instead of
opening the app with incomplete profile data. Guest entry does not make this
request.

Splash and Authentication continue to handle their own startup and Remember Me
refresh failures; they do not use this dialog flow.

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
    home_layout/
      controller/
      screen/
      feature_dependency_injection.dart
```

Application-wide components belong in Core when multiple Application features
share them. Styles stay in this module only when Application owns them.
