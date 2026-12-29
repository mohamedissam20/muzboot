begin;

create schema if not exists extensions;
create extension if not exists postgis with schema extensions;
do $$
begin
  if not exists (
    select 1
    from pg_catalog.pg_extension extension_record
    join pg_catalog.pg_namespace extension_schema
      on extension_schema.oid = extension_record.extnamespace
    where extension_record.extname = 'postgis'
      and extension_schema.nspname = 'extensions'
  ) then
    raise exception
      'PostGIS is installed outside the extensions schema. Move it to extensions using the documented Supabase procedure before applying the catalog migration.';
  end if;
end;
$$;

grant usage on schema extensions to anon, authenticated, service_role;

create table public.partitions (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) between 1 and 120),
  image_path text check (image_path is null or length(trim(image_path)) > 0),
  status text not null default 'draft'
    check (status in ('draft', 'published', 'archived')),
  admin_sort_order integer check (admin_sort_order is null or admin_sort_order >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (status <> 'published' or image_path is not null)
);
create unique index partitions_name_case_insensitive_uidx
  on public.partitions (lower(trim(name)));
create index partitions_admin_order_idx
  on public.partitions (admin_sort_order, lower(name));

create table public.brands (
  id uuid primary key default gen_random_uuid(),
  partition_id uuid not null references public.partitions (id) on delete restrict,
  owner_user_id uuid not null references auth.users (id) on delete restrict,
  name text not null check (length(trim(name)) between 1 and 120),
  description text,
  image_path text check (image_path is null or length(trim(image_path)) > 0),
  cover_image_path text check (
    cover_image_path is null or length(trim(cover_image_path)) > 0
  ),
  phone_number text not null check (length(trim(phone_number)) between 3 and 32),
  phone_country_code text not null
    check (length(trim(phone_country_code)) between 2 and 3),
  phone_country_key text not null
    check (length(trim(phone_country_key)) between 1 and 8),
  email text not null check (length(trim(email)) between 3 and 320),
  written_address text not null
    check (length(trim(written_address)) between 1 and 1000),
  location extensions.geometry(Point, 4326) not null
    check (
      extensions.st_isvalid(location)
      and extensions.st_x(location) between -180 and 180
      and extensions.st_y(location) between -90 and 90
    ),
  latitude double precision generated always as (extensions.st_y(location)) stored,
  longitude double precision generated always as (extensions.st_x(location)) stored,
  currency_code text not null default 'EGP'
    check (currency_code in ('EGP', 'USD', 'EUR')),
  delivery_fee numeric(12, 2) not null check (delivery_fee > 0),
  delivery_time_from_minutes integer not null
    check (delivery_time_from_minutes > 0),
  delivery_time_to_minutes integer not null
    check (delivery_time_to_minutes >= delivery_time_from_minutes),
  status text not null default 'draft'
    check (status in ('draft', 'published', 'archived')),
  is_open boolean not null default false,
  is_verified boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (not is_open or status = 'published')
);
create unique index brands_partition_name_case_insensitive_uidx
  on public.brands (partition_id, lower(trim(name)));
create index brands_owner_user_id_idx on public.brands (owner_user_id);
create index brands_location_gist_idx
  on public.brands using gist (location);
create index brands_public_catalog_idx
  on public.brands (partition_id, lower(name))
  where status = 'published' and is_verified;

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  brand_id uuid not null references public.brands (id) on delete cascade,
  name text not null check (length(trim(name)) between 1 and 120),
  image_path text check (image_path is null or length(trim(image_path)) > 0),
  status text not null default 'draft'
    check (status in ('draft', 'published', 'archived')),
  display_order integer check (display_order is null or display_order >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (status <> 'published' or image_path is not null)
);
create unique index categories_brand_name_case_insensitive_uidx
  on public.categories (brand_id, lower(trim(name)));
create index categories_brand_order_idx
  on public.categories (brand_id, display_order, lower(name));

create table public.products (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.categories (id) on delete cascade,
  name text not null check (length(trim(name)) between 1 and 160),
  description text,
  price numeric(12, 2) not null check (price > 0),
  max_order_quantity integer check (max_order_quantity is null or max_order_quantity > 0),
  status text not null default 'draft'
    check (status in ('draft', 'published', 'archived')),
  display_order integer check (display_order is null or display_order >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create unique index products_category_name_case_insensitive_uidx
  on public.products (category_id, lower(trim(name)));
create index products_category_order_idx
  on public.products (category_id, display_order, lower(name));

create table public.product_images (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products (id) on delete cascade,
  storage_path text not null check (length(trim(storage_path)) > 0),
  display_order integer not null default 0 check (display_order >= 0),
  created_at timestamptz not null default now(),
  unique (product_id, storage_path),
  unique (product_id, display_order)
);

create table public.product_discounts (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products (id) on delete cascade,
  percentage numeric(5, 2) not null check (percentage > 0 and percentage <= 100),
  expires_at timestamptz,
  created_at timestamptz not null default now()
);
create index product_discounts_product_expiry_idx
  on public.product_discounts (product_id, expires_at);

create table public.brand_delivery_zones (
  id uuid primary key default gen_random_uuid(),
  brand_id uuid not null references public.brands (id) on delete cascade,
  name text check (name is null or length(trim(name)) between 1 and 120),
  boundary extensions.geometry(Polygon, 4326) not null
    check (
      extensions.st_isvalid(boundary)
      and extensions.st_xmin(extensions.box3d(boundary)) >= -180
      and extensions.st_xmax(extensions.box3d(boundary)) <= 180
      and extensions.st_ymin(extensions.box3d(boundary)) >= -90
      and extensions.st_ymax(extensions.box3d(boundary)) <= 90
    ),
  boundary_wkt text generated always as (extensions.st_astext(boundary)) stored,
  delivery_fee_override numeric(12, 2)
    check (delivery_fee_override is null or delivery_fee_override > 0),
  delivery_time_from_minutes_override integer
    check (
      delivery_time_from_minutes_override is null
      or delivery_time_from_minutes_override > 0
    ),
  delivery_time_to_minutes_override integer
    check (
      delivery_time_to_minutes_override is null
      or delivery_time_to_minutes_override > 0
    ),
  created_at timestamptz not null default now(),
  check (
    (delivery_time_from_minutes_override is null)
    = (delivery_time_to_minutes_override is null)
  ),
  check (
    delivery_time_from_minutes_override is null
    or delivery_time_to_minutes_override >= delivery_time_from_minutes_override
  )
);
create index brand_delivery_zones_brand_id_idx
  on public.brand_delivery_zones (brand_id);
create index brand_delivery_zones_boundary_gist_idx
  on public.brand_delivery_zones using gist (boundary);

create or replace function public.set_catalog_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := pg_catalog.now();
  return new;
end;
$$;

create trigger partitions_set_updated_at
  before update on public.partitions
  for each row execute function public.set_catalog_updated_at();
create trigger brands_set_updated_at
  before update on public.brands
  for each row execute function public.set_catalog_updated_at();

create or replace function public.prevent_currency_change_after_products_exist()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.currency_code is distinct from old.currency_code and exists (
    select 1
    from public.categories category
    join public.products product on product.category_id = category.id
    where category.brand_id = old.id
  ) then
    raise exception using errcode = '23514',
      message = 'Brand currency cannot change after products have been added';
  end if;

  return new;
end;
$$;
create trigger brands_prevent_currency_change_after_products_exist
  before update of currency_code on public.brands
  for each row execute function public.prevent_currency_change_after_products_exist();
create trigger categories_set_updated_at
  before update on public.categories
  for each row execute function public.set_catalog_updated_at();
create trigger products_set_updated_at
  before update on public.products
  for each row execute function public.set_catalog_updated_at();

create or replace function public.assign_brand_owner_from_session()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.owner_user_id := (select auth.uid());
  if new.owner_user_id is null
    or (select auth.jwt() ->> 'is_anonymous') is distinct from 'false' then
    raise exception using errcode = '42501',
      message = 'A registered user account is required to create a brand';
  end if;
  return new;
end;
$$;
create trigger brands_assign_owner_from_session
  before insert on public.brands
  for each row execute function public.assign_brand_owner_from_session();

create or replace function public.enforce_partition_publication_requirements()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.status = 'published' and (
    new.image_path is null
    or new.image_path not like 'partitions/' || new.id::text || '/%'
    or not exists (
      select 1 from storage.objects object
      where object.bucket_id = 'furniture-1a005.appspot.com'
        and object.name = new.image_path
    )
  ) then
    raise exception using errcode = '23514',
      message = 'Upload a partition image before publishing';
  end if;
  return new;
end;
$$;
create trigger partitions_enforce_publication_requirements
  before insert or update of status, image_path on public.partitions
  for each row execute function public.enforce_partition_publication_requirements();

create or replace function public.enforce_brand_publication_requirements()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.image_path is not null
    and new.image_path not like 'brands/' || new.id::text || '/brand/%' then
    raise exception using errcode = '23514',
      message = 'The brand image path must be inside the brand storage folder';
  end if;

  if new.cover_image_path is not null
    and new.cover_image_path not like 'brands/' || new.id::text || '/brand/%' then
    raise exception using errcode = '23514',
      message = 'The brand cover path must be inside the brand storage folder';
  end if;

  if new.status = 'published' and new.image_path is null then
    raise exception using errcode = '23514',
      message = 'A brand image is required before publishing';
  end if;

  if new.status = 'published' and not exists (
    select 1 from storage.objects object
    where object.bucket_id = 'furniture-1a005.appspot.com'
      and object.name = new.image_path
  ) then
    raise exception using errcode = '23514',
      message = 'Upload the brand image before publishing';
  end if;

  if new.status = 'published'
    and new.cover_image_path is not null
    and not exists (
    select 1 from storage.objects object
    where object.bucket_id = 'furniture-1a005.appspot.com'
      and object.name = new.cover_image_path
  ) then
    raise exception using errcode = '23514',
      message = 'Upload the brand cover before saving it';
  end if;

  if (new.status = 'published' or new.is_open)
    and not exists (
      select 1 from public.brand_delivery_zones zone where zone.brand_id = new.id
    ) then
    raise exception using errcode = '23514',
      message = 'At least one delivery zone is required before publishing or opening a brand';
  end if;
  return new;
end;
$$;
create trigger brands_enforce_publication_requirements
  before insert or update of status, is_open, image_path, cover_image_path
  on public.brands
  for each row execute function public.enforce_brand_publication_requirements();

create or replace function public.enforce_category_publication_requirements()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.image_path is not null
    and new.image_path not like (
      'brands/' || new.brand_id::text || '/categories/' || new.id::text || '/%'
    ) then
    raise exception using errcode = '23514',
      message = 'The category image path must be inside the brand storage folder';
  end if;

  if new.status = 'published' and new.image_path is null then
    raise exception using errcode = '23514',
      message = 'A category image is required before publishing';
  end if;

  if new.status = 'published' and not exists (
    select 1 from storage.objects object
    where object.bucket_id = 'furniture-1a005.appspot.com'
      and object.name = new.image_path
  ) then
    raise exception using errcode = '23514',
      message = 'Upload the category image before publishing';
  end if;
  return new;
end;
$$;
create trigger categories_enforce_publication_requirements
  before insert or update of status, image_path on public.categories
  for each row execute function public.enforce_category_publication_requirements();

create or replace function public.enforce_product_image_before_publish()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.status = 'published'
    and not exists (
      select 1 from public.product_images image where image.product_id = new.id
    ) then
    raise exception using errcode = '23514',
      message = 'At least one product image is required before publishing';
  end if;
  return new;
end;
$$;
create trigger products_enforce_image_before_publish
  before insert or update of status on public.products
  for each row execute function public.enforce_product_image_before_publish();

create or replace function public.lock_brand_when_adding_product()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_brand_id uuid;
begin
  select category.brand_id into v_brand_id
  from public.categories category
  where category.id = new.category_id;
  if not found then
    raise exception using errcode = '23503',
      message = 'The product category does not exist';
  end if;

  perform brand.id from public.brands brand
  where brand.id = v_brand_id
  for update;
  return new;
end;
$$;
create trigger products_lock_brand_before_write
  before insert or update of category_id on public.products
  for each row execute function public.lock_brand_when_adding_product();

create or replace function public.prevent_removing_last_published_product_image()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_product_is_published boolean;
  v_image_count integer;
begin
  if pg_catalog.pg_trigger_depth() > 1 then
    return old;
  end if;

  select product.status = 'published'
  into v_product_is_published
  from public.products product
  where product.id = old.product_id
  for update;
  if not found or not v_product_is_published then
    return old;
  end if;

  select count(*) into v_image_count
  from public.product_images image
  where image.product_id = old.product_id;
  if v_image_count <= 1 then
    raise exception using errcode = '23514',
      message = 'A published product must keep at least one image';
  end if;
  return old;
end;
$$;
create trigger product_images_keep_one_for_published_product
  before delete on public.product_images
  for each row execute function public.prevent_removing_last_published_product_image();

create or replace function public.prevent_deleting_product_with_catalog_files()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if exists (
    select 1
    from public.categories category
    join storage.objects object
      on object.bucket_id = 'furniture-1a005.appspot.com'
      and object.name like (
        'brands/' || category.brand_id::text || '/products/' || old.id::text || '/%'
      )
    where category.id = old.category_id
  ) then
    raise exception using errcode = '23514',
      message = 'Remove the product files from Storage before deleting the product';
  end if;

  if exists (
    select 1
    from public.product_images image
    join storage.objects object
      on object.bucket_id = 'furniture-1a005.appspot.com'
      and object.name = image.storage_path
    where image.product_id = old.id
  ) then
    raise exception using errcode = '23514',
      message = 'Remove the product images from Storage before deleting the product';
  end if;
  return old;
end;
$$;
create trigger products_prevent_orphaned_storage_files
  before delete on public.products
  for each row execute function public.prevent_deleting_product_with_catalog_files();

create or replace function public.prevent_deleting_category_with_catalog_files()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if exists (
    select 1 from storage.objects object
    where object.bucket_id = 'furniture-1a005.appspot.com'
      and object.name like (
        'brands/' || old.brand_id::text || '/categories/' || old.id::text || '/%'
      )
  ) then
    raise exception using errcode = '23514',
      message = 'Remove category files from Storage before deleting the category';
  end if;

  if old.image_path is not null and exists (
    select 1 from storage.objects object
    where object.bucket_id = 'furniture-1a005.appspot.com' and object.name = old.image_path
  ) then
    raise exception using errcode = '23514',
      message = 'Remove the category image from Storage before deleting the category';
  end if;

  if exists (
    select 1
    from public.products product
    join storage.objects object
      on object.bucket_id = 'furniture-1a005.appspot.com'
      and object.name like (
        'brands/' || old.brand_id::text || '/products/' || product.id::text || '/%'
      )
    where product.category_id = old.id
  ) then
    raise exception using errcode = '23514',
      message = 'Remove product images from Storage before deleting the category';
  end if;
  return old;
end;
$$;
create trigger categories_prevent_orphaned_storage_files
  before delete on public.categories
  for each row execute function public.prevent_deleting_category_with_catalog_files();

create or replace function public.prevent_deleting_brand_with_catalog_files()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if exists (
    select 1 from storage.objects object
    where object.bucket_id = 'furniture-1a005.appspot.com'
      and object.name like 'brands/' || old.id::text || '/%'
  ) then
    raise exception using errcode = '23514',
      message = 'Remove all brand files from Storage before deleting the brand';
  end if;
  return old;
end;
$$;
create trigger brands_prevent_orphaned_storage_files
  before delete on public.brands
  for each row execute function public.prevent_deleting_brand_with_catalog_files();

create or replace function public.prevent_deleting_partition_with_catalog_files()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if exists (
    select 1 from storage.objects object
    where object.bucket_id = 'furniture-1a005.appspot.com'
      and object.name like 'partitions/' || old.id::text || '/%'
  ) then
    raise exception using errcode = '23514',
      message = 'Remove partition files from Storage before deleting the partition';
  end if;
  return old;
end;
$$;
create trigger partitions_prevent_orphaned_storage_files
  before delete on public.partitions
  for each row execute function public.prevent_deleting_partition_with_catalog_files();

create or replace function public.validate_product_image_storage_path()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_brand_id uuid;
begin
  select category.brand_id into v_brand_id
  from public.products product
  join public.categories category on category.id = product.category_id
  where product.id = new.product_id;

  if not found then
    raise exception using errcode = '23503',
      message = 'The product does not exist';
  end if;

  if new.storage_path not like (
    'brands/' || v_brand_id::text || '/products/' || new.product_id::text || '/%'
  ) then
    raise exception using errcode = '23514',
      message = 'The product image path must be inside the brand storage folder';
  end if;

  if not exists (
    select 1 from storage.objects object
    where object.bucket_id = 'furniture-1a005.appspot.com'
      and object.name = new.storage_path
  ) then
    raise exception using errcode = '23514',
      message = 'Upload the product image before adding it to the catalog';
  end if;
  return new;
end;
$$;
create trigger product_images_validate_storage_path
  before insert or update of storage_path, product_id on public.product_images
  for each row execute function public.validate_product_image_storage_path();

create or replace function public.prevent_delivery_zone_overlap()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  perform brand.id
  from public.brands brand
  where brand.id = new.brand_id
  for update;
  if not found then
    raise exception using errcode = '23503',
      message = 'The delivery zone brand does not exist';
  end if;

  if exists (
    select 1
    from public.brand_delivery_zones existing_zone
    where existing_zone.brand_id = new.brand_id
      and existing_zone.id is distinct from new.id
      and extensions.st_relate(existing_zone.boundary, new.boundary, 'T********')
  ) then
    raise exception using errcode = '23P01',
      message = 'Delivery zones for the same brand cannot overlap';
  end if;
  return new;
end;
$$;
create trigger delivery_zones_prevent_overlap
  before insert or update of boundary, brand_id on public.brand_delivery_zones
  for each row execute function public.prevent_delivery_zone_overlap();

create or replace function public.prevent_removing_last_active_delivery_zone()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_brand_is_active boolean;
  v_remaining_zone_count integer;
begin
  if pg_catalog.pg_trigger_depth() > 1 then
    return old;
  end if;

  select brand.status = 'published' or brand.is_open
  into v_brand_is_active
  from public.brands brand
  where brand.id = old.brand_id
  for update;
  if not found or not v_brand_is_active then
    return old;
  end if;

  select count(*) into v_remaining_zone_count
  from public.brand_delivery_zones zone
  where zone.brand_id = old.brand_id;
  if v_remaining_zone_count <= 1 then
    raise exception using errcode = '23514',
      message = 'An open or published brand must keep at least one delivery zone';
  end if;
  return old;
end;
$$;
create trigger delivery_zones_keep_one_for_active_brand
  before delete on public.brand_delivery_zones
  for each row execute function public.prevent_removing_last_active_delivery_zone();

create or replace function public.enforce_product_discount_total()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_other_active_discount_total numeric(7, 2);
  v_new_discount_is_active boolean;
begin
  perform product.id from public.products product
  where product.id = new.product_id for update;

  select coalesce(sum(discount.percentage), 0)
  into v_other_active_discount_total
  from public.product_discounts discount
  where discount.product_id = new.product_id
    and discount.id is distinct from new.id
    and (discount.expires_at is null or discount.expires_at > pg_catalog.now());

  v_new_discount_is_active :=
    new.expires_at is null or new.expires_at > pg_catalog.now();
  if v_new_discount_is_active
    and v_other_active_discount_total + new.percentage > 100 then
    raise exception using errcode = '23514',
      message = 'The total active product discount cannot exceed 100 percent';
  end if;
  return new;
end;
$$;
create trigger product_discounts_enforce_total
  before insert or update of percentage, expires_at on public.product_discounts
  for each row execute function public.enforce_product_discount_total();

alter table public.partitions enable row level security;
alter table public.brands enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.product_images enable row level security;
alter table public.product_discounts enable row level security;
alter table public.brand_delivery_zones enable row level security;
alter table public.partitions force row level security;
alter table public.brands force row level security;
alter table public.categories force row level security;
alter table public.products force row level security;
alter table public.product_images force row level security;
alter table public.product_discounts force row level security;
alter table public.brand_delivery_zones force row level security;

create policy partitions_public_or_admin_read
  on public.partitions for select to anon, authenticated
  using (
    status = 'published'
    or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
  );
create policy partitions_admin_manage
  on public.partitions for all to authenticated
  using ((select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
  with check ((select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

create policy brands_public_owner_or_admin_read
  on public.brands for select to anon, authenticated
  using (
    (
      status = 'published'
      and is_verified
      and exists (
        select 1 from public.partitions catalog_partition
        where catalog_partition.id = brands.partition_id
          and catalog_partition.status = 'published'
      )
    )
    or owner_user_id = (select auth.uid())
    or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
  );
create policy brands_owner_create
  on public.brands for insert to authenticated
  with check (
    owner_user_id = (select auth.uid())
    and (select auth.jwt() ->> 'is_anonymous') = 'false'
    and exists (
      select 1 from public.partitions catalog_partition
      where catalog_partition.id = brands.partition_id
        and catalog_partition.status = 'published'
    )
  );
create policy brands_owner_update
  on public.brands for update to authenticated
  using (
    owner_user_id = (select auth.uid())
    and (select auth.jwt() ->> 'is_anonymous') = 'false'
  )
  with check (
    owner_user_id = (select auth.uid())
    and (select auth.jwt() ->> 'is_anonymous') = 'false'
  );
create policy brands_owner_delete
  on public.brands for delete to authenticated
  using (
    owner_user_id = (select auth.uid())
    and (select auth.jwt() ->> 'is_anonymous') = 'false'
  );

create policy categories_public_owner_or_admin_read
  on public.categories for select to anon, authenticated
  using (
    exists (
      select 1 from public.brands brand
      where brand.id = brand_id
        and (
          (
            categories.status = 'published'
            and brand.status = 'published'
            and brand.is_verified
          )
          or brand.owner_user_id = (select auth.uid())
          or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
        )
    )
  );
create policy categories_owner_manage
  on public.categories for all to authenticated
  using (
    exists (
      select 1 from public.brands brand
      where brand.id = brand_id
        and brand.owner_user_id = (select auth.uid())
        and (select auth.jwt() ->> 'is_anonymous') = 'false'
    )
  )
  with check (
    exists (
      select 1 from public.brands brand
      where brand.id = brand_id
        and brand.owner_user_id = (select auth.uid())
        and (select auth.jwt() ->> 'is_anonymous') = 'false'
    )
  );

create policy products_public_owner_or_admin_read
  on public.products for select to anon, authenticated
  using (
    exists (
      select 1
      from public.categories category
      join public.brands brand on brand.id = category.brand_id
      where category.id = category_id
        and (
          (
            products.status = 'published'
            and
            category.status = 'published'
            and brand.status = 'published'
            and brand.is_verified
          )
          or brand.owner_user_id = (select auth.uid())
          or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
        )
    )
  );
create policy products_owner_manage
  on public.products for all to authenticated
  using (
    exists (
      select 1
      from public.categories category
      join public.brands brand on brand.id = category.brand_id
      where category.id = category_id
        and brand.owner_user_id = (select auth.uid())
        and (select auth.jwt() ->> 'is_anonymous') = 'false'
    )
  )
  with check (
    exists (
      select 1
      from public.categories category
      join public.brands brand on brand.id = category.brand_id
      where category.id = category_id
        and brand.owner_user_id = (select auth.uid())
        and (select auth.jwt() ->> 'is_anonymous') = 'false'
    )
  );

create policy product_images_public_owner_or_admin_read
  on public.product_images for select to anon, authenticated
  using (
    exists (
      select 1
      from public.products product
      join public.categories category on category.id = product.category_id
      join public.brands brand on brand.id = category.brand_id
      where product.id = product_id
        and (
          (
            product.status = 'published'
            and category.status = 'published'
            and brand.status = 'published'
            and brand.is_verified
          )
          or brand.owner_user_id = (select auth.uid())
          or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
        )
    )
  );
create policy product_images_owner_manage
  on public.product_images for all to authenticated
  using (
    exists (
      select 1
      from public.products product
      join public.categories category on category.id = product.category_id
      join public.brands brand on brand.id = category.brand_id
      where product.id = product_id
        and brand.owner_user_id = (select auth.uid())
        and (select auth.jwt() ->> 'is_anonymous') = 'false'
    )
  )
  with check (
    exists (
      select 1
      from public.products product
      join public.categories category on category.id = product.category_id
      join public.brands brand on brand.id = category.brand_id
      where product.id = product_id
        and brand.owner_user_id = (select auth.uid())
        and (select auth.jwt() ->> 'is_anonymous') = 'false'
    )
  );

create policy product_discounts_public_active_read
  on public.product_discounts for select to anon, authenticated
  using (
    (expires_at is null or expires_at > pg_catalog.now())
    and exists (
      select 1
      from public.products product
      join public.categories category on category.id = product.category_id
      join public.brands brand on brand.id = category.brand_id
      where product.id = product_id
        and product.status = 'published'
        and category.status = 'published'
        and brand.status = 'published'
        and brand.is_verified
    )
  );
create policy product_discounts_owner_read
  on public.product_discounts for select to authenticated
  using (
    exists (
      select 1
      from public.products product
      join public.categories category on category.id = product.category_id
      join public.brands brand on brand.id = category.brand_id
      where product.id = product_id
        and brand.owner_user_id = (select auth.uid())
    )
  );
create policy product_discounts_owner_manage
  on public.product_discounts for all to authenticated
  using (
    exists (
      select 1
      from public.products product
      join public.categories category on category.id = product.category_id
      join public.brands brand on brand.id = category.brand_id
      where product.id = product_id
        and brand.owner_user_id = (select auth.uid())
        and (select auth.jwt() ->> 'is_anonymous') = 'false'
    )
  )
  with check (
    exists (
      select 1
      from public.products product
      join public.categories category on category.id = product.category_id
      join public.brands brand on brand.id = category.brand_id
      where product.id = product_id
        and brand.owner_user_id = (select auth.uid())
        and (select auth.jwt() ->> 'is_anonymous') = 'false'
    )
  );

create policy delivery_zones_public_owner_or_admin_read
  on public.brand_delivery_zones for select to anon, authenticated
  using (
    exists (
      select 1 from public.brands brand
      where brand.id = brand_id
        and (
          (brand.status = 'published' and brand.is_verified)
          or brand.owner_user_id = (select auth.uid())
          or (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
        )
    )
  );
create policy delivery_zones_owner_manage
  on public.brand_delivery_zones for all to authenticated
  using (
    exists (
      select 1 from public.brands brand
      where brand.id = brand_id
        and brand.owner_user_id = (select auth.uid())
        and (select auth.jwt() ->> 'is_anonymous') = 'false'
    )
  )
  with check (
    exists (
      select 1 from public.brands brand
      where brand.id = brand_id
        and brand.owner_user_id = (select auth.uid())
        and (select auth.jwt() ->> 'is_anonymous') = 'false'
    )
  );

revoke all on table public.partitions from public, anon, authenticated;
revoke all on table public.brands from public, anon, authenticated;
revoke all on table public.categories from public, anon, authenticated;
revoke all on table public.products from public, anon, authenticated;
revoke all on table public.product_images from public, anon, authenticated;
revoke all on table public.product_discounts from public, anon, authenticated;
revoke all on table public.brand_delivery_zones from public, anon, authenticated;

grant select on public.partitions to anon, authenticated;
grant insert (name, image_path, status, admin_sort_order)
  on public.partitions to authenticated;
grant update (name, image_path, status, admin_sort_order)
  on public.partitions to authenticated;
grant delete on public.partitions to authenticated;
grant select on public.brands to anon, authenticated;
grant insert (
  partition_id, name, description, image_path, cover_image_path,
  phone_number, phone_country_code, phone_country_key, email, written_address,
  location, currency_code, delivery_fee, delivery_time_from_minutes,
  delivery_time_to_minutes, status, is_open
) on public.brands to authenticated;
grant update (
  name, description, image_path, cover_image_path, phone_number,
  phone_country_code, phone_country_key, email, written_address, location,
  currency_code, delivery_fee, delivery_time_from_minutes,
  delivery_time_to_minutes, status, is_open
) on public.brands to authenticated;
grant delete on public.brands to authenticated;

grant select on public.categories to anon, authenticated;
grant insert (brand_id, name, image_path, status, display_order)
  on public.categories to authenticated;
grant update (name, image_path, status, display_order)
  on public.categories to authenticated;
grant delete on public.categories to authenticated;
grant select on public.products to anon, authenticated;
grant insert (
  category_id, name, description, price, max_order_quantity, status, display_order
) on public.products to authenticated;
grant update (name, description, price, max_order_quantity, status, display_order)
  on public.products to authenticated;
grant delete on public.products to authenticated;
grant select on public.product_images to anon, authenticated;
grant insert (product_id, storage_path, display_order)
  on public.product_images to authenticated;
grant update (display_order) on public.product_images to authenticated;
grant delete on public.product_images to authenticated;
grant select on public.product_discounts to anon, authenticated;
grant insert (product_id, percentage, expires_at)
  on public.product_discounts to authenticated;
grant update (percentage, expires_at)
  on public.product_discounts to authenticated;
grant delete on public.product_discounts to authenticated;
grant select on public.brand_delivery_zones to anon, authenticated;
grant insert (
  brand_id, name, boundary, delivery_fee_override,
  delivery_time_from_minutes_override, delivery_time_to_minutes_override
) on public.brand_delivery_zones to authenticated;
grant update (
  name, boundary, delivery_fee_override,
  delivery_time_from_minutes_override, delivery_time_to_minutes_override
) on public.brand_delivery_zones to authenticated;
grant delete on public.brand_delivery_zones to authenticated;

grant all on table public.partitions to service_role;
grant all on table public.brands to service_role;
grant all on table public.categories to service_role;
grant all on table public.products to service_role;
grant all on table public.product_images to service_role;
grant all on table public.product_discounts to service_role;
grant all on table public.brand_delivery_zones to service_role;

grant select, insert, delete on storage.objects to authenticated;

create or replace function public.set_brand_verification(
  p_brand_id uuid,
  p_is_verified boolean
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (auth.jwt() -> 'app_metadata' ->> 'role') is distinct from 'admin' then
    raise exception using errcode = '42501',
      message = 'Only an administrator can change brand verification';
  end if;

  update public.brands
  set is_verified = p_is_verified
  where id = p_brand_id;
  if not found then
    raise exception using errcode = 'P0002',
      message = 'The brand does not exist';
  end if;
end;
$$;
revoke all on function public.set_brand_verification(uuid, boolean)
  from public, anon, authenticated;
grant execute on function public.set_brand_verification(uuid, boolean)
  to authenticated;

create or replace function public.get_delivery_quote(
  p_brand_id uuid,
  p_latitude double precision,
  p_longitude double precision
)
returns table (
  zone_id uuid,
  currency_code text,
  delivery_fee numeric,
  delivery_time_from_minutes integer,
  delivery_time_to_minutes integer
)
language plpgsql
set search_path = ''
as $$
begin
  if p_latitude is null or p_latitude not between -90 and 90
    or p_longitude is null or p_longitude not between -180 and 180 then
    raise exception using errcode = '22023',
      message = 'The delivery coordinates are invalid';
  end if;

  return query
  select
    zone.id,
    brand.currency_code,
    coalesce(zone.delivery_fee_override, brand.delivery_fee),
    coalesce(
      zone.delivery_time_from_minutes_override,
      brand.delivery_time_from_minutes
    ),
    coalesce(
      zone.delivery_time_to_minutes_override,
      brand.delivery_time_to_minutes
    )
  from public.brands brand
  join public.brand_delivery_zones zone on zone.brand_id = brand.id
  where brand.id = p_brand_id
    and brand.status = 'published'
    and brand.is_verified
    and extensions.st_covers(
      zone.boundary,
      extensions.st_setsrid(
        extensions.st_makepoint(p_longitude, p_latitude), 4326
      )
    )
  order by zone.id
  limit 1;
end;
$$;
revoke all on function public.get_delivery_quote(uuid, double precision, double precision)
  from public;
grant execute on function public.get_delivery_quote(uuid, double precision, double precision)
  to anon, authenticated;

create policy catalog_images_owner_or_admin_read
  on storage.objects for select to authenticated
  using (
    bucket_id = 'furniture-1a005.appspot.com'
    and (
      (
        (storage.foldername(objects.name))[1] = 'brands'
        and exists (
          select 1 from public.brands brand
          where brand.id::text = (storage.foldername(objects.name))[2]
            and brand.owner_user_id = (select auth.uid())
        )
      )
      or (
        (storage.foldername(objects.name))[1] = 'partitions'
        and (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
        and exists (
          select 1 from public.partitions catalog_partition
          where catalog_partition.id::text = (storage.foldername(objects.name))[2]
        )
      )
    )
  );
create policy catalog_images_owner_or_admin_insert
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'furniture-1a005.appspot.com'
    and (
      (
        (storage.foldername(objects.name))[1] = 'brands'
        and exists (
          select 1 from public.brands brand
          where brand.id::text = (storage.foldername(objects.name))[2]
            and brand.owner_user_id = (select auth.uid())
        )
      )
      or (
        (storage.foldername(objects.name))[1] = 'partitions'
        and (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
        and exists (
          select 1 from public.partitions catalog_partition
          where catalog_partition.id::text = (storage.foldername(objects.name))[2]
        )
      )
    )
  );
create policy catalog_images_owner_or_admin_delete_unreferenced
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'furniture-1a005.appspot.com'
    and (
      (
        (storage.foldername(objects.name))[1] = 'brands'
        and exists (
          select 1 from public.brands brand
          where brand.id::text = (storage.foldername(objects.name))[2]
            and brand.owner_user_id = (select auth.uid())
        )
      )
      or (
        (storage.foldername(objects.name))[1] = 'partitions'
        and (select auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
      )
    )
    and not exists (
      select 1 from public.partitions catalog_partition
      where catalog_partition.image_path = objects.name
      union all
      select 1 from public.brands brand
      where brand.image_path = objects.name
        or brand.cover_image_path = objects.name
      union all
      select 1 from public.categories category
      where category.image_path = objects.name
      union all
      select 1 from public.product_images image
      where image.storage_path = objects.name
    )
  );

commit;
