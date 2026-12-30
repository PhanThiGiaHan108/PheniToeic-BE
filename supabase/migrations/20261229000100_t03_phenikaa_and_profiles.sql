-- ============================================================================
-- Task T-03: Migration nhóm Phenikaa (faculties, majors, output_standards)
--            + profiles, triggers, indexes, Storage bucket & RLS Policies
-- Spec refs: 03_Database_Schema (STT 1..4), QT-01, QT-02, FN-01..FN-05
-- ============================================================================

-- 1. Private helper schema (not exposed to PostgREST Data API)
create schema if not exists private;

revoke all on schema private from public, anon, authenticated;
grant usage on schema private to authenticated, service_role;

-- 2. Tables: Phenikaa catalog (faculties, majors, output_standards)
create table if not exists public.faculties (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.majors (
  id uuid primary key default gen_random_uuid(),
  faculty_id uuid not null references public.faculties(id) on delete cascade,
  code text not null unique,
  name text not null,
  program_type text not null default 'standard'
    check (program_type in ('standard', 'special', 'language')),
  created_at timestamptz not null default now()
);

create index if not exists majors_faculty_id_idx
  on public.majors (faculty_id);

create table if not exists public.output_standards (
  id uuid primary key default gen_random_uuid(),
  major_id uuid not null references public.majors(id) on delete cascade,
  min_cohort integer not null default 17 check (min_cohort > 0),
  cefr_level text not null check (cefr_level in ('B1', 'B2', 'C1')),
  min_listening integer check (min_listening is null or (min_listening >= 0 and min_listening <= 495)),
  min_reading integer check (min_reading is null or (min_reading >= 0 and min_reading <= 495)),
  min_lr_total integer check (min_lr_total is null or (min_lr_total >= 0 and min_lr_total <= 990)),
  min_speaking integer check (min_speaking is null or (min_speaking >= 0 and min_speaking <= 200)),
  min_writing integer check (min_writing is null or (min_writing >= 0 and min_writing <= 200)),
  min_sw_total integer check (min_sw_total is null or (min_sw_total >= 0 and min_sw_total <= 400)),
  equivalents_json jsonb not null default '{}'::jsonb,
  decision_ref text not null default '1010/QĐ-ĐHP-ĐT',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint output_standards_major_cohort_unique unique (major_id, min_cohort)
);

create index if not exists output_standards_major_id_idx
  on public.output_standards (major_id);

-- 3. Table: User Profiles
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  full_name text,
  avatar_url text,
  role text not null default 'student' check (role in ('student', 'admin')),
  is_phenikaa boolean not null default false,
  student_id text unique,
  cohort integer check (cohort is null or (cohort >= 1 and cohort <= 50)),
  faculty_id uuid references public.faculties(id) on delete set null,
  major_id uuid references public.majors(id) on delete set null,
  requires_four_skills boolean not null default false,
  target_lr_score integer check (target_lr_score is null or (target_lr_score >= 10 and target_lr_score <= 990)),
  target_sw_score integer check (target_sw_score is null or (target_sw_score >= 0 and target_sw_score <= 400)),
  target_exam_date date,
  onboarding_completed boolean not null default false,
  current_streak integer not null default 0 check (current_streak >= 0),
  longest_streak integer not null default 0 check (longest_streak >= 0),
  last_activity_date date,
  theme text not null default 'system' check (theme in ('light', 'dark', 'system')),
  sfx_enabled boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists profiles_faculty_id_idx
  on public.profiles (faculty_id);

create index if not exists profiles_major_id_idx
  on public.profiles (major_id);

-- 4. Security Definer helper in private schema to check admin role without RLS recursion
create or replace function private.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles
    where id = (select auth.uid())
      and role = 'admin'
  );
$$;

revoke execute on function private.is_admin() from public, anon;
grant execute on function private.is_admin() to authenticated, service_role;

-- 5. Triggers: updated_at, role self-escalation protection, QT-02 invariant & auto-create profile
create or replace function private.set_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists set_output_standards_updated_at on public.output_standards;
create trigger set_output_standards_updated_at
  before update on public.output_standards
  for each row
  execute function private.set_updated_at();

create or replace function private.before_profile_write()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' then
    new.updated_at := now();
    -- Prevent non-admin client roles from changing their own role
    if current_user in ('authenticated', 'anon')
       and new.role is distinct from old.role
       and not (select private.is_admin()) then
      raise exception 'Insufficient privileges to modify profile role'
        using errcode = '42501';
    end if;
  end if;

  -- QT-02: Phenikaa students with cohort >= 17 always track all 4 skills
  if new.is_phenikaa and new.cohort is not null and new.cohort >= 17 then
    new.requires_four_skills := true;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_before_profile_write on public.profiles;
create trigger trg_before_profile_write
  before insert or update on public.profiles
  for each row
  execute function private.before_profile_write();

-- Auto-create profile row when a new user signs up via Email or Google OAuth (FN-01, FN-02, QT-01)
create or replace function private.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_email text := coalesce(new.email, '');
  v_email_lower text := lower(coalesce(new.email, ''));
  v_full_name text := coalesce(
    new.raw_user_meta_data ->> 'full_name',
    new.raw_user_meta_data ->> 'name'
  );
  v_avatar_url text := coalesce(
    new.raw_user_meta_data ->> 'avatar_url',
    new.raw_user_meta_data ->> 'picture'
  );
  v_is_phenikaa boolean := false;
  v_local_part text := '';
  v_student_id text := null;
  v_cohort integer := null;
  v_requires_four boolean := false;
  v_calc_cohort integer := null;
begin
  if v_email_lower like '%@st.phenikaa-uni.edu.vn' then
    v_is_phenikaa := true;
    v_local_part := split_part(v_email_lower, '@', 1);

    -- Check QT-01: pure 8-digit (K17/K18) or 12-digit (K19+) MSSV in email prefix
    if v_local_part ~ '^\d{8}$' then
      v_calc_cohort := substring(v_local_part, 1, 2)::integer - 6;
      if v_calc_cohort in (17, 18) then
        v_student_id := v_local_part;
        v_cohort := v_calc_cohort;
      end if;
    elsif v_local_part ~ '^\d{12}$' then
      v_calc_cohort := substring(v_local_part, 1, 2)::integer - 6;
      if v_calc_cohort >= 19 then
        v_student_id := v_local_part;
        v_cohort := v_calc_cohort;
      end if;
    end if;

    if v_student_id is not null and exists (
      select 1 from public.profiles where student_id = v_student_id
    ) then
      v_student_id := null;
    end if;

    if v_cohort is not null and v_cohort >= 17 then
      v_requires_four := true;
    end if;
  end if;

  insert into public.profiles (
    id,
    email,
    full_name,
    avatar_url,
    role,
    is_phenikaa,
    student_id,
    cohort,
    requires_four_skills
  )
  values (
    new.id,
    v_email,
    v_full_name,
    v_avatar_url,
    'student',
    v_is_phenikaa,
    v_student_id,
    v_cohort,
    v_requires_four
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

revoke execute on function private.handle_new_auth_user() from public, anon, authenticated;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function private.handle_new_auth_user();

-- 6. Enable Row Level Security & Define Policies
alter table public.faculties enable row level security;
alter table public.majors enable row level security;
alter table public.output_standards enable row level security;
alter table public.profiles enable row level security;

-- Faculties: public read, admin write
drop policy if exists faculties_select_public on public.faculties;
create policy faculties_select_public on public.faculties
  for select to anon, authenticated
  using (true);

drop policy if exists faculties_insert_admin on public.faculties;
create policy faculties_insert_admin on public.faculties
  for insert to authenticated
  with check ((select private.is_admin()));

drop policy if exists faculties_update_admin on public.faculties;
create policy faculties_update_admin on public.faculties
  for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

drop policy if exists faculties_delete_admin on public.faculties;
create policy faculties_delete_admin on public.faculties
  for delete to authenticated
  using ((select private.is_admin()));

-- Majors: public read, admin write
drop policy if exists majors_select_public on public.majors;
create policy majors_select_public on public.majors
  for select to anon, authenticated
  using (true);

drop policy if exists majors_insert_admin on public.majors;
create policy majors_insert_admin on public.majors
  for insert to authenticated
  with check ((select private.is_admin()));

drop policy if exists majors_update_admin on public.majors;
create policy majors_update_admin on public.majors
  for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

drop policy if exists majors_delete_admin on public.majors;
create policy majors_delete_admin on public.majors
  for delete to authenticated
  using ((select private.is_admin()));

-- Output Standards: public read, admin write
drop policy if exists output_standards_select_public on public.output_standards;
create policy output_standards_select_public on public.output_standards
  for select to anon, authenticated
  using (true);

drop policy if exists output_standards_insert_admin on public.output_standards;
create policy output_standards_insert_admin on public.output_standards
  for insert to authenticated
  with check ((select private.is_admin()));

drop policy if exists output_standards_update_admin on public.output_standards;
create policy output_standards_update_admin on public.output_standards
  for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

drop policy if exists output_standards_delete_admin on public.output_standards;
create policy output_standards_delete_admin on public.output_standards
  for delete to authenticated
  using ((select private.is_admin()));

-- Profiles: own profile or admin read/update; own insert (student role only); admin delete
drop policy if exists profiles_select_own_or_admin on public.profiles;
create policy profiles_select_own_or_admin on public.profiles
  for select to authenticated
  using ((select auth.uid()) = id or (select private.is_admin()));

drop policy if exists profiles_insert_own on public.profiles;
create policy profiles_insert_own on public.profiles
  for insert to authenticated
  with check ((select auth.uid()) = id and role = 'student');

drop policy if exists profiles_update_own_or_admin on public.profiles;
create policy profiles_update_own_or_admin on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id or (select private.is_admin()))
  with check ((select auth.uid()) = id or (select private.is_admin()));

drop policy if exists profiles_delete_admin on public.profiles;
create policy profiles_delete_admin on public.profiles
  for delete to authenticated
  using ((select private.is_admin()));

-- 7. Explicit Grants for PostgREST Data API
grant usage on schema public to anon, authenticated, service_role;

grant select on public.faculties, public.majors, public.output_standards to anon, authenticated;
grant insert, update, delete on public.faculties, public.majors, public.output_standards to authenticated;
grant select, insert, update, delete on public.profiles to authenticated;
grant all on public.faculties, public.majors, public.output_standards, public.profiles to service_role;

-- 8. Storage bucket for user avatars (FN-05 / API-59 fallback when R2 is not yet configured)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'avatars',
  'avatars',
  true,
  2097152, -- 2 MB
  array['image/jpeg', 'image/png', 'image/webp', 'image/gif']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists avatars_public_read on storage.objects;
create policy avatars_public_read on storage.objects
  for select to anon, authenticated
  using (bucket_id = 'avatars');

drop policy if exists avatars_user_insert on storage.objects;
create policy avatars_user_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists avatars_user_update on storage.objects;
create policy avatars_user_update on storage.objects
  for update to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists avatars_user_delete on storage.objects;
create policy avatars_user_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
