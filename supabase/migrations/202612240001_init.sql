-- Gym & Fitness Club Management System - initial schema
-- Based on SRS v1.0 + blueprint (9 core entities) + audit defaults
create extension if not exists pgcrypto;
create extension if not exists citext;
create extension if not exists btree_gist;

do $$ begin
  create type app_role as enum ('member','trainer','admin');
exception when duplicate_object then null; end $$;
do $$ begin
  create type account_status as enum ('active','inactive');
exception when duplicate_object then null; end $$;
do $$ begin
  create type subscription_status as enum ('pending','active','failed','expired');
exception when duplicate_object then null; end $$;
do $$ begin
  create type payment_status as enum ('pending','paid','failed');
exception when duplicate_object then null; end $$;
do $$ begin
  create type payment_method as enum ('cash','bank_transfer','other');
exception when duplicate_object then null; end $$;
do $$ begin
  create type availability_status as enum ('published','unpublished');
exception when duplicate_object then null; end $$;
do $$ begin
  create type session_status as enum ('booked');
exception when duplicate_object then null; end $$;

create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end; $$;

-- USERS (application profile; credentials in auth.users)
create table if not exists public.users (
  user_id uuid primary key references auth.users(id) on delete restrict,
  full_name text not null check (btrim(full_name) <> ''),
  email citext not null unique,
  phone text,
  role app_role not null default 'member',
  status account_status not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger trg_users_updated before update on public.users for each row execute function public.set_updated_at();

create table if not exists public.member_profiles (
  user_id uuid primary key references public.users(user_id) on delete restrict,
  member_code text not null unique default ('M-' || upper(substr(replace(gen_random_uuid()::text,'-',''),1,8))),
  created_at timestamptz not null default now()
);

create table if not exists public.trainer_profiles (
  user_id uuid primary key references public.users(user_id) on delete restrict,
  specialization text not null default '',
  bio text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger trg_trainer_profiles_updated before update on public.trainer_profiles for each row execute function public.set_updated_at();

create table if not exists public.membership_plans (
  plan_id uuid primary key default gen_random_uuid(),
  name text not null check (btrim(name) <> ''),
  description text not null default '',
  duration_days integer not null check (duration_days > 0),
  price numeric(12,2) not null check (price >= 0),
  currency_code char(3) not null default 'EGP',
  facilities text[] not null default '{}',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger trg_membership_plans_updated before update on public.membership_plans for each row execute function public.set_updated_at();

create table if not exists public.subscriptions (
  subscription_id uuid primary key default gen_random_uuid(),
  member_id uuid not null references public.member_profiles(user_id) on delete restrict,
  plan_id uuid not null references public.membership_plans(plan_id) on delete restrict,
  requested_at timestamptz not null default now(),
  start_date date,
  end_date date,
  status subscription_status not null default 'pending',
  plan_name_snapshot text not null,
  duration_days_snapshot integer not null check (duration_days_snapshot > 0),
  price_snapshot numeric(12,2) not null check (price_snapshot >= 0),
  currency_snapshot char(3) not null default 'EGP',
  constraint subscriptions_dates_valid check (
    (status = 'pending' and start_date is null and end_date is null)
    or (status in ('active','expired','failed') and (start_date is null or end_date is null or end_date >= start_date))
  )
);
create unique index if not exists one_open_subscription_per_member
  on public.subscriptions(member_id) where status in ('pending','active');
create index if not exists idx_subscriptions_member on public.subscriptions(member_id);
create index if not exists idx_subscriptions_status on public.subscriptions(status);

create table if not exists public.payments (
  payment_id uuid primary key default gen_random_uuid(),
  subscription_id uuid not null references public.subscriptions(subscription_id) on delete restrict,
  recorded_by_user_id uuid references public.users(user_id) on delete restrict,
  amount numeric(12,2) not null check (amount >= 0),
  currency_code char(3) not null default 'EGP',
  method payment_method not null default 'cash',
  status payment_status not null default 'pending',
  paid_at timestamptz,
  note text,
  created_at timestamptz not null default now(),
  constraint payments_paid_at_valid check ((status = 'paid' and paid_at is not null) or (status <> 'paid'))
);
create index if not exists idx_payments_subscription on public.payments(subscription_id);
create index if not exists idx_payments_status on public.payments(status);

create table if not exists public.trainer_availability (
  availability_id uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references public.trainer_profiles(user_id) on delete restrict,
  start_at timestamptz not null,
  end_at timestamptz not null,
  status availability_status not null default 'published',
  created_at timestamptz not null default now(),
  constraint availability_time_valid check (end_at > start_at)
);
create index if not exists idx_availability_trainer_start on public.trainer_availability(trainer_id, start_at);

create table if not exists public.training_sessions (
  session_id uuid primary key default gen_random_uuid(),
  member_id uuid not null references public.member_profiles(user_id) on delete restrict,
  trainer_id uuid not null references public.trainer_profiles(user_id) on delete restrict,
  start_at timestamptz not null,
  end_at timestamptz not null,
  status session_status not null default 'booked',
  created_at timestamptz not null default now(),
  constraint session_time_valid check (end_at > start_at)
);
create index if not exists idx_sessions_member_start on public.training_sessions(member_id, start_at);
create index if not exists idx_sessions_trainer_start on public.training_sessions(trainer_id, start_at);

-- Prevent overlapping booked sessions for same trainer and same member (BR-009)
alter table public.training_sessions
  drop constraint if exists training_sessions_no_trainer_overlap;
alter table public.training_sessions
  add constraint training_sessions_no_trainer_overlap
  exclude using gist (
    trainer_id with =,
    tstzrange(start_at, end_at, '[)') with &&
  ) where (status = 'booked');

alter table public.training_sessions
  drop constraint if exists training_sessions_no_member_overlap;
alter table public.training_sessions
  add constraint training_sessions_no_member_overlap
  exclude using gist (
    member_id with =,
    tstzrange(start_at, end_at, '[)') with &&
  ) where (status = 'booked');

create table if not exists public.gym_schedule (
  schedule_id uuid primary key default gen_random_uuid(),
  updated_by_user_id uuid references public.users(user_id) on delete restrict,
  day_of_week smallint not null check (day_of_week between 0 and 6), -- 0=Sunday
  opens_at time,
  closes_at time,
  is_closed boolean not null default false,
  effective_from date not null default current_date,
  effective_to date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint gym_schedule_time_valid check (
    (is_closed = true and opens_at is null and closes_at is null)
    or (is_closed = false and opens_at is not null and closes_at is not null and closes_at > opens_at)
  ),
  constraint gym_schedule_dates_valid check (effective_to is null or effective_to >= effective_from)
);
create trigger trg_gym_schedule_updated before update on public.gym_schedule for each row execute function public.set_updated_at();

-- Audit log (technical extension; supports FR-035). See DEC-010.
create table if not exists public.audit_logs (
  audit_id uuid primary key default gen_random_uuid(),
  actor_user_id uuid references public.users(user_id) on delete restrict,
  action text not null,
  entity_type text not null,
  entity_id uuid,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index if not exists idx_audit_logs_entity on public.audit_logs(entity_type, entity_id);
