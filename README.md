# PheniToeic-BE (NestJS API & Database Repository)

Dịch vụ Backend REST API xây dựng bằng **NestJS** & Quản lý Cơ sở dữ liệu PostgreSQL (Supabase) cho hệ thống **PheniToeic Web** — Hỗ trợ ôn thi TOEIC 4 kỹ năng và chuẩn ngoại ngữ Trường Đại học Phenikaa.

## Công nghệ sử dụng

- **Framework**: NestJS 11, TypeScript, `class-validator`, `class-transformer`
- **Database & Auth**: Supabase (`@supabase/supabase-js` — PostgreSQL, Auth JWT Guard, RLS)
- **Media Storage**: Cloudflare R2 (`@aws-sdk/client-s3`, `@aws-sdk/s3-request-presigner`) cho Audio Listening & ảnh Part 1–4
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
4. Build production:
   ```bash
   npm run build
   npm run start:prod
   ```

## Cấu trúc Thư mục

- **`src/`**:
  - `main.ts`: Điểm khởi chạy NestJS (CORS, Global Prefix `/api/v1`, `ValidationPipe`, `AllExceptionsFilter`).
  - `app.module.ts` & `app.controller.ts`: Module gốc & endpoint `GET /health`, `GET /api/v1`.
  - `config/`: `IntegrationsModule` (`@Global()`) cung cấp:
    - `supabase.service.ts`: `getAdminClient()` (Service Role / Secret Key) & `getAnonClient()` (Publishable Key).
    - `r2.service.ts`: Kết nối Cloudflare R2 (S3-compatible).
    - `gemini.service.ts`: Kết nối Gemini API.
  - `common/`:
    - `guards/supabase-auth.guard.ts`: Xác thực Supabase JWT Bearer token (`@UseGuards(SupabaseAuthGuard)`).
    - `decorators/current-user.decorator.ts`: Lấy thông tin user đã xác thực (`@CurrentUser()`).
    - `filters/http-exception.filter.ts`: Chuẩn hóa JSON response khi có lỗi.
  - `modules/` (chia theo đúng 12 nhóm chức năng đặc tả):
    - `auth/`, `portal/`, `mock-tests/`, `practice/`, `vocabulary/`, `mistakes/`, `speaking-writing/`, `phenikaa-zone/`, `analytics/`, `community/`, `media/`, `admin/`.
  - `utils/`: `phenikaa-mssv.ts` (kiểm tra MSSV/email sinh viên Phenikaa: `Khóa = 2 số đầu - 6`, K17–18 8 số, K19+ 12 số).
- **`supabase/`**:
  - `migrations/`: Các file SQL khởi tạo bảng PostgreSQL & chính sách bảo mật RLS.
  - `seed/`: Dữ liệu danh mục Khoa/Viện/Ngành theo QĐ 1010/QĐ-ĐHP-ĐT, bộ 600 từ TOEIC & đề thi mẫu.
  - `functions/`: Supabase Edge Functions (nếu sử dụng).
