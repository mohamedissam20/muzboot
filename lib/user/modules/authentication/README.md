# Authentication module

This module owns the shared authentication Data and Domain layers and the
presentation flows for Splash, Register, Remember Me, Forget Password, Reset
Password, and Verify OTP. Phone verification remains in its separate existing
feature package.

## Structure

```text
authentication/
  core/
    main/                       AuthenticationMain route wrapper
    routes/                     Authentication ShellRoute and child routes
    components/                 Authentication module component API
    dependency_injection/       Module dependency composition
    styles/                     Module-only style resources when needed
    themes/                     Module-only theme resources when needed
  data/
    data_source/local/          Shared local authentication I/O
    data_source/remote/         Shared remote authentication I/O
    models/                     Authentication DTOs
    repository_implementation/  Shared repository implementation
    data.dart
  domain/
    entities/                   Shared authentication entities
    repository_abstraction/     Shared authentication contract
    use_cases/                  Authentication operations
    domain.dart
  controller/                   Shell-scoped AuthenticationCubit and states
  failures/                      Authentication and authorization failures and mapping
  features/<flow>/              Flow controllers, screens, and widgets
  presentation.dart
  authentication.dart
```

Each flow owns its controller, screen, and screen widgets. The module Data and
Domain layers hold the shared authentication repositories and use cases.
Authentication-only bootstrap, routes, component APIs, and dependency setup live
under `core/`. Authentication and authorization failures, including response
code mapping for authentication requests, live under `failures/`; the shared
Core network layer only classifies generic transport and HTTP failures.
Authentication uses the active app theme instead of copying app-wide theme
tokens. Shared visual components used by `VerificationScreenBody` remain in
`lib/user/core/components/` because that body is also used by phone verification.
`AuthenticationCubit` is created by the ShellRoute's `BlocProvider`, so leaving
the authentication route shell closes it. The app's `StatefulShellRoute` stays
in the application router and continues to manage its tabs.

## Registration and integration

The host registers shared Core dependencies such as `CacheHelper`,
`SecureStorageHelper`, and `DioHelper`, then calls
`registerAuthenticationFeatureDependencies` from its dependency container.
The module function registers Authentication data sources, repository,
use cases, flow Cubits, and the shell Cubit. The app router imports
`core/routes/authentication_routes.dart` and adds
`AuthenticationRoutes.shell(serviceLocator: serviceLocator)` while keeping
onboarding and application routes at their existing owners. Routes receive the
host's `GetIt` instance; the module does not import the app's dependency
container. The host imports the public `authentication.dart` entry point for
module registration; its implementation lives under `core/dependency_injection/`.

The `data.dart`, `domain.dart`, and `presentation.dart` barrels expose their
layer APIs. `authentication.dart` is the public module entry point for those
barrels, its DI registration, Core APIs, and feature presentations.

## Host adaptation for another app

The module's route factory accepts the host `GetIt`, but the current screens
still import this project's Core failure types, cache/secure-storage/Dio
services, form fields, toast and layout components, route paths/transitions,
and navigation flags. Splash also expects the app's video asset. A consuming
app must provide compatible Core APIs and assets or adapt those imports and
navigation seams before using the module. Stage 2 verifies integration in this
shopping app; it does not certify a drop-in standalone package for unrelated
apps.

## Adding an Authentication flow

1. Add the flow under `features/<flow>/controller/` and
   `features/<flow>/screen/`, placing screen widgets under `screen/widgets/`.
2. Add a flow `presentation.dart` barrel and a flow DI registration when the
   flow owns a Cubit.
3. Register the flow from
   `core/dependency_injection/authentication_dependency_injection.dart`.
4. Add its route to `AuthenticationRoutes.shell` and export its presentation
   barrel from the module's `presentation.dart` and `authentication.dart`.
