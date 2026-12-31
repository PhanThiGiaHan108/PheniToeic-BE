import {
  ForbiddenException,
  Injectable,
  InternalServerErrorException,
  NotFoundException,
} from '@nestjs/common';
import { SupabaseService } from '../../config/supabase.service';
import { GuestSubmitDto } from './dto/guest-submit.dto';

export interface SafeQuestionRow {
  id: string;
  group_id: string | null;
  part: number;
  question_number: number;
  stem: string | null;
  options_json: Record<string, string>;
  difficulty: number;
}

export interface SafeQuestionGroupRow {
  id: string;
  part: number;
  group_order: number;
  audio_url: string | null;
  audio_start_sec: number | null;
  audio_end_sec: number | null;
  image_urls: string[];
  passage_en: string | null;
}

/**
 * Helper thuần để lọc sạch mọi trường đáp án/giải thích/transcript
 * trước khi trả về cho client trong lúc đang làm bài.
 */
export function stripSensitiveQuestionFields(q: Record<string, unknown>): SafeQuestionRow {
  return {
    id: String(q.id),
    group_id: q.group_id ? String(q.group_id) : null,
    part: Number(q.part),
    question_number: Number(q.question_number),
    stem: q.stem != null ? String(q.stem) : null,
    options_json: (q.options_json as Record<string, string>) ?? {},
    difficulty: Number(q.difficulty ?? 2),
  };
}

export function stripSensitiveGroupFields(g: Record<string, unknown>): SafeQuestionGroupRow {
  return {
    id: String(g.id),
    part: Number(g.part),
    group_order: Number(g.group_order),
    audio_url: g.audio_url ? String(g.audio_url) : null,
    audio_start_sec: g.audio_start_sec != null ? Number(g.audio_start_sec) : null,
    audio_end_sec: g.audio_end_sec != null ? Number(g.audio_end_sec) : null,
    image_urls: Array.isArray(g.image_urls) ? (g.image_urls as string[]) : [],
    passage_en: g.passage_en != null ? String(g.passage_en) : null,
  };
}

@Injectable()
export class PortalService {
  constructor(private readonly supabaseService: SupabaseService) {}

  /**
   * GET /api/v1/portal/articles?category=guide|faq
   */
  async listArticles(category?: string) {
    const db = this.supabaseService.getAdminClient();
    let query = db
      .from('articles')
      .select('id, slug, category, title, excerpt, published_at, updated_at')
      .eq('is_published', true)
      .order('published_at', { ascending: false });

    if (category && ['guide', 'faq'].includes(category)) {
      query = query.eq('category', category);
    }

    const { data, error } = await query;
    if (error) {
      throw new InternalServerErrorException(error.message);
    }

    return data ?? [];
  }

  /**
   * GET /api/v1/portal/articles/:slug
   */
  async getArticleBySlug(slug: string) {
    const db = this.supabaseService.getAdminClient();
    const { data, error } = await db
      .from('articles')
      .select('id, slug, category, title, excerpt, content_md, published_at, updated_at')
      .eq('slug', slug)
      .eq('is_published', true)
      .maybeSingle();

    if (error) {
      throw new InternalServerErrorException(error.message);
    }
    if (!data) {
      throw new NotFoundException('Không tìm thấy bài viết.');
    }

    return data;
  }

  /**
   * GET /api/v1/portal/exams
   */
  async listExams(examType?: string) {
    const db = this.supabaseService.getAdminClient();
    let query = db
      .from('exams')
      .select(
        'id, slug, title, description, exam_type, duration_minutes, total_questions, is_guest_allowed, attempt_count, created_at',
      )
      .eq('is_published', true)
      .order('duration_minutes', { ascending: true });

    if (examType && ['mini_20', 'phenikaa_entry_50', 'full_200'].includes(examType)) {
      query = query.eq('exam_type', examType);
    }

    const { data, error } = await query;
    if (error) {
      throw new InternalServerErrorException(error.message);
    }

    return data ?? [];
  }

  /**
   * GET /api/v1/portal/exams/:slug/guest-session
   * Trả về câu hỏi KHÔNG kèm đáp án, giải thích hay transcript.
   */
  async getGuestExamSession(slug: string) {
    const db = this.supabaseService.getAdminClient();

    const { data: exam, error: examErr } = await db
      .from('exams')
      .select(
        'id, slug, title, description, exam_type, duration_minutes, total_questions, full_audio_url, is_guest_allowed, is_published',
      )
      .eq('slug', slug)
      .eq('is_published', true)
      .maybeSingle();

    if (examErr) {
      throw new InternalServerErrorException(examErr.message);
    }
    if (!exam) {
      throw new NotFoundException('Không tìm thấy đề thi.');
    }
    if (!exam.is_guest_allowed) {
      throw new ForbiddenException(
        'Đề thi này yêu cầu đăng nhập tài khoản để bắt đầu làm bài.',
      );
    }

    // Chỉ select các cột không nhạy cảm ngay từ SQL + lọc lớp thứ 2 qua helper
    const [groupsRes, questionsRes] = await Promise.all([
      db
        .from('question_groups')
        .select('id, part, group_order, audio_url, audio_start_sec, audio_end_sec, image_urls, passage_en')
        .eq('exam_id', exam.id)
        .order('part', { ascending: true })
        .order('group_order', { ascending: true }),
      db
        .from('questions')
        .select('id, group_id, part, question_number, stem, options_json, difficulty')
        .eq('exam_id', exam.id)
        .order('question_number', { ascending: true }),
    ]);

    if (groupsRes.error || questionsRes.error) {
      throw new InternalServerErrorException(
        groupsRes.error?.message || questionsRes.error?.message || 'Không thể tải câu hỏi.',
      );
    }

    return {
      exam: {
        id: exam.id,
        slug: exam.slug,
        title: exam.title,
        description: exam.description,
        exam_type: exam.exam_type,
        duration_minutes: exam.duration_minutes,
        total_questions: exam.total_questions,
        full_audio_url: exam.full_audio_url,
        is_guest_allowed: exam.is_guest_allowed,
      },
      groups: (groupsRes.data ?? []).map((g) => stripSensitiveGroupFields(g)),
      questions: (questionsRes.data ?? []).map((q) => stripSensitiveQuestionFields(q)),
    };
  }

  /**
   * POST /api/v1/portal/exams/:slug/guest-submit
   * Chấm bài phía server cho Guest Mode (không ghi DB lượt làm).
   */
  async submitGuestExam(slug: string, dto: GuestSubmitDto) {
    const db = this.supabaseService.getAdminClient();

    const { data: exam, error: examErr } = await db
      .from('exams')
      .select('id, slug, title, exam_type, total_questions, is_guest_allowed, is_published')
      .eq('slug', slug)
      .eq('is_published', true)
      .maybeSingle();

    if (examErr) {
      throw new InternalServerErrorException(examErr.message);
    }
    if (!exam) {
      throw new NotFoundException('Không tìm thấy đề thi.');
    }
    if (!exam.is_guest_allowed) {
      throw new ForbiddenException(
        'Đề thi này yêu cầu đăng nhập tài khoản để nộp bài.',
      );
    }

    const [questionsRes, conversionsRes] = await Promise.all([
      db
        .from('questions')
        .select(
          'id, part, question_number, stem, options_json, correct_option, explanation_vi, evidence_quote',
        )
        .eq('exam_id', exam.id)
        .order('question_number', { ascending: true }),
      db.from('score_conversions').select('section, correct_count, scaled_score'),
    ]);

    if (questionsRes.error || conversionsRes.error) {
      throw new InternalServerErrorException(
        questionsRes.error?.message || conversionsRes.error?.message || 'Lỗi chấm bài.',
      );
    }

    const questions = questionsRes.data ?? [];
    const conversions = conversionsRes.data ?? [];

    let listeningTotal = 0;
    let listeningCorrect = 0;
    let readingTotal = 0;
    let readingCorrect = 0;
    const partMap = new Map<number, { part: number; total: number; correct: number }>();

    const reviews = questions.map((q) => {
      const rawSelected = dto.answers?.[q.id];
      const selected =
        typeof rawSelected === 'string' && ['A', 'B', 'C', 'D'].includes(rawSelected.toUpperCase())
          ? rawSelected.toUpperCase()
          : null;
      const isCorrect = selected !== null && selected === q.correct_option;

      if (q.part <= 4) {
        listeningTotal += 1;
        if (isCorrect) listeningCorrect += 1;
      } else {
        readingTotal += 1;
        if (isCorrect) readingCorrect += 1;
      }

      const prev = partMap.get(q.part) ?? { part: q.part, total: 0, correct: 0 };
      prev.total += 1;
      if (isCorrect) prev.correct += 1;
      partMap.set(q.part, prev);

      return {
        id: q.id,
        part: q.part,
        question_number: q.question_number,
        stem: q.stem,
        options_json: q.options_json,
        selected_option: selected,
        correct_option: q.correct_option,
        is_correct: isCorrect,
        explanation_vi: q.explanation_vi,
        evidence_quote: q.evidence_quote,
      };
    });

    // Quy đổi tham khảo sang thang 100 câu mỗi phần
    const estListeningCount100 =
      listeningTotal > 0 ? Math.round((listeningCorrect / listeningTotal) * 100) : 0;
    const estReadingCount100 =
      readingTotal > 0 ? Math.round((readingCorrect / readingTotal) * 100) : 0;

    const findScaled = (section: 'listening' | 'reading', count: number) =>
      conversions.find((c) => c.section === section && c.correct_count === count)?.scaled_score ?? 5;

    const estimatedListeningScore = findScaled('listening', estListeningCount100);
    const estimatedReadingScore = findScaled('reading', estReadingCount100);

    return {
      exam: {
        slug: exam.slug,
        title: exam.title,
        exam_type: exam.exam_type,
      },
      summary: {
        total_questions: questions.length,
        correct_count: listeningCorrect + readingCorrect,
        listening_correct: listeningCorrect,
        listening_total: listeningTotal,
        reading_correct: readingCorrect,
        reading_total: readingTotal,
        estimated_listening_score: estimatedListeningScore,
        estimated_reading_score: estimatedReadingScore,
        estimated_total_score: estimatedListeningScore + estimatedReadingScore,
        time_spent_sec: dto.time_spent_sec ?? 0,
        is_reference_only: true,
        guest_mode: true,
      },
      part_breakdown: Array.from(partMap.values()).sort((a, b) => a.part - b.part),
      reviews,
    };
  }

  /**
   * GET /api/v1/portal/score-conversions
   */
  async getScoreConversions() {
    const db = this.supabaseService.getAdminClient();
    const { data, error } = await db
      .from('score_conversions')
      .select('section, correct_count, scaled_score')
      .order('section', { ascending: true })
      .order('correct_count', { ascending: true });

    if (error) {
      throw new InternalServerErrorException(error.message);
    }

    return data ?? [];
  }
}
