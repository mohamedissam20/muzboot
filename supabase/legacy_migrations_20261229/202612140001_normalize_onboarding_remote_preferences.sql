-- The original backfill could preserve JSON null for a missing location flag
-- because SQL evaluates FALSE OR NULL as NULL. Normalize both legacy flags to
-- booleans while preserving completed profiles and prior location skips.
with current_metadata as (
  select
    auth_user.id,
    case
      when jsonb_typeof(auth_user.raw_user_meta_data) = 'object'
        then auth_user.raw_user_meta_data
      else '{}'::jsonb
    end as user_metadata,
    case
      when jsonb_typeof(auth_user.raw_user_meta_data -> 'remote_preferences') = 'object'
        then auth_user.raw_user_meta_data -> 'remote_preferences'
      else '{}'::jsonb
    end as remote_preferences,
    exists (
      select 1
      from public.user_profiles profile
      where profile.id = auth_user.id
    ) as has_profile,
    exists (
      select 1
      from public.user_locations location
      where location.user_id = auth_user.id
    ) as has_location
  from auth.users auth_user
)
update auth.users auth_user
set raw_user_meta_data = jsonb_set(
  current_metadata.user_metadata,
  '{remote_preferences}',
  current_metadata.remote_preferences || jsonb_build_object(
    'basic_info_skipped', current_metadata.has_profile,
    'at_least_one_location_skipped',
      current_metadata.has_location
      or coalesce(
        current_metadata.remote_preferences ->> 'at_least_one_location_skipped' = 'true',
        false
      )
  ),
  true
)
from current_metadata
where auth_user.id = current_metadata.id;
