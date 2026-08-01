begin;

create schema if not exists private;

revoke all on schema private from public;
grant usage on schema private to authenticated;

create or replace function private.is_admin()
returns boolean
language sql
stable
set search_path = ''
as $$
  select coalesce(
    (auth.jwt() -> 'app_metadata' ->> 'role') = 'ADMIN',
    false
  );
$$;

create or replace function private.is_competition_member(target_competition_id bigint)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.participations as participation
    where participation.competition_id = target_competition_id
      and participation.profile_id = auth.uid()
  );
$$;

revoke all on function private.is_admin() from public;
revoke all on function private.is_competition_member(bigint) from public;
grant execute on function private.is_admin() to authenticated;
grant execute on function private.is_competition_member(bigint) to authenticated;

alter table public.profiles enable row level security;
alter table public.competitions enable row level security;
alter table public.participations enable row level security;
alter table public.matchdays enable row level security;
alter table public.matches enable row level security;
alter table public.predictions enable row level security;

revoke all on table public.profiles from anon;
revoke all on table public.competitions from anon;
revoke all on table public.participations from anon;
revoke all on table public.matchdays from anon;
revoke all on table public.matches from anon;
revoke all on table public.predictions from anon;
revoke all on all sequences in schema public from anon;

grant select, insert, update, delete on table public.profiles to authenticated;
grant select, insert, update, delete on table public.competitions to authenticated;
grant select, insert, update, delete on table public.participations to authenticated;
grant select, insert, update, delete on table public.matchdays to authenticated;
grant select, insert, update, delete on table public.matches to authenticated;
grant select, insert, update, delete on table public.predictions to authenticated;

grant usage, select on all sequences in schema public to authenticated;

create policy profiles_select_own
on public.profiles
for select
to authenticated
using (
  private.is_admin()
  or id = auth.uid()
);

create policy profiles_update_own
on public.profiles
for update
to authenticated
using (id = auth.uid())
with check (id = auth.uid());

create policy competitions_select_assigned
on public.competitions
for select
to authenticated
using (
  private.is_admin()
  or private.is_competition_member(id)
);

create policy participations_select_own
on public.participations
for select
to authenticated
using (
  private.is_admin()
  or profile_id = auth.uid()
);

create policy matchdays_select_assigned
on public.matchdays
for select
to authenticated
using (
  private.is_admin()
  or private.is_competition_member(competition_id)
);

create policy matches_select_assigned
on public.matches
for select
to authenticated
using (
  private.is_admin()
  or private.is_competition_member(competition_id)
);

create policy predictions_select_own
on public.predictions
for select
to authenticated
using (
  private.is_admin()
  or exists (
    select 1
    from public.participations as participation
    where participation.id = predictions.participation_id
      and participation.profile_id = auth.uid()
  )
);

create policy profiles_admin_all
on public.profiles
for all
to authenticated
using (private.is_admin())
with check (private.is_admin());

create policy competitions_admin_all
on public.competitions
for all
to authenticated
using (private.is_admin())
with check (private.is_admin());

create policy participations_admin_all
on public.participations
for all
to authenticated
using (private.is_admin())
with check (private.is_admin());

create policy matchdays_admin_all
on public.matchdays
for all
to authenticated
using (private.is_admin())
with check (private.is_admin());

create policy matches_admin_all
on public.matches
for all
to authenticated
using (private.is_admin())
with check (private.is_admin());

create policy predictions_admin_all
on public.predictions
for all
to authenticated
using (private.is_admin())
with check (private.is_admin());

commit;
