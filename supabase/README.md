# User profile service

This service backs the app's basic-information and first-location onboarding screens. It is local project code only; apply the database migration and deploy the Edge Function in the Supabase project before using these screens against a live project.

## Install

1. Apply `migrations/202612130001_user_profiles_and_onboarding.sql` to the project database.
2. Deploy the `user-profile` Edge Function. Supabase provides `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` to the function runtime; do not put the service role key in the Flutter app.
3. Keep JWT verification enabled for the function. The function also validates the caller's access token and gets the user ID from Supabase Auth; it never accepts a user ID from the request body.
4. Configure the Supabase Auth email template to include the numeric OTP (`{{ .Token }}`) for email confirmation. Keep Auth's email-enumeration protection enabled.

## Atomic preference updates

The database functions write either the profile/location or the corresponding `raw_user_meta_data.remote_preferences` flag. The profile and location triggers update the metadata in the same database transaction. A trigger error rolls back the related row write. Skipping a step updates only its flag to `true`. The app interprets `false` as “show this step” and `true` as “do not show it again.”

The app calls only the authenticated Edge Function. Direct client writes to profile, location, and liked-product tables are revoked; authenticated clients have owner-scoped read policies, and the service role is held only by the Edge Function.

The `user_liked_products` table establishes an owner-scoped link for future product likes. This feature currently reads that list; it does not add/remove liked products.
