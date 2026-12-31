-- ============================================================================
-- Task T-10 Seed: Bảng quy đổi điểm TOEIC L&R, Cẩm nang (guide), Hỏi đáp (faq)
--               và bộ đề mẫu (Mini Test 20 câu cho Guest Mode + metadata đề)
-- ============================================================================

-- 1. Score Conversions (0..100 -> 5..495, tham khảo thang điểm ETS)
insert into public.score_conversions (section, correct_count, scaled_score)
select 'listening', n,
  least(495, greatest(5,
    case
      when n <= 7 then 5
      when n <= 16 then 5 + (n - 7) * 5
      when n <= 90 then 50 + round((n - 16) * 5.8)::integer
      else 495
    end
  ))
from generate_series(0, 100) as n
on conflict (section, correct_count) do update
set scaled_score = excluded.scaled_score;

insert into public.score_conversions (section, correct_count, scaled_score)
select 'reading', n,
  least(495, greatest(5,
    case
      when n <= 10 then 5
      when n <= 20 then 5 + (n - 10) * 5
      when n <= 96 then 55 + round((n - 20) * 5.75)::integer
      else 495
    end
  ))
from generate_series(0, 100) as n
on conflict (section, correct_count) do update
set scaled_score = excluded.scaled_score;

-- 2. Articles: Cẩm nang SEO (guide) & Hỏi đáp (faq)
insert into public.articles (slug, category, title, excerpt, content_md, is_published, published_at)
values
(
  'lo-trinh-toeic-4-ky-nang-phenikaa',
  'guide',
  'Lộ trình ôn thi TOEIC 4 kỹ năng đạt chuẩn QĐ 1010 cho sinh viên Phenikaa',
  'Phân chia từng giai đoạn từ mất gốc đến đạt B1 (L&R 450, S 100, W 90) và B2 (L&R 600, S 140, W 130) trong 12–16 tuần.',
  E'## 1. Xác định đúng chuẩn đầu ra của khóa & ngành\n\nTheo **Quyết định 1010/QĐ-ĐHP-ĐT** ngày 14/07/2023 và **Thông báo 434/TB-ĐHP-ĐT**:\n- **Khóa K16 trở về trước**: Xét chuẩn theo TOEIC 2 kỹ năng (Listening & Reading).\n- **Khóa K17 trở đi**: Bắt buộc đạt đủ cả **3 ngưỡng độc lập**: Listening & Reading, Speaking, và Writing.\n- Ngành không chuyên thường yêu cầu **Bậc 3/6 (B1)**; các ngành nhóm ngôn ngữ hoặc chương trình đặc thù có thể yêu cầu **Bậc 4/6 (B2)** hoặc **Bậc 5/6 (C1)**.\n\n## 2. Giai đoạn 1 (Tuần 1–4): Xây nền từ vựng & ngữ pháp cốt lõi\n- Ôn 600 từ vựng TOEIC theo chủ đề công sở, hợp đồng, lịch trình.\n- Nắm chắc từ loại, thì cơ bản, mệnh đề quan hệ, câu điều kiện để xử lý **Part 5**.\n- Nghe chép chính tả **Part 1 & Part 2** mỗi ngày 15 phút.\n\n## 3. Giai đoạn 2 (Tuần 5–8): Bứt tốc Listening & Reading\n- Luyện cụm câu **Part 3–4** với kỹ thuật đọc trước câu hỏi (skimming).\n- Tăng tốc **Part 6–7** bằng cách xác định từ khóa và đọc đoạn văn theo cặp.\n- Bắt đầu làm **Đề đầu vào Phenikaa (50 câu / 60 phút: Nghe 10, Ngữ pháp 15, Từ vựng 15, Đọc hiểu 10)** mỗi cuối tuần.\n\n## 4. Giai đoạn 3 (Tuần 9–12): Luyện Speaking & Writing + Thi thử Full Test\n- **Speaking**: Tập đọc to đúng trọng âm (Q1–2), mô tả tranh (Q3–4), trả lời câu hỏi ngắn (Q5–7) và bày tỏ quan điểm (Q11).\n- **Writing**: Luyện viết câu mô tả tranh (Q1–5), phản hồi email công việc (Q6–7) và bài luận ngắn (Q8).\n- Hoàn thành ít nhất 3 bài **Full Test 200 câu** trong môi trường thi nghiêm túc trước ngày thi thật.',
  true,
  '2026-12-20T08:00:00Z'
),
(
  'cach-phan-biet-3-dang-de-phenitoeic',
  'guide',
  'Phân biệt 3 dạng đề: Mini Test 20 câu, Đầu vào Phenikaa 50 câu và Full Test 200 câu',
  'Chọn đúng định dạng đề thi giúp bạn tiết kiệm thời gian và đánh giá sát năng lực ở từng chặng ôn luyện.',
  E'## 1. Mini Test Đánh giá nhanh (20 câu · 15 phút)\n- **Cấu trúc**: 8 câu Listening (Part 1–4) + 12 câu Reading (Part 5–7).\n- **Đối tượng**: Khách truy cập (Guest Mode) hoặc sinh viên mới bắt đầu muốn biết nhanh trình độ.\n- **Ưu điểm**: Làm ngay không cần đăng nhập, xem kết quả ước lượng và phân tích Part yếu tức thì.\n\n## 2. Đề Tiếng Anh Đầu vào Phenikaa (50 câu · 60 phút)\n- **Cấu trúc**: **Nghe 10 câu · Ngữ pháp 15 câu · Từ vựng 15 câu · Đọc hiểu 10 câu** mô phỏng bài kiểm tra phân lớp đầu khóa.\n- **Đối tượng**: Tân sinh viên chuẩn bị thi phân lớp hoặc sinh viên muốn luyện đề ngắn vừa sức.\n- **Tính năng**: Cảnh báo mốc 15 phút & 5 phút cuối, khóa tua audio ở chế độ thi thật.\n\n## 3. TOEIC Full Test Chuẩn Quốc tế (200 câu · 120 phút)\n- **Cấu trúc**: 100 câu Listening (45 phút) + 100 câu Reading (75 phút) đúng định dạng IIG/ETS.\n- **Đối tượng**: Sinh viên sắp thi lấy chứng chỉ nộp xét chuẩn tốt nghiệp.\n- **Tính năng**: Phòng thi Split-pane 2 cột, lưu nháp tự động chống mất bài, quy đổi thang 10–990.',
  true,
  '2026-12-22T08:00:00Z'
),
(
  'meo-lam-bai-listening-reading-hieu-qua',
  'guide',
  'Chiến thuật làm bài Listening Part 1–4 và Reading Part 5–7 không bị cháy giờ',
  'Cách phân bổ thời gian vàng 75 phút Reading và kỹ thuật loại trừ đáp án nhiễu trong bài thi TOEIC L&R.',
  E'## Chiến thuật Listening (45 phút)\n- **Part 1 (Mô tả tranh)**: Quan sát nhanh chủ thể (người/vật), hành động và vị trí trước khi audio đọc.\n- **Part 2 (Hỏi – Đáp)**: Tập trung 100% vào từ để hỏi đầu câu (*Who, Where, When, Why, How*). Cảnh giác bẫy đồng âm.\n- **Part 3 & 4 (Hội thoại / Bài nói)**: Đọc lướt 3 câu hỏi trước khi audio bắt đầu. Đáp án thường xuất hiện theo đúng thứ tự câu hỏi.\n\n## Phân bổ thời gian vàng Reading (75 phút)\n- **Part 5 (30 câu)**: Tối đa **10 phút** (20 giây/câu). Câu ngữ pháp xử lý nhanh để dành giờ cho Part 7.\n- **Part 6 (16 câu)**: Tối đa **10 phút**. Đọc cả câu trước và sau chỗ trống.\n- **Part 7 (54 câu)**: **55 phút còn lại**. Ưu tiên đoạn đơn trước, đoạn đôi và đoạn ba đọc từ câu hỏi tìm thông tin cụ thể rồi mới đến câu suy luận.\n\n> Mẹo: Không bỏ trống bất kỳ câu nào vì bài thi TOEIC **không trừ điểm** khi chọn sai.',
  true,
  '2026-12-24T08:00:00Z'
),
(
  'huong-dan-doc-hieu-qd1010-va-quy-doi',
  'guide',
  'Hướng dẫn tra cứu chuẩn đầu ra QĐ 1010 & quy đổi chứng chỉ tương đương',
  'Giải đáp chi tiết cách đối chiếu chứng chỉ IELTS, VSTEP, APTIS, TOEFL iBT, Cambridge và Linguaskill với TOEIC 4 kỹ năng.',
  E'## 1. Nguyên tắc xét đủ 3 ngưỡng TOEIC 4 kỹ năng\nKhi xét chuẩn ngoại ngữ theo **QĐ 1010/QĐ-ĐHP-ĐT**, sinh viên phải đạt **đồng thời** cả 3 phần:\n1. **Listening & Reading** (tổng điểm 2 kỹ năng nghe & đọc)\n2. **Speaking**\n3. **Writing**\n\nChỉ cần 1 kỹ năng dưới ngưỡng (ví dụ L&R đạt 600 nhưng Writing chỉ 80/90) thì hồ sơ vẫn được tính là **chưa đạt**.\n\n## 2. Quy đổi chứng chỉ quốc tế\nTrường chấp nhận quy đổi sang Bậc 3/6 (B1), Bậc 4/6 (B2) hoặc Bậc 5/6 (C1) bằng các chứng chỉ hợp lệ như **VSTEP, IELTS, APTIS ESOL, TOEFL iBT, Cambridge** và **Linguaskill** theo Phụ lục 2 của Quyết định 1010.\n\nBạn có thể dùng công cụ **Tra cứu chuẩn & Tính điểm còn thiếu** ngay trên mục *Chuẩn QĐ 1010* để xem chính xác bảng quy đổi và số điểm còn thiếu của ngành mình.',
  true,
  '2026-12-26T08:00:00Z'
),
(
  'faq-khach-co-can-dang-nhap-khong',
  'faq',
  'Chưa đăng nhập (Chế độ Khách) có dùng được PheniToeic không?',
  'Có. Bạn có thể tra cứu chuẩn QĐ 1010, tính điểm còn thiếu, đọc cẩm nang và làm thử Mini Test 20 câu mà không cần tạo tài khoản.',
  E'Ở **Chế độ Khách (Guest Mode)**, bạn có thể sử dụng ngay không cần đăng nhập:\n- Tra cứu chuẩn đầu ra của 7 Trường & 2 Khoa (85 CTĐT) theo QĐ 1010/QĐ-ĐHP-ĐT.\n- Tính số điểm còn thiếu theo từng kỹ năng và xem bảng quy đổi chứng chỉ.\n- Đọc toàn bộ Cẩm nang ôn thi, FAQ và tải 2 văn bản gốc (QĐ 1010 & TB 434).\n- Làm thử **Mini Test 20 câu** để ước lượng nhanh trình độ.\n\nKhi đăng ký tài khoản miễn phí, bạn sẽ được lưu lịch sử làm bài, đồng bộ Sổ tay lỗi sai, Flashcard từ vựng và tự động nhận diện chuẩn theo email sinh viên.',
  true,
  '2026-12-20T09:00:00Z'
),
(
  'faq-tai-sao-khong-doc-duoc-dap-an-khi-dang-thi',
  'faq',
  'Vì sao đáp án và giải thích không hiển thị khi đang làm bài thi?',
  'Để đảm bảo tính trung thực và công bằng như phòng thi thật, hệ thống khóa hoàn toàn quyền truy cập bảng câu hỏi và đáp án ở phía client.',
  E'Trên PheniToeic, bảng câu hỏi (`questions`) và ngữ liệu (`question_groups`) được bảo vệ bằng **PostgreSQL Row Level Security (RLS)** và thu hồi toàn bộ quyền đọc trực tiếp từ `anon`/`authenticated`.\n\n- Khi **đang thi**: Backend chỉ trả về đề bài, lựa chọn A/B/C/D và audio/ảnh — **tuyệt đối không gửi kèm `correct_option`, `explanation_vi` hay `transcript`**.\n- Khi **đã nộp bài**: Backend mới chấm điểm phía máy chủ, lưu kết quả và trả về đáp án, dẫn chứng, giải thích song ngữ để bạn xem lại.',
  true,
  '2026-12-21T09:00:00Z'
),
(
  'faq-khac-biet-k16-va-k17',
  'faq',
  'Sinh viên K16 trở về trước và K17 trở đi khác nhau thế nào về chuẩn TOEIC?',
  'K16 trở về trước chỉ xét 2 kỹ năng (Nghe & Đọc); từ K17 trở đi bắt buộc đủ 4 kỹ năng (Nghe, Đọc, Nói, Viết).',
  E'- **K16 trở về trước**: Hệ thống tự động áp chế độ **2 kỹ năng (Listening & Reading)** khi bạn nhập mã sinh viên hoặc chọn khóa.\n- **K17 trở đi**: Bắt buộc đạt đủ cả 3 ngưỡng **L&R, Speaking và Writing** theo QĐ 1010/QĐ-ĐHP-ĐT.\n- Về định dạng MSSV: **K18 trở về trước** có **8 chữ số**, còn **K19 trở đi** có **12 chữ số**.',
  true,
  '2026-12-22T09:00:00Z'
),
(
  'faq-diem-thi-thu-co-thay-the-chung-chi-khong',
  'faq',
  'Điểm thi thử trên PheniToeic có dùng để xét tốt nghiệp được không?',
  'Không. Điểm thi thử chỉ mang tính tham khảo giúp bạn ước lượng năng lực và chuẩn bị tốt nhất cho kỳ thi chính thức.',
  E'Mọi bài thi trên PheniToeic (Mini Test, Đề đầu vào, Full Test) đều được chấm theo **bảng quy đổi tham khảo**, chỉ phục vụ mục đích tự đánh giá năng lực và xây dựng lộ trình học tập.\n\nĐể được công nhận đạt chuẩn ngoại ngữ tốt nghiệp tại Đại học Phenikaa, sinh viên cần nộp chứng chỉ hợp lệ theo **QĐ 1010/QĐ-ĐHP-ĐT** và hướng dẫn của Phòng Đào tạo / Trung tâm Ngoại ngữ.',
  true,
  '2026-12-23T09:00:00Z'
),
(
  'faq-dang-nhap-google-va-quen-mat-khau',
  'faq',
  'Tôi dùng Google Sign-In hoặc quên mật khẩu thì xử lý thế nào?',
  'Bạn có thể đăng nhập nhanh bằng tài khoản Google (ưu tiên email @st.phenikaa-uni.edu.vn) hoặc dùng tính năng Quên mật khẩu để nhận link đặt lại.',
  E'- **Google Sign-In**: Chọn nút *Đăng nhập với Google* ở trang Đăng nhập. Sau khi xác thực lần đầu, hệ thống chuyển bạn tới bước Onboarding để xác nhận Khóa, Trường/Khoa và Ngành học.\n- **Quên mật khẩu**: Truy cập trang *Quên mật khẩu*, nhập email đã đăng ký để nhận liên kết đặt lại.\n- **Đổi mật khẩu trong Hồ sơ**: Vì lý do bảo mật, bạn cần nhập đúng **mật khẩu hiện tại** trước khi đặt mật khẩu mới.',
  true,
  '2026-12-24T09:00:00Z'
)
on conflict (slug) do update set
  category = excluded.category,
  title = excluded.title,
  excerpt = excluded.excerpt,
  content_md = excluded.content_md,
  is_published = excluded.is_published,
  published_at = excluded.published_at;

-- 3. Exams metadata (1 Mini Test 20 câu cho Guest Mode + 2 đề metadata mẫu)
insert into public.exams (slug, title, description, exam_type, duration_minutes, total_questions, is_guest_allowed, is_published)
values
(
  'de-danh-gia-nhanh-mini-20',
  'Mini Test Đánh giá nhanh TOEIC (20 câu)',
  'Gồm 8 câu Listening (Part 1–4) và 12 câu Reading (Part 5–7). Cho phép làm thử ngay ở Chế độ Khách để ước lượng nhanh trình độ.',
  'mini_20',
  15,
  20,
  true,
  true
),
(
  'de-dau-vao-phenikaa-mau-01',
  'Đề Tiếng Anh Đầu vào Phenikaa – Đề mẫu 01',
  'Cấu trúc 50 câu / 60 phút: Nghe 10 câu · Ngữ pháp 15 câu · Từ vựng 15 câu · Đọc hiểu 10 câu (kiểm tra phân lớp đầu khóa tại Đại học Phenikaa).',
  'phenikaa_entry_50',
  60,
  50,
  false,
  true
),
(
  'de-full-test-ets-mau-01',
  'TOEIC Full Test Chuẩn Quốc tế – Đề mẫu 01',
  'Trải nghiệm trọn vẹn 100 câu Listening (45 phút) và 100 câu Reading (75 phút) trên phòng thi Split-pane 2 cột.',
  'full_200',
  120,
  200,
  false,
  true
)
on conflict (slug) do update set
  title = excluded.title,
  description = excluded.description,
  exam_type = excluded.exam_type,
  duration_minutes = excluded.duration_minutes,
  total_questions = excluded.total_questions,
  is_guest_allowed = excluded.is_guest_allowed,
  is_published = excluded.is_published;

-- 4. Seed Question Groups & 20 Questions cho Mini Test (de-danh-gia-nhanh-mini-20)
do $$
declare
  v_exam_id uuid;
  v_g_p3 uuid;
  v_g_p4 uuid;
  v_g_p6 uuid;
  v_g_p7 uuid;
begin
  select id into v_exam_id from public.exams where slug = 'de-danh-gia-nhanh-mini-20';
  if v_exam_id is null then
    return;
  end if;

  -- Tránh seed trùng khi chạy lại
  if exists (select 1 from public.questions where exam_id = v_exam_id) then
    return;
  end if;

  -- Question group: Part 3 (Q5-Q6)
  insert into public.question_groups (exam_id, part, group_order, transcript_en, transcript_vi)
  values (
    v_exam_id, 3, 1,
    E'W: Hi, Mark. Did you receive the updated schedule for the orientation workshop?\nM: Yes, I saw it moved from Tuesday to Thursday afternoon in Room 302.\nW: Great. Could you print 40 copies of the handout before 1 P.M.?\nM: Sure, I will stop by the copy center right after lunch.',
    E'Nữ: Chào Mark. Cậu nhận được lịch mới cho buổi hướng dẫn chưa?\nNam: Rồi, mình thấy đổi từ thứ Ba sang chiều thứ Năm ở phòng 302.\nNữ: Tốt quá. Cậu in giúp 40 bản tài liệu trước 1 giờ chiều được không?\nNam: Được chứ, mình sẽ ghé phòng in ngay sau bữa trưa.'
  ) returning id into v_g_p3;

  -- Question group: Part 4 (Q7-Q8)
  insert into public.question_groups (exam_id, part, group_order, transcript_en, transcript_vi)
  values (
    v_exam_id, 4, 2,
    E'Attention passengers. The shuttle bus to the West Campus Library will depart in five minutes from Gate B. Please have your student ID card ready when boarding. Due to maintenance work, the bus will not stop at the Science Building today.',
    E'Xin quý hành khách chú ý. Xe buýt trung chuyển đến Thư viện Cơ sở Tây sẽ khởi hành sau 5 phút nữa tại Cổng B. Vui lòng chuẩn bị sẵn thẻ sinh viên khi lên xe. Do bảo trì, hôm nay xe sẽ không dừng tại Tòa nhà Khoa học.'
  ) returning id into v_g_p4;

  -- Question group: Part 6 (Q15-Q16)
  insert into public.question_groups (exam_id, part, group_order, passage_en, passage_vi)
  values (
    v_exam_id, 6, 3,
    E'Dear Students,\n\nWe are pleased to announce that the Language Center will open a new self-study room next Monday. All registered students can reserve a seat online up to 24 hours in ______(15). ______(16) the room is open until 9:00 P.M. on weekdays, weekend hours will end at 5:00 P.M.',
    E'Thân gửi các bạn sinh viên,\n\nTrung tâm Ngoại ngữ vui mừng thông báo phòng tự học mới sẽ mở cửa vào thứ Hai tới. Tất cả sinh viên đã đăng ký có thể đặt chỗ trực tuyến trước tối đa 24 giờ. Mặc dù phòng mở đến 9 giờ tối vào ngày thường, giờ mở cửa cuối tuần sẽ kết thúc lúc 5 giờ chiều.'
  ) returning id into v_g_p6;

  -- Question group: Part 7 (Q17-Q20)
  insert into public.question_groups (exam_id, part, group_order, passage_en, passage_vi)
  values (
    v_exam_id, 7, 4,
    E'MEMO\nTo: All Engineering Students\nFrom: Academic Affairs Office\nDate: October 12\nSubject: English Output Standard Verification\n\nStudents planning to graduate in the spring semester must submit their official English certificates no later than November 30. Accepted exams include TOEIC (4 skills), IELTS, VSTEP, and APTIS ESOL. Original certificates must be presented at Room A2-204 for verification. Please note that mock test scores from practice websites are not accepted for graduation clearance.\n\nIf you have any questions about equivalent score levels, please review Decision 1010/QĐ-ĐHP-ĐT on the student portal or email daotao@phenikaa-uni.edu.vn.',
    E'THÔNG BÁO NỘI BỘ\nGửi: Toàn thể sinh viên khối Kỹ thuật\nTừ: Phòng Đào tạo\nNgày: 12/10\nChủ đề: Xác minh chuẩn đầu ra tiếng Anh\n\nSinh viên dự kiến tốt nghiệp học kỳ mùa xuân phải nộp chứng chỉ tiếng Anh chính thức chậm nhất ngày 30/11. Các kỳ thi được chấp nhận gồm TOEIC (4 kỹ năng), IELTS, VSTEP và APTIS ESOL. Cần mang chứng chỉ gốc đến phòng A2-204 để đối chiếu. Lưu ý điểm thi thử trên các website luyện tập không được dùng để xét tốt nghiệp.\n\nMọi thắc mắc về mức quy đổi vui lòng xem QĐ 1010/QĐ-ĐHP-ĐT trên cổng sinh viên hoặc gửi email daotao@phenikaa-uni.edu.vn.'
  ) returning id into v_g_p7;

  insert into public.questions (exam_id, group_id, part, question_number, stem, options_json, correct_option, explanation_vi, evidence_quote, difficulty)
  values
  -- Part 1 (Q1-Q2)
  (v_exam_id, null, 1, 1,
    'Look at the picture description: A student is typing on a laptop at a library desk.',
    '{"A":"He is putting books into a backpack.","B":"He is working on a laptop at a desk.","C":"He is standing near a bookshelf.","D":"He is repairing a printer."}'::jsonb,
    'B', 'Đáp án B mô tả đúng hành động đang sử dụng laptop tại bàn thư viện.', 'working on a laptop at a desk', 1),
  (v_exam_id, null, 1, 2,
    'Look at the picture description: Two engineers are reviewing a blueprint on a table.',
    '{"A":"They are examining a document together.","B":"They are leaving the conference room.","C":"They are painting a wall.","D":"They are carrying chairs outdoors."}'::jsonb,
    'A', 'examining a document together đồng nghĩa với reviewing a blueprint.', 'examining a document together', 1),
  -- Part 2 (Q3-Q4)
  (v_exam_id, null, 2, 3,
    'Where is the TOEIC placement test being held this Saturday?',
    '{"A":"Yes, I passed it last year.","B":"In Building A9, Room 405.","C":"About two hours long."}'::jsonb,
    'B', 'Câu hỏi "Where" cần đáp án chỉ địa điểm (In Building A9, Room 405).', 'Where is the TOEIC placement test', 1),
  (v_exam_id, null, 2, 4,
    'When should we submit the internship report?',
    '{"A":"By Friday at 5:00 P.M.","B":"To Professor Nguyen.","C":"Sure, I will read it."}'::jsonb,
    'A', 'Câu hỏi "When" cần mốc thời gian cụ thể (By Friday at 5:00 P.M.).', 'When should we submit', 1),
  -- Part 3 (Q5-Q6)
  (v_exam_id, v_g_p3, 3, 5,
    'When will the orientation workshop take place now?',
    '{"A":"On Tuesday morning","B":"On Thursday afternoon","C":"On Friday evening","D":"Next Monday morning"}'::jsonb,
    'B', 'Nam nói buổi hướng dẫn đã dời từ thứ Ba sang chiều thứ Năm.', 'moved from Tuesday to Thursday afternoon', 2),
  (v_exam_id, v_g_p3, 3, 6,
    'What does the woman ask the man to do?',
    '{"A":"Reserve Room 302","B":"Send an email reminder","C":"Print 40 copies of a handout","D":"Buy lunch for the team"}'::jsonb,
    'C', 'Người phụ nữ nhờ Mark in 40 bản tài liệu trước 1 giờ chiều.', 'print 40 copies of the handout', 2),
  -- Part 4 (Q7-Q8)
  (v_exam_id, v_g_p4, 4, 7,
    'What should passengers have ready when boarding the bus?',
    '{"A":"A printed ticket","B":"A student ID card","C":"A parking pass","D":"A passport"}'::jsonb,
    'B', 'Thông báo yêu cầu chuẩn bị sẵn thẻ sinh viên khi lên xe.', 'have your student ID card ready', 2),
  (v_exam_id, v_g_p4, 4, 8,
    'Why will the bus skip the Science Building today?',
    '{"A":"Because of heavy rain","B":"Because of maintenance work","C":"Because the library is closed","D":"Because of a sports event"}'::jsonb,
    'B', 'Do đang bảo trì (maintenance work) nên xe không dừng tại Tòa nhà Khoa học.', 'Due to maintenance work', 2),
  -- Part 5 (Q9-Q14)
  (v_exam_id, null, 5, 9,
    'All applicants are required ______ the online registration form before Friday.',
    '{"A":"complete","B":"to complete","C":"completing","D":"completed"}'::jsonb,
    'B', 'Cấu trúc "be required + to V" (được yêu cầu làm gì).', 'required to complete', 1),
  (v_exam_id, null, 5, 10,
    'The quarterly financial report was reviewed ______ by the accounting team.',
    '{"A":"care","B":"careful","C":"carefully","D":"carefulness"}'::jsonb,
    'C', 'Cần trạng từ bổ nghĩa cho động từ "was reviewed" -> carefully.', 'reviewed carefully', 2),
  (v_exam_id, null, 5, 11,
    'Because of the ______ demand, the library extended its opening hours during finals week.',
    '{"A":"high","B":"highly","C":"height","D":"heighten"}'::jsonb,
    'A', 'Cần tính từ đứng trước danh từ "demand" -> high.', 'high demand', 1),
  (v_exam_id, null, 5, 12,
    'Mr. Tran has worked for this technology firm ______ 2021.',
    '{"A":"during","B":"since","C":"for","D":"until"}'::jsonb,
    'B', 'Thì hiện tại hoàn thành đi với mốc thời gian cụ thể (2021) dùng "since".', 'since 2021', 1),
  (v_exam_id, null, 5, 13,
    'If the audio file ______ correctly, please refresh the browser page.',
    '{"A":"does not load","B":"did not load","C":"will not load","D":"had not loaded"}'::jsonb,
    'A', 'Câu điều kiện loại 1 (mệnh đề chính ở dạng mệnh lệnh) -> mệnh đề If dùng hiện tại đơn.', 'does not load', 2),
  (v_exam_id, null, 5, 14,
    'Students who achieve a B2 level can ______ their graduation requirement early.',
    '{"A":"fulfill","B":"ignore","C":"delay","D":"cancel"}'::jsonb,
    'A', 'fulfill a requirement = hoàn thành / đáp ứng yêu cầu.', 'fulfill their graduation requirement', 2),
  -- Part 6 (Q15-Q16)
  (v_exam_id, v_g_p6, 6, 15,
    'Select the best word to complete blank (15).',
    '{"A":"front","B":"advance","C":"order","D":"time"}'::jsonb,
    'B', 'Cụm cố định "in advance" = đặt trước.', 'up to 24 hours in advance', 2),
  (v_exam_id, v_g_p6, 6, 16,
    'Select the best word to complete blank (16).',
    '{"A":"Because","B":"Although","C":"Unless","D":"Therefore"}'::jsonb,
    'B', 'Hai mệnh đề mang nghĩa tương phản (ngày thường đến 9h tối vs cuối tuần đến 5h chiều) -> Although.', 'Although the room is open until 9:00 P.M.', 2),
  -- Part 7 (Q17-Q20)
  (v_exam_id, v_g_p7, 7, 17,
    'What is the deadline to submit English certificates for spring graduation?',
    '{"A":"October 12","B":"November 15","C":"November 30","D":"December 18"}'::jsonb,
    'C', 'Thông báo ghi rõ hạn chót nộp chứng chỉ là ngày 30/11.', 'no later than November 30', 1),
  (v_exam_id, v_g_p7, 7, 18,
    'Where must students bring their original certificates for verification?',
    '{"A":"Room A2-204","B":"Room A9-405","C":"The West Campus Library","D":"The Language Center lobby"}'::jsonb,
    'A', 'Cần mang chứng chỉ gốc đến phòng A2-204 để đối chiếu.', 'presented at Room A2-204', 1),
  (v_exam_id, v_g_p7, 7, 19,
    'Which of the following is NOT accepted for graduation clearance?',
    '{"A":"TOEIC 4 skills","B":"IELTS","C":"VSTEP","D":"Mock test scores from practice websites"}'::jsonb,
    'D', 'Thông báo nhấn mạnh điểm thi thử trên web luyện tập không được chấp nhận.', 'mock test scores from practice websites are not accepted', 2),
  (v_exam_id, v_g_p7, 7, 20,
    'Where can students check equivalent certificate score levels?',
    '{"A":"In the printed campus map","B":"In Decision 1010/QĐ-ĐHP-ĐT on the student portal","C":"At Gate B of the shuttle bus","D":"In the library self-study room"}'::jsonb,
    'B', 'Xem mức quy đổi tại Quyết định 1010/QĐ-ĐHP-ĐT trên cổng sinh viên.', 'review Decision 1010/QĐ-ĐHP-ĐT', 1);
end $$;
