-- ============================================================================
-- Migration: Cập nhật cấu trúc Đề thi Tiếng Anh đầu vào Phenikaa
--   50 câu / 60 phút: Nghe 10c · Ngữ pháp 15c · Từ vựng 15c · Đọc hiểu 10c
--   exam_type: 'phenikaa_entry_100' -> 'phenikaa_entry_50'
-- ============================================================================

-- 1. Drop old CHECK constraint on exams.exam_type (if present) and allow phenikaa_entry_50
do $$
declare
  v_constraint record;
begin
  for v_constraint in
    select conname
    from pg_constraint
    where conrelid = 'public.exams'::regclass
      and contype = 'c'
      and pg_get_constraintdef(oid) ilike '%exam_type%'
  loop
    execute format('alter table public.exams drop constraint if exists %I', v_constraint.conname);
  end loop;
end;
$$;

-- 2. Migrate existing rows from phenikaa_entry_100 to phenikaa_entry_50
update public.exams
set
  exam_type = 'phenikaa_entry_50',
  total_questions = 50,
  duration_minutes = 60,
  description = 'Cấu trúc 50 câu / 60 phút: Nghe 10 câu · Ngữ pháp 15 câu · Từ vựng 15 câu · Đọc hiểu 10 câu (kiểm tra phân lớp đầu khóa tại Đại học Phenikaa).',
  updated_at = now()
where exam_type = 'phenikaa_entry_100'
   or slug = 'de-dau-vao-phenikaa-mau-01';

-- 3. Add updated CHECK constraint
alter table public.exams
  add constraint exams_exam_type_check
  check (exam_type in ('mini_20', 'phenikaa_entry_50', 'full_200'));

-- 4. Update guide articles mentioning the old 100-question entrance exam format
update public.articles
set
  title = 'Phân biệt 3 dạng đề: Mini Test 20 câu, Đầu vào Phenikaa 50 câu và Full Test 200 câu',
  content_md = E'## 1. Mini Test Đánh giá nhanh (20 câu · 15 phút)\n- **Cấu trúc**: 8 câu Listening (Part 1–4) + 12 câu Reading (Part 5–7).\n- **Đối tượng**: Khách truy cập (Guest Mode) hoặc sinh viên mới bắt đầu muốn biết nhanh trình độ.\n- **Ưu điểm**: Làm ngay không cần đăng nhập, xem kết quả ước lượng và phân tích Part yếu tức thì.\n\n## 2. Đề Tiếng Anh Đầu vào Phenikaa (50 câu · 60 phút)\n- **Cấu trúc**: **Nghe 10 câu · Ngữ pháp 15 câu · Từ vựng 15 câu · Đọc hiểu 10 câu** mô phỏng bài kiểm tra phân lớp đầu khóa.\n- **Đối tượng**: Tân sinh viên chuẩn bị thi phân lớp hoặc sinh viên muốn luyện đề ngắn vừa sức.\n- **Tính năng**: Cảnh báo mốc 15 phút & 5 phút cuối, khóa tua audio ở chế độ thi thật.\n\n## 3. TOEIC Full Test Chuẩn Quốc tế (200 câu · 120 phút)\n- **Cấu trúc**: 100 câu Listening (45 phút) + 100 câu Reading (75 phút) đúng định dạng IIG/ETS.\n- **Đối tượng**: Sinh viên sắp thi lấy chứng chỉ nộp xét chuẩn tốt nghiệp.\n- **Tính năng**: Phòng thi Split-pane 2 cột, lưu nháp tự động chống mất bài, quy đổi thang 10–990.',
  updated_at = now()
where slug = 'cach-phan-biet-3-dang-de-phenitoeic';

update public.articles
set
  content_md = replace(
    content_md,
    'Đề đầu vào Phenikaa (100 câu / 60 phút)',
    'Đề đầu vào Phenikaa (50 câu / 60 phút: Nghe 10, Ngữ pháp 15, Từ vựng 15, Đọc hiểu 10)'
  ),
  updated_at = now()
where slug = 'lo-trinh-toeic-4-ky-nang-phenikaa';
