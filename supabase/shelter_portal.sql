-- AASHRAY shelter-owner portal tables.
-- Run this in Supabase SQL Editor after creating Auth users.

create table if not exists public.shelters (
  id text primary key,
  owner_id uuid references auth.users(id) on delete restrict,
  name text not null,
  district text not null default 'Unspecified',
  lat double precision check (lat between -90 and 90),
  lng double precision check (lng between -180 and 180),
  land_capacity integer not null default 0 check (land_capacity >= 0),
  housing_capacity integer not null default 0 check (housing_capacity >= 0),
  water_capacity integer not null default 0 check (water_capacity >= 0),
  sanitation_capacity integer not null default 0 check (sanitation_capacity >= 0),
  occupancy integer not null default 0 check (occupancy >= 0),
  access_status text not null default 'Unknown',
  healthcare_distance text not null default 'Unknown',
  legal_status text not null default 'Pending verification',
  hazard_status text not null default 'Needs review',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- PostgreSQL requires the referenced column set to be unique before the FK is created.
create unique index if not exists shelters_id_owner_uidx on public.shelters(id, owner_id);

create table if not exists public.shelter_requests (
  id uuid primary key default gen_random_uuid(),
  shelter_id text not null references public.shelters(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  requester_id uuid references auth.users(id) on delete set null,
  requested_places integer not null check (requested_places > 0),
  message text,
  status text not null default 'pending' check (status in ('pending','approved','rejected','cancelled')),
  created_at timestamptz not null default now(),
  decided_at timestamptz,
  constraint shelter_requests_owner_matches_shelter
    foreign key (shelter_id, owner_id) references public.shelters(id, owner_id)
    deferrable initially immediate
);

-- Supports upgrades from the earlier owner-required schema.
alter table public.shelters alter column owner_id drop not null;

create index if not exists shelters_owner_id_idx on public.shelters(owner_id);
create index if not exists shelter_requests_owner_created_idx on public.shelter_requests(owner_id, created_at desc);
create index if not exists shelter_requests_shelter_status_idx on public.shelter_requests(shelter_id, status);

alter table public.shelters enable row level security;
alter table public.shelter_requests enable row level security;

grant select, update on public.shelters to authenticated;
grant select, update on public.shelter_requests to authenticated;

drop policy if exists "Owners can view their shelters" on public.shelters;
create policy "Owners can view their shelters" on public.shelters
  for select to authenticated using ((select auth.uid()) = owner_id or owner_id is null);

drop policy if exists "Owners can update their shelters" on public.shelters;
create policy "Owners can update their shelters" on public.shelters
  for update to authenticated using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

drop policy if exists "Owners can claim unassigned shelters" on public.shelters;
create policy "Owners can claim unassigned shelters" on public.shelters
  for update to authenticated using (owner_id is null)
  with check ((select auth.uid()) = owner_id);

drop policy if exists "Owners can view requests for their shelters" on public.shelter_requests;
create policy "Owners can view requests for their shelters" on public.shelter_requests
  for select to authenticated using ((select auth.uid()) = owner_id);

drop policy if exists "Owners can decide requests for their shelters" on public.shelter_requests;
create policy "Owners can decide requests for their shelters" on public.shelter_requests
  for update to authenticated using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

-- Request creation is intentionally limited to trusted application/backend flows.
revoke all on public.shelters from anon;
revoke all on public.shelter_requests from anon;

-- To assign a shelter to an existing Auth user, replace the ID and sample values:
-- select id, email from auth.users order by created_at desc;
-- insert into public.shelters (id, owner_id, name, district, land_capacity, housing_capacity, water_capacity, sanitation_capacity, occupancy)
-- values ('SHELTER-001', 'AUTH-USER-UUID-HERE', 'Community Shelter North', 'Haridwar', 500, 400, 350, 380, 40);
