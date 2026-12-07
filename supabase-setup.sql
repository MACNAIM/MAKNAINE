-- MAKNAI beat store setup
-- 1) Create a Supabase project.
-- 2) Replace YOUR_ADMIN_EMAIL below with the email you will use to log in.
-- 3) Run this entire script in Supabase SQL Editor.
create table if not exists public.beats (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  bpm integer,
  musical_key text,
  price numeric(8,2),
  audio_url text not null,
  cover_url text,
  published boolean not null default true,
  created_at timestamptz not null default now()
);
alter table public.beats enable row level security;
drop policy if exists "Public can view published beats" on public.beats;
create policy "Public can view published beats" on public.beats for select using (published = true);
drop policy if exists "Owner can manage beats" on public.beats;
create policy "Owner can manage beats" on public.beats for all
using (auth.jwt() ->> 'email' = 'YOUR_ADMIN_EMAIL')
with check (auth.jwt() ->> 'email' = 'YOUR_ADMIN_EMAIL');
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('beats','beats',true,52428800,array['audio/mpeg','audio/wav','audio/x-wav','image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=true, file_size_limit=52428800;
drop policy if exists "Public can read beat files" on storage.objects;
create policy "Public can read beat files" on storage.objects for select using (bucket_id='beats');
drop policy if exists "Owner can upload beat files" on storage.objects;
create policy "Owner can upload beat files" on storage.objects for insert
with check (bucket_id='beats' and (select email from auth.users where id=auth.uid())='YOUR_ADMIN_EMAIL');
drop policy if exists "Owner can delete beat files" on storage.objects;
create policy "Owner can delete beat files" on storage.objects for delete
using (bucket_id='beats' and (select email from auth.users where id=auth.uid())='YOUR_ADMIN_EMAIL');
