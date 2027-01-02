create table public.trip_driver_locations (
  trip_id uuid primary key references public.trips(id) on delete cascade,
  driver_id uuid not null references public.drivers(id) on delete cascade,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  accuracy_m real,
  heading real,
  updated_at timestamptz not null default now()
);

alter table public.trip_driver_locations enable row level security;
grant select, insert, update on public.trip_driver_locations to authenticated;

create policy "Trip participants can read driver location"
on public.trip_driver_locations for select to authenticated
using (
  exists (select 1 from public.trips t
    where t.id = trip_driver_locations.trip_id
      and (t.customer_id = (select auth.uid()) or t.driver_id = (select auth.uid())))
);

create policy "Assigned driver can publish own location"
on public.trip_driver_locations for insert to authenticated
with check (
  driver_id = (select auth.uid())
  and exists (select 1 from public.trips t
    where t.id = trip_driver_locations.trip_id
      and t.driver_id = (select auth.uid())
      and t.status in ('accepted', 'arrived', 'in_progress'))
);

create policy "Assigned driver can update own location"
on public.trip_driver_locations for update to authenticated
using (
  driver_id = (select auth.uid())
  and exists (select 1 from public.trips t
    where t.id = trip_driver_locations.trip_id
      and t.driver_id = (select auth.uid())
      and t.status in ('accepted', 'arrived', 'in_progress'))
)
with check (
  driver_id = (select auth.uid())
  and exists (select 1 from public.trips t
    where t.id = trip_driver_locations.trip_id
      and t.driver_id = (select auth.uid())
      and t.status in ('accepted', 'arrived', 'in_progress'))
);

create or replace function public.set_wasalny_trip_pickup_location(
  p_trip_id uuid, p_latitude double precision, p_longitude double precision
)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  if auth.uid() is null then raise exception 'Authentication required'; end if;
  if p_latitude is null or p_latitude < -90 or p_latitude > 90
     or p_longitude is null or p_longitude < -180 or p_longitude > 180 then
    raise exception 'Invalid pickup coordinates';
  end if;
  update public.trips
  set pickup_lat = p_latitude, pickup_lng = p_longitude, updated_at = now()
  where id = p_trip_id and customer_id = auth.uid() and status = 'requested';
  if not found then raise exception 'Trip not found or cannot be updated'; end if;
end;
$$;

revoke all on function public.set_wasalny_trip_pickup_location(uuid, double precision, double precision) from public;
revoke all on function public.set_wasalny_trip_pickup_location(uuid, double precision, double precision) from anon;
grant execute on function public.set_wasalny_trip_pickup_location(uuid, double precision, double precision) to authenticated;

do $$
begin
  if not exists (select 1 from pg_publication_tables
    where pubname='supabase_realtime' and schemaname='public' and tablename='trip_driver_locations') then
    alter publication supabase_realtime add table public.trip_driver_locations;
  end if;
end $$;
