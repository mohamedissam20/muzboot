# Supabase authentication, profile, and catalog backend

This project uses Supabase Auth plus a private profile service. Keep all secret
keys in Supabase Edge Function secrets; never put them in Flutter, this
repository, or `.env.example.json`.

## Apply database migrations

Only SQL files in `migrations/` are deployable migrations. The files in
`legacy_migrations_20261229/` are historical profile SQL kept for reference;
they are not part of the active chain and must not be replayed on Production.

From `C:\src\shopping`, first confirm the linked target and preview what is
pending:

```powershell
npx --yes supabase@latest migration list --remote
npx --yes supabase@latest db push --dry-run --remote
```

Continue only when the target is the intended project and the preview lists the
migrations you expect. If the preview says the remote database is up to date,
there is nothing to apply. Otherwise apply the pending migrations, then verify
the history again:

```powershell
npx --yes supabase@latest db push --remote
npx --yes supabase@latest migration list --remote
```

`db push` applies pending files from `migrations/` in timestamp order; it does
not replay already-recorded versions or reset the database. If local and remote
history differ, stop and inspect the mismatch before considering
`migration repair`. Do not use `db reset --remote` against Production.

The first active catalog migration creates the new catalog and imports none of
the old Firebase catalog data. The former profile schema predates this
migration chain; a fresh local database cannot recreate that historical schema
from the active migrations alone. `db pull` was not used to create a baseline
because the local machine did not have Docker Desktop or Podman available.

## Other Supabase deployment notes

1. Reuse the existing public Storage bucket
   `furniture-1a005.appspot.com`. Confirm its existing public setting in the
   Dashboard; this migration adds scoped object policies but does not create or
   reconfigure the bucket or touch existing files.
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
backfilled from profile/location rows and their prior location-skip flag. The
wire keys retain their historical `*_skipped` names: `true` means the step was
resolved by an action, and `false` means no action has resolved it. Saving Basic
Info writes the profile and sets `basic_info_skipped` to `true` in the same
database transaction. Basic Info is required and has no skip endpoint. Saving a
place or choosing Skip sets `at_least_one_location_skipped` to `true`; only the
location step is skippable. Location actions are rejected until a profile
exists. A trigger failure rolls back the related write.

The follow-up migration converts any historical `null` or missing preference
to a boolean. It sets Basic Info from whether a profile exists, and sets the
location flag to `true` when a location exists or a previous explicit Skip was
recorded; otherwise it sets the flag to `false`.

The metadata flags are navigation hints, not authorization data: a user can
change `user_metadata` from the client. RLS and server authorization therefore
check the authenticated user and the presence of the profile row directly.
Guest users bypass these onboarding screens in the app but cannot read or write
profile data through this service.

`user_liked_products` is owner-private and currently read-only in this feature;
there are no endpoint actions to add or remove likes yet.

## Catalog schema and authorization

The catalog migration creates a new UUID-based hierarchy:

`partitions → brands → categories → products`

It also creates `product_images`, `product_discounts`, and
`brand_delivery_zones`. Supabase generates each catalog record UUID. Names are
unique case-insensitively within their agreed parent: Partition globally, Brand
inside Partition, Category inside Brand, and Product inside Category.

Partitions, Brands, Categories, and Products use `draft`, `published`, and
`archived`. A public Brand must be `published` and Admin-verified. A closed
Brand remains visible; its `is_open` value is a purchase gate. A Brand needs a
primary image and at least one valid delivery zone before it can be published
or opened. Categories need an image to publish, and Products need at least one
uploaded image to publish. Draft rows can be created first so their UUIDs are
available for Storage paths.

The currency is stored once on the Brand (`EGP`, `USD`, or `EUR`, defaulting to
`EGP`). Product prices and the Brand's delivery fees therefore share one
currency. Products have one price and an optional maximum order quantity;
`NULL` means no maximum. There is no stock, specification, addition, variant,
rating, or order table in this first catalog schema.
Product photos are separate ordered rows; the lowest `display_order` is the
primary image.
Once a Brand has any Product, its currency cannot be changed; this prevents
existing numeric prices from silently switching currency. An empty Brand can
still change its currency.

Product discounts are percentages that apply to the original price and add
together. The database rejects more than 100% active discount in total.
`expires_at = NULL` means the discount stays active until its owner removes it.
Expired discounts remain stored for owner history but are not visible to
public readers.

| Action | Permission |
| --- | --- |
| Read published Partitions | Public, through the publishable key and RLS |
| Read published, verified Brands and their published catalog | Public; a closed Brand is still readable |
| Create and manage a Brand, its categories, products, discounts, images, and delivery zones | The registered Brand owner, through the user's access token and RLS |
| Manage Partitions and their ordering | Admin only |
| Verify or unverify a Brand | Admin only, through `set_brand_verification`; direct table updates cannot touch `is_verified` |

Admin identity is the protected JWT claim
`app_metadata.role = 'admin'`. Provision that claim only in the Supabase
Dashboard or trusted server tooling. Do not accept it from Flutter or
`user_metadata`. No service-role key belongs in the app.
After changing an Admin's `app_metadata`, that Admin must obtain a fresh access
token before the new claim is visible to RLS.

Brand ordering is alphabetical for now. Admin control is limited to Brand
verification; `brand_rank` and `brand_orders_rate` are deferred until real
Orders exist.
Partition ordering uses the Admin's `admin_sort_order`, with the Partition name
as the alphabetical fallback. Category and Product owners can set
`display_order`; records without an explicit order fall back to their names.

## Delivery zones and image lifecycle

The migration enables PostGIS in the `extensions` schema. A zone stores one
valid polygon. Its fee and delivery-time range can override the Brand defaults;
time overrides must be supplied as a pair. Zone polygons for one Brand may
share an edge but may not overlap in their interiors. `get_delivery_quote`
checks a customer's coordinates against the published, verified Brand's
polygons and returns the matching zone's effective fee, time range, and
currency. A point exactly on a shared edge is covered by both polygons and is
resolved consistently by the zone UUID. The quote call does not place an order
or reserve a price; a future trusted order operation must re-check the Brand's
open state, current catalog price, discounts, and delivery quote at checkout.
Send PostGIS values through the Data API as WKT strings: a Brand point uses
`POINT(longitude latitude)`, and a delivery boundary uses a closed
`POLYGON((longitude latitude, ...))` ring. Longitude comes first. The Brand's
`latitude` and `longitude` are generated scalar fields for easy map display;
`boundary_wkt` is generated for reading zone outlines back into the map.

Images use the existing public `furniture-1a005.appspot.com` bucket. Store
object paths in SQL, not full URLs. Use `partitions/<partition-uuid>/...` for
Admin Partition images,
`partitions/<partition-uuid>/brands/<brand-uuid>/...` for Brand images,
`partitions/<partition-uuid>/brands/<brand-uuid>/categories/<category-uuid>/...`
for Category images, and
`partitions/<partition-uuid>/brands/<brand-uuid>/categories/<category-uuid>/products/<product-uuid>/...`
for Product images. A concrete layout is:

```text
partitions/<partition-uuid>/partition-image.jpg
partitions/<partition-uuid>/brands/<brand-uuid>/brand-image.jpg
partitions/<partition-uuid>/brands/<brand-uuid>/brand-cover.jpg
partitions/<partition-uuid>/brands/<brand-uuid>/categories/<category-uuid>/category-image.jpg
partitions/<partition-uuid>/brands/<brand-uuid>/categories/<category-uuid>/products/<product-uuid>/<image-name>.jpg
```

Public bucket URLs allow
download by anyone who has the path; Storage RLS still limits upload, listing,
and removal to the owner or Admin for the appropriate prefix. Supabase combines
permissive Storage policies with OR, so review existing `storage.objects`
policies before deployment: any older broad policy can continue to grant
access. The follow-up catalog storage-path migration updates only the catalog
path checks and catalog policies; it does not remove or alter policies used by
the existing bucket.

Storage objects and SQL rows are separate resources. The migration blocks
deleting a catalog record while files remain under its Storage folder. Before
deleting/replacing a referenced file, first update or remove its SQL reference,
then remove the Storage object, then delete the catalog row. If any Storage
operation fails, keep the catalog row and retry cleanup; do not delete the row
first. The owner-account foreign key also prevents deleting an Auth account
while it still owns a Brand. The database cannot make a multi-file Storage
cleanup atomic.

The existing `user_liked_products.product_id` column remains text and is not
rewritten by this migration. No old Firebase IDs or catalog records are
imported. A later Favorites integration should use new Product UUID strings
and decide separately whether to add a UUID foreign key or replace that legacy
column.

The catalog migrations use the existing bucket ID and add catalog-scoped
policies without removing the profile-image policies.
