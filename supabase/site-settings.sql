-- Editable homepage settings for AUP School Kunnumkai.
create table if not exists public.site_settings (
  key text primary key,
  value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.site_settings enable row level security;
drop policy if exists "public read site settings" on public.site_settings;
create policy "public read site settings" on public.site_settings for select using (true);
drop policy if exists "admins manage site settings" on public.site_settings;
create policy "admins manage site settings" on public.site_settings for all using (public.is_site_admin()) with check (public.is_site_admin());
insert into public.site_settings(key,value) values
('homepage', jsonb_build_object(
 'school_name','AUP SCHOOL KUNNUMKAI',
 'location','Kunnumkai, Kerala',
 'start_year',1976,
 'end_year',2026,
 'jubilee_title','Golden Jubilee',
 'jubilee_subtitle','Celebrating 50 Years of Learning, Service and Community',
 'phone','0467-2245779',
 'email','aupskunnumkai@gmail.com',
 'classes',jsonb_build_array(5,6,7)
))
on conflict (key) do nothing;
