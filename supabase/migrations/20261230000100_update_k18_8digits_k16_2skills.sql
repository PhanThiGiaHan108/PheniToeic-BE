-- ============================================================================
-- Migration: Cập nhật quy tắc MSSV & Kỹ năng cho K18 trở về trước và K16 trở về trước
-- - K18 trở về trước (cohort 1..18): MSSV gồm đúng 8 chữ số
-- - K19 trở lên (cohort >= 19): MSSV gồm đúng 12 chữ số
-- - K16 trở về trước (cohort <= 16): chỉ cần 2 kỹ năng (requires_four_skills = false)
-- - K17 trở lên (cohort >= 17): cần đủ 4 kỹ năng (requires_four_skills = true)
-- ============================================================================

create or replace function private.before_profile_write()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' then
    new.updated_at := now();
    if current_user in ('authenticated', 'anon')
       and new.role is distinct from old.role
       and not (select private.is_admin()) then
      raise exception 'Insufficient privileges to modify profile role'
        using errcode = '42501';
    end if;
  end if;

  -- K17+ -> 4 kỹ năng; K16 trở về trước (hoặc không phải SV Phenikaa) -> 2 kỹ năng
  if new.is_phenikaa and new.cohort is not null then
    new.requires_four_skills := (new.cohort >= 17);
  elsif not new.is_phenikaa then
    new.requires_four_skills := false;
  end if;

  return new;
end;
$$;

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

    -- K18 trở về trước: 8 chữ số; K19 trở lên: 12 chữ số
    if v_local_part ~ '^\d{8}$' then
      v_calc_cohort := substring(v_local_part, 1, 2)::integer - 6;
      if v_calc_cohort between 1 and 18 then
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

    -- K17+ -> 4 kỹ năng; K16 trở về trước -> 2 kỹ năng (false)
    if v_cohort is not null and v_cohort >= 17 then
      v_requires_four := true;
    else
      v_requires_four := false;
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
