create or replace function public.get_trip_driver_public_details(p_trip_id uuid)
returns table (
  driver_name text,
  driver_phone text,
  vehicle_type text,
  vehicle_number text,
  profile_photo_path text
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    p.full_name,
    p.phone,
    d.vehicle_type,
    d.vehicle_number,
    d.profile_photo_path
  from public.trips t
  join public.drivers d on d.id = t.driver_id
  join public.profiles p on p.id = d.id
  where t.id = p_trip_id
    and t.customer_id = (select auth.uid())
    and t.driver_id is not null
    and t.status in ('accepted', 'arrived', 'in_progress', 'completed', 'cancelled');
$$;

revoke all on function public.get_trip_driver_public_details(uuid) from public;
revoke all on function public.get_trip_driver_public_details(uuid) from anon;
grant execute on function public.get_trip_driver_public_details(uuid) to authenticated;
