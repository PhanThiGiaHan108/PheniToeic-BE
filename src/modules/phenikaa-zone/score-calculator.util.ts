export interface OutputStandardInput {
  id?: string;
  major_id: string;
  min_cohort: number;
  cefr_level: 'B1' | 'B2' | 'C1';
  min_lr_total: number | null;
  min_speaking: number | null;
  min_writing: number | null;
  min_sw_total: number | null;
  equivalents_json: Record<string, string>;
  decision_ref: string;
}

export interface ScoreInput {
  cohort: number;
  lr_score?: number | null;
  listening_score?: number | null;
  reading_score?: number | null;
  speaking_score?: number | null;
  writing_score?: number | null;
}

export interface ScoreGapResult {
  cohort: number;
  cohort_label: string;
  requires_four_skills: boolean;
  cefr_level: string;
  knlnn_level: string;
  decision_ref: string;
  is_passed: boolean;
  current: {
    lr_total: number;
    speaking: number | null;
    writing: number | null;
    sw_total: number | null;
  };
  required: {
    lr_total: number;
    speaking: number | null;
    writing: number | null;
    sw_total: number | null;
  };
  missing: {
    lr_total: number;
    speaking: number | null;
    writing: number | null;
    sw_total: number | null;
  };
  checks: {
    lr_passed: boolean;
    speaking_passed: boolean | null;
    writing_passed: boolean | null;
  };
  equivalents: Record<string, string>;
  suggestions: string[];
}

/**
 * Bảng quy đổi chứng chỉ tương đương theo Phụ lục 2 QĐ 1010/QĐ-ĐHP-ĐT (14/07/2023)
 * Bao gồm: VSTEP, APTIS ESOL (General/Advanced), IELTS, TOEFL iBT, Cambridge Tests,
 * Linguaskill, TOEIC 4 kỹ năng (KHÔNG bao gồm PTE Academic).
 */
export const APPENDIX_2_EQUIVALENCE_ROWS = [
  {
    level: 'Bậc 1/6',
    cefr: 'A1',
    vstep: 'VSTEP.1',
    aptis_esol: 'APTIS ESOL General: A1',
    ielts: '—',
    toefl_ibt: '—',
    cambridge: 'A1 Key/Key for Schools (KET): 100–119',
    linguaskill: '100–119',
    toeic_4_skills: 'L&R 120–220, S 50–60, W 30–40',
    note: '',
  },
  {
    level: 'Bậc 2/6',
    cefr: 'A2',
    vstep: 'VSTEP.2',
    aptis_esol: 'APTIS ESOL General: A2',
    ielts: '4.0',
    toefl_ibt: '30',
    cambridge: 'A2 Key/Key for Schools (KET): 210–139*',
    linguaskill: '120–139',
    toeic_4_skills: 'L&R 225–445, S 70–90, W 50–80',
    note: '*Lưu ý: bản in gốc Phụ lục 2 dòng Bậc 2 (KET) ghi 210–139 (khả năng lỗi đánh máy của 120–139).',
  },
  {
    level: 'Bậc 3/6',
    cefr: 'B1',
    vstep: 'VSTEP.3-5: 4.0–5.5',
    aptis_esol: 'General: B1 / Advanced: B1',
    ielts: '4.5–5.0',
    toefl_ibt: '31–45',
    cambridge: 'B1 Preliminary (PET) / Business Preliminary',
    linguaskill: '140–159',
    toeic_4_skills: 'L&R 450–595, S 100–130, W 90–120',
    note: 'Áp dụng cho CTĐT chuẩn (K17+ đủ 4 kỹ năng; K16 trở về trước chỉ cần L&R ≥ 450).',
  },
  {
    level: 'Bậc 4/6',
    cefr: 'B2',
    vstep: 'VSTEP.3-5: 6.0–8.0',
    aptis_esol: 'General: B2 / Advanced: B2',
    ielts: '5.5–6.5',
    toefl_ibt: '46–93',
    cambridge: 'B2 First (FCE) / Business Vantage',
    linguaskill: '160–179',
    toeic_4_skills: 'L&R 600–845, S 140–160, W 130–150',
    note: 'Áp dụng cho CTĐT đặc thù, tài năng (theo Phụ lục 1 QĐ 1010).',
  },
  {
    level: 'Bậc 5/6',
    cefr: 'C1',
    vstep: 'VSTEP.3-5: 8.5–10',
    aptis_esol: 'APTIS ESOL Advanced: C1',
    ielts: '7.0–8.0',
    toefl_ibt: '94–109',
    cambridge: 'C1 Advanced (CAE) / C1 Business Higher',
    linguaskill: '—',
    toeic_4_skills: 'L&R 850–940, S 170–180, W 160–180',
    note: 'Áp dụng cho chuyên ngành Ngôn ngữ Anh (FLE1).',
  },
  {
    level: 'Bậc 6/6',
    cefr: 'C2',
    vstep: '—',
    aptis_esol: 'APTIS ESOL Advanced: C2',
    ielts: '8.5–9.0',
    toefl_ibt: '110–120',
    cambridge: 'C2 Proficiency (CPE)',
    linguaskill: '—',
    toeic_4_skills: 'L&R 945–990, S 190–200, W 190–200',
    note: '',
  },
];

/**
 * QT-03: Tính điểm còn thiếu theo chuẩn áp dụng.
 * - K17+ (cohort >= 17): kiểm tra ĐỘC LẬP cả 3 ngưỡng TOEIC 4 kỹ năng (L&R, Speaking, Writing).
 * - K16 trở về trước (cohort <= 16): chỉ kiểm tra ngưỡng TOEIC 2 kỹ năng (L&R).
 */
export function calculateScoreGap(
  standard: OutputStandardInput,
  input: ScoreInput,
): ScoreGapResult {
  const requiresFourSkills = input.cohort >= 17;

  const computedLr =
    input.lr_score !== undefined && input.lr_score !== null
      ? input.lr_score
      : (input.listening_score ?? 0) + (input.reading_score ?? 0);

  const reqLr = standard.min_lr_total ?? 450;
  const missingLr = Math.max(0, reqLr - computedLr);
  const lrPassed = missingLr === 0;

  let currentSpeaking: number | null = null;
  let currentWriting: number | null = null;
  let currentSwTotal: number | null = null;
  let reqSpeaking: number | null = null;
  let reqWriting: number | null = null;
  let reqSwTotal: number | null = null;
  let missingSpeaking: number | null = null;
  let missingWriting: number | null = null;
  let missingSwTotal: number | null = null;
  let speakingPassed: boolean | null = null;
  let writingPassed: boolean | null = null;

  const suggestions: string[] = [];

  if (!lrPassed) {
    suggestions.push(
      `TOEIC Nghe & Đọc còn thiếu ${missingLr} điểm. Nên ưu tiên luyện Part 1–4 (audio song ngữ) và Part 5–7 theo đề chuẩn.`,
    );
  }

  if (requiresFourSkills) {
    currentSpeaking = input.speaking_score ?? 0;
    currentWriting = input.writing_score ?? 0;
    currentSwTotal = currentSpeaking + currentWriting;

    reqSpeaking = standard.min_speaking ?? 100;
    reqWriting = standard.min_writing ?? 90;
    reqSwTotal = standard.min_sw_total ?? reqSpeaking + reqWriting;

    missingSpeaking = Math.max(0, reqSpeaking - currentSpeaking);
    missingWriting = Math.max(0, reqWriting - currentWriting);
    missingSwTotal = Math.max(0, reqSwTotal - currentSwTotal);

    speakingPassed = missingSpeaking === 0;
    writingPassed = missingWriting === 0;

    if (!speakingPassed) {
      suggestions.push(
        `TOEIC Speaking còn thiếu ${missingSpeaking} điểm (yêu cầu ≥ ${reqSpeaking}). Nên luyện đọc to đoạn văn và miêu tả tranh hàng ngày.`,
      );
    }
    if (!writingPassed) {
      suggestions.push(
        `TOEIC Writing còn thiếu ${missingWriting} điểm (yêu cầu ≥ ${reqWriting}). Nên rèn viết câu theo tranh và email phản hồi đúng cấu trúc.`,
      );
    }
  }

  const isPassed = requiresFourSkills
    ? lrPassed && Boolean(speakingPassed) && Boolean(writingPassed)
    : lrPassed;

  if (isPassed) {
    suggestions.push(
      'Chúc mừng! Điểm hiện tại của bạn đã đạt đủ toàn bộ ngưỡng chuẩn đầu ra của ngành.',
    );
  }

  const knlnnLevel =
    standard.equivalents_json?.knlnn_vn ||
    (standard.cefr_level === 'C1'
      ? 'Bậc 5/6'
      : standard.cefr_level === 'B2'
        ? 'Bậc 4/6'
        : 'Bậc 3/6');

  return {
    cohort: input.cohort,
    cohort_label: `K${input.cohort}`,
    requires_four_skills: requiresFourSkills,
    cefr_level: standard.cefr_level,
    knlnn_level: knlnnLevel,
    decision_ref: standard.decision_ref,
    is_passed: isPassed,
    current: {
      lr_total: computedLr,
      speaking: currentSpeaking,
      writing: currentWriting,
      sw_total: currentSwTotal,
    },
    required: {
      lr_total: reqLr,
      speaking: reqSpeaking,
      writing: reqWriting,
      sw_total: reqSwTotal,
    },
    missing: {
      lr_total: missingLr,
      speaking: missingSpeaking,
      writing: missingWriting,
      sw_total: missingSwTotal,
    },
    checks: {
      lr_passed: lrPassed,
      speaking_passed: speakingPassed,
      writing_passed: writingPassed,
    },
    equivalents: standard.equivalents_json,
    suggestions,
  };
}
