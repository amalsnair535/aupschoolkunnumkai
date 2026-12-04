-- Web Push subscriptions. The Edge Function uses the service-role key; no browser role can read subscriptions.
create table if not exists public.push_subscriptions (
 endpoint text primary key,
 subscription jsonb not null,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
alter table public.push_subscriptions enable row level security;
-- Intentionally no anon/authenticated policies. Only the Edge Function service role accesses this table.
