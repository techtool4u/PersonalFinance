-- =====================================================================
-- Personal Finance Vault — Supabase schema
-- Run this once in Supabase Dashboard → SQL Editor → New query → Run.
-- All tables are prefixed with personalFinance_ (quoted, case-sensitive).
-- =====================================================================

-- Allow-list of people who may read/write the vault (matched on auth email).
create table if not exists public."personalFinance_users" (
  email       text primary key,
  username    text not null unique,
  created_at  timestamptz not null default now()
);

create table if not exists public."personalFinance_accounts" (
  id           uuid primary key default gen_random_uuid(),
  name         text not null,
  type         text not null default 'Savings',
  institution  text,
  principal    numeric(16,2) not null default 0,
  rate         numeric(8,4)  not null default 0,
  compounding  text not null default '0',          -- 0,1,2,4,12,365
  start_date   date,
  sort_order   integer not null default 0,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

create table if not exists public."personalFinance_properties" (
  id                uuid primary key default gen_random_uuid(),
  name              text not null,
  type              text not null default 'Land',
  location          text,
  area              numeric(16,2) default 0,
  area_unit         text default 'sq ft',
  purchase_price    numeric(16,2) not null default 0,
  market_value      numeric(16,2) not null default 0,
  purchase_date     date,
  loan_outstanding  numeric(16,2) not null default 0,
  emi               numeric(16,2) not null default 0,
  rent              numeric(16,2) not null default 0,
  notes             text,
  sort_order        integer not null default 0,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

-- One row per snapshot (created on every add/edit/delete).
create table if not exists public."personalFinance_history" (
  id          uuid primary key default gen_random_uuid(),
  date        timestamptz not null default now(),
  date_key    date not null,
  action      text not null,
  snapshot    jsonb not null,            -- totals, byType, entries, propEntries
  created_by  text,
  created_at  timestamptz not null default now()
);
create index if not exists "personalFinance_history_date_idx"
  on public."personalFinance_history" (date);

-- Keep updated_at fresh
create or replace function public."personalFinance_touch"() returns trigger
language plpgsql as $$ begin new.updated_at = now(); return new; end $$;

drop trigger if exists "personalFinance_accounts_touch" on public."personalFinance_accounts";
create trigger "personalFinance_accounts_touch" before update on public."personalFinance_accounts"
  for each row execute function public."personalFinance_touch"();
drop trigger if exists "personalFinance_properties_touch" on public."personalFinance_properties";
create trigger "personalFinance_properties_touch" before update on public."personalFinance_properties"
  for each row execute function public."personalFinance_touch"();

-- ---------------------------------------------------------------------
-- Row Level Security: only signed-in users on the allow-list get access.
-- The publishable key alone can read NOTHING.
-- ---------------------------------------------------------------------
create or replace function public."personalFinance_is_member"() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public."personalFinance_users"
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;

alter table public."personalFinance_users"      enable row level security;
alter table public."personalFinance_accounts"   enable row level security;
alter table public."personalFinance_properties" enable row level security;
alter table public."personalFinance_history"    enable row level security;

drop policy if exists "pf_users_read" on public."personalFinance_users";
create policy "pf_users_read" on public."personalFinance_users"
  for select to authenticated using (public."personalFinance_is_member"());

drop policy if exists "pf_accounts_all" on public."personalFinance_accounts";
create policy "pf_accounts_all" on public."personalFinance_accounts"
  for all to authenticated
  using (public."personalFinance_is_member"()) with check (public."personalFinance_is_member"());

drop policy if exists "pf_properties_all" on public."personalFinance_properties";
create policy "pf_properties_all" on public."personalFinance_properties"
  for all to authenticated
  using (public."personalFinance_is_member"()) with check (public."personalFinance_is_member"());

drop policy if exists "pf_history_all" on public."personalFinance_history";
create policy "pf_history_all" on public."personalFinance_history"
  for all to authenticated
  using (public."personalFinance_is_member"()) with check (public."personalFinance_is_member"());

revoke all on public."personalFinance_users", public."personalFinance_accounts",
              public."personalFinance_properties", public."personalFinance_history" from anon;
grant select on public."personalFinance_users" to authenticated;
grant select, insert, update, delete on public."personalFinance_accounts",
  public."personalFinance_properties", public."personalFinance_history" to authenticated;

-- ---------------------------------------------------------------------
-- Allow-listed members. Create matching users in
-- Authentication → Users → "Add user" (tick "Auto Confirm User").
-- The app lets you sign in with just the username; it appends @personalfinance.app
-- ---------------------------------------------------------------------
insert into public."personalFinance_users" (email, username) values
  ('anil@personalfinance.app',    'anil'),
  ('sujatha@personalfinance.app', 'sujatha')
on conflict (email) do nothing;
