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

The user app now starts with the Supabase Auth/Profile flow. It uses REST through
Dio and does not use the Supabase Flutter SDK. Run the user flavor with the
project URL and its public publishable/anon key:

```powershell
flutter run --flavor user -t lib/user/main_user.dart `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Never include a Supabase `service_role` or secret key in the client. Apply the
profile/Auth migration and configure email/SMS delivery, OAuth providers, and
the redirect allow-list before expecting live sign-in to work. See
[the implementation guide](supabase/AUTH_PROFILE_IMPLEMENTATION.md) for exact
setup, security boundaries, and current limitations.

## Account session behavior

- The user app keeps the Supabase refresh token in secure storage and the access
  token in memory. Startup refreshes the session, then checks for both the
  user's profile and Home coordinates before routing to the temporary account
  screen.
- A missing profile or Home location routes to profile setup. Creating the
  profile row and Home location uses one database RPC transaction; optional
  avatar upload is a separate Storage request and its URL is public.
- This starts a new user system. It does not import Firebase accounts or data,
  and the legacy Firebase-dependent shopping features are not reachable from
  this Supabase entry flow yet. The admin entry point remains separate.
- Phone sign-in always uses OTP. Losing access to a phone without an active
  session or recovery option can permanently prevent a new login; a reassigned
  number could receive OTP for the prior account. The app discloses this risk.
