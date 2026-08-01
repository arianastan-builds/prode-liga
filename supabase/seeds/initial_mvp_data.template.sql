-- TEMPLATE ONLY: do not execute until every input section has been completed
-- with approved real data.
--
-- This file is intentionally not named supabase/seed.sql so Supabase CLI does
-- not treat it as the project's automatic seed.

begin;

create temporary table seed_config (
  ari_auth_user_id uuid not null,
  ari_display_name text not null,
  competition_name text not null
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

-- REQUIRED INPUT 1: exactly one configuration row.
--
-- insert into seed_config (
--   ari_auth_user_id,
--   ari_display_name,
--   competition_name
-- ) values (
--   '<ARI_AUTH_USER_UUID>'::uuid,
--   '<ARI_DISPLAY_NAME>',
--   '<COMPETITION_NAME>'
-- );

-- REQUIRED INPUT 2: one row per real matchday.
-- Use NULL as name when the matchday has no separate display name.
--
-- insert into seed_matchdays (number, name) values
--   (<MATCHDAY_NUMBER>, NULL);

-- REQUIRED INPUT 3: one row per real match.
-- starts_at must include its UTC offset. A scheduled match has NULL scores.
--
-- insert into seed_matches (
--   matchday_number,
--   home_team,
--   away_team,
--   starts_at,
--   status,
--   home_score,
--   away_score
-- ) values
--   (
--     <MATCHDAY_NUMBER>,
--     '<HOME_TEAM>',
--     '<AWAY_TEAM>',
--     '<YYYY-MM-DDTHH:MM:SS-03:00>'::timestamptz,
--     'scheduled',
--     NULL,
--     NULL
--   );

-- Safety checks. With the input sections still empty, this block raises an
-- exception and the transaction writes no permanent data.
do $$
begin
  if (select count(*) from pg_temp.seed_config) <> 1 then
    raise exception 'seed_config must contain exactly one approved row';
  end if;

  if not exists (select 1 from pg_temp.seed_matchdays) then
    raise exception 'seed_matchdays must contain approved real matchdays';
  end if;

  if not exists (select 1 from pg_temp.seed_matches) then
    raise exception 'seed_matches must contain approved real matches';
  end if;

  if not exists (
    select 1
    from auth.users as auth_user
    join pg_temp.seed_config as config
      on config.ari_auth_user_id = auth_user.id
  ) then
    raise exception 'ari_auth_user_id does not exist in auth.users';
  end if;

  if exists (
    select 1
    from public.profiles as profile
    join pg_temp.seed_config as config
      on config.ari_auth_user_id = profile.id
    where profile.display_name is distinct from config.ari_display_name
  ) then
    raise exception 'Ari profile already exists with a different display_name';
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
select config.ari_auth_user_id, config.ari_display_name
from pg_temp.seed_config as config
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
select competition.id, config.ari_auth_user_id
from pg_temp.seed_created_competition as competition
cross join pg_temp.seed_config as config;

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
