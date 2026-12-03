-- Run this in Supabase SQL Editor.
create table if not exists public.notices (
 id uuid primary key default gen_random_uuid(), title text not null, body text not null,
 created_at timestamptz not null default now()
);
create table if not exists public.resources (
 id uuid primary key default gen_random_uuid(), class_no integer not null check(class_no in (5,6,7)),
 subject text not null, title text not null, url text not null, created_at timestamptz not null default now()
);
create table if not exists public.gallery (
 id uuid primary key default gen_random_uuid(), caption text not null default '', image_url text not null,
 storage_path text, created_at timestamptz not null default now()
);
-- Admin allow-list. Add the authenticated admin's UUID after creating their account.
create table if not exists public.site_admins (
 user_id uuid primary key references auth.users(id) on delete cascade
);
create or replace function public.is_site_admin()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.site_admins where user_id=auth.uid()) $$;
alter table public.notices enable row level security;
alter table public.resources enable row level security;
alter table public.gallery enable row level security;
alter table public.site_admins enable row level security;
-- Public read access
create policy "public read notices" on public.notices for select using(true);
create policy "public read resources" on public.resources for select using(true);
create policy "public read gallery" on public.gallery for select using(true);
-- Admin-only changes
create policy "admins manage notices" on public.notices for all using(public.is_site_admin()) with check(public.is_site_admin());
create policy "admins manage resources" on public.resources for all using(public.is_site_admin()) with check(public.is_site_admin());
create policy "admins manage gallery" on public.gallery for all using(public.is_site_admin()) with check(public.is_site_admin());
-- Admin list is readable only by the matching user; do not expose admin membership publicly.
create policy "admin reads own membership" on public.site_admins for select using(user_id=auth.uid());

-- Homepage carousel slides (managed by staff)
create table if not exists public.carousel_slides (
 id uuid primary key default gen_random_uuid(),
 headline text not null,
 content text not null default '',
 image_url text not null,
 storage_path text,
 created_at timestamptz not null default now()
);
alter table public.carousel_slides enable row level security;
drop policy if exists "public read carousel slides" on public.carousel_slides;
create policy "public read carousel slides" on public.carousel_slides for select using(true);
drop policy if exists "admins manage carousel slides" on public.carousel_slides;
create policy "admins manage carousel slides" on public.carousel_slides for all using(public.is_site_admin()) with check(public.is_site_admin());

-- Optional storage_path records which uploaded PDF belongs to each resource.
alter table public.resources add column if not exists storage_path text;

-- Storage bucket: create it in dashboard as public bucket named school-gallery.
-- Storage RLS policies (bucket should be created before these):
create policy "public view school gallery" on storage.objects for select using(bucket_id='school-gallery');
create policy "admins upload school gallery" on storage.objects for insert with check(bucket_id='school-gallery' and public.is_site_admin());
create policy "admins update school gallery" on storage.objects for update using(bucket_id='school-gallery' and public.is_site_admin()) with check(bucket_id='school-gallery' and public.is_site_admin());
create policy "admins delete school gallery" on storage.objects for delete using(bucket_id='school-gallery' and public.is_site_admin());

-- Media attachments for notices and gallery (run this migration on an existing database).
alter table public.notices add column if not exists media_url text;
alter table public.notices add column if not exists media_type text;
alter table public.notices add column if not exists storage_path text;
alter table public.gallery add column if not exists media_url text;
alter table public.gallery add column if not exists media_type text not null default 'image';
alter table public.gallery alter column image_url drop not null;


-- Golden Jubilee content collection. Run this migration in Supabase SQL Editor.
create table if not exists public.jubilee_items (
 id uuid primary key default gen_random_uuid(),
 item_type text not null check(item_type in ('video','image','notice','text')),
 title text not null default '',
 body text not null default '',
 media_url text,
 media_type text,
 storage_path text,
 created_at timestamptz not null default now()
);
alter table public.jubilee_items enable row level security;
drop policy if exists "public read jubilee items" on public.jubilee_items;
create policy "public read jubilee items" on public.jubilee_items for select using(true);
drop policy if exists "admins manage jubilee items" on public.jubilee_items;
create policy "admins manage jubilee items" on public.jubilee_items for all using(public.is_site_admin()) with check(public.is_site_admin());
