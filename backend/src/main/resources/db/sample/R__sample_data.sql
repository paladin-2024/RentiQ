-- Sample data for development. Companies, people and prices are invented.
-- Every account's password is "rentiq-demo".
create extension if not exists pgcrypto;

insert into company (name, city, phone)
select * from (values
  ('Nyiragongo Auto', 'GOMA', '+243 000 000 001'),
  ('Kivu Mobilité', 'GOMA', '+243 000 000 002'),
  ('Gombe Location', 'KINSHASA', '+243 000 000 003'),
  ('Fleuve Cars', 'KINSHASA', '+243 000 000 004')) v
where not exists (select 1 from company);

insert into app_user (email, password_hash, full_name, phone, company_id)
select v.email, crypt('rentiq-demo', gen_salt('bf', 10)), v.full_name, v.phone, c.id
from (values
  ('client@rentiq.test', 'Amani Client', '+243 000 000 010', null),
  ('client2@rentiq.test', 'Neema Client', '+243 000 000 011', null),
  ('goma@rentiq.test', 'Agent Nyiragongo', '+243 000 000 001', 'Nyiragongo Auto'),
  ('kinshasa@rentiq.test', 'Agent Gombe', '+243 000 000 003', 'Gombe Location')) v(email, full_name, phone, company)
left join company c on c.name = v.company
on conflict (email) do nothing;

insert into car (company_id, make, model, year, category, seats, automatic, four_by_four, plate, usd_per_day)
select c.id, v.make, v.model, v.year, v.category, v.seats, v.automatic, v.awd, v.plate, v.usd
from (values
  ('Nyiragongo Auto', 'Toyota', 'Land Cruiser Prado', 2019, 'SUV', 7, true, true, 'DEMO-001', 120),
  ('Nyiragongo Auto', 'Toyota', 'RAV4', 2017, 'SUV', 5, true, true, 'DEMO-002', 75),
  ('Nyiragongo Auto', 'Toyota', 'Hilux', 2020, 'PICKUP', 5, false, true, 'DEMO-003', 110),
  ('Kivu Mobilité', 'Toyota', 'HiAce', 2016, 'MINIBUS', 14, false, false, 'DEMO-004', 95),
  ('Kivu Mobilité', 'Nissan', 'X-Trail', 2018, 'SUV', 5, true, true, 'DEMO-005', 70),
  ('Gombe Location', 'Toyota', 'Corolla', 2019, 'SEDAN', 5, true, false, 'DEMO-006', 50),
  ('Gombe Location', 'Mercedes-Benz', 'Classe E', 2020, 'SEDAN', 5, true, false, 'DEMO-007', 150),
  ('Gombe Location', 'Hyundai', 'H-1', 2018, 'MINIBUS', 9, false, false, 'DEMO-008', 90),
  ('Fleuve Cars', 'Mitsubishi', 'Pajero', 2016, 'SUV', 7, true, true, 'DEMO-009', 85),
  ('Fleuve Cars', 'Ford', 'Ranger', 2021, 'PICKUP', 5, false, true, 'DEMO-010', 105)
) v(company, make, model, year, category, seats, automatic, awd, plate, usd)
join company c on c.name = v.company
on conflict (company_id, plate) do nothing;

insert into booking (car_id, renter_id, period, status, payment_method, total_usd, total_cdf)
select c.id, u.id, daterange(current_date + v.start_in, current_date + v.start_in + v.days),
       v.status, v.pay, c.usd_per_day * v.days, c.usd_per_day * v.days * 2500
from (values
  ('DEMO-001', 'client@rentiq.test', 2, 4, 'CONFIRMED', 'MPESA'),
  ('DEMO-001', 'client2@rentiq.test', 9, 3, 'PENDING', 'AIRTEL'),
  ('DEMO-002', 'client2@rentiq.test', 1, 6, 'CONFIRMED', 'CASH'),
  ('DEMO-003', 'client2@rentiq.test', 5, 5, 'PENDING', 'ORANGE'),
  ('DEMO-005', 'client2@rentiq.test', 0, 3, 'CONFIRMED', 'CASH'),
  ('DEMO-006', 'client@rentiq.test', 12, 2, 'PENDING', 'AIRTEL'),
  ('DEMO-007', 'client2@rentiq.test', 3, 7, 'CONFIRMED', 'MPESA')
) v(plate, email, start_in, days, status, pay)
join car c on c.plate = v.plate
join app_user u on u.email = v.email
where not exists (select 1 from booking);
