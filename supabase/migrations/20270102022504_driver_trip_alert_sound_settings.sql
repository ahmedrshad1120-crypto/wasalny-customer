alter table public.app_settings
  add column if not exists trip_alert_sound_path text,
  add column if not exists trip_alert_sound_enabled boolean not null default true;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'trip-alert-sounds',
  'trip-alert-sounds',
  true,
  10485760,
  array['audio/mpeg','audio/mp3','audio/wav','audio/x-wav','audio/ogg','audio/aac','audio/mp4']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Active admins manage trip alert sounds" on storage.objects;
create policy "Active admins manage trip alert sounds"
on storage.objects
for all
to authenticated
using (
  bucket_id = 'trip-alert-sounds'
  and public.is_active_wasalny_admin()
)
with check (
  bucket_id = 'trip-alert-sounds'
  and public.is_active_wasalny_admin()
);
