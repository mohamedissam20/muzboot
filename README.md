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
