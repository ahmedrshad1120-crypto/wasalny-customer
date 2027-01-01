-- Outside-city driver offers: customer approval is required before assignment.
begin;

create unique index if not exists trip_offers_trip_driver_unique
  on public.trip_offers (trip_id, driver_id);

create or replace function public.create_wasalny_outside_trip(
  p_pickup_address text,
  p_destination_address text
) returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_trip_id uuid;
begin
  if v_user_id is null then raise exception 'Authentication required'; end if;
  if nullif(trim(p_pickup_address), '') is null or nullif(trim(p_destination_address), '') is null then
    raise exception 'Pickup and destination are required';
  end if;
  if not exists (
    select 1 from public.profiles p
    where p.id = v_user_id and p.role = 'customer' and p.is_active = true
  ) then raise exception 'An active customer account is required'; end if;

  insert into public.trips (
    customer_id, pickup_address, destination_address, trip_type, offers_open, status
  ) values (
    v_user_id, trim(p_pickup_address), trim(p_destination_address), 'outside', true, 'requested'
  ) returning id into v_trip_id;
  return v_trip_id;
end;
$$;

create or replace function public.submit_wasalny_trip_offer(
  p_trip_id uuid,
  p_proposed_fare numeric
) returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_offer_id uuid;
begin
  if v_user_id is null then raise exception 'Authentication required'; end if;
  if p_proposed_fare is null or p_proposed_fare < 15 then
    raise exception 'Offer must be at least EGP 15';
  end if;
  if not exists (
    select 1 from public.profiles p
    join public.drivers d on d.id = p.id
    where p.id = v_user_id and p.role = 'driver' and p.is_active = true
      and d.approval_status = 'approved'
  ) then raise exception 'An active approved driver account is required'; end if;

  perform 1 from public.trips t
  where t.id = p_trip_id and t.trip_type = 'outside'
    and t.status = 'requested' and t.offers_open = true
    and t.customer_id <> v_user_id
  for update;
  if not found then raise exception 'This outside-city trip is no longer accepting offers'; end if;

  insert into public.trip_offers (trip_id, driver_id, proposed_fare, status)
  values (p_trip_id, v_user_id, round(p_proposed_fare, 2), 'pending')
  on conflict (trip_id, driver_id) do update
    set proposed_fare = excluded.proposed_fare,
        status = 'pending', updated_at = now()
  returning id into v_offer_id;

  if v_offer_id is null then
    select o.id into v_offer_id from public.trip_offers o
    where o.trip_id = p_trip_id and o.driver_id = v_user_id and o.status = 'pending'
    limit 1;
    if v_offer_id is null then raise exception 'Could not submit offer'; end if;
  end if;
  return v_offer_id;
end;
$$;

create or replace function public.accept_wasalny_trip_offer(p_offer_id uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_offer public.trip_offers;
  v_trip public.trips;
  v_commission_percent numeric(5,2);
begin
  if v_user_id is null then raise exception 'Authentication required'; end if;

  select t.* into v_trip
  from public.trips t
  join public.trip_offers o on o.trip_id = t.id
  where o.id = p_offer_id and t.customer_id = v_user_id
  for update of t;
  if not found or v_trip.trip_type <> 'outside' or v_trip.status <> 'requested'
     or v_trip.offers_open <> true then
    raise exception 'This trip is no longer accepting an offer';
  end if;

  select o.* into v_offer from public.trip_offers o
  where o.id = p_offer_id and o.trip_id = v_trip.id and o.status = 'pending'
  for update;
  if not found then raise exception 'Offer is no longer available'; end if;

  select s.commission_percent into v_commission_percent
  from public.app_settings s where s.id = 1;
  v_commission_percent := coalesce(v_commission_percent, 10);

  update public.trips
  set driver_id = v_offer.driver_id,
      fare = v_offer.proposed_fare,
      commission = round(v_offer.proposed_fare * v_commission_percent / 100, 2),
      status = 'accepted',
      offers_open = false,
      updated_at = now()
  where id = v_trip.id;

  update public.trip_offers
  set status = case when id = p_offer_id then 'accepted' else 'closed' end,
      updated_at = now()
  where trip_id = v_trip.id and status = 'pending';

  return v_trip.id;
end;
$$;

create or replace function public.reject_wasalny_trip_offer(p_offer_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
begin
  if v_user_id is null then raise exception 'Authentication required'; end if;
  update public.trip_offers o
  set status = 'rejected', updated_at = now()
  from public.trips t
  where o.id = p_offer_id and o.trip_id = t.id
    and t.customer_id = v_user_id and t.status = 'requested'
    and o.status = 'pending';
  if not found then raise exception 'Offer cannot be rejected'; end if;
end;
$$;

revoke all on function public.create_wasalny_outside_trip(text,text) from public, anon;
revoke all on function public.submit_wasalny_trip_offer(uuid,numeric) from public, anon;
revoke all on function public.accept_wasalny_trip_offer(uuid) from public, anon;
revoke all on function public.reject_wasalny_trip_offer(uuid) from public, anon;
grant execute on function public.create_wasalny_outside_trip(text,text) to authenticated;
grant execute on function public.submit_wasalny_trip_offer(uuid,numeric) to authenticated;
grant execute on function public.accept_wasalny_trip_offer(uuid) to authenticated;
grant execute on function public.reject_wasalny_trip_offer(uuid) to authenticated;

commit;
