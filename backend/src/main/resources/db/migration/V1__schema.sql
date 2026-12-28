create extension if not exists btree_gist;

create table company (
  id         bigint generated always as identity primary key,
  name       text not null,
  city       text not null check (city in ('GOMA', 'KINSHASA')),
  phone      text not null,
  created_at timestamptz not null default now()
);

create table app_user (
  id            bigint generated always as identity primary key,
  email         text not null unique check (email = lower(email)),
  password_hash text not null,
  full_name     text not null,
  phone         text not null,
  company_id    bigint references company, -- null for renters
  created_at    timestamptz not null default now()
);

create table car (
  id           bigint generated always as identity primary key,
  company_id   bigint not null references company,
  make         text not null,
  model        text not null,
  year         int not null,
  category     text not null check (category in ('SUV', 'SEDAN', 'PICKUP', 'MINIBUS')),
  seats        int not null check (seats between 1 and 60),
  automatic    boolean not null,
  four_by_four boolean not null,
  plate        text not null,
  usd_per_day  numeric(8, 2) not null check (usd_per_day > 0),
  listed       boolean not null default true,
  unique (company_id, plate)
);

create table booking (
  id             bigint generated always as identity primary key,
  car_id         bigint not null references car,
  renter_id      bigint not null references app_user,
  period         daterange not null check (not isempty(period)), -- return day is excluded
  status         text not null default 'PENDING'
                 check (status in ('PENDING', 'CONFIRMED', 'DECLINED', 'CANCELLED', 'EXPIRED')),
  payment_method text not null check (payment_method in ('MPESA', 'AIRTEL', 'ORANGE', 'CASH')),
  total_usd      numeric(10, 2) not null,
  total_cdf      numeric(14, 0) not null,
  created_at     timestamptz not null default now(),
  constraint booking_no_overlap exclude using gist (car_id with =, period with &&)
    where (status in ('PENDING', 'CONFIRMED'))
);

create index on booking (renter_id);
