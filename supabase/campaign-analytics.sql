-- Golden Jubilee campaign analytics. Run once in the Supabase SQL Editor.
-- Stores anonymous event counts only; no photos or contact details are collected.
create table if not exists public.campaign_events (
 id bigint generated always as identity primary key,
 visitor_id uuid not null,
 event_type text not null check (event_type in ('visit','download','share')),
 created_at timestamptz not null default now()
);
create index if not exists campaign_events_created_at_idx on public.campaign_events (created_at);
create index if not exists campaign_events_visitor_id_idx on public.campaign_events (visitor_id);
alter table public.campaign_events enable row level security;
drop policy if exists "public can record campaign events" on public.campaign_events;
create policy "public can record campaign events" on public.campaign_events for insert to anon, authenticated with check (event_type in ('visit','download','share') and visitor_id is not null);
drop policy if exists "admins can read campaign events" on public.campaign_events;
create policy "admins can read campaign events" on public.campaign_events for select to authenticated using (public.is_site_admin());
create or replace function public.get_campaign_stats()
returns table (visits bigint, unique_visitors bigint, downloads bigint, shares bigint)
language sql stable security definer set search_path = public
as $$ select count(*) filter (where event_type='visit'), count(distinct visitor_id) filter (where event_type='visit'), count(*) filter (where event_type='download'), count(*) filter (where event_type='share') from public.campaign_events where public.is_site_admin(); $$;
revoke all on function public.get_campaign_stats() from public;
grant execute on function public.get_campaign_stats() to authenticated;
