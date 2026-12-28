# PheniToeic-BE (Backend API & Database Repository)

Dịch vụ Backend REST API & Quản lý Cơ sở dữ liệu PostgreSQL (Supabase) cho hệ thống **PheniToeic Web** — Hỗ trợ ôn thi TOEIC 4 kỹ năng và chuẩn ngoại ngữ Trường Đại học Phenikaa.

## Công nghệ sử dụng

- **Runtime & Framework**: Node.js, Express 5, TypeScript, Zod
- **Database & Auth**: Supabase (`@supabase/supabase-js` — PostgreSQL, Auth JWT Verification, RLS)
- **Media Storage**: Cloudflare R2 (`@aws-sdk/client-s3`, `@aws-sdk/s3-request-presigner`, `multer`) cho Audio Listening & ảnh Part 1–4
- **Batch Exam Import**: `xlsx` (hỗ trợ Admin import đề thi hàng loạt từ Excel/CSV/JSON)
- **AI Grading**: `@google/genai` (Gemini API chấm TOEIC Writing thang 200 & đánh giá Speaking)

## Cài đặt & Chạy dự án

1. Cài đặt thư viện:
   ```bash
   npm install
   ```
2. Cấu hình biến môi trường:
   Sao chép `.env.example` thành `.env` và điền thông tin Supabase, Cloudflare R2 và Gemini API Key.
3. Chạy môi trường phát triển (`http://localhost:4000`):
   ```bash
   npm run dev
   ```
   - Health check: `GET http://localhost:4000/health`
   - Base API v1: `GET http://localhost:4000/api/v1`

## Cấu trúc Thư mục

- **`src/`**:
  - `config/`: Cấu hình biến môi trường (`env.ts`), kết nối Supabase (`supabase.ts`), Cloudflare R2 (`r2.ts`), Gemini AI (`gemini.ts`).
  - `middlewares/`: Xác thực Supabase Bearer Token & Guest Mode (`auth.middleware.ts`), xử lý file upload (`upload.middleware.ts`), bắt lỗi tập trung (`error.middleware.ts`).
  - `modules/` (chia theo đúng các nhóm chức năng đặc tả):
    - `auth/`: Hồ sơ sinh viên, nhận diện MSSV Phenikaa (`Khóa = 2 số đầu - 6`, K17–18 8 số, K19+ 12 số), Onboarding.
    - `portal/`: Dữ liệu trang chủ, đề thi nổi bật, bài viết SEO & Guest Mode.
    - `mock-tests/`: Phòng thi Mini Test (20c), Đầu vào Phenikaa (100c), Full Test (200c), lưu nháp, chấm điểm thang 990 & Review Mode.
    - `practice/`: Luyện tập Part 1–7, ngữ pháp & tra từ Tap-to-translate.
    - `vocabulary/`: Kho 600 từ TOEIC, từ vựng đầu vào Phenikaa & thuật toán Flashcard SRS.
    - `mistakes/`: Tự động gom câu làm sai theo Part & Bookmark câu hỏi.
    - `speaking-writing/`: Lưu bài làm/ghi âm & tích hợp AI chấm chữa Speaking/Writing.
    - `phenikaa-zone/`: Tra cứu chuẩn đầu ra QĐ 1010/QĐ-ĐHP-ĐT, tính điểm còn thiếu & tài liệu FAQ.
    - `analytics/`: Tổng hợp biểu đồ tiến bộ, Radar Part 1–7 & Bảng xếp hạng (Tất cả / Khoa-Viện Phenikaa).
    - `community/`: Ghép cặp Study Buddy 1-1, Streak, Nhắc học nhẹ, Hội nhóm Study Groups & Group Challenge.
    - `media/`: Upload trực tiếp / tạo Presigned URL Cloudflare R2.
    - `admin/`: Quản lý hệ thống, Import đề thi hàng loạt (Excel/CSV/JSON) & thống kê lượt thi.
  - `routes/`: Định tuyến gốc `/api/v1`.
  - `utils/`: Chuẩn hóa JSON response (`api-response.ts`), kiểm tra MSSV Phenikaa (`phenikaa-mssv.ts`).
  - `app.ts` & `server.ts`: Khởi tạo Express App và HTTP Server.
- **`supabase/`**:
  - `migrations/`: Các file SQL khởi tạo bảng PostgreSQL & chính sách bảo mật RLS.
  - `seed/`: Dữ liệu danh mục Khoa/Viện/Ngành theo QĐ 1010/QĐ-ĐHP-ĐT, bộ 600 từ TOEIC & đề thi mẫu.
  - `functions/`: Supabase Edge Functions (nếu sử dụng).
