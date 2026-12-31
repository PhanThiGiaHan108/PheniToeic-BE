-- ============================================================================
-- Migration: phenikaa_documents (FN-33 / API-09)
-- Văn bản quy định, lịch thi tham khảo, biểu mẫu xét chuẩn ngoại ngữ Phenikaa
-- ============================================================================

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

alter table public.phenikaa_documents enable row level security;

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

grant select on public.phenikaa_documents to anon, authenticated;
grant insert, update, delete on public.phenikaa_documents to authenticated;
grant all on public.phenikaa_documents to service_role;
