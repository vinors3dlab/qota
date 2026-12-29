-- QOTA V1.19: tabelle personali per utente loggato (eseguire una volta in Supabase > SQL Editor)
create extension if not exists pgcrypto;

create table if not exists public.qota_materiali (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  dati jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.qota_materiali enable row level security;
drop policy if exists "qota_materiali_propri" on public.qota_materiali;
create policy "qota_materiali_propri" on public.qota_materiali
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

create table if not exists public.qota_stampanti (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  dati jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.qota_stampanti enable row level security;
drop policy if exists "qota_stampanti_propri" on public.qota_stampanti;
create policy "qota_stampanti_propri" on public.qota_stampanti
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

create table if not exists public.qota_commesse (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  dati jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.qota_commesse enable row level security;
drop policy if exists "qota_commesse_propri" on public.qota_commesse;
create policy "qota_commesse_propri" on public.qota_commesse
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

create table if not exists public.qota_impostazioni (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  dati jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.qota_impostazioni enable row level security;
drop policy if exists "qota_impostazioni_propri" on public.qota_impostazioni;
create policy "qota_impostazioni_propri" on public.qota_impostazioni
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- V1.88: configurazione pubblica (modalita test pubblico)
create table if not exists public.qota_config (
  chiave text primary key,
  valore jsonb not null default 'false'::jsonb
);
alter table public.qota_config enable row level security;
drop policy if exists "qota_config_lettura" on public.qota_config;
create policy "qota_config_lettura" on public.qota_config
  for select to anon, authenticated using (true);
drop policy if exists "qota_config_admin" on public.qota_config;
create policy "qota_config_admin" on public.qota_config
  for all to authenticated
  using (exists (select 1 from public.qota_admin a where a.email = auth.jwt() ->> 'email'))
  with check (exists (select 1 from public.qota_admin a where a.email = auth.jwt() ->> 'email'));
insert into public.qota_config (chiave, valore) values ('test_pubblico', 'false'::jsonb)
  on conflict (chiave) do nothing;
