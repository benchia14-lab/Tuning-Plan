-- Run once in the Supabase SQL editor (project jpodxbzhzgndujdaqldl) to create what the app needs.
-- Already applied to the live project; kept here so the database can be rebuilt.

-- Hydraulic Tuning Plan: one row per building tuning plan, filed under a state.
-- `snap` is the whole plan as the app saves it (the .htpj contents). When a plan
-- carries heavy parts (action photos, daily series) the full copy goes to the
-- htp-files bucket at `snap_path` and `snap` keeps the light copy.
-- `version` goes up on every save so two people saving over each other is noticed.
create table public.htp_projects (
  id bigint generated always as identity primary key,
  state text not null,
  title text not null,
  project_number text not null default '',
  client text not null default '',
  address text not null default '',
  prepared_by text not null default '',
  active boolean not null default true,
  deleted boolean not null default false,
  deleted_at timestamptz,
  deleted_by text not null default '',
  period_count integer not null default 0,
  system_count integer not null default 0,
  latest_period text not null default '',
  latest_revision text not null default '',
  snap jsonb,
  snap_path text not null default '',
  version integer not null default 1,
  created_by text not null default '',
  updated_by text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index htp_projects_state on public.htp_projects (state);

-- who may see and do what: level admin | editor | viewer | none,
-- states ["*"] or a list of state codes, projects { "VIC": "*" | ["1","2"] }
create table public.htp_users (
  email text primary key,
  name text not null default '',
  level text not null default 'none' check (level in ('admin','editor','viewer','none')),
  states jsonb not null default '[]'::jsonb,
  projects jsonb not null default '{}'::jsonb,
  first_seen timestamptz not null default now(),
  last_seen timestamptz not null default now(),
  updated_by text not null default '',
  updated_at timestamptz not null default now()
);

create table public.htp_settings (
  key text primary key,
  value jsonb not null default 'null'::jsonb,
  updated_by text not null default '',
  updated_at timestamptz not null default now()
);

alter table public.htp_projects enable row level security;
alter table public.htp_users enable row level security;
alter table public.htp_settings enable row level security;

create policy "htp read projects" on public.htp_projects for select to anon, authenticated using (true);
create policy "htp add projects" on public.htp_projects for insert to anon, authenticated with check (true);
create policy "htp update projects" on public.htp_projects for update to anon, authenticated using (true) with check (true);
create policy "htp read users" on public.htp_users for select to anon, authenticated using (true);
create policy "htp add users" on public.htp_users for insert to anon, authenticated with check (true);
create policy "htp update users" on public.htp_users for update to anon, authenticated using (true) with check (true);
create policy "htp read settings" on public.htp_settings for select to anon, authenticated using (true);
create policy "htp add settings" on public.htp_settings for insert to anon, authenticated with check (true);
create policy "htp update settings" on public.htp_settings for update to anon, authenticated using (true) with check (true);
-- no delete policy: projects are marked deleted, never removed

insert into storage.buckets (id, name, public, file_size_limit)
values ('htp-files', 'htp-files', false, 52428800)
on conflict (id) do nothing;
create policy "htp read files" on storage.objects for select to anon, authenticated using (bucket_id = 'htp-files');
create policy "htp write files" on storage.objects for insert to anon, authenticated with check (bucket_id = 'htp-files');
create policy "htp update files" on storage.objects for update to anon, authenticated using (bucket_id = 'htp-files') with check (bucket_id = 'htp-files');
