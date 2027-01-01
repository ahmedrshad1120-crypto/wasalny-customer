-- Apply only when the new Flutter client is ready to create city trips via RPC.
-- Prevents clients from submitting arbitrary fare/commission values directly.
begin;

drop policy if exists "Customers create own trips" on public.trips;

revoke insert on table public.trips from anon, authenticated;

alter function public.create_wasalny_trip(text, text, numeric)
  set search_path = pg_catalog, public;

revoke all on function public.create_wasalny_trip(text, text, numeric)
  from public, anon;

grant execute on function public.create_wasalny_trip(text, text, numeric)
  to authenticated;

commit;
