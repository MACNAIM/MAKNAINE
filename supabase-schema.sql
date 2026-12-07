-- Run this in the Supabase SQL Editor for the MAKNAI beat store.
create table if not exists public.beats (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  genre text,
  bpm integer,
  musical_key text,
  price_label text,
  cover_url text not null,
  preview_url text not null,
  published boolean not null default false,
  created_at timestamptz not null default now()
);
alter table public.beats enable row level security;
create policy "Public can read published beats" on public.beats
  for select using (published = true or auth.uid() = owner_id);
create policy "Owner can insert own beats" on public.beats
  for insert to authenticated with check (auth.uid() = owner_id);
create policy "Owner can update own beats" on public.beats
  for update to authenticated using (auth.uid() = owner_id) with check (auth.uid() = owner_id);
create policy "Owner can delete own beats" on public.beats
  for delete to authenticated using (auth.uid() = owner_id);

insert into storage.buckets (id, name, public) values
  ('beat-covers','beat-covers',true),
  ('beat-previews','beat-previews',true)
on conflict (id) do nothing;
create policy "Public can view beat media" on storage.objects
  for select using (bucket_id in ('beat-covers','beat-previews'));
create policy "Owner can upload beat media" on storage.objects
  for insert to authenticated with check (
    bucket_id in ('beat-covers','beat-previews')
    and (storage.foldername(name))[1] = auth.uid()::text
  );
create policy "Owner can delete beat media" on storage.objects
  for delete to authenticated using (
    bucket_id in ('beat-covers','beat-previews')
    and (storage.foldername(name))[1] = auth.uid()::text
  );
