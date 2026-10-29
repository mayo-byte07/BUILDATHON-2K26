-- Run this once in the Supabase SQL Editor for project vrgzkggnxaavrnwgiypx.
-- All application-owned data is protected by row-level security.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.assessments (
  id text primary key,
  owner_id uuid not null references auth.users(id) on delete cascade,
  status text not null,
  scenario_id text not null,
  hazard_type text not null,
  payload jsonb not null,
  created_at timestamptz not null default now()
);

create table if not exists public.relocation_plans (
  id text primary key,
  owner_id uuid not null references auth.users(id) on delete cascade,
  status text not null,
  requested_demand integer not null check (requested_demand >= 0),
  allocated integer not null check (allocated >= 0),
  unallocated_demand integer not null check (unallocated_demand >= 0),
  payload jsonb not null,
  created_at timestamptz not null default now()
);

create table if not exists public.reports (
  id uuid primary key,
  owner_id uuid not null references auth.users(id) on delete cascade,
  assessment_id text,
  plan_id text,
  format text not null check (format = 'json'),
  payload jsonb not null,
  created_at timestamptz not null default now()
);

create index if not exists assessments_owner_id_created_at_idx on public.assessments(owner_id, created_at desc);
create index if not exists relocation_plans_owner_id_created_at_idx on public.relocation_plans(owner_id, created_at desc);
create index if not exists reports_owner_id_created_at_idx on public.reports(owner_id, created_at desc);

grant select, insert, update on public.profiles to authenticated;
grant select, insert on public.assessments to authenticated;
grant select, insert on public.relocation_plans to authenticated;
grant select, insert on public.reports to authenticated;

alter table public.profiles enable row level security;
alter table public.assessments enable row level security;
alter table public.relocation_plans enable row level security;
alter table public.reports enable row level security;

create policy "Users can read their own profile" on public.profiles for select to authenticated using ((select auth.uid()) = id);
create policy "Users can create their own profile" on public.profiles for insert to authenticated with check ((select auth.uid()) = id);
create policy "Users can update their own profile" on public.profiles for update to authenticated using ((select auth.uid()) = id) with check ((select auth.uid()) = id);

create policy "Users can read their assessments" on public.assessments for select to authenticated using ((select auth.uid()) = owner_id);
create policy "Users can create their assessments" on public.assessments for insert to authenticated with check ((select auth.uid()) = owner_id);
create policy "Users can read their relocation plans" on public.relocation_plans for select to authenticated using ((select auth.uid()) = owner_id);
create policy "Users can create their relocation plans" on public.relocation_plans for insert to authenticated with check ((select auth.uid()) = owner_id);
create policy "Users can read their reports" on public.reports for select to authenticated using ((select auth.uid()) = owner_id);
create policy "Users can create their reports" on public.reports for insert to authenticated with check ((select auth.uid()) = owner_id);
