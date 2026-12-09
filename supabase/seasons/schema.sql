-- Seasons patient diary. Run this entire file in the SQL editor of a NEW
-- Supabase project. Do not run it on the clinic-nav project, and do not run
-- the clinic-nav migrations (supabase/migrations) on this project.
--
-- Google Auth is configured in the dashboard, not here.
-- The anon key is what the Android app uses. Do not put the service_role
-- key in the app or in git. This file grants no other login access to a
-- patient's rows. Clinic staff access is not in this prototype.

-- ---------------------------------------------------------------------------
-- clinics. The patient can read one clinic by its code. She cannot write.
-- ---------------------------------------------------------------------------
create table public.clinics (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code = upper(code) and length(trim(code)) > 0),
  name text not null,
  region text not null,
  created_at timestamptz not null default now()
);

insert into public.clinics (code, name, region)
values ('AMBER', 'Amber Health', 'Hong Kong');

alter table public.clinics enable row level security;
revoke all on table public.clinics from anon, authenticated;

-- No select policy: a table read returns nothing. Lookup is the function
-- below, which returns a row only when the code matches. That is the
-- clinic-code screen, not a directory.

create or replace function public.clinic_for_code(p_code text)
returns table (id uuid, code text, name text, region text)
language sql
security definer
stable
set search_path = public
as $$
  select c.id, c.code, c.name, c.region
  from public.clinics c
  where c.code = upper(trim(coalesce(p_code, '')));
$$;

revoke all on function public.clinic_for_code(text) from public, anon;
grant execute on function public.clinic_for_code(text) to authenticated;

-- ---------------------------------------------------------------------------
-- profiles. Her Google name and email. Own row only.
-- ---------------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text,
  display_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
revoke all on table public.profiles from anon, authenticated;
grant select, insert, update on table public.profiles to authenticated;

create policy profiles_select_own
  on public.profiles for select to authenticated
  using (id = auth.uid());

create policy profiles_insert_own
  on public.profiles for insert to authenticated
  with check (id = auth.uid());

create policy profiles_update_own
  on public.profiles for update to authenticated
  using (id = auth.uid())
  with check (id = auth.uid());

create or replace function public.force_own_profile()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if auth.uid() is not null then
    new.id := auth.uid();
  end if;
  return new;
end;
$$;

create trigger profiles_force_own
  before insert or update on public.profiles
  for each row execute function public.force_own_profile();

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, display_name)
  values (
    new.id,
    new.email,
    coalesce(
      new.raw_user_meta_data ->> 'full_name',
      new.raw_user_meta_data ->> 'name',
      new.raw_user_meta_data ->> 'display_name'
    )
  )
  on conflict (id) do update
    set email = excluded.email,
        display_name = coalesce(excluded.display_name, public.profiles.display_name);
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- enrollments. One active clinic link. ended keeps her check-ins and drops
-- clinic access. Nothing in this prototype sets ended, and no policy lets
-- another login read her row.
-- ---------------------------------------------------------------------------
create table public.enrollments (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references auth.users (id) on delete cascade,
  clinic_id uuid not null references public.clinics (id),
  status text not null check (status in ('active', 'ended')),
  created_at timestamptz not null default now(),
  ended_at timestamptz
);

create unique index enrollments_one_active_per_patient
  on public.enrollments (patient_id)
  where status = 'active';

alter table public.enrollments enable row level security;
revoke all on table public.enrollments from anon, authenticated;
grant select, insert, update on table public.enrollments to authenticated;

create policy enrollments_select_own
  on public.enrollments for select to authenticated
  using (patient_id = auth.uid());

create policy enrollments_insert_own
  on public.enrollments for insert to authenticated
  with check (patient_id = auth.uid() and status = 'active');

create policy enrollments_update_own
  on public.enrollments for update to authenticated
  using (patient_id = auth.uid())
  with check (patient_id = auth.uid());

create or replace function public.force_own_patient()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if auth.uid() is not null then
    new.patient_id := auth.uid();
  end if;
  return new;
end;
$$;

create trigger enrollments_force_own
  before insert or update on public.enrollments
  for each row execute function public.force_own_patient();

-- ---------------------------------------------------------------------------
-- check_ins. One row per patient per Hong Kong calendar day. Scores are
-- required. Period defaults to skip. Sleep and steps are not stored.
-- ---------------------------------------------------------------------------
create table public.check_ins (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references auth.users (id) on delete cascade,
  log_date date not null,
  hot_flashes text not null check (hot_flashes in ('none', 'mild', 'moderate', 'severe')),
  night_sweats text not null check (night_sweats in ('none', 'mild', 'moderate', 'severe')),
  sleep text not null check (sleep in ('none', 'mild', 'moderate', 'severe')),
  mood text not null check (mood in ('none', 'mild', 'moderate', 'severe')),
  brain_fog text not null check (brain_fog in ('none', 'mild', 'moderate', 'severe')),
  joint_pain text not null check (joint_pain in ('none', 'mild', 'moderate', 'severe')),
  period text not null default 'skip' check (period in ('skip', 'none', 'spotting', 'bleeding')),
  note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (patient_id, log_date)
);

alter table public.check_ins enable row level security;
revoke all on table public.check_ins from anon, authenticated;
grant select, insert, update on table public.check_ins to authenticated;

create policy check_ins_select_own
  on public.check_ins for select to authenticated
  using (patient_id = auth.uid());

create policy check_ins_insert_own
  on public.check_ins for insert to authenticated
  with check (patient_id = auth.uid());

create policy check_ins_update_own
  on public.check_ins for update to authenticated
  using (patient_id = auth.uid())
  with check (patient_id = auth.uid());

create trigger check_ins_force_own
  before insert or update on public.check_ins
  for each row execute function public.force_own_patient();

create or replace function public.enforce_check_in_is_hk_today()
returns trigger
language plpgsql
set search_path = public
as $$
declare
  hk_today date := (timezone('Asia/Hong_Kong', now()))::date;
begin
  if tg_op = 'UPDATE' and old.log_date is distinct from hk_today then
    raise exception 'Earlier days stay as saved'
      using errcode = '23514';
  end if;
  if new.log_date is distinct from hk_today then
    raise exception 'A check-in can only be saved for today in Asia/Hong_Kong'
      using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger check_ins_hk_today
  before insert or update on public.check_ins
  for each row execute function public.enforce_check_in_is_hk_today();

create trigger check_ins_set_updated_at
  before update on public.check_ins
  for each row execute function public.set_updated_at();

comment on table public.check_ins is
  'Patient-owned daily scores. Sleep, steps, heart rate, diagnosis, price, and employer are not columns.';
