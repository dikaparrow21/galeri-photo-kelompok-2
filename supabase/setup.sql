
-- 1. Membuat tabel photos
create table if not exists public.photos (
  id bigint generated always as identity primary key,
  title text not null,
  description text,
  image_url text not null,
  image_path text not null,
  created_at timestamptz not null default now()
);

-- 2. Mengaktifkan RLS
alter table public.photos enable row level security;

-- 3. Mengatur hak akses tabel
grant select, insert, update, delete
on public.photos to anon, authenticated;

drop policy if exists "photos_akses_publik" on public.photos;

create policy "photos_akses_publik"
on public.photos
for all
to anon, authenticated
using (true)
with check (true);

-- 4. Mengaktifkan Realtime
do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'photos'
  ) then
    alter publication supabase_realtime
    add table public.photos;
  end if;
end $$;

-- 5. Membuat Storage Bucket photos
insert into storage.buckets (id, name, public)
values ('photos', 'photos', true)
on conflict (id) do update set public = true;

-- 6. Mengatur akses file foto
drop policy if exists "photos_lihat" on storage.objects;
create policy "photos_lihat"
on storage.objects
for select
to anon, authenticated
using (bucket_id = 'photos');

drop policy if exists "photos_unggah" on storage.objects;
create policy "photos_unggah"
on storage.objects
for insert
to anon, authenticated
with check (bucket_id = 'photos');

drop policy if exists "photos_hapus" on storage.objects;
create policy "photos_hapus"
on storage.objects
for delete
to anon, authenticated
using (bucket_id = 'photos');
