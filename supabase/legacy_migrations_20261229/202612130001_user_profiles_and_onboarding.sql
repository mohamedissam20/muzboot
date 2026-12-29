create table if not exists public.user_profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  firstname text not null check (length(trim(firstname)) between 1 and 80),
  lastname text not null check (length(trim(lastname)) between 1 and 80),
  age integer not null check (age between 1 and 120),
  gender text not null check (gender in ('male', 'female', 'other')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_locations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  name text not null check (length(trim(name)) between 1 and 80),
  written text not null check (length(trim(written)) between 1 and 1000),
  created_at timestamptz not null default now()
);

create index if not exists user_locations_user_id_created_at_idx
  on public.user_locations (user_id, created_at);

create table if not exists public.user_liked_products (
  user_id uuid not null references auth.users (id) on delete cascade,
  product_id text not null check (length(trim(product_id)) > 0),
  created_at timestamptz not null default now(),
  primary key (user_id, product_id)
);

alter table public.user_profiles enable row level security;
alter table public.user_locations enable row level security;
alter table public.user_liked_products enable row level security;
alter table public.user_profiles force row level security;
alter table public.user_locations force row level security;
alter table public.user_liked_products force row level security;

drop policy if exists "Users can read their own profile" on public.user_profiles;
create policy "Users can read their own profile"
  on public.user_profiles for select to authenticated
  using (
    id = (select auth.uid())
    and (select auth.jwt() ->> 'is_anonymous') = 'false'
  );

drop policy if exists "Users can read their own locations" on public.user_locations;
create policy "Users can read their own locations"
  on public.user_locations for select to authenticated
  using (
    user_id = (select auth.uid())
    and (select auth.jwt() ->> 'is_anonymous') = 'false'
  );

drop policy if exists "Users can read their own liked products" on public.user_liked_products;
create policy "Users can read their own liked products"
  on public.user_liked_products for select to authenticated
  using (
    user_id = (select auth.uid())
    and (select auth.jwt() ->> 'is_anonymous') = 'false'
  );

revoke all on table public.user_profiles from public, anon, authenticated;
revoke all on table public.user_locations from public, anon, authenticated;
revoke all on table public.user_liked_products from public, anon, authenticated;
grant select on table public.user_profiles to authenticated;
grant select on table public.user_locations to authenticated;
grant select on table public.user_liked_products to authenticated;
grant all on table public.user_profiles to service_role;
grant all on table public.user_locations to service_role;
grant all on table public.user_liked_products to service_role;

create or replace function public.initialize_user_remote_preferences()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_user_metadata jsonb;
  v_remote_preferences jsonb;
begin
  v_user_metadata := case
    when jsonb_typeof(new.raw_user_meta_data) = 'object'
      then new.raw_user_meta_data
    else '{}'::jsonb
  end;

  v_remote_preferences := case
    when jsonb_typeof(v_user_metadata -> 'remote_preferences') = 'object'
      then v_user_metadata -> 'remote_preferences'
    else '{}'::jsonb
  end;

  new.raw_user_meta_data := jsonb_set(
    v_user_metadata,
    '{remote_preferences}',
    v_remote_preferences || jsonb_build_object(
      'basic_info_skipped', false,
      'at_least_one_location_skipped', false
    ),
    true
  );

  return new;
end;
$$;

drop trigger if exists users_initialize_remote_preferences on auth.users;
create trigger users_initialize_remote_preferences
  before insert on auth.users
  for each row execute function public.initialize_user_remote_preferences();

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
      or current_metadata.remote_preferences ->> 'at_least_one_location_skipped' = 'true'
  ),
  true
)
from current_metadata
where auth_user.id = current_metadata.id;

create or replace function public.mark_basic_info_complete_from_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update auth.users
  set raw_user_meta_data = jsonb_set(
    jsonb_set(
      case
        when jsonb_typeof(raw_user_meta_data) = 'object'
          then raw_user_meta_data
        else '{}'::jsonb
      end,
      '{remote_preferences}',
      case
        when jsonb_typeof(raw_user_meta_data -> 'remote_preferences') = 'object'
          then raw_user_meta_data -> 'remote_preferences'
        else '{}'::jsonb
      end,
      true
    ),
    '{remote_preferences,basic_info_skipped}',
    'true'::jsonb,
    true
  )
  where id = new.id and is_anonymous is false;

  if not found then
    raise exception using errcode = '42501', message = 'A full user account is required';
  end if;

  return new;
end;
$$;

drop trigger if exists user_profiles_mark_basic_info_complete
  on public.user_profiles;
create trigger user_profiles_mark_basic_info_complete
  after insert or update of firstname, lastname, age, gender
  on public.user_profiles
  for each row execute function public.mark_basic_info_complete_from_profile();

create or replace function public.mark_location_complete_from_location()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update auth.users
  set raw_user_meta_data = jsonb_set(
    jsonb_set(
      case
        when jsonb_typeof(raw_user_meta_data) = 'object'
          then raw_user_meta_data
        else '{}'::jsonb
      end,
      '{remote_preferences}',
      case
        when jsonb_typeof(raw_user_meta_data -> 'remote_preferences') = 'object'
          then raw_user_meta_data -> 'remote_preferences'
        else '{}'::jsonb
      end,
      true
    ),
    '{remote_preferences,at_least_one_location_skipped}',
    'true'::jsonb,
    true
  )
  where id = new.user_id and is_anonymous is false;

  if not found then
    raise exception using errcode = '42501', message = 'A full user account is required';
  end if;

  return new;
end;
$$;

drop trigger if exists user_locations_mark_location_complete
  on public.user_locations;
create trigger user_locations_mark_location_complete
  after insert on public.user_locations
  for each row execute function public.mark_location_complete_from_location();

create or replace function public.save_user_basic_info(
  p_user_id uuid,
  p_firstname text,
  p_lastname text,
  p_age integer,
  p_gender text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_profile public.user_profiles%rowtype;
begin
  if p_firstname is null or length(trim(p_firstname)) not between 1 and 80
    or p_lastname is null or length(trim(p_lastname)) not between 1 and 80
    or p_age is null or p_age not between 1 and 120
    or p_gender is null or p_gender not in ('male', 'female', 'other') then
    raise exception using errcode = '22023', message = 'Basic information is invalid';
  end if;

  if not exists (
    select 1
    from auth.users auth_user
    where auth_user.id = p_user_id and auth_user.is_anonymous is false
  ) then
    raise exception using errcode = '42501', message = 'A full user account is required';
  end if;

  insert into public.user_profiles (id, firstname, lastname, age, gender)
  values (p_user_id, trim(p_firstname), trim(p_lastname), p_age, p_gender)
  on conflict (id) do update set
    firstname = excluded.firstname,
    lastname = excluded.lastname,
    age = excluded.age,
    gender = excluded.gender,
    updated_at = now()
  returning * into v_profile;

  return jsonb_build_object(
    'success', true,
    'profile', jsonb_build_object(
      'id', v_profile.id,
      'firstname', v_profile.firstname,
      'lastname', v_profile.lastname,
      'age', v_profile.age,
      'gender', v_profile.gender
    )
  );
end;
$$;

create or replace function public.save_user_location(
  p_user_id uuid,
  p_latitude double precision,
  p_longitude double precision,
  p_name text,
  p_written text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_location public.user_locations%rowtype;
begin
  if p_latitude is null or p_latitude not between -90 and 90
    or p_longitude is null or p_longitude not between -180 and 180
    or p_name is null or length(trim(p_name)) not between 1 and 80
    or p_written is null or length(trim(p_written)) not between 1 and 1000 then
    raise exception using errcode = '22023', message = 'Location is invalid';
  end if;

  if not exists (
    select 1
    from auth.users auth_user
    where auth_user.id = p_user_id and auth_user.is_anonymous is false
  ) then
    raise exception using errcode = '42501', message = 'A full user account is required';
  end if;

  if not exists (
    select 1 from public.user_profiles profile where profile.id = p_user_id
  ) then
    raise exception using errcode = '23514', message = 'Basic information must be saved first';
  end if;

  insert into public.user_locations (
    user_id, latitude, longitude, name, written
  ) values (
    p_user_id, p_latitude, p_longitude, trim(p_name), trim(p_written)
  ) returning * into v_location;

  return jsonb_build_object(
    'success', true,
    'location', jsonb_build_object(
      'id', v_location.id,
      'latitude', v_location.latitude,
      'longitude', v_location.longitude,
      'name', v_location.name,
      'written', v_location.written
    )
  );
end;
$$;

create or replace function public.skip_user_location(p_user_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (
    select 1
    from auth.users auth_user
    where auth_user.id = p_user_id and auth_user.is_anonymous is false
  ) then
    raise exception using errcode = '42501', message = 'A full user account is required';
  end if;

  if not exists (
    select 1 from public.user_profiles profile where profile.id = p_user_id
  ) then
    raise exception using errcode = '23514', message = 'Basic information must be saved first';
  end if;

  update auth.users
  set raw_user_meta_data = jsonb_set(
    jsonb_set(
      case
        when jsonb_typeof(raw_user_meta_data) = 'object'
          then raw_user_meta_data
        else '{}'::jsonb
      end,
      '{remote_preferences}',
      case
        when jsonb_typeof(raw_user_meta_data -> 'remote_preferences') = 'object'
          then raw_user_meta_data -> 'remote_preferences'
        else '{}'::jsonb
      end,
      true
    ),
    '{remote_preferences,at_least_one_location_skipped}',
    'true'::jsonb,
    true
  )
  where id = p_user_id and is_anonymous is false;

  if not found then
    raise exception using errcode = '42501', message = 'A full user account is required';
  end if;

  return jsonb_build_object('success', true);
end;
$$;

revoke all on function public.initialize_user_remote_preferences() from public, anon, authenticated;
revoke all on function public.mark_basic_info_complete_from_profile() from public, anon, authenticated;
revoke all on function public.mark_location_complete_from_location() from public, anon, authenticated;
revoke all on function public.save_user_basic_info(uuid, text, text, integer, text) from public, anon, authenticated;
revoke all on function public.save_user_location(uuid, double precision, double precision, text, text) from public, anon, authenticated;
revoke all on function public.skip_user_location(uuid) from public, anon, authenticated;

grant execute on function public.save_user_basic_info(uuid, text, text, integer, text) to service_role;
grant execute on function public.save_user_location(uuid, double precision, double precision, text, text) to service_role;
grant execute on function public.skip_user_location(uuid) to service_role;
