begin;

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null,
  created_at timestamptz not null default now(),

  constraint profiles_display_name_not_blank
    check (char_length(btrim(display_name)) between 1 and 80)
);

comment on table public.profiles is
  'Public application data associated one-to-one with an authenticated user.';

create table public.competitions (
  id bigint generated always as identity primary key,
  name text not null,
  created_at timestamptz not null default now(),

  constraint competitions_name_not_blank
    check (char_length(btrim(name)) between 1 and 120)
);

comment on table public.competitions is
  'Prediction tournaments to which players are assigned.';

create table public.participations (
  id bigint generated always as identity primary key,
  competition_id bigint not null,
  profile_id uuid not null,
  created_at timestamptz not null default now(),

  constraint participations_competition_fk
    foreign key (competition_id)
    references public.competitions (id)
    on delete cascade,
  constraint participations_profile_fk
    foreign key (profile_id)
    references public.profiles (id)
    on delete cascade,
  constraint participations_competition_profile_key
    unique (competition_id, profile_id),
  constraint participations_id_competition_key
    unique (id, competition_id)
);

comment on table public.participations is
  'Membership of a profile in a competition.';

create table public.matchdays (
  id bigint generated always as identity primary key,
  competition_id bigint not null,
  number smallint not null,
  name text,
  created_at timestamptz not null default now(),

  constraint matchdays_competition_fk
    foreign key (competition_id)
    references public.competitions (id)
    on delete cascade,
  constraint matchdays_number_positive
    check (number > 0),
  constraint matchdays_name_not_blank
    check (name is null or char_length(btrim(name)) between 1 and 80),
  constraint matchdays_competition_number_key
    unique (competition_id, number),
  constraint matchdays_id_competition_key
    unique (id, competition_id)
);

comment on table public.matchdays is
  'Numbered rounds or fechas within a competition.';

create table public.matches (
  id bigint generated always as identity primary key,
  competition_id bigint not null,
  matchday_id bigint not null,
  home_team text not null,
  away_team text not null,
  starts_at timestamptz not null,
  status text not null default 'scheduled',
  home_score smallint,
  away_score smallint,
  created_at timestamptz not null default now(),

  constraint matches_matchday_competition_fk
    foreign key (matchday_id, competition_id)
    references public.matchdays (id, competition_id)
    on delete cascade,
  constraint matches_home_team_not_blank
    check (char_length(btrim(home_team)) between 1 and 100),
  constraint matches_away_team_not_blank
    check (char_length(btrim(away_team)) between 1 and 100),
  constraint matches_teams_are_different
    check (lower(btrim(home_team)) <> lower(btrim(away_team))),
  constraint matches_status_valid
    check (status in ('scheduled', 'in_progress', 'finished')),
  constraint matches_home_score_non_negative
    check (home_score is null or home_score >= 0),
  constraint matches_away_score_non_negative
    check (away_score is null or away_score >= 0),
  constraint matches_result_complete
    check (
      (status = 'finished' and home_score is not null and away_score is not null)
      or
      (status <> 'finished' and home_score is null and away_score is null)
    ),
  constraint matches_id_competition_key
    unique (id, competition_id)
);

comment on table public.matches is
  'Scheduled football matches and, once finished, their official score.';

create table public.predictions (
  id bigint generated always as identity primary key,
  competition_id bigint not null,
  participation_id bigint not null,
  match_id bigint not null,
  predicted_home_score smallint not null,
  predicted_away_score smallint not null,
  points_awarded smallint,
  created_at timestamptz not null default now(),

  constraint predictions_participation_competition_fk
    foreign key (participation_id, competition_id)
    references public.participations (id, competition_id)
    on delete cascade,
  constraint predictions_match_competition_fk
    foreign key (match_id, competition_id)
    references public.matches (id, competition_id)
    on delete cascade,
  constraint predictions_home_score_non_negative
    check (predicted_home_score >= 0),
  constraint predictions_away_score_non_negative
    check (predicted_away_score >= 0),
  constraint predictions_points_valid
    check (points_awarded is null or points_awarded in (0, 3, 6)),
  constraint predictions_participation_match_key
    unique (participation_id, match_id)
);

comment on table public.predictions is
  'One predicted score per participant and match; points remain null until calculated.';

create index participations_profile_id_idx
  on public.participations (profile_id);

create index matches_competition_starts_at_idx
  on public.matches (competition_id, starts_at);

create index matches_matchday_starts_at_idx
  on public.matches (matchday_id, starts_at);

create index predictions_match_id_idx
  on public.predictions (match_id);

commit;
