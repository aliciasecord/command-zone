-- Connector system: the shared substrate every mini-app builds on.
-- Run via `supabase db push` or the Supabase SQL editor.

-- ============================================================
-- Profiles: one row per family member, extends auth.users with
-- the adult/kid tier every RLS policy in this system checks.
-- ============================================================
create type family_role as enum ('adult', 'kid');

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null,
  role family_role not null default 'kid',
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

-- Everyone can see everyone's name/role (needed for kiosk quick-switch and
-- assigning chores/tasks to each other) but can only edit their own row.
create policy "profiles are viewable by any authenticated family member"
  on public.profiles for select
  using (auth.role() = 'authenticated');

create policy "users can update their own profile"
  on public.profiles for update
  using (auth.uid() = id);

-- ============================================================
-- Calendar events: the shared view every date-bearing bucket
-- (meal plan, chores, budget, project management, kid/school
-- logistics) writes into. One table, one set of RLS rules,
-- instead of nine separate calendar implementations.
-- ============================================================
create table public.calendar_events (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  starts_at timestamptz not null,
  ends_at timestamptz,
  source_bucket text not null,       -- e.g. 'meal_plan', 'chores', 'budget',
                                      -- 'project_management', 'school_logistics'
  source_id uuid,                    -- id of the originating row in that
                                      -- bucket's own table, if applicable
  owner_id uuid references public.profiles (id),
  kid_visible boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.calendar_events enable row level security;

-- Kids see only events marked kid_visible (this is what keeps budget due
-- dates, for example, out of a kid's calendar without a separate table).
-- Adults see everything.
create policy "adults see all calendar events"
  on public.calendar_events for select
  using (
    exists (
      select 1 from public.profiles
      where id = auth.uid() and role = 'adult'
    )
  );

create policy "kids see only kid-visible calendar events"
  on public.calendar_events for select
  using (
    kid_visible = true
    and exists (
      select 1 from public.profiles
      where id = auth.uid() and role = 'kid'
    )
  );

-- Any authenticated family member can create/update events tied to
-- themselves; tighten this per-bucket later if a bucket needs stricter
-- rules (e.g. only adults can create budget-sourced events).
create policy "family members manage their own calendar events"
  on public.calendar_events for insert
  with check (auth.uid() = owner_id);

create policy "family members update their own calendar events"
  on public.calendar_events for update
  using (auth.uid() = owner_id);

-- ============================================================
-- Notifications: shared in-app alert feed, read live via
-- Supabase Realtime. MVP is in-app only — no push yet.
-- ============================================================
create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  title text not null,
  body text,
  source_bucket text not null,
  read boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.notifications enable row level security;

-- Notifications are strictly private to the person they're for.
create policy "users see only their own notifications"
  on public.notifications for select
  using (auth.uid() = user_id);

create policy "users can mark their own notifications read"
  on public.notifications for update
  using (auth.uid() = user_id);

-- Any authenticated family member/bucket can create a notification for
-- someone (e.g. a chore bucket notifying its assignee). Tighten later if
-- needed.
create policy "family members can create notifications for anyone"
  on public.notifications for insert
  with check (auth.role() = 'authenticated');
