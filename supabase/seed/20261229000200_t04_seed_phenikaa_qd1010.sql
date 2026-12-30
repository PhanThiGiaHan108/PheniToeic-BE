-- ============================================================================
-- Task T-04: Seed chính xác 7 Trường trực thuộc, 2 Khoa & 85 Ngành/CTĐT
--            theo Thông tin tuyển sinh Đại học chính quy năm 2026 của ĐH Phenikaa
-- Nguồn ngành: https://phenikaa-uni.edu.vn/vi/post/tuyen-sinh/tin-tuyen-sinh/thong-tin-tuyen-sinh-dai-hoc-chinh-quy-nam-2026
-- Nguồn chuẩn ngoại ngữ: Quyết định số 1010/QĐ-ĐHP-ĐT ngày 14/07/2023
-- ============================================================================

-- 1. Seed 7 Trường trực thuộc & 2 Khoa thuộc Đại học Phenikaa (9 đơn vị)
insert into public.faculties (code, name)
values
  ('PSE',  'Trường Kỹ thuật Phenikaa'),
  ('PSC',  'Trường Công nghệ thông tin Phenikaa'),
  ('PIDS', 'Trường Công nghệ số liên ngành Phenikaa'),
  ('PBE',  'Trường Kinh tế Phenikaa'),
  ('PMS',  'Trường Y – Dược Phenikaa'),
  ('PFL',  'Trường Ngoại ngữ – Khoa học Xã hội Phenikaa'),
  ('PTS',  'Trường Du lịch Phenikaa'),
  ('FLAW', 'Khoa Luật'),
  ('FBS',  'Khoa Khoa học cơ bản')
on conflict (code) do update
set name = excluded.name;

-- 2. Seed đầy đủ 85 Ngành / Chương trình đào tạo năm 2026
with major_data (faculty_code, code, name, program_type) as (
  values
    -- 1. Trường Kỹ thuật Phenikaa (20 CTĐT)
    ('PSE',  'BIO1',     'Công nghệ sinh học',                                                 'standard'),
    ('PSE',  'BIO2',     'Công nghệ mỹ phẩm',                                                  'standard'),
    ('PSE',  'CHE1',     'Kỹ thuật hóa học',                                                   'standard'),
    ('PSE',  'CHE2',     'Công nghệ pin xe điện',                                              'standard'),
    ('PSE',  'EEE1',     'Kỹ thuật điều khiển và tự động hóa',                                 'standard'),
    ('PSE',  'EEE2',     'Kỹ thuật y sinh (Điện tử y sinh)',                                   'standard'),
    ('PSE',  'EEE3',     'Kỹ thuật điện tử - viễn thông (Hệ thống nhúng thông minh và IoT)',   'standard'),
    ('PSE',  'EEE4',     'Kỹ thuật điện tử - viễn thông (Thiết kế vi mạch bán dẫn)',           'standard'),
    ('PSE',  'EEE-AI',   'Kỹ thuật điều khiển và tự động hóa (Robot và trí tuệ nhân tạo)',     'standard'),
    ('PSE',  'MEM1',     'Kỹ thuật cơ điện tử',                                                'standard'),
    ('PSE',  'MEM1-IMS', 'Kỹ thuật cơ điện tử (Hệ thống cơ điện tử thông minh)',               'standard'),
    ('PSE',  'MEM2',     'Kỹ thuật cơ khí',                                                    'standard'),
    ('PSE',  'MEM2-IMD', 'Kỹ thuật cơ khí (Thiết kế cơ khí thông minh)',                       'standard'),
    ('PSE',  'MSE1',     'Vật liệu tiên tiến và công nghệ nano',                               'standard'),
    ('PSE',  'MSE-AI',   'Vật liệu thông minh và trí tuệ nhân tạo',                            'standard'),
    ('PSE',  'MSE-IC',   'Chip bán dẫn và công nghệ đóng gói',                                 'standard'),
    ('PSE',  'MSE-TN',   'Khoa học và công nghệ bán dẫn (CTĐT tài năng*)',                     'special'),
    ('PSE',  'VEE1',     'Kỹ thuật ô tô',                                                      'standard'),
    ('PSE',  'VEE2',     'Cơ điện tử ô tô',                                                    'standard'),
    ('PSE',  'VEE3',     'Kỹ thuật phần mềm ô tô',                                             'standard'),

    -- 2. Trường Công nghệ thông tin Phenikaa (10 CTĐT)
    ('PSC',  'ICT1',     'Công nghệ thông tin',                                                'standard'),
    ('PSC',  'ICT2',     'Kỹ thuật phần mềm (**)',                                             'special'),
    ('PSC',  'ICT-VJ',   'Công nghệ thông tin Việt Nhật',                                      'standard'),
    ('PSC',  'ICT3',     'Khoa học máy tính (Trí tuệ nhân tạo và khoa học dữ liệu)',           'standard'),
    ('PSC',  'ICT-TN',   'Khoa học máy tính (CTĐT tài năng*)',                                 'special'),
    ('PSC',  'ICT4',     'An toàn thông tin (**)',                                             'special'),
    ('PSC',  'ICT5',     'Trí tuệ nhân tạo',                                                   'standard'),
    ('PSC',  'ICT6',     'Khoa học dữ liệu',                                                   'standard'),
    ('PSC',  'ICT7',     'Hệ thống thông tin',                                                 'standard'),
    ('PSC',  'ICT8',     'An ninh mạng (**)',                                                  'special'),

    -- 3. Trường Công nghệ số liên ngành Phenikaa (10 CTĐT)
    ('PIDS', 'FIDT1',    'Kinh tế số',                                                         'standard'),
    ('PIDS', 'FIDT2',    'Quản trị kinh doanh (Kinh doanh số)',                                'standard'),
    ('PIDS', 'FIDT3',    'Thương mại điện tử',                                                 'standard'),
    ('PIDS', 'FIDT4',    'Logistics và quản lý chuỗi cung ứng (Logistics số)',                 'standard'),
    ('PIDS', 'FIDT5',    'Marketing (Công nghệ Marketing)',                                    'standard'),
    ('PIDS', 'FIDT6',    'Truyền thông đa phương tiện',                                        'standard'),
    ('PIDS', 'FIDT7',    'Công nghệ tài chính',                                                'standard'),
    ('PIDS', 'FIDT8',    'Hệ thống thông tin quản lý',                                         'standard'),
    ('PIDS', 'FIDT9',    'Kinh tế quốc tế (Phân tích dữ liệu kinh tế - kinh doanh)',           'standard'),
    ('PIDS', 'FIDT10',   'Quan hệ công chúng',                                                 'standard'),

    -- 4. Trường Kinh tế Phenikaa (11 CTĐT)
    ('PBE',  'FBE1',     'Quản trị kinh doanh',                                                'standard'),
    ('PBE',  'FBE2',     'Kế toán',                                                            'standard'),
    ('PBE',  'FBE3',     'Tài chính - Ngân hàng',                                              'standard'),
    ('PBE',  'FBE4',     'Quản trị nhân lực',                                                  'standard'),
    ('PBE',  'FBE5',     'Kiểm toán',                                                          'standard'),
    ('PBE',  'FBE6',     'Kinh doanh quốc tế (Các học phần chuyên ngành học bằng tiếng Anh)',  'special'),
    ('PBE',  'FBE7',     'Logistics và quản lý chuỗi cung ứng (**)',                           'special'),
    ('PBE',  'FBE8',     'Marketing (**)',                                                     'special'),
    ('PBE',  'FBE10',    'Kinh tế và quản lý đầu tư',                                          'standard'),
    ('PBE',  'FBE11',    'Kinh doanh quốc tế (Chương trình học bằng tiếng Việt)',              'standard'),
    ('PBE',  'FBE12',    'Kinh doanh thương mại',                                              'standard'),

    -- 5. Trường Y – Dược Phenikaa (11 CTĐT)
    ('PMS',  'NUR1',     'Điều dưỡng',                                                         'standard'),
    ('PMS',  'PHA1',     'Dược học',                                                           'standard'),
    ('PMS',  'RET1',     'Kỹ thuật phục hồi chức năng',                                        'standard'),
    ('PMS',  'MTT1',     'Kỹ thuật xét nghiệm y học',                                          'standard'),
    ('PMS',  'RTS1',     'Kỹ thuật hình ảnh y học',                                            'standard'),
    ('PMS',  'MED1',     'Y khoa',                                                             'special'),
    ('PMS',  'DEN1',     'Răng - Hàm - Mặt',                                                   'special'),
    ('PMS',  'HM1',      'Quản lý bệnh viện',                                                  'standard'),
    ('PMS',  'FTME',     'Y học cổ truyền',                                                    'standard'),
    ('PMS',  'MIW',      'Hộ sinh',                                                            'standard'),
    ('PMS',  'BMS',      'Khoa học y sinh',                                                    'standard'),

    -- 6. Trường Ngoại ngữ – Khoa học Xã hội Phenikaa (7 CTĐT)
    ('PFL',  'FLE1',     'Ngôn ngữ Anh',                                                       'language'),
    ('PFL',  'FLC1',     'Ngôn ngữ Trung Quốc',                                                'language'),
    ('PFL',  'FLK1',     'Ngôn ngữ Hàn Quốc',                                                  'language'),
    ('PFL',  'FLJ1',     'Ngôn ngữ Nhật',                                                      'language'),
    ('PFL',  'FLF1',     'Ngôn ngữ Pháp',                                                      'language'),
    ('PFL',  'FOS1',     'Đông phương học',                                                    'standard'),
    ('PFL',  'FOS2',     'Việt Nam học',                                                       'standard'),

    -- 7. Trường Du lịch Phenikaa (7 CTĐT)
    ('PTS',  'FTS1',     'Du lịch (Định hướng Quản trị du lịch)',                              'standard'),
    ('PTS',  'FTS2',     'Quản trị khách sạn',                                                 'standard'),
    ('PTS',  'FTS3',     'Kinh doanh du lịch số',                                              'standard'),
    ('PTS',  'FTS4',     'Hướng dẫn du lịch quốc tế',                                          'special'),
    ('PTS',  'FTS5',     'Quản trị dịch vụ du lịch và lữ hành',                                'standard'),
    ('PTS',  'FTS6',     'Du lịch văn hóa',                                                    'standard'),
    ('PTS',  'FTS7',     'Quản trị nhà hàng và dịch vụ ăn uống',                               'standard'),

    -- 8. Khoa Luật (6 CTĐT)
    ('FLAW', 'FOL1',     'Luật kinh tế',                                                       'standard'),
    ('FLAW', 'FOL2',     'Luật kinh doanh',                                                    'standard'),
    ('FLAW', 'FOL3',     'Luật',                                                               'standard'),
    ('FLAW', 'FOL4',     'Luật quốc tế',                                                       'special'),
    ('FLAW', 'FOL5',     'Luật thương mại quốc tế',                                            'special'),
    ('FLAW', 'FOL6',     'Luật hình sự và tố tụng hình sự',                                    'standard'),

    -- 9. Khoa Khoa học cơ bản (3 CTĐT)
    ('FBS',  'MAT01',    'Toán tin ứng dụng',                                                  'standard'),
    ('FBS',  'MAT02',    'Toán ứng dụng trong kinh tế và logistics',                           'standard'),
    ('FBS',  'PAS1',     'Vật lý thiên văn và khoa học dữ liệu không gian',                    'standard')
)
insert into public.majors (faculty_id, code, name, program_type)
select f.id, md.code, md.name, md.program_type
from major_data md
join public.faculties f on f.code = md.faculty_code
on conflict (code) do update
set faculty_id = excluded.faculty_id,
    name = excluded.name,
    program_type = excluded.program_type;

-- 3. Seed Chuẩn ngoại ngữ đầu ra từ K17+ theo Quyết định 1010/QĐ-ĐHP-ĐT (Phụ lục 2)
--   - FLE1 (Ngôn ngữ Anh): Bậc 5/6 (C1) -> TOEIC 4 kỹ năng LR >= 785, S >= 160, W >= 150
--   - program_type = 'special' (* CTĐT tài năng / ** học phần tiếng Anh chuẩn quốc tế / đặc thù):
--     Bậc 4/6 (B2) -> TOEIC 4 kỹ năng LR >= 600, S >= 140, W >= 130
--   - Các ngành chuẩn & NN2 Tiếng Anh của khối ngôn ngữ Trung/Hàn/Nhật/Pháp:
--     Bậc 3/6 (B1) -> TOEIC 4 kỹ năng LR >= 450, S >= 100, W >= 90
insert into public.output_standards (
  major_id,
  min_cohort,
  cefr_level,
  min_listening,
  min_reading,
  min_lr_total,
  min_speaking,
  min_writing,
  min_sw_total,
  equivalents_json,
  decision_ref
)
select
  m.id as major_id,
  17 as min_cohort,
  case
    when m.code = 'FLE1' then 'C1'
    when m.program_type = 'special' then 'B2'
    else 'B1'
  end as cefr_level,
  null as min_listening,
  null as min_reading,
  case
    when m.code = 'FLE1' then 785
    when m.program_type = 'special' then 600
    else 450
  end as min_lr_total,
  case
    when m.code = 'FLE1' then 160
    when m.program_type = 'special' then 140
    else 100
  end as min_speaking,
  case
    when m.code = 'FLE1' then 150
    when m.program_type = 'special' then 130
    else 90
  end as min_writing,
  case
    when m.code = 'FLE1' then 310
    when m.program_type = 'special' then 270
    else 190
  end as min_sw_total,
  case
    when m.code = 'FLE1' then jsonb_build_object(
      'knlnn_vn', 'Bậc 5/6',
      'vstep', 'VSTEP C1 (8.5 – 10.0)',
      'aptis_esol', 'APTIS ESOL Advanced: C1',
      'ielts', 'IELTS 7.0 – 8.0',
      'toefl_ibt', 'TOEFL iBT 94 – 114',
      'cambridge', 'Cambridge C1 Advanced (CAE): 180 – 199',
      'linguaskill', 'Linguaskill: ≥ 180',
      'toeic_4_skills', 'TOEIC 4 kỹ năng: Nghe & Đọc ≥ 785, Nói ≥ 160, Viết ≥ 150',
      'appendix_note', 'Phụ lục 2 QĐ 1010/QĐ-ĐHP-ĐT ngày 14/07/2023 (không áp dụng PTE Academic).'
    )
    when m.program_type = 'special' then jsonb_build_object(
      'knlnn_vn', 'Bậc 4/6',
      'vstep', 'VSTEP B2 (6.0 – 8.0)',
      'aptis_esol', 'APTIS ESOL General/Advanced: B2',
      'ielts', 'IELTS 5.5 – 6.5',
      'toefl_ibt', 'TOEFL iBT 46 – 93',
      'cambridge', 'Cambridge B2 First (FCE): 160 – 179',
      'linguaskill', 'Linguaskill: 160 – 179',
      'toeic_4_skills', 'TOEIC 4 kỹ năng: Nghe & Đọc ≥ 600, Nói ≥ 140, Viết ≥ 130',
      'appendix_note', 'Phụ lục 2 QĐ 1010/QĐ-ĐHP-ĐT ngày 14/07/2023 (không áp dụng PTE Academic).'
    )
    else jsonb_build_object(
      'knlnn_vn', 'Bậc 3/6',
      'vstep', 'VSTEP B1 (4.0 – 5.5)',
      'aptis_esol', 'APTIS ESOL General: B1',
      'ielts', 'IELTS 4.0 – 5.0',
      'toefl_ibt', 'TOEFL iBT 30 – 45',
      'cambridge', 'Cambridge B1 Preliminary (PET): 140 – 159',
      'linguaskill', 'Linguaskill: 140 – 159',
      'toeic_4_skills', 'TOEIC 4 kỹ năng: Nghe & Đọc ≥ 450, Nói ≥ 100, Viết ≥ 90',
      'b2_ket_reference_note', 'Tham chiếu dòng Bậc 2/6 Phụ lục 2: Cambridge A2 Key (KET) 120 – 139 (lưu ý bản in gốc ghi 210–139).',
      'appendix_note', 'Phụ lục 2 QĐ 1010/QĐ-ĐHP-ĐT ngày 14/07/2023 (không áp dụng PTE Academic).'
    )
  end as equivalents_json,
  '1010/QĐ-ĐHP-ĐT' as decision_ref
from public.majors m
on conflict (major_id, min_cohort) do update
set cefr_level = excluded.cefr_level,
    min_listening = excluded.min_listening,
    min_reading = excluded.min_reading,
    min_lr_total = excluded.min_lr_total,
    min_speaking = excluded.min_speaking,
    min_writing = excluded.min_writing,
    min_sw_total = excluded.min_sw_total,
    equivalents_json = excluded.equivalents_json,
    decision_ref = excluded.decision_ref;


-- 4. Seed Chuẩn ngoại ngữ 2 kỹ năng (Nghe & Đọc) cho K16 trở về trước (min_cohort = 1)
insert into public.output_standards (
  major_id,
  min_cohort,
  cefr_level,
  min_listening,
  min_reading,
  min_lr_total,
  min_speaking,
  min_writing,
  min_sw_total,
  equivalents_json,
  decision_ref
)
select
  m.id as major_id,
  1 as min_cohort,
  case
    when m.code = 'FLE1' then 'C1'
    when m.program_type = 'special' then 'B2'
    else 'B1'
  end as cefr_level,
  null as min_listening,
  null as min_reading,
  case
    when m.code = 'FLE1' then 785
    when m.program_type = 'special' then 600
    else 450
  end as min_lr_total,
  null as min_speaking,
  null as min_writing,
  null as min_sw_total,
  case
    when m.code = 'FLE1' then jsonb_build_object(
      'knlnn_vn', 'Bậc 5/6',
      'skills_mode', '2_skills',
      'vstep', 'VSTEP C1 (8.5 – 10.0)',
      'ielts', 'IELTS 7.0 – 8.0',
      'toefl_ibt', 'TOEFL iBT 94 – 114',
      'toeic_2_skills', 'TOEIC 2 kỹ năng (Nghe & Đọc): ≥ 785',
      'appendix_note', 'Áp dụng cho khóa K16 trở về trước (chỉ yêu cầu 2 kỹ năng Nghe & Đọc đối với TOEIC).'
    )
    when m.program_type = 'special' then jsonb_build_object(
      'knlnn_vn', 'Bậc 4/6',
      'skills_mode', '2_skills',
      'vstep', 'VSTEP B2 (6.0 – 8.0)',
      'ielts', 'IELTS 5.5 – 6.5',
      'toefl_ibt', 'TOEFL iBT 46 – 93',
      'toeic_2_skills', 'TOEIC 2 kỹ năng (Nghe & Đọc): ≥ 600',
      'appendix_note', 'Áp dụng cho khóa K16 trở về trước (chỉ yêu cầu 2 kỹ năng Nghe & Đọc đối với TOEIC).'
    )
    else jsonb_build_object(
      'knlnn_vn', 'Bậc 3/6',
      'skills_mode', '2_skills',
      'vstep', 'VSTEP B1 (4.0 – 5.5)',
      'ielts', 'IELTS 4.0 – 5.0',
      'toefl_ibt', 'TOEFL iBT 30 – 45',
      'toeic_2_skills', 'TOEIC 2 kỹ năng (Nghe & Đọc): ≥ 450',
      'appendix_note', 'Áp dụng cho khóa K16 trở về trước (chỉ yêu cầu 2 kỹ năng Nghe & Đọc đối với TOEIC).'
    )
  end as equivalents_json,
  'Chuẩn K16 trở về trước (2 kỹ năng)' as decision_ref
from public.majors m
on conflict (major_id, min_cohort) do update
set cefr_level = excluded.cefr_level,
    min_lr_total = excluded.min_lr_total,
    min_speaking = excluded.min_speaking,
    min_writing = excluded.min_writing,
    min_sw_total = excluded.min_sw_total,
    equivalents_json = excluded.equivalents_json,
    decision_ref = excluded.decision_ref;
