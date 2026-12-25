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
```

Application-wide components belong in Core when multiple Application features
share them. Styles stay in this module only when Application owns them.
