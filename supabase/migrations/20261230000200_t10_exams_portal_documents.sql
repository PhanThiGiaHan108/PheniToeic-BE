-- ============================================================================
-- Task T-10: Migration nhóm Đề thi, Câu hỏi, Quy đổi điểm, Lượt làm bài
--            và Nội dung Portal (Cẩm nang SEO / FAQ / Văn bản Phenikaa)
-- Spec refs: 03_Database_Schema (STT 5..10, 19..20), FN-07..FN-17, FN-31..FN-34
-- Security:
--   - question_groups & questions: KHÓA hoàn toàn với anon/authenticated
--     (chỉ truy cập qua Backend service_role để KHÔNG lộ đáp án & transcript khi đang thi!)
--   - exam_attempts & attempt_answers: chỉ chủ sở hữu đọc; điểm chỉ BE ghi.
--   - articles (published) & phenikaa_documents: đọc công khai (Guest Mode), ghi Admin.
-- ============================================================================

-- 1. Exams (Đề thi L&R: mini_20, phenikaa_entry_100, full_200)
create table if not exists public.exams (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title text not null,
  description text,
  exam_type text not null check (exam_type in ('mini_20', 'phenikaa_entry_100', 'full_200')),
  duration_minutes integer not null check (duration_minutes > 0),
  total_questions integer not null check (total_questions > 0),
  full_audio_url text,
  is_guest_allowed boolean not null default false,
  is_published boolean not null default false,
  attempt_count integer not null default 0 check (attempt_count >= 0),
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists exams_type_published_idx
  on public.exams (exam_type, is_published);

create index if not exists exams_created_by_idx
  on public.exams (created_by);

drop trigger if exists set_exams_updated_at on public.exams;
create trigger set_exams_updated_at
  before update on public.exams
  for each row
  execute function private.set_updated_at();

-- 2. Question Groups (Ngữ liệu dùng chung cho cụm câu — KHÔNG expose cho client!)
create table if not exists public.question_groups (
  id uuid primary key default gen_random_uuid(),
  exam_id uuid not null references public.exams(id) on delete cascade,
  part integer not null check (part between 1 and 7),
  group_order integer not null check (group_order > 0),
  audio_url text,
  audio_start_sec integer check (audio_start_sec is null or audio_start_sec >= 0),
  audio_end_sec integer check (audio_end_sec is null or audio_end_sec >= 0),
  image_urls text[] not null default '{}'::text[],
  passage_en text,
  passage_vi text,
  transcript_en text,
  transcript_vi text,
  created_at timestamptz not null default now()
);

create index if not exists question_groups_exam_part_order_idx
  on public.question_groups (exam_id, part, group_order);

-- 3. Questions (Câu hỏi trắc nghiệm — KHÔNG expose cho client!)
create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  exam_id uuid not null references public.exams(id) on delete cascade,
  group_id uuid references public.question_groups(id) on delete set null,
  part integer not null check (part between 1 and 7),
  question_number integer not null check (question_number > 0),
  stem text,
  options_json jsonb not null default '{}'::jsonb,
  correct_option char(1) not null check (correct_option in ('A', 'B', 'C', 'D')),
  explanation_vi text,
  evidence_quote text,
  difficulty integer not null default 2 check (difficulty between 1 and 5),
  created_at timestamptz not null default now(),
  constraint questions_exam_number_unique unique (exam_id, question_number)
);

create index if not exists questions_group_id_idx
  on public.questions (group_id);

-- 4. Score Conversions (Bảng quy đổi tham khảo 0-100 -> 5-495 cho Full Test 200 câu)
create table if not exists public.score_conversions (
  id uuid primary key default gen_random_uuid(),
  section text not null check (section in ('listening', 'reading')),
  correct_count integer not null check (correct_count between 0 and 100),
  scaled_score integer not null check (scaled_score between 5 and 495),
  constraint score_conversions_section_count_unique unique (section, correct_count)
);

-- 5. Exam Attempts (Lượt làm bài — khách không ghi DB)
create table if not exists public.exam_attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  exam_id uuid not null references public.exams(id) on delete cascade,
  mode text not null default 'mock_test' check (mode in ('mock_test', 'part_practice')),
  selected_parts integer[] not null default '{}'::integer[],
  status text not null default 'in_progress'
    check (status in ('in_progress', 'submitted', 'abandoned')),
  draft_answers_json jsonb not null default '{}'::jsonb,
  time_spent_sec integer not null default 0 check (time_spent_sec >= 0),
  listening_correct integer check (listening_correct is null or listening_correct >= 0),
  reading_correct integer check (reading_correct is null or reading_correct >= 0),
  listening_score integer check (listening_score is null or (listening_score >= 5 and listening_score <= 495)),
  reading_score integer check (reading_score is null or (reading_score >= 5 and reading_score <= 495)),
  total_score integer check (total_score is null or (total_score >= 10 and total_score <= 990)),
  started_at timestamptz not null default now(),
  submitted_at timestamptz
);

create index if not exists exam_attempts_user_submitted_idx
  on public.exam_attempts (user_id, submitted_at desc);

create index if not exists exam_attempts_exam_id_idx
  on public.exam_attempts (exam_id);

-- 6. Attempt Answers (Chi tiết câu trả lời — chỉ BE ghi)
create table if not exists public.attempt_answers (
  id uuid primary key default gen_random_uuid(),
  attempt_id uuid not null references public.exam_attempts(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  selected_option char(1) check (selected_option is null or selected_option in ('A', 'B', 'C', 'D')),
  is_correct boolean,
  is_flagged boolean not null default false,
  constraint attempt_answers_attempt_question_unique unique (attempt_id, question_id)
);

create index if not exists attempt_answers_question_id_idx
  on public.attempt_answers (question_id);

-- 7. Articles (Cẩm nang ôn thi SEO & FAQ)
create table if not exists public.articles (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  category text not null check (category in ('guide', 'faq')),
  title text not null,
  excerpt text,
  content_md text not null default '',
  is_published boolean not null default false,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists articles_category_published_idx
  on public.articles (category, is_published, published_at desc);

drop trigger if exists set_articles_updated_at on public.articles;
create trigger set_articles_updated_at
  before update on public.articles
  for each row
  execute function private.set_updated_at();

-- 8. Phenikaa Documents (Văn bản quy định, lịch thi, biểu mẫu xét chuẩn)
create table if not exists public.phenikaa_documents (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  doc_type text not null check (doc_type in ('regulation', 'form', 'schedule')),
  file_url text not null,
  summary text,
  published_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create index if not exists phenikaa_documents_type_idx
  on public.phenikaa_documents (doc_type, published_at desc);

-- ============================================================================
-- Enable Row Level Security (RLS) on ALL tables
-- ============================================================================
alter table public.exams enable row level security;
alter table public.question_groups enable row level security;
alter table public.questions enable row level security;
alter table public.score_conversions enable row level security;
alter table public.exam_attempts enable row level security;
alter table public.attempt_answers enable row level security;
alter table public.articles enable row level security;
alter table public.phenikaa_documents enable row level security;

-- Exams: public read published, admin write/read all
drop policy if exists exams_select_published_or_admin on public.exams;
create policy exams_select_published_or_admin on public.exams
  for select to anon, authenticated
  using (is_published = true or (select private.is_admin()));

drop policy if exists exams_insert_admin on public.exams;
create policy exams_insert_admin on public.exams
  for insert to authenticated
  with check ((select private.is_admin()));

drop policy if exists exams_update_admin on public.exams;
create policy exams_update_admin on public.exams
  for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

drop policy if exists exams_delete_admin on public.exams;
create policy exams_delete_admin on public.exams
  for delete to authenticated
  using ((select private.is_admin()));

-- Question Groups & Questions: NO anon/authenticated access (service_role only!)
-- Explicit deny policies not needed when RLS enabled with zero policies + revoke grants.
revoke all on public.question_groups, public.questions from anon, authenticated;
grant all on public.question_groups, public.questions to service_role;

-- Score Conversions: public read, admin write
drop policy if exists score_conversions_select_public on public.score_conversions;
create policy score_conversions_select_public on public.score_conversions
  for select to anon, authenticated
  using (true);

drop policy if exists score_conversions_insert_admin on public.score_conversions;
create policy score_conversions_insert_admin on public.score_conversions
  for insert to authenticated
  with check ((select private.is_admin()));

drop policy if exists score_conversions_update_admin on public.score_conversions;
create policy score_conversions_update_admin on public.score_conversions
  for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

drop policy if exists score_conversions_delete_admin on public.score_conversions;
create policy score_conversions_delete_admin on public.score_conversions
  for delete to authenticated
  using ((select private.is_admin()));

-- Exam Attempts: owner or admin read; NO client direct write of scores (service_role only)
drop policy if exists exam_attempts_select_own_or_admin on public.exam_attempts;
create policy exam_attempts_select_own_or_admin on public.exam_attempts
  for select to authenticated
  using ((select auth.uid()) = user_id or (select private.is_admin()));

-- Attempt Answers: owner or admin read via parent attempt; BE writes only
drop policy if exists attempt_answers_select_own_or_admin on public.attempt_answers;
create policy attempt_answers_select_own_or_admin on public.attempt_answers
  for select to authenticated
  using (
    exists (
      select 1 from public.exam_attempts ea
      where ea.id = attempt_answers.attempt_id
        and (ea.user_id = (select auth.uid()) or (select private.is_admin()))
    )
  );

-- Articles: public read published, admin read/write all
drop policy if exists articles_select_published_or_admin on public.articles;
create policy articles_select_published_or_admin on public.articles
  for select to anon, authenticated
  using (is_published = true or (select private.is_admin()));

drop policy if exists articles_insert_admin on public.articles;
create policy articles_insert_admin on public.articles
  for insert to authenticated
  with check ((select private.is_admin()));

drop policy if exists articles_update_admin on public.articles;
create policy articles_update_admin on public.articles
  for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

drop policy if exists articles_delete_admin on public.articles;
create policy articles_delete_admin on public.articles
  for delete to authenticated
  using ((select private.is_admin()));

-- Phenikaa Documents: public read, admin write
drop policy if exists phenikaa_documents_select_public on public.phenikaa_documents;
create policy phenikaa_documents_select_public on public.phenikaa_documents
  for select to anon, authenticated
  using (true);

drop policy if exists phenikaa_documents_insert_admin on public.phenikaa_documents;
create policy phenikaa_documents_insert_admin on public.phenikaa_documents
  for insert to authenticated
  with check ((select private.is_admin()));

drop policy if exists phenikaa_documents_update_admin on public.phenikaa_documents;
create policy phenikaa_documents_update_admin on public.phenikaa_documents
  for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

drop policy if exists phenikaa_documents_delete_admin on public.phenikaa_documents;
create policy phenikaa_documents_delete_admin on public.phenikaa_documents
  for delete to authenticated
  using ((select private.is_admin()));

-- Explicit minimal grants
grant select on public.exams, public.score_conversions, public.articles, public.phenikaa_documents to anon, authenticated;
grant insert, update, delete on public.exams, public.score_conversions, public.articles, public.phenikaa_documents to authenticated;
grant select on public.exam_attempts, public.attempt_answers to authenticated;
revoke insert, update, delete on public.exam_attempts, public.attempt_answers from anon, authenticated;
grant all on public.exams, public.score_conversions, public.exam_attempts, public.attempt_answers, public.articles, public.phenikaa_documents to service_role;
