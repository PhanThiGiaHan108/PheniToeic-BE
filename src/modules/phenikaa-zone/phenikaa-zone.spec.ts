import assert from 'node:assert/strict';
import {
  APPENDIX_2_EQUIVALENCE_ROWS,
  calculateScoreGap,
  type OutputStandardInput,
} from './score-calculator.util';

const standardBac3: OutputStandardInput = {
  major_id: 'major-b1',
  min_cohort: 17,
  cefr_level: 'B1',
  min_lr_total: 450,
  min_speaking: 100,
  min_writing: 90,
  min_sw_total: 190,
  equivalents_json: {
    knlnn_vn: 'Bậc 3/6',
    vstep: 'VSTEP B1 (4.0 – 5.5)',
    ielts: 'IELTS 4.0 – 5.0',
  },
  decision_ref: '1010/QĐ-ĐHP-ĐT',
};

const standardBac4: OutputStandardInput = {
  major_id: 'major-b2',
  min_cohort: 17,
  cefr_level: 'B2',
  min_lr_total: 600,
  min_speaking: 140,
  min_writing: 130,
  min_sw_total: 270,
  equivalents_json: {
    knlnn_vn: 'Bậc 4/6',
    vstep: 'VSTEP B2 (6.0 – 8.0)',
    ielts: 'IELTS 5.5 – 6.5',
  },
  decision_ref: '1010/QĐ-ĐHP-ĐT',
};

const standardBac5: OutputStandardInput = {
  major_id: 'major-c1',
  min_cohort: 17,
  cefr_level: 'C1',
  min_lr_total: 850,
  min_speaking: 170,
  min_writing: 160,
  min_sw_total: 330,
  equivalents_json: {
    knlnn_vn: 'Bậc 5/6',
    vstep: 'VSTEP.3-5: 8.5–10',
    ielts: '7.0–8.0',
  },
  decision_ref: '1010/QĐ-ĐHP-ĐT',
};

console.log('Running FN-31..FN-34 / QT-03 Score Calculator Unit Tests...');

// === 1. BẬC 3/6 (B1): L&R >= 450, Speaking >= 100, Writing >= 90 ===
// Case 1a: Đạt đủ cả 3 ngưỡng
const b3Pass = calculateScoreGap(standardBac3, {
  cohort: 17,
  lr_score: 450,
  speaking_score: 100,
  writing_score: 90,
});
assert.equal(b3Pass.is_passed, true);
assert.equal(b3Pass.requires_four_skills, true);
assert.equal(b3Pass.missing.lr_total, 0);
assert.equal(b3Pass.missing.speaking, 0);
assert.equal(b3Pass.missing.writing, 0);

// Case 1b: Thiếu duy nhất Speaking (tổng S&W dư vẫn KHÔNG đạt!)
const b3FailS = calculateScoreGap(standardBac3, {
  cohort: 18,
  lr_score: 600,
  speaking_score: 90,
  writing_score: 130,
});
assert.equal(b3FailS.is_passed, false);
assert.equal(b3FailS.checks.lr_passed, true);
assert.equal(b3FailS.checks.speaking_passed, false);
assert.equal(b3FailS.checks.writing_passed, true);
assert.equal(b3FailS.missing.speaking, 10);

// Case 1c: Thiếu duy nhất Writing
const b3FailW = calculateScoreGap(standardBac3, {
  cohort: 19,
  lr_score: 500,
  speaking_score: 110,
  writing_score: 70,
});
assert.equal(b3FailW.is_passed, false);
assert.equal(b3FailW.checks.writing_passed, false);
assert.equal(b3FailW.missing.writing, 20);

// Case 1d: Thiếu duy nhất L&R (tính từ listening + reading)
const b3FailLr = calculateScoreGap(standardBac3, {
  cohort: 17,
  listening_score: 210,
  reading_score: 200,
  speaking_score: 120,
  writing_score: 110,
});
assert.equal(b3FailLr.is_passed, false);
assert.equal(b3FailLr.current.lr_total, 410);
assert.equal(b3FailLr.missing.lr_total, 40);

// === 2. BẬC 4/6 (B2): L&R >= 600, Speaking >= 140, Writing >= 130 ===
// Case 2a: Đạt đủ cả 3 ngưỡng
const b4Pass = calculateScoreGap(standardBac4, {
  cohort: 17,
  lr_score: 650,
  speaking_score: 140,
  writing_score: 130,
});
assert.equal(b4Pass.is_passed, true);
assert.equal(b4Pass.knlnn_level, 'Bậc 4/6');

// Case 2b: Đạt Bậc 3 nhưng CHƯA đạt Bậc 4 ở cả 3 ngưỡng
const b4FailAll = calculateScoreGap(standardBac4, {
  cohort: 18,
  lr_score: 480,
  speaking_score: 110,
  writing_score: 100,
});
assert.equal(b4FailAll.is_passed, false);
assert.equal(b4FailAll.missing.lr_total, 120);
assert.equal(b4FailAll.missing.speaking, 30);
assert.equal(b4FailAll.missing.writing, 30);

// Case 2c: Đủ tổng S&W (280 >= 270) nhưng Writing = 120 < 130 -> CHƯA ĐẠT
const b4FailIndependent = calculateScoreGap(standardBac4, {
  cohort: 19,
  lr_score: 620,
  speaking_score: 160,
  writing_score: 120,
});
assert.equal(b4FailIndependent.is_passed, false);
assert.equal(b4FailIndependent.checks.speaking_passed, true);
assert.equal(b4FailIndependent.checks.writing_passed, false);
assert.equal(b4FailIndependent.missing.writing, 10);

// === 3. BẬC 5/6 (C1 - Ngôn ngữ Anh theo bản scan gốc Phụ lục 2 QĐ 1010): L&R >= 850, Speaking >= 170, Writing >= 160 ===
const b5Fail = calculateScoreGap(standardBac5, {
  cohort: 17,
  lr_score: 800,
  speaking_score: 160,
  writing_score: 150,
});
assert.equal(b5Fail.is_passed, false);
assert.equal(b5Fail.missing.lr_total, 50);
assert.equal(b5Fail.missing.speaking, 10);
assert.equal(b5Fail.missing.writing, 10);

// === 4. K16 TRỞ VỀ TRƯỚC (2 kỹ năng: chỉ kiểm tra L&R) ===
const k16Pass = calculateScoreGap(standardBac3, {
  cohort: 16,
  lr_score: 460,
  speaking_score: 0,
  writing_score: 0,
});
assert.equal(k16Pass.requires_four_skills, false);
assert.equal(k16Pass.is_passed, true);
assert.equal(k16Pass.missing.speaking, null);
assert.equal(k16Pass.missing.writing, null);

// === 5. Phụ lục 2 QĐ 1010: không có PTE Academic, có ghi chú KET 210-139 ===
const matrixText = JSON.stringify(APPENDIX_2_EQUIVALENCE_ROWS);
assert.equal(/PTE Academic/i.test(matrixText), false);
assert.equal(matrixText.includes('210–139'), true);
assert.equal(matrixText.includes('APTIS ESOL'), true);
assert.equal(/linguaskill/i.test(matrixText), true);

console.log('ALL FN-31..FN-34 / QT-03 UNIT TESTS PASSED (Bậc 3, Bậc 4, Bậc 5, K16 2-skills, Phụ lục 2)!');
