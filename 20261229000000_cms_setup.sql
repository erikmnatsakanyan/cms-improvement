-- CMS settings: anyone can read, only the admin user can write
create table if not exists public.cms_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now()
);
alter table public.cms_settings enable row level security;
grant select on public.cms_settings to anon, authenticated;
grant insert, update on public.cms_settings to authenticated;

drop policy if exists "read settings" on public.cms_settings;
create policy "read settings" on public.cms_settings for select using (true);
drop policy if exists "admin insert settings" on public.cms_settings;
create policy "admin insert settings" on public.cms_settings for insert to authenticated
  with check (auth.uid() = '04ffe223-2083-4844-b86a-b73403b77f92');
drop policy if exists "admin update settings" on public.cms_settings;
create policy "admin update settings" on public.cms_settings for update to authenticated
  using (auth.uid() = '04ffe223-2083-4844-b86a-b73403b77f92')
  with check (auth.uid() = '04ffe223-2083-4844-b86a-b73403b77f92');

-- Public bucket for GIFs and logos, 1 MB per file
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('cms-media', 'cms-media', true, 1048576,
        array['image/png','image/gif','image/webp','image/svg+xml'])
on conflict (id) do update set public = excluded.public,
  file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "admin read media" on storage.objects;
create policy "admin read media" on storage.objects for select to authenticated
  using (bucket_id = 'cms-media' and auth.uid() = '04ffe223-2083-4844-b86a-b73403b77f92');
drop policy if exists "admin add media" on storage.objects;
create policy "admin add media" on storage.objects for insert to authenticated
  with check (bucket_id = 'cms-media' and auth.uid() = '04ffe223-2083-4844-b86a-b73403b77f92');
drop policy if exists "admin replace media" on storage.objects;
create policy "admin replace media" on storage.objects for update to authenticated
  using (bucket_id = 'cms-media' and auth.uid() = '04ffe223-2083-4844-b86a-b73403b77f92')
  with check (bucket_id = 'cms-media' and auth.uid() = '04ffe223-2083-4844-b86a-b73403b77f92');

-- Check: should return one row
select id, public from storage.buckets where id = 'cms-media';
