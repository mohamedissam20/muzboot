# Application module

The module scaffold contains the shared controller, Data source seams, a
repository seam, module routing, and module dependency registration. Its Data
sources and repository have no operations yet. Feature code will be added in a
separate task under `features/`.

`ApplicationCubit.logout()` runs the shared Core logout use case. It prevents
duplicate submissions, cancels an in-flight request when the Cubit is closed,
and emits a typed success or failure state. `ApplicationMain` displays logout
failures and resets the router to Remember Me when that preference was active,
or Register otherwise. Successful logout also enables the existing logout
route transition before the reset.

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
    repository_abstraction/
  features/
```

Application-wide components belong in Core when multiple Application features
share them. Styles stay in this module only when Application owns them.
