export const PHENIKAA_STUDENT_EMAIL_DOMAIN = '@st.phenikaa-uni.edu.vn';

export interface ParsedPhenikaaStudent {
  isValid: boolean;
  studentId: string;
  cohort: number | null;
  cohortLabel: string | null;
  requiresFourSkills: boolean;
  error?: string;
}

/**
 * Kiểm tra định dạng MSSV / Email Sinh viên ĐH Phenikaa theo tài liệu đặc tả:
 * - Khóa = 2 chữ số đầu - 6 (VD: 23xxxx -> K17, 24xxxx -> K18, 25xxxx -> K19)
 * - K17, K18: đúng 8 chữ số
 * - K19 trở lên: đúng 12 chữ số
 * - Từ K17 trở lên: tự động bật theo dõi đủ 4 kỹ năng theo QĐ 1010/QĐ-ĐHP-ĐT
 */
export function parsePhenikaaStudentId(input: string): ParsedPhenikaaStudent {
  const trimmed = input.trim().toLowerCase();
  const rawId = trimmed.endsWith(PHENIKAA_STUDENT_EMAIL_DOMAIN)
    ? trimmed.slice(0, -PHENIKAA_STUDENT_EMAIL_DOMAIN.length)
    : trimmed;

  const digitsMatch = rawId.match(/(\d{8}|\d{12})$/);
  const studentId = /^\d+$/.test(rawId) ? rawId : digitsMatch?.[1] ?? '';

  if (!/^\d+$/.test(studentId) || studentId.length < 2) {
    return {
      isValid: false,
      studentId: rawId,
      cohort: null,
      cohortLabel: null,
      requiresFourSkills: false,
      error: 'MSSV không hợp lệ.',
    };
  }

  const cohort = parseInt(studentId.slice(0, 2), 10) - 6;

  if ((cohort === 17 || cohort === 18) && studentId.length !== 8) {
    return {
      isValid: false,
      studentId,
      cohort,
      cohortLabel: `K${cohort}`,
      requiresFourSkills: true,
      error: `MSSV khóa K${cohort} phải gồm đúng 8 chữ số.`,
    };
  }

  if (cohort >= 19 && studentId.length !== 12) {
    return {
      isValid: false,
      studentId,
      cohort,
      cohortLabel: `K${cohort}`,
      requiresFourSkills: true,
      error: `MSSV từ khóa K19 trở lên phải gồm đúng 12 chữ số.`,
    };
  }

  return {
    isValid: cohort > 0,
    studentId,
    cohort: cohort > 0 ? cohort : null,
    cohortLabel: cohort > 0 ? `K${cohort}` : null,
    requiresFourSkills: cohort >= 17,
  };
}
