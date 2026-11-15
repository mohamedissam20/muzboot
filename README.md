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
