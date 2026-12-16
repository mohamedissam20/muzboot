# Authentication module

This module owns the shared authentication Data and Domain layers and the
presentation flows for Splash, Register, Remember Me, Forget Password, Reset
Password, and Verify OTP. It also contains a temporary `authentication_test`
result screen for the current app's integration checks. Phone verification
remains in its separate existing feature package.

## Structure

```text
authentication/
  core/
    main/                       AuthenticationMain route wrapper
    routes/                     Module path constants and Authentication ShellRoute
    components/                 Authentication module components
    dependency_injection/       Module dependency composition
    failures/                   Authentication and authorization failures and mapping
    styles/                     Module-only style resources when needed
    themes/                     Module-only theme resources when needed
  data/
    data_source/local/          Shared local authentication I/O
    data_source/remote/         Shared remote authentication I/O
    models/                     Authentication DTOs
    repository_implementation/  Shared repository implementation
  domain/
    entities/                   Shared authentication entities
    repository_abstraction/     Shared authentication contract
    use_cases/                  Authentication operations
  controller/                   Shell-scoped AuthenticationCubit and states
  features/<flow>/              Flow controllers, screens, and widgets
  features/authentication_test/ Temporary app integration result screen
```

Each flow owns its controller, screen, and screen widgets. The module Data and
Domain layers hold the shared authentication repositories and use cases.
Authentication-only bootstrap, routes, component APIs, and dependency setup live
under `core/`. Authentication and authorization failures, including response
code mapping for authentication requests, live under `core/failures/`; the shared
Core network layer only classifies generic transport and HTTP failures.
Authentication uses the active app theme instead of copying app-wide theme
tokens. Shared visual components used by `VerificationScreenBody` remain in
`lib/user/core/components/` because that body is also used by phone verification.
`AuthenticationCubit` is created by the ShellRoute's `BlocProvider`, so leaving
the authentication route shell closes it. The app's `StatefulShellRoute` stays
in the application router and continues to manage its tabs.

## Registration and integration

Authentication path strings are owned by
`core/routes/authentication_route_paths.dart`. The root router imports those
paths to compose the module's ShellRoute; it does not redefine them in its own
`Routes` class. Paths for application features remain with the current host
router until their owning application module is created.

The host registers shared Core dependencies such as `CacheHelper`,
`SecureStorageHelper`, and `DioHelper`, then calls
`registerAuthenticationFeatureDependencies` from its dependency container.
The module function registers Authentication data sources, repository,
use cases, flow Cubits, and the shell Cubit. The app router imports
`core/routes/authentication_routes.dart` and adds `AuthenticationRoutes.shell`
while keeping the two onboarding routes at their application-owned paths. Each
successful sign-in or saved-account flow checks the user's onboarding flags
and writes its destination directly at that flow's navigation point. Successful
email OTP verification keeps its current direct route to Basic Info. Guest
continuation from Register currently goes to the temporary
`authentication_test` screen. A guest session restored by Splash goes to the
host's Home Screen. Authentication keeps its existing reset/go behavior and
animation flags. Routes receive the host's `GetIt` instance; the
module does not import the app's dependency container. The host imports
`core/dependency_injection/authentication_dependency_injection.dart` to register
the module. This module does not use Dart export barrels: import each needed
entity, use case, Cubit, screen, or component directly from its concrete source
file.

## Post-authentication onboarding

After a non-Guest sign-in, saved-account activation, or session restore, the
flow reads the two boolean flags in the returned user metadata at its
navigation point. Successful email OTP verification currently goes directly
to Basic Info. The flags' historical `*_skipped` names do not mean that `true` always
means the user skipped the step: `true` means the step has been resolved, while
`false` means no action has resolved it yet. A `false` `basic_info_skipped`
flag opens the app-owned Basic Info screen. It is required, so saving the profile
sets its flag to `true`; there is no Basic Info skip action. A `false`
`at_least_one_location_skipped` flag opens the app-owned location screen. Saving
a location or choosing Skip sets its flag to `true`; this is the only skippable
step. A guest restored during Splash goes to the host's Home Screen and cannot
use profile endpoints. When both flags are resolved, sign-in, saved-account,
and session-restoration flows go to the temporary `authentication_test` result
screen until the application destination is integrated.

The Core `user_profile` capability owns the shared aggregate profile model and
profile read operation. The Basic Info feature owns its remote save operation,
repository, and use case. The At Least One Location feature owns its remote
save/skip operations, repository, use cases, and local SQLite draft data source.
The Edge Function remains a host Supabase dependency. Apply all ordered
migrations, including the onboarding preference normalization migration, and
deploy the `user-profile` Edge Function before using the pages against a live
project. The database trigger updates Auth metadata in the same transaction as
a profile or location write. The client never writes those tables directly. The
metadata flags only guide routing; they are not trusted for authorization.

During signup, the module sends both skip flags as `false` and includes a
random registration-attempt marker in user metadata. After OTP verification,
the app compares the verified account's marker with the current attempt. If
they differ or the verified account has no marker, the existing-account dialog
explains that the submitted password was not applied and the original password
must be used. The marker is only a UI hint and is not trusted for
authorization. The client does not infer account existence from `identities`
or an `email already exists` error. Supabase may hide confirmed duplicate
signup details in its response; without a distinct backend response or a
different verified marker, the client cannot reliably identify that case or
show the dialog for it. Login keeps its original credential error and adds
that the email may not be confirmed.

## Server-side setup and trust boundary

The repository-side Supabase contract, expected Auth and Edge Function
settings, migration order, secret names, RLS rules, and a live-project
verification checklist are documented in [SERVER_SIDE.md](SERVER_SIDE.md).
The root [`supabase/README.md`](../../../../supabase/README.md) remains the
canonical deployment reference for the SQL migrations and Edge Functions.
These files describe the checked-in configuration; they do not prove that a
Supabase dashboard has the same settings or that a live deployment has been
verified.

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
2. Add a flow DI registration when the flow owns a Cubit. Import the Cubit and
   screen directly from their source files.
3. Register the flow from
   `core/dependency_injection/authentication_dependency_injection.dart`.
4. Add its route to `AuthenticationRoutes.shell` and import its source files
   directly where they are used.
