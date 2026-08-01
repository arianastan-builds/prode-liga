begin;

-- Regular players write only through save_prediction. ADMIN keeps the full
-- direct access established by the initial RLS migration.
drop policy if exists predictions_admin_all on public.predictions;

create policy predictions_admin_all
on public.predictions
for all
to authenticated
using (private.is_admin())
with check (private.is_admin());

create or replace function public.save_prediction(
  p_match_id bigint,
  p_home_score integer,
  p_away_score integer
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  authenticated_user_id uuid := auth.uid();
  target_competition_id bigint;
  target_participation_id bigint;
  target_starts_at timestamptz;
  affected_rows integer;
begin
  if authenticated_user_id is null then
    raise exception using
      errcode = '28000',
      message = 'authentication_required';
  end if;

  if p_match_id is null or p_match_id <= 0 then
    raise exception using
      errcode = '22023',
      message = 'invalid_match';
  end if;

  if p_home_score is null
    or p_away_score is null
    or p_home_score < 0
    or p_away_score < 0
    or p_home_score > 32767
    or p_away_score > 32767
  then
    raise exception using
      errcode = '22023',
      message = 'invalid_score';
  end if;

  select
    target_match.competition_id,
    participation.id,
    target_match.starts_at
  into
    target_competition_id,
    target_participation_id,
    target_starts_at
  from public.matches as target_match
  join public.participations as participation
    on participation.competition_id = target_match.competition_id
   and participation.profile_id = authenticated_user_id
  where target_match.id = p_match_id;

  if not found then
    raise exception using
      errcode = 'P0001',
      message = 'match_not_assigned';
  end if;

  if now() >= target_starts_at then
    raise exception using
      errcode = 'P0001',
      message = 'prediction_locked';
  end if;

  insert into public.predictions (
    competition_id,
    participation_id,
    match_id,
    predicted_home_score,
    predicted_away_score
  )
  values (
    target_competition_id,
    target_participation_id,
    p_match_id,
    p_home_score::smallint,
    p_away_score::smallint
  )
  on conflict (participation_id, match_id)
  do update set
    predicted_home_score = excluded.predicted_home_score,
    predicted_away_score = excluded.predicted_away_score
  where public.predictions.points_awarded is null;

  get diagnostics affected_rows = row_count;

  if affected_rows = 0 then
    raise exception using
      errcode = 'P0001',
      message = 'prediction_already_scored';
  end if;
end;
$$;

comment on function public.save_prediction(bigint, integer, integer) is
  'Creates or edits the authenticated participant prediction before kickoff.';

revoke execute
on function public.save_prediction(bigint, integer, integer)
from public;

revoke execute
on function public.save_prediction(bigint, integer, integer)
from anon;

grant execute
on function public.save_prediction(bigint, integer, integer)
to authenticated;

commit;
