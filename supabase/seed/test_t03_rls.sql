-- ============================================================================
-- Task T-03 Reproducible RLS & Trigger Test Suite
-- Run inside a transaction (rolls back automatically at the end)
-- ============================================================================

begin;

do $$
declare
  v_user_a uuid := '00000000-0000-0000-0000-0000000000a1';
  v_user_b uuid := '00000000-0000-0000-0000-0000000000b2';
  v_admin  uuid := '00000000-0000-0000-0000-0000000000ad';
  v_cnt integer;
  v_profile public.profiles%rowtype;
  v_escalated boolean := false;
begin
  -- 1. Simulate auth.users signup to verify on_auth_user_created trigger (QT-01 & QT-02)
  insert into auth.users (id, email, raw_user_meta_data, aud, role)
  values
    (v_user_a, '23019999@st.phenikaa-uni.edu.vn', '{"full_name":"Student A"}'::jsonb, 'authenticated', 'authenticated'),
    (v_user_b, 'guestlearner@gmail.com', '{"name":"Student B"}'::jsonb, 'authenticated', 'authenticated'),
    (v_admin,  'admin@phenikaa-uni.edu.vn', '{"full_name":"System Admin"}'::jsonb, 'authenticated', 'authenticated');

  update public.profiles set role = 'admin' where id = v_admin;

  select * into v_profile from public.profiles where id = v_user_a;
  if not (
    v_profile.is_phenikaa = true
    and v_profile.student_id = '23019999'
    and v_profile.cohort = 17
    and v_profile.requires_four_skills = true
  ) then
    raise exception 'Trigger QT-01/QT-02 auto-detection failed for Phenikaa email';
  end if;

  -- 2. ANON role: can read public catalog, cannot write
  execute 'set local role anon';
  perform set_config('request.jwt.claims', '{}', true);

  select count(*) into v_cnt from public.faculties;
  if v_cnt < 5 then
    raise exception 'Anon could not read faculties';
  end if;

  begin
    insert into public.faculties (code, name) values ('HACK', 'Hack');
    raise exception 'Anon must not insert into faculties';
  exception when insufficient_privilege then null;
  end;

  -- 3. AUTHENTICATED Student A: isolated to own profile, cannot change role
  execute 'set local role authenticated';
  perform set_config('request.jwt.claims', json_build_object('sub', v_user_a::text, 'role', 'authenticated')::text, true);

  select count(*) into v_cnt from public.profiles;
  if v_cnt <> 1 then
    raise exception 'Student A should only see 1 profile, saw %', v_cnt;
  end if;

  begin
    update public.profiles set role = 'admin' where id = v_user_a;
    v_escalated := true;
  exception when insufficient_privilege then
    v_escalated := false;
  end;
  if v_escalated then
    raise exception 'Student A must NOT be able to self-escalate role to admin';
  end if;

  update public.profiles set full_name = 'Updated Student A', target_lr_score = 650 where id = v_user_a;

  -- 4. AUTHENTICATED Admin: can read all profiles
  perform set_config('request.jwt.claims', json_build_object('sub', v_admin::text, 'role', 'authenticated')::text, true);
  select count(*) into v_cnt from public.profiles;
  if v_cnt < 3 then
    raise exception 'Admin should see all profiles, saw %', v_cnt;
  end if;

  execute 'reset role';
end;
$$;

rollback;
