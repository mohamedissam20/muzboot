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

## Supabase client configuration

Build the user app with the project's public anon key:

```powershell
flutter run --flavor user -t lib/user/main_user.dart `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Use only the public anon/publishable key in the client. Supabase `service_role`
keys bypass Row Level Security and must stay on a trusted backend. Since this
app authenticates users with Firebase, configure Firebase as a Supabase third
party auth provider and add the `authenticated` role claim to Firebase ID
tokens. Storage uploads, listing, and deletion require narrowly scoped
user-folder policies; do not grant broad anonymous delete access to make the
client calls succeed. Without this project setup, the authenticated Storage
requests intentionally fail closed.

## Account session behavior

- Every successful account login stores its Firebase refresh token, whether or
  not the user selected Remember Me. The token restores the authenticated
  account after the app process closes; it does not represent the Remember Me
  choice.
- `isLoggedIn` records whether an authenticated account session is active;
  guest browsing leaves it false. `wasRememberMe` records the choice from the
  last successful account login.
- On startup, an active session refreshes its token and loads the account before
  opening Home. A logged-out session with `wasRememberMe == true` refreshes the
  stored token and opens the Remember Me screen. A logged-out session with
  `wasRememberMe == false` opens Register.
- Logging out always sets `isLoggedIn` to false. If Remember Me was selected,
  the refresh token remains on the device and the app opens Remember Me. If it
  was not selected, the token is removed and the app opens Register.
- `AppCubit.clearAppData()` clears in-memory account data and tokens; it does
  not update the persistent `isLoggedIn` or `wasRememberMe` preferences.
- Continue as guest only opens Home in guest mode; it does not change
  `isLoggedIn`, `wasRememberMe`, or the saved refresh token. Logout and the
  account-switch flow must establish the logged-out state before this button is
  available. After a restart, `wasRememberMe` decides whether the saved account
  appears on the Remember Me screen or the app opens Register.
- These writes span secure storage and local preferences, so the client cannot
  make them one atomic transaction. Each write is performed sequentially and a
  failure is returned to the caller; server-backed session coordination can
  replace this client workflow later.
