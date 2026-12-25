-- RLS, helper functions, auth trigger, and critical RPCs

-- Helper functions
create or replace function public.current_app_role()
returns app_role
language sql stable security definer set search_path = public as $$
  select role from public.users where user_id = auth.uid();
$$;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.users where user_id = auth.uid() and role='admin' and status='active');
$$;

create or replace function public.is_active_user()
returns boolean language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.users where user_id = auth.uid() and status='active');
$$;

create or replace function public.is_trainer()
returns boolean language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.users where user_id = auth.uid() and role='trainer' and status='active');
$$;

create or replace function public.is_member()
returns boolean language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.users where user_id = auth.uid() and role='member' and status='active');
$$;

-- Auth signup trigger: always create member profile. Ignore client role metadata.
create or replace function public.handle_new_auth_user()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  v_name text;
  v_phone text;
  v_email text;
begin
  v_name := coalesce(nullif(btrim(new.raw_user_meta_data ->> 'full_name'),''), split_part(coalesce(new.email,''),'@',1));
  v_phone := nullif(btrim(new.raw_user_meta_data ->> 'phone'),'');
  v_email := lower(coalesce(new.email,''));
  insert into public.users(user_id, full_name, email, phone, role, status)
  values (new.id, v_name, v_email, v_phone, 'member', 'active')
  on conflict (user_id) do update set email=excluded.email, full_name=excluded.full_name, phone=coalesce(excluded.phone, public.users.phone);
  insert into public.member_profiles(user_id) values (new.id) on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_auth_user();

-- RLS
alter table public.users enable row level security;
alter table public.member_profiles enable row level security;
alter table public.trainer_profiles enable row level security;
alter table public.membership_plans enable row level security;
alter table public.subscriptions enable row level security;
alter table public.payments enable row level security;
alter table public.trainer_availability enable row level security;
alter table public.training_sessions enable row level security;
alter table public.gym_schedule enable row level security;
alter table public.audit_logs enable row level security;

-- USERS policies
drop policy if exists users_select_self_or_admin on public.users;
create policy users_select_self_or_admin on public.users for select
  using (auth.uid() = user_id or public.is_admin());
drop policy if exists users_update_self_limited on public.users;
create policy users_update_self_limited on public.users for update
  using (auth.uid() = user_id or public.is_admin())
  with check (
    (public.is_admin())
    or (auth.uid() = user_id and role = (select role from public.users u where u.user_id = auth.uid()) and status = (select status from public.users u where u.user_id = auth.uid()))
  );
drop policy if exists users_insert_admin_only on public.users;
create policy users_insert_admin_only on public.users for insert with check (public.is_admin());
drop policy if exists users_delete_admin_only on public.users;
create policy users_delete_admin_only on public.users for delete using (public.is_admin());

-- member_profiles
drop policy if exists member_profiles_select on public.member_profiles;
create policy member_profiles_select on public.member_profiles for select
  using (user_id = auth.uid() or public.is_admin() or public.is_trainer());
drop policy if exists member_profiles_insert on public.member_profiles;
create policy member_profiles_insert on public.member_profiles for insert with check (public.is_admin() or user_id = auth.uid());
drop policy if exists member_profiles_update on public.member_profiles;
create policy member_profiles_update on public.member_profiles for update using (public.is_admin() or user_id = auth.uid());

-- trainer_profiles
drop policy if exists trainer_profiles_select on public.trainer_profiles;
create policy trainer_profiles_select on public.trainer_profiles for select
  using (is_active = true or user_id = auth.uid() or public.is_admin());
drop policy if exists trainer_profiles_insert on public.trainer_profiles;
create policy trainer_profiles_insert on public.trainer_profiles for insert with check (public.is_admin());
drop policy if exists trainer_profiles_update on public.trainer_profiles;
create policy trainer_profiles_update on public.trainer_profiles for update
  using (public.is_admin() or user_id = auth.uid())
  with check (public.is_admin() or (user_id = auth.uid() and public.is_trainer()));

-- membership_plans
drop policy if exists plans_select on public.membership_plans;
create policy plans_select on public.membership_plans for select
  using (is_active = true or public.is_admin());
drop policy if exists plans_admin_write on public.membership_plans;
create policy plans_admin_write on public.membership_plans for all
  using (public.is_admin()) with check (public.is_admin());

-- subscriptions
drop policy if exists subscriptions_select on public.subscriptions;
create policy subscriptions_select on public.subscriptions for select
  using (member_id = auth.uid() or public.is_admin());
drop policy if exists subscriptions_insert_member_own on public.subscriptions;
create policy subscriptions_insert_member_own on public.subscriptions for insert
  with check (member_id = auth.uid() and public.is_member());
drop policy if exists subscriptions_update_admin on public.subscriptions;
create policy subscriptions_update_admin on public.subscriptions for update
  using (public.is_admin()) with check (public.is_admin());

-- payments
drop policy if exists payments_select on public.payments;
create policy payments_select on public.payments for select
  using (public.is_admin() or exists (
    select 1 from public.subscriptions s where s.subscription_id = payments.subscription_id and s.member_id = auth.uid()
  ));
drop policy if exists payments_insert_member_or_admin on public.payments;
create policy payments_insert_member_or_admin on public.payments for insert
  with check (public.is_admin() or exists (
    select 1 from public.subscriptions s where s.subscription_id = payments.subscription_id and s.member_id = auth.uid() and public.is_member()
  ));
drop policy if exists payments_update_admin on public.payments;
create policy payments_update_admin on public.payments for update
  using (public.is_admin()) with check (public.is_admin());

-- trainer_availability
drop policy if exists availability_select on public.trainer_availability;
create policy availability_select on public.trainer_availability for select
  using (status = 'published' or trainer_id = auth.uid() or public.is_admin());
drop policy if exists availability_insert_own on public.trainer_availability;
create policy availability_insert_own on public.trainer_availability for insert
  with check ((trainer_id = auth.uid() and public.is_trainer()) or public.is_admin());
drop policy if exists availability_update_own on public.trainer_availability;
create policy availability_update_own on public.trainer_availability for update
  using ((trainer_id = auth.uid() and public.is_trainer()) or public.is_admin())
  with check ((trainer_id = auth.uid() and public.is_trainer()) or public.is_admin());
drop policy if exists availability_delete_own on public.trainer_availability;
create policy availability_delete_own on public.trainer_availability for delete
  using ((trainer_id = auth.uid() and public.is_trainer()) or public.is_admin());

-- training_sessions
drop policy if exists sessions_select on public.training_sessions;
create policy sessions_select on public.training_sessions for select
  using (member_id = auth.uid() or trainer_id = auth.uid() or public.is_admin());
drop policy if exists sessions_insert_booking on public.training_sessions;
create policy sessions_insert_booking on public.training_sessions for insert
  with check ((member_id = auth.uid() and public.is_member()) or public.is_admin());
drop policy if exists sessions_update_admin on public.training_sessions;
create policy sessions_update_admin on public.training_sessions for update
  using (public.is_admin()) with check (public.is_admin());

-- gym_schedule
drop policy if exists gym_schedule_select on public.gym_schedule;
create policy gym_schedule_select on public.gym_schedule for select using (auth.uid() is not null);
drop policy if exists gym_schedule_admin_write on public.gym_schedule;
create policy gym_schedule_admin_write on public.gym_schedule for all
  using (public.is_admin()) with check (public.is_admin());

-- audit_logs
drop policy if exists audit_logs_admin_select on public.audit_logs;
create policy audit_logs_admin_select on public.audit_logs for select using (public.is_admin());
drop policy if exists audit_logs_no_client_insert on public.audit_logs;
create policy audit_logs_no_client_insert on public.audit_logs for insert with check (public.is_admin());

-- RPC: request subscription (atomic; enforces BR-003/BR-004/FR-011/12/13)
create or replace function public.request_subscription(p_plan_id uuid)
returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_plan record;
  v_sub_id uuid;
begin
  if v_uid is null or not public.is_member() then
    raise exception 'Only an active member can request a subscription.';
  end if;
  select * into v_plan from public.membership_plans where plan_id = p_plan_id and is_active = true;
  if not found then raise exception 'Selected plan is not available.'; end if;

  if exists (
    select 1 from public.subscriptions s where s.member_id = v_uid and s.status in ('pending','active')
  ) then
    raise exception 'You already have an active or pending subscription.';
  end if;

  insert into public.subscriptions(member_id, plan_id, status, plan_name_snapshot, duration_days_snapshot, price_snapshot, currency_snapshot)
  values (v_uid, p_plan_id, 'pending', v_plan.name, v_plan.duration_days, v_plan.price, v_plan.currency_code)
  returning subscription_id into v_sub_id;

  insert into public.payments(subscription_id, amount, currency_code, method, status)
  values (v_sub_id, v_plan.price, v_plan.currency_code, 'cash', 'pending');

  insert into public.audit_logs(actor_user_id, action, entity_type, entity_id, details)
  values (v_uid, 'subscription_requested', 'subscription', v_sub_id, jsonb_build_object('plan_id', p_plan_id));

  return v_sub_id;
end;
$$;

-- RPC: admin finalize payment (atomic; FR-014/18/19/35, BR-005/06/12, DEC-02 default)
create or replace function public.admin_finalize_payment(p_payment_id uuid, p_decision text)
returns void
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_payment record;
  v_sub record;
  v_start date;
  v_end date;
begin
  if not public.is_admin() then raise exception 'Only an admin can finalize payments.'; end if;
  if p_decision not in ('paid','failed') then raise exception 'Invalid payment decision.'; end if;

  select * into v_payment from public.payments where payment_id = p_payment_id for update;
  if not found then raise exception 'Payment not found.'; end if;
  if v_payment.status <> 'pending' then raise exception 'Payment is already finalized.'; end if;

  select * into v_sub from public.subscriptions where subscription_id = v_payment.subscription_id for update;
  if not found then raise exception 'Subscription not found.'; end if;

  if p_decision = 'paid' then
    v_start := current_date;
    v_end := (v_start + (v_sub.duration_days_snapshot - 1));
    update public.payments
      set status='paid', paid_at=now(), recorded_by_user_id=v_uid
      where payment_id = p_payment_id;
    update public.subscriptions
      set status='active', start_date=v_start, end_date=v_end
      where subscription_id = v_sub.subscription_id;
  else
    update public.payments
      set status='failed', recorded_by_user_id=v_uid
      where payment_id = p_payment_id;
    -- DEC-02 default: close subscription as failed so member can request again
    update public.subscriptions
      set status='failed'
      where subscription_id = v_sub.subscription_id and status='pending';
  end if;

  insert into public.audit_logs(actor_user_id, action, entity_type, entity_id, details)
  values (v_uid, 'payment_finalized', 'payment', p_payment_id, jsonb_build_object('decision', p_decision, 'subscription_id', v_sub.subscription_id));
end;
$$;

-- RPC: create training booking (BR-007/08/09, FR-023-026)
create or replace function public.create_training_booking(p_trainer_id uuid, p_start_at timestamptz, p_end_at timestamptz)
returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_session_id uuid;
  v_has_active_sub boolean;
  v_day smallint;
  v_start_time time;
  v_end_time time;
  v_ok_schedule boolean;
begin
  if v_uid is null or not public.is_member() then raise exception 'Only an active member can book sessions.'; end if;
  if p_end_at <= p_start_at then raise exception 'End time must be after start time.'; end if;
  if p_start_at < now() then raise exception 'Cannot book a session in the past.'; end if;

  -- BR-007 (TBD-01 default YES)
  select exists(select 1 from public.subscriptions s where s.member_id=v_uid and s.status='active' and (s.end_date is null or s.end_date >= current_date))
    into v_has_active_sub;
  if not v_has_active_sub then raise exception 'An active membership is required to book a session.'; end if;

  if not exists(select 1 from public.trainer_profiles tp join public.users u on u.user_id=tp.user_id where tp.user_id=p_trainer_id and tp.is_active=true and u.status='active') then
    raise exception 'Selected trainer is not available.';
  end if;

  -- must be inside a published availability window
  if not exists(
    select 1 from public.trainer_availability a
    where a.trainer_id=p_trainer_id and a.status='published' and a.start_at <= p_start_at and a.end_at >= p_end_at
  ) then
    raise exception 'Selected time is outside trainer availability.';
  end if;

  -- gym hours / closure (simple same-day check using day-of-week; date-specific exception overrides if exists)
  v_day := extract(dow from p_start_at at time zone 'Africa/Cairo')::smallint;
  v_start_time := (p_start_at at time zone 'Africa/Cairo')::time;
  v_end_time := (p_end_at at time zone 'Africa/Cairo')::time;
  select exists(
    select 1 from public.gym_schedule g
    where g.is_closed=false
      and g.day_of_week = v_day
      and g.opens_at <= v_start_time and g.closes_at >= v_end_time
      and g.effective_from <= (p_start_at at time zone 'Africa/Cairo')::date
      and (g.effective_to is null or g.effective_to >= (p_start_at at time zone 'Africa/Cairo')::date)
  ) into v_ok_schedule;
  if not v_ok_schedule then
    -- allow if no schedule configured yet (demo-friendly) but block explicit closed-day/exception rows
    if exists(select 1 from public.gym_schedule) then
      raise exception 'Selected time is outside gym operating hours.';
    end if;
  end if;

  -- overlap prevention also enforced by exclusion constraints
  insert into public.training_sessions(member_id, trainer_id, start_at, end_at, status)
  values (v_uid, p_trainer_id, p_start_at, p_end_at, 'booked')
  returning session_id into v_session_id;

  insert into public.audit_logs(actor_user_id, action, entity_type, entity_id, details)
  values (v_uid, 'session_booked', 'training_session', v_session_id, jsonb_build_object('trainer_id',p_trainer_id,'start_at',p_start_at,'end_at',p_end_at));
  return v_session_id;
exception
  when exclusion_violation then
    raise exception 'This time slot is no longer available.';
end;
$$;

-- RPC: trainer upsert own availability (FR-028/29/30)
create or replace function public.upsert_own_availability(p_availability_id uuid, p_start_at timestamptz, p_end_at timestamptz, p_status availability_status default 'published')
returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_id uuid;
begin
  if not public.is_trainer() then raise exception 'Only a trainer can manage availability.'; end if;
  if p_end_at <= p_start_at then raise exception 'End time must be after start time.'; end if;

  if p_availability_id is null then
    insert into public.trainer_availability(trainer_id,start_at,end_at,status)
    values (v_uid,p_start_at,p_end_at,p_status) returning availability_id into v_id;
  else
    -- prevent updates that conflict with booked sessions
    if exists (
      select 1 from public.training_sessions s
      where s.trainer_id = v_uid and s.status='booked'
        and tstzrange(s.start_at,s.end_at,'[)') && tstzrange(p_start_at,p_end_at,'[)')
        and not (tstzrange(s.start_at,s.end_at,'[)') <@ tstzrange(p_start_at,p_end_at,'[)'))
    ) then
      -- if editing shrinks/moves window such that booked session is no longer fully contained
      raise exception 'Availability change conflicts with an existing booked session.';
    end if;
    update public.trainer_availability
      set start_at=p_start_at,end_at=p_end_at,status=p_status
      where availability_id=p_availability_id and trainer_id=v_uid
      returning availability_id into v_id;
    if v_id is null then raise exception 'Availability window not found.'; end if;
  end if;

  -- also block when any booked session would fall outside published window after edit? check booked sessions not contained
  if exists (
    select 1 from public.training_sessions s
    where s.trainer_id=v_uid and s.status='booked'
      and not exists (
        select 1 from public.trainer_availability a
        where a.trainer_id=v_uid and a.status='published' and a.start_at <= s.start_at and a.end_at >= s.end_at
      )
  ) then
    raise exception 'Availability change would leave a booked session outside published availability.';
  end if;

  insert into public.audit_logs(actor_user_id, action, entity_type, entity_id, details)
  values (v_uid,'availability_upserted','trainer_availability',v_id,jsonb_build_object('start_at',p_start_at,'end_at',p_end_at,'status',p_status));
  return v_id;
end;
$$;

grant usage on schema public to anon, authenticated;
grant select on public.membership_plans to anon, authenticated;
grant select, insert, update, delete on public.users, public.member_profiles, public.trainer_profiles, public.membership_plans, public.subscriptions, public.payments, public.trainer_availability, public.training_sessions, public.gym_schedule, public.audit_logs to authenticated;
grant execute on function public.request_subscription(uuid) to authenticated;
grant execute on function public.admin_finalize_payment(uuid,text) to authenticated;
grant execute on function public.create_training_booking(uuid,timestamptz,timestamptz) to authenticated;
grant execute on function public.upsert_own_availability(uuid,timestamptz,timestamptz,availability_status) to authenticated;
