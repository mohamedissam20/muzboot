begin;

create or replace function public.enforce_brand_publication_requirements()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.image_path is not null
    and new.image_path not like (
      'partitions/' || new.partition_id::text || '/brands/' || new.id::text || '/%'
    ) then
    raise exception using errcode = '23514',
      message = 'The brand image path must be inside its partition and brand storage folders';
  end if;

  if new.cover_image_path is not null
    and new.cover_image_path not like (
      'partitions/' || new.partition_id::text || '/brands/' || new.id::text || '/%'
    ) then
    raise exception using errcode = '23514',
      message = 'The brand cover path must be inside its partition and brand storage folders';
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

create or replace function public.enforce_category_publication_requirements()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.image_path is not null and not exists (
    select 1
    from public.brands brand
    where brand.id = new.brand_id
      and new.image_path like (
        'partitions/' || brand.partition_id::text || '/brands/' || brand.id::text ||
        '/categories/' || new.id::text || '/%'
      )
  ) then
    raise exception using errcode = '23514',
      message = 'The category image path must be inside its partition, brand, and category storage folders';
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

create or replace function public.prevent_deleting_product_with_catalog_files()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if exists (
    select 1
    from public.categories category
    join public.brands brand on brand.id = category.brand_id
    join storage.objects object
      on object.bucket_id = 'furniture-1a005.appspot.com'
      and object.name like (
        'partitions/' || brand.partition_id::text || '/brands/' || brand.id::text ||
        '/categories/' || category.id::text || '/products/' || old.id::text || '/%'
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

create or replace function public.prevent_deleting_category_with_catalog_files()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_partition_id uuid;
begin
  select brand.partition_id into v_partition_id
  from public.brands brand
  where brand.id = old.brand_id;

  if exists (
    select 1 from storage.objects object
    where object.bucket_id = 'furniture-1a005.appspot.com'
      and object.name like (
        'partitions/' || v_partition_id::text || '/brands/' || old.brand_id::text ||
        '/categories/' || old.id::text || '/%'
      )
  ) then
    raise exception using errcode = '23514',
      message = 'Remove category files from Storage before deleting the category';
  end if;

  if old.image_path is not null and exists (
    select 1 from storage.objects object
    where object.bucket_id = 'furniture-1a005.appspot.com'
      and object.name = old.image_path
  ) then
    raise exception using errcode = '23514',
      message = 'Remove the category image from Storage before deleting the category';
  end if;

  if exists (
    select 1
    from public.products product
    join public.categories category on category.id = product.category_id
    join public.brands brand on brand.id = category.brand_id
    join storage.objects object
      on object.bucket_id = 'furniture-1a005.appspot.com'
      and object.name like (
        'partitions/' || brand.partition_id::text || '/brands/' || brand.id::text ||
        '/categories/' || category.id::text || '/products/' || product.id::text || '/%'
      )
    where product.category_id = old.id
  ) then
    raise exception using errcode = '23514',
      message = 'Remove product images from Storage before deleting the category';
  end if;
  return old;
end;
$$;

create or replace function public.prevent_deleting_brand_with_catalog_files()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if exists (
    select 1 from storage.objects object
    where object.bucket_id = 'furniture-1a005.appspot.com'
      and object.name like (
        'partitions/' || old.partition_id::text || '/brands/' || old.id::text || '/%'
      )
  ) then
    raise exception using errcode = '23514',
      message = 'Remove all brand files from Storage before deleting the brand';
  end if;
  return old;
end;
$$;

create or replace function public.validate_product_image_storage_path()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_partition_id uuid;
  v_brand_id uuid;
  v_category_id uuid;
begin
  select brand.partition_id, brand.id, category.id
  into v_partition_id, v_brand_id, v_category_id
  from public.products product
  join public.categories category on category.id = product.category_id
  join public.brands brand on brand.id = category.brand_id
  where product.id = new.product_id;

  if not found then
    raise exception using errcode = '23503',
      message = 'The product does not exist';
  end if;

  if new.storage_path not like (
    'partitions/' || v_partition_id::text || '/brands/' || v_brand_id::text ||
    '/categories/' || v_category_id::text || '/products/' || new.product_id::text || '/%'
  ) then
    raise exception using errcode = '23514',
      message = 'The product image path must be inside its partition, brand, category, and product storage folders';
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

drop policy if exists catalog_images_owner_or_admin_read on storage.objects;
drop policy if exists catalog_images_owner_or_admin_insert on storage.objects;
drop policy if exists catalog_images_owner_or_admin_delete_unreferenced on storage.objects;

create policy catalog_images_owner_or_admin_read
  on storage.objects for select to authenticated
  using (
    bucket_id = 'furniture-1a005.appspot.com'
    and (
      exists (
        select 1 from public.brands brand
        where (storage.foldername(objects.name))[1] = 'partitions'
          and (storage.foldername(objects.name))[2] = brand.partition_id::text
          and (storage.foldername(objects.name))[3] = 'brands'
          and (storage.foldername(objects.name))[4] = brand.id::text
          and brand.owner_user_id = (select auth.uid())
      )
      or (
        (storage.foldername(objects.name))[1] = 'partitions'
        and (storage.foldername(objects.name))[3] is null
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
      exists (
        select 1 from public.brands brand
        where (storage.foldername(objects.name))[1] = 'partitions'
          and (storage.foldername(objects.name))[2] = brand.partition_id::text
          and (storage.foldername(objects.name))[3] = 'brands'
          and (storage.foldername(objects.name))[4] = brand.id::text
          and brand.owner_user_id = (select auth.uid())
      )
      or (
        (storage.foldername(objects.name))[1] = 'partitions'
        and (storage.foldername(objects.name))[3] is null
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
      exists (
        select 1 from public.brands brand
        where (storage.foldername(objects.name))[1] = 'partitions'
          and (storage.foldername(objects.name))[2] = brand.partition_id::text
          and (storage.foldername(objects.name))[3] = 'brands'
          and (storage.foldername(objects.name))[4] = brand.id::text
          and brand.owner_user_id = (select auth.uid())
      )
      or (
        (storage.foldername(objects.name))[1] = 'partitions'
        and (storage.foldername(objects.name))[3] is null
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
