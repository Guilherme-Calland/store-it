-- Items may be out of storage: location_id null keeps the row, name, and photo-ready catalog entry.

alter table public.items
  alter column location_id drop not null;

drop index if exists public.items_live_name_per_location;

create unique index items_live_name_per_location
  on public.items (household_id, location_id, name)
  where deleted_at is null
    and location_id is not null;

create unique index items_live_name_out_of_storage
  on public.items (household_id, name)
  where deleted_at is null
    and location_id is null;

create or replace function public.enforce_item_live_location()
returns trigger
language plpgsql
as $$
begin
  if new.location_id is null then
    return new;
  end if;

  if not exists (
    select 1
    from public.locations loc
    where loc.id = new.location_id
      and loc.household_id = new.household_id
      and loc.deleted_at is null
  ) then
    raise exception 'Item location must exist in the same household and not be deleted';
  end if;

  return new;
end;
$$;