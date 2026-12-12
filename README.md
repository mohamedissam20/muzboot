# shopping

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Authentication module architecture

Authentication now lives under `lib/user/modules/authentication/`. The app
entry point remains `lib/user/main_user.dart`; `AuthenticationMain` wraps the
child pages in the Authentication route shell.

```text
lib/user/modules/authentication/
  core/                         Authentication-only bootstrap and UI APIs
    main/                       Authentication route wrapper
    routes/                     Authentication ShellRoute and flow routes
    components/                 Module component facade
    dependency_injection/       Module dependency composition
    styles/                     Module-only styles when needed
    themes/                     Module-only themes when needed
  data/                         Shared authentication data and providers
    data_source/
      local/
      remote/
    models/
    repository_implementation/
    data.dart
  domain/                       Shared authentication contracts and use cases
    entities/
    repository_abstraction/
    use_cases/
    domain.dart
  controller/                   Module-scoped AuthenticationCubit and state
  features/
    splash/
      controller/               State and controller for this flow
      screen/
        widgets/
    register/
      controller/
      screen/widgets/
    remember_me/
      controller/
      screen/widgets/
    forget_password/
      controller/
      screen/widgets/
    reset_password/
      controller/
      screen/widgets/
    verify_otp/
      controller/
      screen/widgets/
  presentation.dart             Presentation exports
  authentication.dart          Public module exports
```

The shared Data and Domain layers stay at the Authentication module level.
Authentication-only bootstrap, routes, and UI APIs live under `core/`.
Application-wide theme tokens remain in `lib/user/core`; Authentication reads
the active app theme. Shared visual pieces used by the generic verification
screen remain app-wide components.
Each flow owns its screen controller and its `screen/` widgets. Splash remains
an Authentication flow. Onboarding stays independent, and screens after
authentication belong to the application area. Phone verification remains in
its existing separate feature package. Layers are added only when they own
real behavior.

`core/routes/authentication_routes.dart` exposes an Authentication `ShellRoute` that
provides `AuthenticationCubit` for the lifetime of the Authentication route
shell. Leaving that shell disposes the cubit. The application router continues
to own the existing `StatefulShellRoute` and its tab navigation.

Authentication dependency registration is grouped in
`core/dependency_injection/authentication_dependency_injection.dart`: shared Data and Domain
dependencies and flow dependencies are registered by one module function. That
function registers `AuthenticationCubit`, shared data sources, the repository
and use cases, then the flow dependencies. The application calls it from
`init()` before registering the shared helper implementations; those helpers
are resolved lazily when a registered dependency is first created. Layer
barrels and root `authentication.dart` expose supported APIs without making
Data depend on Presentation. The app router includes `AuthenticationRoutes.shell`
and continues to own its existing `StatefulShellRoute` tab navigation.

## Adding another module

1. Create `lib/user/modules/<module_name>/` and add only the Data and Domain
   layers that the module itself owns.
2. Put each user flow under `features/<flow>/`, with its controller and
   `screen/`; place screen-specific widgets under `screen/widgets/`.
3. Add layer barrels, a public module entry point, module dependency
   registration, and a README describing ownership and host prerequisites.
4. Register the module from `lib/user/injection_container.dart` after its
   dependencies have been registered, or earlier when all registrations are
   lazy and complete before first resolution.
5. Add a module `ShellRoute` only when flows need a shared route lifecycle or
   wrapper. Keep application-wide tab navigation in the app's
   `StatefulShellRoute`.

## Supabase client configuration

Create the ignored local config file from the example, then set `API_KEY` to
the project's public anon/publishable key:

```powershell
Copy-Item .env.example.json .env.json
# Edit .env.json and replace the empty API_KEY value.
flutter run --flavor user -t lib/user/main_user.dart `
  --dart-define-from-file=.env.json
```

The token manager sends this value as the `apikey` header for requests marked
with `ApiKeyType.stored`. The ignored file only keeps local configuration out
of Git; compile-time values are included in the app binary. Use only a public
or restricted client key. Supabase `service_role` keys bypass Row Level
Security and must stay on a trusted backend.

## Account session behavior

- Every successful account login stores its refresh token in the active-session
  slot. The app keeps a separate remembered-account token when the user selects
  Remember Me and no account is already saved. A later sign-in cannot replace
  that saved account; only Remove saved account deletes it.
- `isLoggedIn` records whether an authenticated account session is active;
  guest browsing leaves it false. `wasRememberMe` indicates that a remembered
  account is available on this device.
- On startup, an active session refreshes its active token and loads the account
  before opening Home. A logged-out session with `wasRememberMe == true`
  refreshes the remembered token and opens the Remember Me screen. A logged-out session with
  `wasRememberMe == false` opens Register.
- Logging out always sets `isLoggedIn` to false and removes the active-session
  token. The remembered token remains and the app opens Remember Me when a
  saved account exists; it is deleted only through Remove saved account.
- `AppCubit.clearAppData()` clears in-memory account data. The Remember Me
  account-switch action clears `AppConstants` token memory in its Cubit; it does
  not change the remembered token or session preferences.
- Continue as guest only opens Home in guest mode; it does not change
  `isLoggedIn`, `wasRememberMe`, or the remembered refresh token. Another
  account can sign in using the active token slot; their logout leaves the
  remembered account available. After a restart, `wasRememberMe` decides
  whether the saved account appears on the Remember Me screen or the app opens
  Register.
- These writes span secure storage and local preferences, so the client cannot
  make them one atomic transaction. Each write is performed sequentially and a
  failure is returned to the caller; server-backed session coordination can
  replace this client workflow later.
