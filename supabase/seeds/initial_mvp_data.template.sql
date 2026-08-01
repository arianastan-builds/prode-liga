-- REAL MVP SEED: do not execute without final approval and a last data review.
--
-- This file is intentionally not named supabase/seed.sql so Supabase CLI does
-- not treat it as the project's automatic seed.

begin;

create temporary table seed_config (
  competition_name text not null
) on commit drop;

create temporary table seed_users (
  user_slot text primary key,
  auth_user_id uuid not null unique,
  display_name text not null,

  constraint seed_users_slot_valid
    check (user_slot in ('ARI', 'USER_1', 'USER_4'))
) on commit drop;

create temporary table seed_matchdays (
  number smallint primary key,
  name text
) on commit drop;

create temporary table seed_matches (
  matchday_number smallint not null references seed_matchdays (number),
  home_team text not null,
  away_team text not null,
  starts_at timestamptz not null,
  status text not null default 'scheduled',
  home_score smallint,
  away_score smallint,

  primary key (matchday_number, home_team, away_team)
) on commit drop;

-- V2 ARCHITECTURE NOTE: public.matches does not currently support source
-- metadata. A future approved schema may add source_type, source_name and
-- external_match_id. The provenance for the 15 fixtures below is:
-- source_type = 'manual', source_name = 'AFA', external_match_id = NULL.
-- These fields are intentionally not written by this V1-compatible seed.

-- REQUIRED INPUT 1: exactly one real competition row.
--
insert into seed_config (competition_name) values
  ('Clausura 2026');

-- REQUIRED INPUT 2: exactly these three real Supabase Auth users.
-- Only replace the UUID and display-name placeholders. Roles remain in
-- auth.users app_metadata and are validated below; this seed never changes them.
--
insert into seed_users (user_slot, auth_user_id, display_name) values
  ('ARI', '99333cc3-e2e0-4a2b-8692-a3665a92f64b'::uuid, 'Ari'),
  ('USER_1', '4f2dbbb6-ae90-4e2f-a1ca-254ad876ee5e'::uuid, 'Daniel'),
  ('USER_4', 'b5aac842-3685-44a2-b275-8c65e4017752'::uuid, 'Marcela');

-- REQUIRED INPUT 3: one row per real matchday.
-- Use NULL as name when the matchday has no separate display name.
--
insert into seed_matchdays (number, name) values
  (3, NULL);

-- REQUIRED INPUT 4: one row per real match.
-- starts_at must include its UTC offset. A scheduled match has NULL scores.
--
insert into seed_matches (
  matchday_number,
  home_team,
  away_team,
  starts_at,
  status,
  home_score,
  away_score
) values
  (3, 'Gimnasia (Mza.)', 'Unión', '2026-08-01T15:30:00-03:00'::timestamptz, 'scheduled', NULL, NULL),
  (3, 'Estudiantes (Río Cuarto)', 'Banfield', '2026-08-01T15:30:00-03:00'::timestamptz, 'scheduled', NULL, NULL),
  (3, 'Belgrano', 'Argentinos', '2026-08-01T18:00:00-03:00'::timestamptz, 'scheduled', NULL, NULL),
  (3, 'Estudiantes', 'Defensa y Justicia', '2026-08-01T18:00:00-03:00'::timestamptz, 'scheduled', NULL, NULL),
  (3, 'Racing', 'Tigre', '2026-08-01T20:30:00-03:00'::timestamptz, 'scheduled', NULL, NULL),
  (3, 'Deportivo Riestra', 'Barracas Central', '2026-08-02T14:30:00-03:00'::timestamptz, 'scheduled', NULL, NULL),
  (3, 'Aldosivi', 'Gimnasia', '2026-08-02T14:30:00-03:00'::timestamptz, 'scheduled', NULL, NULL),
  (3, 'Newell’s', 'Boca', '2026-08-02T17:00:00-03:00'::timestamptz, 'scheduled', NULL, NULL),
  (3, 'River', 'Rosario Central', '2026-08-02T19:15:00-03:00'::timestamptz, 'scheduled', NULL, NULL),
  (3, 'Lanús', 'Instituto', '2026-08-02T21:30:00-03:00'::timestamptz, 'scheduled', NULL, NULL),
  (3, 'Sarmiento', 'Independiente Rivadavia Mza.', '2026-08-03T16:45:00-03:00'::timestamptz, 'scheduled', NULL, NULL),
  (3, 'Platense', 'Talleres', '2026-08-03T19:00:00-03:00'::timestamptz, 'scheduled', NULL, NULL),
  (3, 'Vélez', 'Independiente', '2026-08-03T19:00:00-03:00'::timestamptz, 'scheduled', NULL, NULL),
  (3, 'Central Córdoba', 'San Lorenzo', '2026-08-03T21:15:00-03:00'::timestamptz, 'scheduled', NULL, NULL),
  (3, 'Huracán', 'Atlético Tucumán', '2026-08-03T21:15:00-03:00'::timestamptz, 'scheduled', NULL, NULL);

-- Safety checks. Any failure aborts the transaction before permanent data is
-- committed.
do $$
begin
  if (select count(*) from pg_temp.seed_config) <> 1 then
    raise exception 'seed_config must contain exactly one approved row';
  end if;

  if (select count(*) from pg_temp.seed_users) <> 3 then
    raise exception 'seed_users must contain exactly ARI, USER_1 and USER_4';
  end if;

  if (select count(*) from pg_temp.seed_matchdays) <> 1
    or not exists (
      select 1
      from pg_temp.seed_matchdays
      where number = 3
    )
  then
    raise exception 'seed_matchdays must contain exactly Matchday 3';
  end if;

  if (select count(*) from pg_temp.seed_matches) <> 15
    or exists (
      select 1
      from pg_temp.seed_matches
      where matchday_number <> 3
    )
  then
    raise exception 'seed_matches must contain exactly 15 Matchday 3 fixtures';
  end if;

  if (
    select count(*)
    from pg_temp.seed_users as seed_user
    join auth.users as auth_user
      on auth_user.id = seed_user.auth_user_id
  ) <> 3 then
    raise exception 'Every seed_users UUID must exist in auth.users';
  end if;

  if exists (
    select 1
    from pg_temp.seed_users as seed_user
    join auth.users as auth_user
      on auth_user.id = seed_user.auth_user_id
    where
      (
        seed_user.user_slot = 'ARI'
        and coalesce(auth_user.raw_app_meta_data ->> 'role', '') <> 'ADMIN'
      )
      or
      (
        seed_user.user_slot <> 'ARI'
        and coalesce(auth_user.raw_app_meta_data ->> 'role', 'USER') <> 'USER'
      )
  ) then
    raise exception 'ARI must be ADMIN and both regular users must be USER in app_metadata';
  end if;

  if exists (
    select 1
    from public.profiles as profile
    join pg_temp.seed_users as seed_user
      on seed_user.auth_user_id = profile.id
    where profile.display_name is distinct from seed_user.display_name
  ) then
    raise exception 'A profile already exists with a different display_name';
  end if;

  if exists (
    select 1
    from public.competitions as competition
    join pg_temp.seed_config as config
      on lower(btrim(config.competition_name)) = lower(btrim(competition.name))
  ) then
    raise exception 'A competition with the same normalized name already exists';
  end if;
end;
$$;

insert into public.profiles (id, display_name)
select seed_user.auth_user_id, seed_user.display_name
from pg_temp.seed_users as seed_user
on conflict (id) do nothing;

create temporary table seed_created_competition (
  id bigint primary key
) on commit drop;

with created_competition as (
  insert into public.competitions (name)
  select config.competition_name
  from pg_temp.seed_config as config
  returning id
)
insert into pg_temp.seed_created_competition (id)
select id
from created_competition;

insert into public.participations (competition_id, profile_id)
select competition.id, seed_user.auth_user_id
from pg_temp.seed_created_competition as competition
cross join pg_temp.seed_users as seed_user;

insert into public.matchdays (competition_id, number, name)
select competition.id, seed_matchday.number, seed_matchday.name
from pg_temp.seed_created_competition as competition
cross join pg_temp.seed_matchdays as seed_matchday;

insert into public.matches (
  competition_id,
  matchday_id,
  home_team,
  away_team,
  starts_at,
  status,
  home_score,
  away_score
)
select
  competition.id,
  matchday.id,
  seed_match.home_team,
  seed_match.away_team,
  seed_match.starts_at,
  seed_match.status,
  seed_match.home_score,
  seed_match.away_score
from pg_temp.seed_created_competition as competition
join public.matchdays as matchday
  on matchday.competition_id = competition.id
join pg_temp.seed_matches as seed_match
  on seed_match.matchday_number = matchday.number;

commit;
