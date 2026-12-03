-- Store it: households, profiles, locations, items, relocate/delete history.

create type public.change_entity as enum (
  'household',
  'household_member',
  'location',
  'item'
);

create type public.change_action as enum ('moved', 'deleted');

create type public.change_label as (
  household public.change_entity,
  household_member public.change_entity,
  location public.change_entity,
  item public.change_entity,
  moved public.change_action,
  deleted public.change_action
);

create or replace function public.change_labels()
returns public.change_label
language sql
immutable
as $$
  select
    'household'::public.change_entity,
    'household_member'::public.change_entity,
    'location'::public.change_entity,
    'item'::public.change_entity,
    'moved'::public.change_action,
    'deleted'::public.change_action;
$$;

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  constraint profiles_name_not_blank check (
    name is null
    or btrim(name) <> ''
  )
);

create table public.households (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  constraint households_name_not_blank check (btrim(name) <> '')
);

create table public.household_members (
  household_id uuid not null references public.households (id),
  user_id uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (household_id, user_id)
);

create table public.locations (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id),
  parent_id uuid,
  name text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  constraint locations_name_not_blank check (btrim(name) <> ''),
  constraint locations_not_own_parent check (parent_id is distinct from id),
  constraint locations_id_household unique (id, household_id),
  constraint locations_parent_same_household foreign key (parent_id, household_id)
    references public.locations (id, household_id)
);

create table public.items (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id),
  location_id uuid not null,
  name text not null,
  observation text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  constraint items_name_not_blank check (btrim(name) <> ''),
  constraint items_location_same_household foreign key (location_id, household_id)
    references public.locations (id, household_id)
);

create table public.changes (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households (id),
  entity public.change_entity not null,
  entity_id uuid not null,
  action public.change_action not null,
  from_location_id uuid,
  to_location_id uuid,
  changed_by uuid not null references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  constraint changes_moved_requires_locations check (
    action <> (public.change_labels()).moved
    or (
      from_location_id is distinct from to_location_id
    )
  )
);

create unique index locations_live_name_per_parent
  on public.locations (household_id, parent_id, name)
  nulls not distinct
  where deleted_at is null;

create unique index items_live_name_per_location
  on public.items (household_id, location_id, name)
  where deleted_at is null;

create index household_members_user_id_idx on public.household_members (user_id);

create index locations_household_id_idx on public.locations (household_id);

create index items_household_id_idx on public.items (household_id);

create index items_location_id_idx on public.items (location_id);

create index changes_household_id_idx on public.changes (household_id);

create index changes_entity_idx on public.changes (entity, entity_id);

-- Timestamp maintenance

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger profiles_set_updated_at
before update on public.profiles
for each row
execute function public.set_updated_at();

create trigger households_set_updated_at
before update on public.households
for each row
execute function public.set_updated_at();

create trigger household_members_set_updated_at
before update on public.household_members
for each row
execute function public.set_updated_at();

create trigger locations_set_updated_at
before update on public.locations
for each row
execute function public.set_updated_at();

create trigger items_set_updated_at
before update on public.items
for each row
execute function public.set_updated_at();

create trigger changes_set_updated_at
before update on public.changes
for each row
execute function public.set_updated_at();

-- Hard delete is forbidden

create or replace function public.prevent_hard_delete()
returns trigger
language plpgsql
as $$
begin
  raise exception 'Hard delete is not allowed; set deleted_at instead';
end;
$$;

create trigger profiles_prevent_hard_delete
before delete on public.profiles
for each row
execute function public.prevent_hard_delete();

create trigger households_prevent_hard_delete
before delete on public.households
for each row
execute function public.prevent_hard_delete();

create trigger household_members_prevent_hard_delete
before delete on public.household_members
for each row
execute function public.prevent_hard_delete();

create trigger locations_prevent_hard_delete
before delete on public.locations
for each row
execute function public.prevent_hard_delete();

create trigger items_prevent_hard_delete
before delete on public.items
for each row
execute function public.prevent_hard_delete();

create trigger changes_prevent_hard_delete
before delete on public.changes
for each row
execute function public.prevent_hard_delete();

-- Profile on sign-up

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id)
  values (new.id);
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row
execute function public.handle_new_user();

-- Household membership helper

create or replace function public.is_household_member(target_household_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.household_members hm
    join public.households h on h.id = hm.household_id
    where hm.household_id = target_household_id
      and hm.user_id = auth.uid()
      and hm.deleted_at is null
      and h.deleted_at is null
  );
$$;

create or replace function public.shares_household_with(target_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.household_members mine
    join public.household_members theirs
      on mine.household_id = theirs.household_id
    join public.households h on h.id = mine.household_id
    where mine.user_id = auth.uid()
      and theirs.user_id = target_user_id
      and mine.deleted_at is null
      and theirs.deleted_at is null
      and h.deleted_at is null
  );
$$;

-- Location tree: no cycles, live parent only

create or replace function public.enforce_location_parent()
returns trigger
language plpgsql
as $$
declare
  ancestor_id uuid;
begin
  if new.parent_id is not null then
    if not exists (
      select 1
      from public.locations parent
      where parent.id = new.parent_id
        and parent.household_id = new.household_id
        and parent.deleted_at is null
    ) then
      raise exception 'Parent location must exist in the same household and not be deleted';
    end if;

    ancestor_id := new.parent_id;
    while ancestor_id is not null loop
      if ancestor_id = new.id then
        raise exception 'Location tree cannot contain a cycle';
      end if;
      select parent.parent_id
      into ancestor_id
      from public.locations parent
      where parent.id = ancestor_id
        and parent.household_id = new.household_id;
    end loop;
  end if;

  return new;
end;
$$;


/**
Bedroom contains Closet, and Closet contains Drawer. Setting Closet's parent to Drawer fails with "Location tree cannot contain a cycle". Pointing Drawer at a deleted location, or at a location from another household, fails with "Parent location must exist in the same household and not be deleted". Renaming Drawer does not run this trigger, because name is not one of the watched columns.
*/
create trigger locations_enforce_parent
before insert or update of parent_id, household_id on public.locations
for each row
execute function public.enforce_location_parent();

-- Items must sit in a live location

create or replace function public.enforce_item_live_location()
returns trigger
language plpgsql
as $$
begin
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

create trigger items_enforce_live_location
before insert or update of location_id, household_id on public.items
for each row
when (new.deleted_at is null)
execute function public.enforce_item_live_location();

-- Soft-delete location: block when subtree has live items; else soft-delete empty descendants

create or replace function public.enforce_location_soft_delete()
returns trigger
language plpgsql
as $$
declare
  has_live_items boolean;
begin
  if old.deleted_at is null and new.deleted_at is not null then
    with recursive subtree as (
      select new.id as id
      union all
      select child.id
      from public.locations child
      join subtree on child.parent_id = subtree.id
      where child.household_id = new.household_id
        and child.deleted_at is null
    )
    select exists (
      select 1
      from public.items it
      join subtree on it.location_id = subtree.id
      where it.deleted_at is null
    )
    into has_live_items;

    if has_live_items then
      raise exception 'Cannot delete location while it or a descendant still holds items';
    end if;

    update public.locations loc
    set deleted_at = new.deleted_at
    where loc.household_id = new.household_id
      and loc.deleted_at is null
      and loc.id in (
        with recursive subtree as (
          select new.id as id
          union all
          select child.id
          from public.locations child
          join subtree on child.parent_id = subtree.id
          where child.household_id = new.household_id
        )
        select id from subtree
        where id <> new.id
      );
  end if;

  return new;
end;
$$;

create trigger locations_enforce_soft_delete
before update of deleted_at on public.locations
for each row
execute function public.enforce_location_soft_delete();

-- Change log: relocate and soft-delete only

create or replace function public.log_entity_change()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  actor uuid;
  hh uuid;
  from_loc uuid;
  to_loc uuid;
  labels constant public.change_label := public.change_labels();
begin
  actor := auth.uid();
  if actor is null then
    if tg_op = 'DELETE' then
      return old;
    end if;
    return new;
  end if;

  if tg_table_name = 'households' then
    hh := new.id;
    if tg_op = 'UPDATE'
      and old.deleted_at is null
      and new.deleted_at is not null then
      insert into public.changes (household_id, entity, entity_id, action, changed_by)
      values (hh, labels.household, new.id, labels.deleted, actor);
    end if;
    return new;
  end if;

  if tg_table_name = 'household_members' then
    hh := new.household_id;
    if tg_op = 'UPDATE'
      and old.deleted_at is null
      and new.deleted_at is not null then
      insert into public.changes (household_id, entity, entity_id, action, changed_by)
      values (hh, labels.household_member, new.user_id, labels.deleted, actor);
    end if;
    return new;
  end if;

  if tg_table_name = 'locations' then
    hh := new.household_id;
    if tg_op = 'UPDATE'
      and old.parent_id is distinct from new.parent_id
      and old.deleted_at is null
      and new.deleted_at is null then
      insert into public.changes (
        household_id,
        entity,
        entity_id,
        action,
        from_location_id,
        to_location_id,
        changed_by
      )
      values (
        hh,
        labels.location,
        new.id,
        labels.moved,
        old.parent_id,
        new.parent_id,
        actor
      );
    elsif tg_op = 'UPDATE'
      and old.deleted_at is null
      and new.deleted_at is not null then
      insert into public.changes (household_id, entity, entity_id, action, changed_by)
      values (hh, labels.location, new.id, labels.deleted, actor);
    end if;
    return new;
  end if;

  if tg_table_name = 'items' then
    hh := new.household_id;
    if tg_op = 'UPDATE'
      and old.location_id is distinct from new.location_id
      and old.deleted_at is null
      and new.deleted_at is null then
      insert into public.changes (
        household_id,
        entity,
        entity_id,
        action,
        from_location_id,
        to_location_id,
        changed_by
      )
      values (
        hh,
        labels.item,
        new.id,
        labels.moved,
        old.location_id,
        new.location_id,
        actor
      );
    elsif tg_op = 'UPDATE'
      and old.deleted_at is null
      and new.deleted_at is not null then
      insert into public.changes (household_id, entity, entity_id, action, changed_by)
      values (hh, labels.item, new.id, labels.deleted, actor);
    end if;
    return new;
  end if;

  if tg_op = 'DELETE' then
    return old;
  end if;
  return new;
end;
$$;

create trigger households_log_change
after update on public.households
for each row
execute function public.log_entity_change();

create trigger household_members_log_change
after update on public.household_members
for each row
execute function public.log_entity_change();

create trigger locations_log_change
after update on public.locations
for each row
execute function public.log_entity_change();

create trigger items_log_change
after update on public.items
for each row
execute function public.log_entity_change();

-- Row level security

alter table public.profiles enable row level security;
alter table public.households enable row level security;
alter table public.household_members enable row level security;
alter table public.locations enable row level security;
alter table public.items enable row level security;
alter table public.changes enable row level security;

create policy profiles_select_own on public.profiles
for select
to authenticated
using (
  id = auth.uid()
  or public.shares_household_with(id)
);

create policy profiles_update_own on public.profiles
for update
to authenticated
using (id = auth.uid())
with check (id = auth.uid());

create policy households_insert on public.households
for insert
to authenticated
with check (created_by = auth.uid());

create policy households_select_member on public.households
for select
to authenticated
using (
  public.is_household_member(id)
  or (created_by = auth.uid() and deleted_at is null)
);

create policy households_update_member on public.households
for update
to authenticated
using (public.is_household_member(id))
with check (public.is_household_member(id));

create policy household_members_select on public.household_members
for select
to authenticated
using (
  user_id = auth.uid()
  or public.is_household_member(household_id)
);

create policy household_members_insert on public.household_members
for insert
to authenticated
with check (
  (
    user_id = auth.uid()
    and exists (
      select 1
      from public.households h
      where h.id = household_id
        and h.created_by = auth.uid()
        and h.deleted_at is null
    )
  )
  or (
    public.is_household_member(household_id)
    and exists (
      select 1
      from public.households h
      where h.id = household_id
        and h.deleted_at is null
    )
  )
);

create policy household_members_update on public.household_members
for update
to authenticated
using (public.is_household_member(household_id))
with check (public.is_household_member(household_id));

create policy locations_select on public.locations
for select
to authenticated
using (public.is_household_member(household_id));

create policy locations_insert on public.locations
for insert
to authenticated
with check (
  public.is_household_member(household_id)
  and deleted_at is null
);

create policy locations_update on public.locations
for update
to authenticated
using (public.is_household_member(household_id))
with check (public.is_household_member(household_id));

create policy items_select on public.items
for select
to authenticated
using (public.is_household_member(household_id));

create policy items_insert on public.items
for insert
to authenticated
with check (
  public.is_household_member(household_id)
  and deleted_at is null
);

create policy items_update on public.items
for update
to authenticated
using (public.is_household_member(household_id))
with check (public.is_household_member(household_id));

create policy changes_select on public.changes
for select
to authenticated
using (public.is_household_member(household_id));

grant usage on schema public to authenticated;

grant usage on type public.change_entity to authenticated;
grant usage on type public.change_action to authenticated;
grant usage on type public.change_label to authenticated;

grant execute on function public.change_labels() to authenticated;

grant select, insert, update on public.profiles to authenticated;
grant select, insert, update on public.households to authenticated;
grant select, insert, update on public.household_members to authenticated;
grant select, insert, update on public.locations to authenticated;
grant select, insert, update on public.items to authenticated;
grant select on public.changes to authenticated;