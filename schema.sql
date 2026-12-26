-- PhysicsHub — Supabase Schema & Security Setup
-- Run once in: Supabase Dashboard -> SQL Editor -> New Query

-- 1. Two-row live status & last_seen table
create table if not exists public.user_status (
  role text primary key check (role in ('me', 'her')),
  state text not null default 'offline' check (state in ('online', 'away', 'offline')),
  activity text not null default 'Offline',
  safety_label text not null default 'Available',
  safety_dot text not null default 'bg-emerald-400',
  last_seen timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

insert into public.user_status (role, state, activity)
values ('me', 'offline', 'Offline'), ('her', 'offline', 'Offline')
on conflict (role) do nothing;

-- 2. Messages, Reels, and Shared Gallery tables
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  sender text not null check (sender in ('me', 'her')),
  text text,
  image_url text,
  reel_url text,
  reactions text[] not null default '{}',
  created_at timestamptz not null default now()
);

create table if not exists public.reels (
  id uuid primary key default gen_random_uuid(),
  author text not null check (author in ('me', 'her')),
  category text not null default 'Funny',
  caption text not null,
  youtube_id text,
  video_url text,
  likes int not null default 0,
  liked_by text[] not null default '{}',
  created_at timestamptz not null default now()
);

create table if not exists public.gallery (
  id uuid primary key default gen_random_uuid(),
  author text not null check (author in ('me', 'her')),
  caption text not null default '',
  image_url text not null,
  likes int not null default 0,
  liked_by text[] not null default '{}',
  created_at timestamptz not null default now()
);

-- 3. Enable Supabase Realtime replication
alter publication supabase_realtime add table public.user_status;
alter publication supabase_realtime add table public.messages;
alter publication supabase_realtime add table public.reels;
alter publication supabase_realtime add table public.gallery;

-- 4. Media Storage bucket
insert into storage.buckets (id, name, public)
values ('hub-media', 'hub-media', true)
on conflict (id) do nothing;

-- 5. Server-side passcode verification (replace placeholder codes!)
create table if not exists public.secret_codes (
  code text primary key,
  role text not null unique check (role in ('me', 'her'))
);

delete from public.secret_codes;
insert into public.secret_codes (code, role) values
  ('1111', 'me'),
  ('2222', 'her');

create or replace function public.verify_unlock_code(input_code text)
returns text
language sql
security definer
set search_path = public
as $$
  select role from public.secret_codes where code = input_code limit 1;
$$;

grant execute on function public.verify_unlock_code(text) to anon, authenticated;

-- 6. Explicit API grants (required when automatic table grants are disabled)
grant usage on schema public to anon, authenticated;
grant all on table public.user_status to anon, authenticated;
grant all on table public.messages to anon, authenticated;
grant all on table public.reels to anon, authenticated;
grant all on table public.gallery to anon, authenticated;

-- 7. Row-Level Security (RLS)
alter table public.secret_codes enable row level security;
alter table public.user_status enable row level security;
alter table public.messages enable row level security;
alter table public.reels enable row level security;
alter table public.gallery enable row level security;

create policy "status_all" on public.user_status for all to anon, authenticated using (true) with check (true);
create policy "messages_all" on public.messages for all to anon, authenticated using (true) with check (true);
create policy "reels_all" on public.reels for all to anon, authenticated using (true) with check (true);
create policy "gallery_all" on public.gallery for all to anon, authenticated using (true) with check (true);

create policy "hub_media_select" on storage.objects for select to anon, authenticated using (bucket_id = 'hub-media');
create policy "hub_media_insert" on storage.objects for insert to anon, authenticated with check (bucket_id = 'hub-media');
create policy "hub_media_delete" on storage.objects for delete to anon, authenticated using (bucket_id = 'hub-media');
