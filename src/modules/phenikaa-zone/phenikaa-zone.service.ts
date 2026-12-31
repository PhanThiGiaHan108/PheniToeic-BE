import { Injectable, InternalServerErrorException, NotFoundException } from '@nestjs/common';
import { SupabaseService } from '../../config/supabase.service';
import { ScoreCalculatorDto } from './dto/score-calculator.dto';
import {
  APPENDIX_2_EQUIVALENCE_ROWS,
  calculateScoreGap,
  type OutputStandardInput,
} from './score-calculator.util';

@Injectable()
export class PhenikaaZoneService {
  constructor(private readonly supabaseService: SupabaseService) {}

  /**
   * API-07: GET /api/v1/phenikaa-zone/standards
   * Lọc theo faculty_id, major_id, cohort (QT-02)
   */
  async getStandards(params: {
    faculty_id?: string;
    major_id?: string;
    cohort?: number;
  }) {
    const db = this.supabaseService.getAdminClient();

    const [facultiesRes, majorsRes, standardsRes] = await Promise.all([
      db.from('faculties').select('id, code, name').order('name', { ascending: true }),
      db
        .from('majors')
        .select('id, faculty_id, code, name, program_type')
        .order('name', { ascending: true }),
      db
        .from('output_standards')
        .select(
          'id, major_id, min_cohort, cefr_level, min_listening, min_reading, min_lr_total, min_speaking, min_writing, min_sw_total, equivalents_json, decision_ref',
        )
        .order('min_cohort', { ascending: false }),
    ]);

    if (facultiesRes.error || majorsRes.error || standardsRes.error) {
      throw new InternalServerErrorException(
        facultiesRes.error?.message ||
          majorsRes.error?.message ||
          standardsRes.error?.message ||
          'Không thể tải dữ liệu chuẩn đầu ra.',
      );
    }

    const faculties = facultiesRes.data ?? [];
    let majors = majorsRes.data ?? [];
    const standards = (standardsRes.data ?? []) as OutputStandardInput[];

    if (params.faculty_id) {
      majors = majors.filter((m) => m.faculty_id === params.faculty_id);
    }
    if (params.major_id) {
      majors = majors.filter((m) => m.id === params.major_id);
    }

    const targetCohort = params.cohort ?? 17;

    const items = majors.map((major) => {
      const applied =
        standards
          .filter((s) => s.major_id === major.id && s.min_cohort <= targetCohort)
          .sort((a, b) => b.min_cohort - a.min_cohort)[0] ?? null;

      return {
        ...major,
        faculty: faculties.find((f) => f.id === major.faculty_id) ?? null,
        applied_standard: applied,
      };
    });

    return {
      cohort: targetCohort,
      requires_four_skills: targetCohort >= 17,
      faculties,
      items,
      equivalence_matrix: APPENDIX_2_EQUIVALENCE_ROWS,
    };
  }

  /**
   * API-08: POST /api/v1/phenikaa-zone/score-calculator
   */
  async calculateScore(dto: ScoreCalculatorDto) {
    const db = this.supabaseService.getAdminClient();

    const { data: major, error: majorErr } = await db
      .from('majors')
      .select('id, faculty_id, code, name, program_type, faculty:faculties(id, code, name)')
      .eq('id', dto.major_id)
      .maybeSingle();

    if (majorErr || !major) {
      throw new NotFoundException('Không tìm thấy ngành đào tạo được chọn.');
    }

    const { data: standards, error: stdErr } = await db
      .from('output_standards')
      .select(
        'id, major_id, min_cohort, cefr_level, min_listening, min_reading, min_lr_total, min_speaking, min_writing, min_sw_total, equivalents_json, decision_ref',
      )
      .eq('major_id', dto.major_id)
      .lte('min_cohort', dto.cohort)
      .order('min_cohort', { ascending: false })
      .limit(1);

    if (stdErr) {
      throw new InternalServerErrorException(stdErr.message);
    }

    const standard = (standards?.[0] as OutputStandardInput | undefined) ?? null;
    if (!standard) {
      throw new NotFoundException(
        `Ngành ${major.name} chưa có cấu hình chuẩn đầu ra cho khóa K${dto.cohort}.`,
      );
    }

    const result = calculateScoreGap(standard, {
      cohort: dto.cohort,
      lr_score: dto.lr_score,
      listening_score: dto.listening_score,
      reading_score: dto.reading_score,
      speaking_score: dto.speaking_score,
      writing_score: dto.writing_score,
    });

    return {
      major,
      ...result,
    };
  }

  /**
   * API-09: GET /api/v1/phenikaa-zone/documents
   */
  async getDocuments(docType?: string) {
    const db = this.supabaseService.getAdminClient();
    let query = db
      .from('phenikaa_documents')
      .select('id, title, doc_type, file_url, summary, published_at')
      .order('published_at', { ascending: false });

    if (docType && ['regulation', 'form', 'schedule'].includes(docType)) {
      query = query.eq('doc_type', docType);
    }

    const { data, error } = await query;
    if (error) {
      throw new InternalServerErrorException(error.message);
    }

    return data ?? [];
  }

  getEquivalenceMatrix() {
    return APPENDIX_2_EQUIVALENCE_ROWS;
  }
}
