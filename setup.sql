-- For the Love mood wall: run once in the Supabase SQL editor (safe to re-run).
-- Anyone can view the wall; only signed-in accounts with a @thebearwalk.com email can change it.

-- Frames ------------------------------------------------------------------
create table if not exists public.frames (
  id          uuid primary key default gen_random_uuid(),
  kind        text not null check (kind in ('image', 'video')),
  path        text not null,
  thumb       text,
  ar          real not null default 1.78,
  caption     text not null default '',
  kaleido     boolean not null default false,
  sort_order  bigint not null default (extract(epoch from now()) * 1000)::bigint,
  created_at  timestamptz not null default now()
);
alter table public.frames add column if not exists thumb text;
alter table public.frames enable row level security;

drop policy if exists "Mood wall: anyone can view"   on public.frames;
drop policy if exists "Mood wall: team can add"      on public.frames;
drop policy if exists "Mood wall: team can edit"     on public.frames;
drop policy if exists "Mood wall: team can remove"   on public.frames;
create policy "Mood wall: anyone can view" on public.frames for select using (true);
create policy "Mood wall: team can add" on public.frames for insert to authenticated
  with check ((auth.jwt() ->> 'email') ilike '%@thebearwalk.com');
create policy "Mood wall: team can edit" on public.frames for update to authenticated
  using ((auth.jwt() ->> 'email') ilike '%@thebearwalk.com')
  with check ((auth.jwt() ->> 'email') ilike '%@thebearwalk.com');
create policy "Mood wall: team can remove" on public.frames for delete to authenticated
  using ((auth.jwt() ->> 'email') ilike '%@thebearwalk.com');

-- Quotes ------------------------------------------------------------------
create table if not exists public.quotes (
  id           uuid primary key default gen_random_uuid(),
  text         text not null,
  attribution  text not null default '',
  on_wall      boolean not null default true,
  sort_order   bigint not null default (extract(epoch from now()) * 1000)::bigint,
  created_at   timestamptz not null default now()
);
alter table public.quotes enable row level security;

drop policy if exists "Mood wall quotes: anyone can view"  on public.quotes;
drop policy if exists "Mood wall quotes: team can add"     on public.quotes;
drop policy if exists "Mood wall quotes: team can edit"    on public.quotes;
drop policy if exists "Mood wall quotes: team can remove"  on public.quotes;
create policy "Mood wall quotes: anyone can view" on public.quotes for select using (true);
create policy "Mood wall quotes: team can add" on public.quotes for insert to authenticated
  with check ((auth.jwt() ->> 'email') ilike '%@thebearwalk.com');
create policy "Mood wall quotes: team can edit" on public.quotes for update to authenticated
  using ((auth.jwt() ->> 'email') ilike '%@thebearwalk.com')
  with check ((auth.jwt() ->> 'email') ilike '%@thebearwalk.com');
create policy "Mood wall quotes: team can remove" on public.quotes for delete to authenticated
  using ((auth.jwt() ->> 'email') ilike '%@thebearwalk.com');

-- Storage for stills and clips (public to view, 20 MB per file) --------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('mood-wall', 'mood-wall', true, 20971520,
        array['image/jpeg','image/png','image/webp','image/gif','video/mp4','video/webm'])
on conflict (id) do update
  set public = true, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Mood wall media: team can read"   on storage.objects;
drop policy if exists "Mood wall media: team can upload" on storage.objects;
drop policy if exists "Mood wall media: team can update" on storage.objects;
drop policy if exists "Mood wall media: team can remove" on storage.objects;
create policy "Mood wall media: team can read" on storage.objects for select to authenticated
  using (bucket_id = 'mood-wall' and (auth.jwt() ->> 'email') ilike '%@thebearwalk.com');
create policy "Mood wall media: team can upload" on storage.objects for insert to authenticated
  with check (bucket_id = 'mood-wall' and (auth.jwt() ->> 'email') ilike '%@thebearwalk.com');
create policy "Mood wall media: team can update" on storage.objects for update to authenticated
  using (bucket_id = 'mood-wall' and (auth.jwt() ->> 'email') ilike '%@thebearwalk.com');
create policy "Mood wall media: team can remove" on storage.objects for delete to authenticated
  using (bucket_id = 'mood-wall' and (auth.jwt() ->> 'email') ilike '%@thebearwalk.com');

-- Live updates: an open wall refreshes when someone adds a frame or quote ------
do $$
begin
  if not exists (select 1 from pg_publication_tables
                 where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'frames') then
    alter publication supabase_realtime add table public.frames;
  end if;
  if not exists (select 1 from pg_publication_tables
                 where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'quotes') then
    alter publication supabase_realtime add table public.quotes;
  end if;
end $$;
