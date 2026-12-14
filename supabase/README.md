# Supabase authentication and profile backend

This project uses Supabase Auth plus a private profile service. Keep all secret
keys in Supabase Edge Function secrets; never put them in Flutter, this
repository, or `.env.example.json`.

## Deploy

1. Apply `migrations/202612130001_user_profiles_and_onboarding.sql` to the
   database. It creates private profile/location/likes tables, owner-scoped RLS,
   signup metadata defaults, atomic profile/location triggers, and server-only
   RPCs. It also backfills the two onboarding flags for existing accounts.
2. Deploy `user-profile` and keep `verify_jwt = true`. It uses
   `@supabase/server` with `auth: 'user'`, rejects Guest sessions, gets the user
   ID only from the verified JWT, reads through caller-scoped RLS, and performs
   writes through `supabaseAdmin` RPCs. It never accepts a user ID from the body.
3. Deploy `send-email` with `verify_jwt = false`. Supabase Auth signs Send Email
   Hook requests with Standard Webhooks headers; the function validates that
   signature before contacting EmailJS. The function needs these secret names:
   `SEND_EMAIL_HOOK_SECRET`, `EMAILJS_SERVICE_ID`, `EMAILJS_PUBLIC_KEY`,
   `EMAILJS_PRIVATE_KEY`, `EMAILJS_TEMPLATE_ID`, and
   `EMAILJS_RECOVERY_TEMPLATE_ID`. Store values only in Supabase.
4. Keep the Supabase Send Email Auth Hook enabled. It replaces Supabase's
   built-in email delivery, so verify the signup and recovery templates inside
   EmailJS instead of relying on Auth's default email templates. Do not send a
   live test email unless the destination and test are authorized.
5. Keep email confirmation and anonymous sign-in enabled as configured for the
   app. No CAPTCHA is configured. Phone sign-in remains outside this setup.

## Profile privacy and onboarding

`user_profiles`, `user_locations`, and `user_liked_products` have RLS enabled
and forced. Only authenticated, non-anonymous users receive SELECT privileges,
and each policy restricts reads to `auth.uid()`. Direct client writes are
revoked. The Edge Function accepts only a verified user JWT and rejects Guests;
the SQL RPCs are executable only by `service_role`.

On signup, a database trigger initializes both `user_metadata.remote_preferences`
flags to `false`, preserving unrelated metadata. Existing accounts are
backfilled from profile/location rows and their prior location-skip flag. Saving
Basic Info writes the profile and sets `basic_info_skipped` to `true` in the same
database transaction. Basic Info has no skip endpoint. Saving or skipping the
location step sets `at_least_one_location_skipped` to `true`; location actions
are rejected until a profile exists. A trigger failure rolls back the related
write.

The metadata flags are navigation hints, not authorization data: a user can
change `user_metadata` from the client. RLS and server authorization therefore
check the authenticated user and the presence of the profile row directly.
Guest users bypass these onboarding screens in the app but cannot read or write
profile data through this service.

`user_liked_products` is owner-private and currently read-only in this feature;
there are no endpoint actions to add or remove likes yet.
