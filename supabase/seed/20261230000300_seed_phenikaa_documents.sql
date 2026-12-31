-- ============================================================================
-- Seed: Văn bản chính thức về chuẩn đầu ra ngoại ngữ ĐH Phenikaa (chỉ 2 file PDF gốc)
-- Spec ref: FN-33, API-09
-- ============================================================================

delete from public.phenikaa_documents;

insert into public.phenikaa_documents (title, doc_type, file_url, summary, published_at)
values
  (
    'Quyết định số 1010/QĐ-ĐHP-ĐT về việc ban hành Quy định chuẩn đầu ra ngoại ngữ (14/07/2023)',
    'regulation',
    '/documents/QD-1010-DHP-DT-14-07-2023.pdf',
    'Văn bản gốc (7 trang) quy định chuẩn đầu ra ngoại ngữ đối với sinh viên đại học chính quy từ K17 (2023) trở về sau, gồm Phụ lục 1 (danh mục CTĐT đặc thù Bậc 4/6) và Phụ lục 2 (bảng tham chiếu quy đổi chứng chỉ tiếng Anh, Trung, Hàn, Nhật, Pháp).',
    '2023-07-14T00:00:00Z'
  ),
  (
    'Thông báo số 434/TB-ĐHP-ĐT bổ sung thông tin chuẩn đầu ra ngoại ngữ và Tin học (18/12/2024)',
    'regulation',
    '/documents/TB-434-DHP-DT-18-12-2024.pdf',
    'Thông báo đính chính & bổ sung: sinh viên từ K17 (nhập học 2023) thi chứng chỉ TOEIC phải đạt đủ cả 4 kỹ năng (Nghe & Đọc: 450–595, Nói: 100–130, Viết: 90–120) mới đạt Chuẩn đầu ra ngoại ngữ.',
    '2024-12-18T00:00:00Z'
  );
