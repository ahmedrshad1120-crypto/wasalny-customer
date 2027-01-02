alter table public.trips
  add column if not exists search_started_at timestamptz not null default now(),
  add column if not exists search_radius_m integer not null default 100
    check (search_radius_m in (100, 500, 1000, 2000));

create table if not exists public.driver_presence (
  driver_id uuid primary key references public.drivers(id) on delete cascade,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  accuracy_m real,
  updated_at timestamptz not null default now()
);

alter table public.driver_presence enable row level security;
revoke all on public.driver_presence from public, anon;
grant select, insert, update on public.driver_presence to authenticated;

drop policy if exists "Drivers manage own presence" on public.driver_presence;
create policy "Drivers manage own presence"
on public.driver_presence for all to authenticated
using (driver_id = (select auth.uid()))
with check (driver_id = (select auth.uid()));

create or replace function public.driver_is_within_trip_search_radius(p_trip_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when t.pickup_lat is null or t.pickup_lng is null then true
    else exists (
      select 1
      from public.driver_presence dp
      where dp.driver_id = auth.uid()
        and dp.updated_at >= now() - interval '2 minutes'
        and 6371000 * acos(least(1.0, greatest(-1.0,
          sin(radians(dp.latitude)) * sin(radians(t.pickup_lat::double precision))
          + cos(radians(dp.latitude)) * cos(radians(t.pickup_lat::double precision))
          * cos(radians(dp.longitude - t.pickup_lng::double precision))
        ))) <= t.search_radius_m
    )
  end
  from public.trips t
  where t.id = p_trip_id
    and t.driver_id is null
    and t.status = 'requested'
    and t.trip_type = 'city';
$$;

revoke all on function public.driver_is_within_trip_search_radius(uuid) from public, anon;
grant execute on function public.driver_is_within_trip_search_radius(uuid) to authenticated;

drop policy if exists "Wallet eligible drivers can read available trips" on public.trips;
create policy "Wallet eligible drivers can read available trips"
on public.trips for select to authenticated
using (
  driver_id is null
  and status = 'requested'
  and trip_type = 'city'
  and public.driver_is_within_trip_search_radius(id)
  and exists (
    select 1
    from public.drivers d
    join public.profiles p on p.id = d.id
    join public.wallets w on w.user_id = d.id
    where d.id = (select auth.uid())
      and d.approval_status = 'approved'
      and d.national_id_front_path is not null
      and d.national_id_back_path is not null
      and d.profile_photo_path is not null
      and p.role = 'driver'
      and p.is_active = true
      and (w.balance - w.reserved_balance) >= round(coalesce(trips.fare, 0) * 0.10, 2)
  )
);

create or replace function public.advance_wasalny_trip_search(p_trip_id uuid)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_radius integer;
begin
  if auth.uid() is null then raise exception 'Authentication required'; end if;

  update public.trips
  set search_radius_m = case
      when now() >= search_started_at + interval '9 minutes' then 2000
      when now() >= search_started_at + interval '6 minutes' then 1000
      when now() >= search_started_at + interval '3 minutes' then 500
      else 100
    end,
    updated_at = case
      when search_radius_m <> case
        when now() >= search_started_at + interval '9 minutes' then 2000
        when now() >= search_started_at + interval '6 minutes' then 1000
        when now() >= search_started_at + interval '3 minutes' then 500
        else 100
      end then now()
      else updated_at
    end
  where id = p_trip_id
    and customer_id = auth.uid()
    and status = 'requested'
    and trip_type = 'city'
  returning search_radius_m into v_radius;

  if v_radius is null then
    select search_radius_m into v_radius
    from public.trips
    where id = p_trip_id and customer_id = auth.uid();
  end if;

  if v_radius is null then raise exception 'Trip not found'; end if;
  return v_radius;
end;
$$;

revoke all on function public.advance_wasalny_trip_search(uuid) from public, anon;
grant execute on function public.advance_wasalny_trip_search(uuid) to authenticated;
