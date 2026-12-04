# Auth and profile implementation

This document describes the new app entry path and the steps needed to connect
it to a Supabase project. The implementation uses Supabase Auth, PostgREST, and
Storage REST endpoints through the app's Dio helper. It does not install or use
the Supabase Flutter SDK.

## Scope and current state

- The app entry point now starts the new Supabase Auth gate. It does not restore
  a Firebase session or open the legacy shopping Home/PIN flow.
- The entry point reads the existing saved light/dark preference without
  creating the Firebase-dependent `AppCubit`; the new auth pages use that
  choice. The legacy in-Home theme toggle remains outside this temporary path.
- Implemented account paths are email/password, email verification and password
  recovery codes, phone OTP for signup and every phone login, Google and Apple
  OAuth with PKCE, session restore/refresh/logout, and initial profile setup.
- The profile stores a required name and required Home coordinates, plus an
  optional public avatar URL in `image_link`.
- Legacy Firebase features remain in their source files but are not reachable
  from the new signed-in Home. They need separate Supabase contracts before
  they can be restored.
- The migration is present but has **not** been applied to a Supabase project.
  Provider credentials, email/SMS delivery, redirect allow-lists, and live
  sign-in have **not** been configured or verified.

## Project setup

1. Create or select a Supabase project with no user/profile migration. Review
   `migrations/20261201000000_auth_profile.sql`, then apply it once using the
   Supabase SQL Editor or the project's migration workflow. It creates the
   `users` and `user_locations` tables, owner-only RLS, the atomic profile
   completion RPC, the public `avatars` bucket, and owner-only write policies.
2. In Supabase Auth, enable Email and Phone. Enable email confirmation. Set the
   confirmation and password-recovery email templates to include the OTP token
   (`{{ .Token }}`); otherwise this app's code-entry flow will not receive a
   usable code. Configure a production email sender/SMTP before relying on
   hosted delivery. The app's resend button waits 60 seconds, matching the
   documented default; Auth's configured server-side rate limits remain the
   authority if the project changes those defaults.
3. Configure an SMS provider or the project's Send SMS Hook, then verify a real
   delivery path outside this code change. This repository's older Supabase
   README mentions EmailJS and YCloud, but this implementation does not prove
   that either hosted hook or its secrets are currently configured. Keep
   provider secrets on the trusted delivery service, never in Flutter. Set
   project Auth send limits deliberately. CAPTCHA is not wired into these REST
   forms yet, so do not require a CAPTCHA token in Auth until a client challenge
   is implemented and sent with the relevant requests.
4. Add this pattern to Supabase Auth's allowed redirect URLs:

   ```text
   com.example.shopping.auth://callback\?state=*
   ```

   The OAuth request appends a random `state` query parameter to the callback.
   Supabase matches redirect allow-list entries against the full URL, so a
   static callback entry without this query pattern will not match this flow.
   The same callback scheme is registered in the Android and iOS app
   configuration. If the app identifier changes, update
   `SupabaseRestConfiguration.authCallbackUrl`, the Android intent filter, the
   iOS URL type, and Supabase's allow-list together.
5. Enable Google and Apple in Supabase Auth and enter each provider's required
   credentials. For Google OAuth, configure the Supabase Auth callback URL
   (`https://<project-ref>.supabase.co/auth/v1/callback`) in the Google
   provider console. For Apple OAuth, configure its Services ID, website domain
   and callback, signing key, and generated client secret. Apple OAuth client
   secrets need rotation every six months. This app currently uses the system
   browser OAuth/PKCE path on both Android and iOS; native Apple Authentication
   is a separate possible integration.
6. Run the app with the project's URL and **publishable** key supplied at
   build time. Example placeholders:

   ```powershell
   flutter run --flavor user -t lib/user/main_user.dart `
     --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
     --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
   ```

   A publishable key is intended for client use and does not replace RLS. Never
   pass a `service_role` or secret key through `--dart-define`, source code,
   CI artifacts, or a mobile build.

## Data and security boundaries

- Auth requests carry the project `apikey`; authenticated profile and Storage
  requests additionally carry the current Supabase access token. The new Dio
  instance has no Firebase token interceptor.
- The app's Bloc observer logs state type transitions only; it does not print
  state values that can contain contact details, Home coordinates, or profile
  data.
- Refresh tokens are kept in secure storage; access tokens stay in the
  in-memory Supabase session repository. Refresh-token rotation is serialized.
- A newly issued session is not persisted until its profile lookup succeeds.
  If that lookup fails after Auth has issued tokens, the app best-effort revokes
  the unpersisted session and returns the original profile failure. This avoids
  showing a failed sign-in while leaving a durable local session behind.
- OAuth callback exchange success is retained even if post-exchange cleanup of
  the encrypted PKCE verifier/state fails; otherwise a valid newly issued
  session could be discarded before it is persisted. A later OAuth attempt
  overwrites those transaction keys. If secure storage remains unavailable,
  starting another OAuth attempt still fails safely.
- `complete_my_profile` derives the owner from `auth.uid()` and creates the
  profile plus Home location in one database transaction. It does not accept a
  client-supplied user ID.
- RLS limits profile/location reads and location changes to the signed-in
  owner. Avatar reads are public by product decision; anybody with an avatar
  URL can read that image. Avatar uploads/deletes are limited to the owner's
  UID folder.
- Avatar upload and profile RPC are separate Storage/Database requests, not a
  cross-service transaction. If the result of the profile RPC is ambiguous,
  the app keeps the uploaded file to avoid deleting an image that may already
  be referenced. That can leave an orphaned file if the RPC did not commit.
- If a phone user loses the number and has no active session, this release has
  no recovery path. A carrier-reassigned number may receive OTP for the old
  account; the app warns users about this accepted temporary risk.
- There is no secondary identity management or manual identity-linking UI.
  Supabase's own automatic OAuth behavior remains enabled as previously
  approved.
- Email password recovery is permitted only when Supabase's server-managed
  `app_metadata.providers` includes the `email` sign-in method. Recovery for an
  OAuth-only account must not silently add a password identity. The temporary
  recovery session is revoked best-effort and is never persisted when that
  method is absent.

## Implementation review and verification

The reviewed flow covers: app startup and route gating; email signup/sign-in,
phone OTP signup/sign-in, code verification/resend, OAuth callback state and
PKCE exchange, email password recovery, session persistence/refresh/logout,
profile lookup, profile plus Home creation, and optional avatar upload/cleanup.
The Supabase path does not launch Firebase-dependent Home or PIN features.

After a successful refresh-token rotation, a secure-storage write failure now
triggers best-effort server-session revocation and removal of the stale local
refresh token, while returning the original storage failure. Profile-image
cleanup also preserves ambiguous profile-write outcomes rather than risking a
broken public URL. Duplicate email/phone signup errors use neutral feedback so
the screen does not confirm that a contact is registered.

The final targeted Flutter analyzer completed with no issues. `dart format`
reported no pending formatting changes; `git diff --check` and the new-file
whitespace scan found no whitespace errors. No automated tests, live Supabase
calls, SMS/email sends, or physical-device validation have been run. Before
shipping, apply the migration and complete the project/provider setup above,
then run the fake-based test matrix and authorized device flows.

## Dependencies added for this path

- `app_links` (Apache-2.0) receives the native OAuth callback URI on Android
  and iOS.
- `crypto` (BSD-style license in its package license) computes the local PKCE
  S256 challenge.
- `url_launcher` (BSD-style license in its package license) opens the system
  browser for OAuth. The plugin generates platform registration changes; it
  does not add a server dependency.

## Official setup references

- [Supabase Auth REST API](https://github.com/supabase/auth/blob/master/openapi.yaml)
- [Supabase email templates](https://supabase.com/docs/guides/auth/auth-email-templates)
- [Supabase phone sign-in](https://supabase.com/docs/guides/auth/phone-login)
- [Supabase Google sign-in](https://supabase.com/docs/guides/auth/social-login/auth-google)
- [Supabase Apple sign-in](https://supabase.com/docs/guides/auth/social-login/auth-apple)
- [Supabase redirect URL configuration](https://supabase.com/docs/guides/auth/redirect-urls)
- [Supabase PKCE flow](https://supabase.com/docs/guides/auth/sessions/pkce-flow)
- [Supabase row-level security](https://supabase.com/docs/guides/database/postgres/row-level-security)
- [Supabase Storage access control](https://supabase.com/docs/guides/storage/security/access-control)
