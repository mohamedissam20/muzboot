create table public.users (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null check (char_length(btrim(full_name)) between 1 and 120),
  image_link text
);

create table public.user_locations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users (id) on delete cascade,
  name text not null check (char_length(btrim(name)) between 1 and 80),
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180)
);

create unique index user_locations_one_home_per_user
  on public.user_locations (user_id)
  where name = 'Home';

alter table public.users enable row level security;
alter table public.user_locations enable row level security;

revoke all on table public.users from anon, authenticated;
revoke all on table public.user_locations from anon, authenticated;

grant select on table public.users to authenticated;
grant select on table public.user_locations to authenticated;

create policy users_select_own
  on public.users
  for select
  to authenticated
  using (id = (select auth.uid()));

create policy locations_select_own
  on public.user_locations
  for select
  to authenticated
  using (user_id = (select auth.uid()));

create or replace function public.complete_my_profile(
  full_name_input text,
  image_link_input text,
  latitude_input double precision,
  longitude_input double precision
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  current_user_id uuid := auth.uid();
  user_row public.users%rowtype;
  home_row public.user_locations%rowtype;
begin
  if current_user_id is null then
    raise exception using errcode = '28000', message = 'Authentication required';
  end if;

  if full_name_input is null
    or char_length(btrim(full_name_input)) not between 1 and 120 then
    raise exception using errcode = '22023', message = 'Invalid full name';
  end if;

  if latitude_input is null or latitude_input not between -90 and 90
    or longitude_input is null or longitude_input not between -180 and 180 then
    raise exception using errcode = '22023', message = 'Invalid Home coordinates';
  end if;

  if image_link_input is not null
    and (char_length(image_link_input) > 2048
      or image_link_input !~ (
        '^https://[^/]+/storage/v1/object/public/avatars/'
        || current_user_id::text
        || '/[^/]+$'
      )) then
    raise exception using errcode = '22023', message = 'Invalid profile image URL';
  end if;

  insert into public.users (id, full_name, image_link)
  values (current_user_id, btrim(full_name_input), image_link_input)
  on conflict (id) do nothing;

  insert into public.user_locations (user_id, name, latitude, longitude)
  values (current_user_id, 'Home', latitude_input, longitude_input)
  on conflict (user_id) where name = 'Home' do nothing;

  select * into user_row
  from public.users
  where id = current_user_id;

  select * into home_row
  from public.user_locations
  where user_id = current_user_id and name = 'Home';

  return jsonb_build_object(
    'user', jsonb_build_object(
      'id', user_row.id,
      'full_name', user_row.full_name,
      'image_link', user_row.image_link
    ),
    'home', jsonb_build_object(
      'id', home_row.id,
      'user_id', home_row.user_id,
      'name', home_row.name,
      'latitude', home_row.latitude,
      'longitude', home_row.longitude
    )
  );
end;
$function$;

revoke all on function public.complete_my_profile(text, text, double precision, double precision)
  from public, anon, authenticated;
grant execute on function public.complete_my_profile(text, text, double precision, double precision)
  to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'avatars',
  'avatars',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do nothing;

do $bucket_check$
begin
  if not exists (
    select 1
    from storage.buckets
    where id = 'avatars' and public = true
  ) then
    raise exception 'The avatars bucket already exists and is not public; review it before applying this migration.';
  end if;
end;
$bucket_check$;

create policy avatar_objects_insert_own
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

create policy avatar_objects_update_own
  on storage.objects
  for update
  to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  )
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

create policy avatar_objects_delete_own
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );
