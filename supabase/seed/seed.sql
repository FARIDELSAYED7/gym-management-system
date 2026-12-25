-- Synthetic demo data (run after creating auth users, or adapt IDs)
-- This file assumes you create auth users in Supabase Auth with these emails and then insert matching public rows.
-- For local demos, easiest path is: create users via Auth UI/API, then run the upserts below with real UUIDs.

insert into public.membership_plans (name, description, duration_days, price, currency_code, facilities, is_active)
values
('Monthly', 'Full access to the gym floor and group area for your training routine.', 30, 400, 'EGP', array['Gym floor','Locker room','Group area'], true),
('Quarterly', 'Three months of full gym access with better value.', 90, 1000, 'EGP', array['Gym floor','Locker room','Group area','Sauna'], true),
('Annual', 'Best value annual plan for committed members.', 365, 3500, 'EGP', array['Gym floor','Locker room','Group area','Sauna','Pool'], true)
on conflict do nothing;

-- Sample schedule (Sun-Sat, 0=Sunday)
insert into public.gym_schedule (day_of_week, opens_at, closes_at, is_closed, effective_from)
values
(0,'08:00','22:00',false,current_date),
(1,'06:00','23:00',false,current_date),
(2,'06:00','23:00',false,current_date),
(3,'06:00','23:00',false,current_date),
(4,'06:00','23:00',false,current_date),
(5,'06:00','23:00',false,current_date),
(6,'08:00','20:00',false,current_date);
