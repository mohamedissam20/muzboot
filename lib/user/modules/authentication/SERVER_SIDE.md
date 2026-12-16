# Authentication server-side contract

This document records the server responsibilities that the Flutter module
depends on. It describes the checked-in repository configuration; it is not
evidence that the current Supabase dashboard, deployed functions, or secrets
match it. Use a non-production Supabase project for verification before
releasing changes.

The root [`supabase/README.md`](../../../../supabase/README.md) and the files in
[`supabase/`](../../../../supabase/) are the deployment source of truth. Keep
deployment changes there and update this overview when the contract changes.

## Responsibilities and trust boundaries

| Server component | Responsibility |
| --- | --- |
| Supabase Auth | Owns email account creation, code generation and verification, password recovery, access tokens, refresh tokens, and anonymous sessions. The Flutter client calls its Auth endpoints through the shared network layer. |
| `send-email` Edge Function | Receives Supabase Auth Send Email Hook requests, verifies the Standard Webhooks signature, and sends supported signup or recovery codes through EmailJS. Supabase Auth remains the authority that validates a code. |
| `user-profile` Edge Function | Requires a verified user JWT, rejects anonymous users, derives the user ID from verified claims, validates each requested operation, and accesses profile data through caller-scoped reads and server-only SQL RPCs. |
| Postgres migrations and triggers | Own profile, location, and saved-product tables; enforce constraints and row-level security; and update onboarding metadata transactionally with the related profile or location change. |

The public Supabase client key identifies the project; it does not grant access
to private rows. A service-role key, hook signing secret, EmailJS private key,
or any other privileged value must remain in Supabase Function secrets. Never
put these values in Flutter configuration, assets, this repository, or
documentation.

## Database contract

Apply these migrations in order:

1. `supabase/migrations/202612130001_user_profiles_and_onboarding.sql`
2. `supabase/migrations/202612140001_normalize_onboarding_remote_preferences.sql`

The first migration creates `user_profiles`, `user_locations`, and
`user_liked_products`. RLS is enabled and forced on all three tables. The
`authenticated` role can read only the signed-in, non-anonymous user's rows;
the SQL policies check both `auth.uid()` and the `is_anonymous` claim. Direct
client writes are revoked from `public`, `anon`, and `authenticated`. The
migration grants table reads to `authenticated` and table-write privileges to
`service_role`; it grants execution of the write RPCs only to `service_role`
after revoking it from the client roles.

The server-side write functions are `save_user_basic_info`,
`save_user_location`, and `skip_user_location`. They run with a fixed empty
`search_path`, are not executable by `public`, `anon`, or `authenticated`, and
are invoked by `user-profile` using the user ID from the verified token. Do not
accept a user ID from a client request body or call these privileged RPCs from
the app.

Triggers initialize `user_metadata.remote_preferences` with both boolean
flags set to `false` when an Auth user is created. A profile write changes
`basic_info_skipped` to `true` in the same database transaction. A location
write or explicit location skip changes `at_least_one_location_skipped` to
`true` transactionally. These flags are navigation hints only; authorization
uses the verified identity, database rows, and RLS policies instead. The
second migration normalizes historical metadata values against the existing
profile and location data.

`user-profile` supports `save_basic_info`, `save_location`, `skip_location`,
and `get_profile`. It validates names, age, gender, coordinates, and address
text before calling SQL. Profile reads are scoped to the verified user. The
current liked-products table has a private read path but no add/remove
operation in this server contract.

Guest sessions can use Supabase Auth but cannot use the profile service. The
Edge Function explicitly rejects them; the metadata flags do not bypass this
rule.

## Edge Function settings

The checked-in `supabase/config.toml` expects:

- `user-profile`: `verify_jwt = true`; its handler also uses the Supabase
  request context in user-auth mode.
- `send-email`: `verify_jwt = false`, because Supabase Auth Hook requests are
  authenticated with signed Standard Webhooks headers instead of an app user
  JWT. The function validates those headers before processing the payload.

After confirming the CLI is linked to the intended project, deploy in this
order:

```text
supabase db push
supabase functions deploy user-profile
supabase functions deploy send-email
```

Keep the Auth Send Email Hook pointed at the deployed
`send-email` function. Since this hook replaces the built-in email delivery,
verify both signup and recovery templates and their expected `email`,
`passcode`, `app_name`, and `email_action_type` values.

Configure these secret names in Supabase Function secrets; this document
intentionally contains no secret values:

- `SEND_EMAIL_HOOK_SECRET`
- `EMAILJS_SERVICE_ID`
- `EMAILJS_PUBLIC_KEY`
- `EMAILJS_PRIVATE_KEY`
- `EMAILJS_TEMPLATE_ID`
- `EMAILJS_RECOVERY_TEMPLATE_ID`

The hook secret must match the secret generated for the Supabase Auth Hook.
The function supports only signup and recovery email actions. It applies a
request-size limit, times out its EmailJS request, redacts sensitive values
from provider diagnostics, and returns retry-aware errors for connection
failures.

## Dashboard verification checklist

Before calling the backend ready, verify each item in the intended Supabase
project rather than inferring it from this repository:

1. Both migrations are applied in order, and the three tables have RLS enabled
   and forced.
2. The deployed `user-profile` and `send-email` versions match the source and
   their JWT settings match `supabase/config.toml`.
3. The Auth Send Email Hook is enabled and targets the deployed `send-email`
   function. Its signing secret matches `SEND_EMAIL_HOOK_SECRET`.
4. Every required EmailJS secret is configured, and signup and recovery
   templates use the expected template variables.
5. Email confirmation and anonymous sign-in settings match the app's chosen
   behavior. Confirm that anonymous users cannot read profile, location, or
   saved-product rows even though Supabase assigns them the `authenticated`
   database role.
6. With two non-anonymous test users, verify each can read only their own rows.
   Confirm that anonymous and unauthenticated requests cannot read or write
   profile data and that the app cannot execute privileged RPCs directly.
7. Verify signup code delivery, code verification, recovery delivery,
   transactional profile/location metadata updates, location skip, and useful
   failure responses in a non-production project.

The repository contains deterministic client tests, but they do not deploy
functions, apply migrations, confirm dashboard settings, or prove live email
delivery. Keep those checks separate from Flutter test results.
