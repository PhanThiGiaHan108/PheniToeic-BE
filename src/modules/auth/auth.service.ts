import {
  BadRequestException,
  ConflictException,
  Injectable,
  InternalServerErrorException,
} from '@nestjs/common';
import { PutObjectCommand } from '@aws-sdk/client-s3';
import { getSignedUrl } from '@aws-sdk/s3-request-presigner';
import type { User } from '@supabase/supabase-js';
import { SupabaseService } from '../../config/supabase.service';
import { R2Service } from '../../config/r2.service';
import {
  parsePhenikaaStudentId,
  PHENIKAA_STUDENT_EMAIL_DOMAIN,
} from '../../utils/phenikaa-mssv';
import { OnboardingDto } from './dto/onboarding.dto';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { AvatarUploadUrlDto } from './dto/avatar-upload-url.dto';

export interface OutputStandardRecord {
  id: string;
  major_id: string;
  min_cohort: number;
  cefr_level: 'B1' | 'B2' | 'C1';
  min_listening: number | null;
  min_reading: number | null;
  min_lr_total: number | null;
  min_speaking: number | null;
  min_writing: number | null;
  min_sw_total: number | null;
  equivalents_json: Record<string, string>;
  decision_ref: string;
}

@Injectable()
export class AuthService {
  constructor(
    private readonly supabaseService: SupabaseService,
    private readonly r2Service: R2Service,
  ) {}

  async getPhenikaaCatalog() {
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
          'Không thể tải danh mục Khoa/Ngành Phenikaa.',
      );
    }

    return {
      faculties: facultiesRes.data ?? [],
      majors: majorsRes.data ?? [],
      standards: standardsRes.data ?? [],
    };
  }

  /**
   * QT-02: Chuẩn = bản ghi output_standards cùng major_id có min_cohort lớn nhất nhưng <= khóa sinh viên.
   */
  private async resolveAppliedStandard(
    majorId: string | null | undefined,
    cohort: number | null | undefined,
  ): Promise<OutputStandardRecord | null> {
    if (!majorId) return null;
    const db = this.supabaseService.getAdminClient();

    let query = db
      .from('output_standards')
      .select(
        'id, major_id, min_cohort, cefr_level, min_listening, min_reading, min_lr_total, min_speaking, min_writing, min_sw_total, equivalents_json, decision_ref',
      )
      .eq('major_id', majorId)
      .order('min_cohort', { ascending: false })
      .limit(1);

    if (cohort !== null && cohort !== undefined) {
      query = query.lte('min_cohort', cohort);
    }

    const { data, error } = await query;
    if (error || !data || data.length === 0) {
      return null;
    }
    return data[0] as OutputStandardRecord;
  }

  private async fetchEnrichedProfile(userId: string) {
    const db = this.supabaseService.getAdminClient();
    const { data: profile, error } = await db
      .from('profiles')
      .select(
        `
        *,
        faculty:faculties(id, code, name),
        major:majors(id, faculty_id, code, name, program_type)
      `,
      )
      .eq('id', userId)
      .maybeSingle();

    if (error) {
      throw new InternalServerErrorException(error.message);
    }
    if (!profile) {
      return null;
    }

    const applied_standard = await this.resolveAppliedStandard(
      profile.major_id,
      profile.cohort,
    );

    return {
      ...profile,
      applied_standard,
    };
  }

  /**
   * API-01: GET /api/v1/auth/me
   */
  async getMe(user: User) {
    let profile = await this.fetchEnrichedProfile(user.id);
    if (profile) {
      return profile;
    }

    // Fallback initialization if user existed prior to DB trigger
    const email = user.email ?? '';
    const emailLower = email.toLowerCase();
    const isPhenikaa = emailLower.endsWith(PHENIKAA_STUDENT_EMAIL_DOMAIN);
    const parsed = isPhenikaa ? parsePhenikaaStudentId(emailLower) : null;

    const fullName =
      (user.user_metadata?.full_name as string | undefined) ||
      (user.user_metadata?.name as string | undefined) ||
      null;
    const avatarUrl =
      (user.user_metadata?.avatar_url as string | undefined) ||
      (user.user_metadata?.picture as string | undefined) ||
      null;

    const db = this.supabaseService.getAdminClient();
    const { error: insertErr } = await db.from('profiles').upsert(
      {
        id: user.id,
        email,
        full_name: fullName,
        avatar_url: avatarUrl,
        role: 'student',
        is_phenikaa: isPhenikaa,
        student_id: parsed?.isValid ? parsed.studentId : null,
        cohort: parsed?.cohort ?? null,
        requires_four_skills: parsed?.requiresFourSkills ?? false,
      },
      { onConflict: 'id' },
    );

    if (insertErr) {
      throw new InternalServerErrorException(insertErr.message);
    }

    profile = await this.fetchEnrichedProfile(user.id);
    return profile;
  }

  private async ensureUniqueStudentId(studentId: string, currentUserId: string) {
    const db = this.supabaseService.getAdminClient();
    const { data: existing } = await db
      .from('profiles')
      .select('id')
      .eq('student_id', studentId)
      .neq('id', currentUserId)
      .maybeSingle();

    if (existing) {
      throw new ConflictException(
        `Mã số sinh viên ${studentId} đã được liên kết với một tài khoản khác.`,
      );
    }
  }

  private async validateFacultyAndMajor(
    facultyId?: string | null,
    majorId?: string | null,
  ): Promise<{ facultyId: string | null; majorId: string | null }> {
    if (!majorId && !facultyId) {
      return { facultyId: null, majorId: null };
    }

    const db = this.supabaseService.getAdminClient();

    if (majorId) {
      const { data: major, error } = await db
        .from('majors')
        .select('id, faculty_id')
        .eq('id', majorId)
        .maybeSingle();

      if (error || !major) {
        throw new BadRequestException('Ngành đào tạo được chọn không tồn tại.');
      }

      if (facultyId && major.faculty_id !== facultyId) {
        throw new BadRequestException(
          'Ngành đào tạo không thuộc Khoa/Trường thành viên đã chọn.',
        );
      }

      return { facultyId: major.faculty_id, majorId: major.id };
    }

    if (facultyId) {
      const { data: faculty, error } = await db
        .from('faculties')
        .select('id')
        .eq('id', facultyId)
        .maybeSingle();

      if (error || !faculty) {
        throw new BadRequestException('Khoa/Trường thành viên không tồn tại.');
      }
    }

    return { facultyId: facultyId ?? null, majorId: null };
  }

  /**
   * Resolve student_id & cohort applying QT-01 + manual cohort fallback for abnormal MSSV.
   */
  private resolvePhenikaaIdentity(
    rawStudentId: string | null | undefined,
    userEmail: string,
    manualCohort?: number | null,
  ): { studentId: string | null; cohort: number; requiresFourSkills: boolean } {
    const emailLower = userEmail.trim().toLowerCase();
    const candidateInput = rawStudentId?.trim() || emailLower;
    const parsed = parsePhenikaaStudentId(candidateInput);

    if (parsed.isValid && parsed.cohort !== null) {
      return {
        studentId: parsed.studentId,
        cohort: parsed.cohort,
        requiresFourSkills: parsed.cohort >= 17,
      };
    }

    // Fallback chọn Khóa thủ công khi MSSV bất thường hoặc email trường tên chữ (QT-01)
    if (manualCohort !== null && manualCohort !== undefined && manualCohort >= 1) {
      const cleanedId = rawStudentId?.trim() || null;
      if (cleanedId && !/^[a-zA-Z0-9_-]{4,32}$/.test(cleanedId)) {
        throw new BadRequestException(
          'Mã số sinh viên chỉ được chứa chữ cái hoặc chữ số (4–32 ký tự).',
        );
      }
      return {
        studentId: cleanedId,
        cohort: manualCohort,
        requiresFourSkills: manualCohort >= 17,
      };
    }

    throw new BadRequestException(
      parsed.error ||
        'MSSV không đúng định dạng chuẩn (K18 trở về trước: 8 chữ số, K19+: 12 chữ số). Nếu MSSV đặc biệt, vui lòng chọn Khóa học thủ công.',
    );
  }

  /**
   * API-02: POST /api/v1/auth/onboarding
   */
  async completeOnboarding(user: User, dto: OnboardingDto) {
    // Ensure base profile exists first
    await this.getMe(user);

    const emailLower = (user.email ?? '').toLowerCase();
    const isPhenikaa =
      dto.is_phenikaa || emailLower.endsWith(PHENIKAA_STUDENT_EMAIL_DOMAIN);

    const db = this.supabaseService.getAdminClient();
    const updatePayload: Record<string, unknown> = {
      is_phenikaa: isPhenikaa,
      onboarding_completed: true,
    };

    if (dto.full_name !== undefined) {
      updatePayload.full_name = dto.full_name.trim() || null;
    }
    if (dto.target_exam_date !== undefined) {
      updatePayload.target_exam_date = dto.target_exam_date || null;
    }

    if (isPhenikaa) {
      if (!dto.major_id) {
        throw new BadRequestException(
          'Sinh viên Phenikaa vui lòng chọn Khoa/Trường và Ngành đào tạo để áp dụng chuẩn đầu ra QĐ 1010.',
        );
      }

      const { studentId, cohort, requiresFourSkills } =
        this.resolvePhenikaaIdentity(dto.student_id, user.email ?? '', dto.cohort);

      if (studentId) {
        await this.ensureUniqueStudentId(studentId, user.id);
      }

      const { facultyId, majorId } = await this.validateFacultyAndMajor(
        dto.faculty_id,
        dto.major_id,
      );

      const standard = await this.resolveAppliedStandard(majorId, cohort);

      updatePayload.student_id = studentId;
      updatePayload.cohort = cohort;
      updatePayload.faculty_id = facultyId;
      updatePayload.major_id = majorId;
      updatePayload.requires_four_skills = requiresFourSkills;
      updatePayload.target_lr_score =
        dto.target_lr_score ?? standard?.min_lr_total ?? 450;
      updatePayload.target_sw_score =
        dto.target_sw_score ??
        (requiresFourSkills ? (standard?.min_sw_total ?? 190) : null);
    } else {
      updatePayload.student_id = null;
      updatePayload.cohort = null;
      updatePayload.faculty_id = null;
      updatePayload.major_id = null;
      updatePayload.requires_four_skills = false;
      updatePayload.target_lr_score = dto.target_lr_score ?? 550;
      updatePayload.target_sw_score = dto.target_sw_score ?? null;
    }

    const { error } = await db
      .from('profiles')
      .update(updatePayload)
      .eq('id', user.id);

    if (error) {
      if (error.code === '23505') {
        throw new ConflictException('Mã số sinh viên đã tồn tại trên hệ thống.');
      }
      throw new InternalServerErrorException(error.message);
    }

    return this.fetchEnrichedProfile(user.id);
  }

  /**
   * API-03: PATCH /api/v1/auth/profile
   */
  async updateProfile(user: User, dto: UpdateProfileDto) {
    const current = await this.getMe(user);
    if (!current) {
      throw new InternalServerErrorException('Không tìm thấy hồ sơ người dùng.');
    }

    const db = this.supabaseService.getAdminClient();
    const updatePayload: Record<string, unknown> = {};

    if (dto.full_name !== undefined) {
      updatePayload.full_name = dto.full_name.trim() || null;
    }
    if (dto.avatar_url !== undefined) {
      updatePayload.avatar_url = dto.avatar_url || null;
    }
    if (dto.target_lr_score !== undefined) {
      updatePayload.target_lr_score = dto.target_lr_score;
    }
    if (dto.target_sw_score !== undefined) {
      updatePayload.target_sw_score = dto.target_sw_score;
    }
    if (dto.target_exam_date !== undefined) {
      updatePayload.target_exam_date = dto.target_exam_date || null;
    }
    if (dto.theme !== undefined) {
      updatePayload.theme = dto.theme;
    }
    if (dto.sfx_enabled !== undefined) {
      updatePayload.sfx_enabled = dto.sfx_enabled;
    }

    const emailLower = (user.email ?? '').toLowerCase();
    const nextIsPhenikaa =
      dto.is_phenikaa !== undefined
        ? dto.is_phenikaa || emailLower.endsWith(PHENIKAA_STUDENT_EMAIL_DOMAIN)
        : Boolean(current.is_phenikaa);

    const identityTouched =
      dto.is_phenikaa !== undefined ||
      dto.student_id !== undefined ||
      dto.cohort !== undefined ||
      dto.faculty_id !== undefined ||
      dto.major_id !== undefined;

    if (identityTouched) {
      updatePayload.is_phenikaa = nextIsPhenikaa;

      if (nextIsPhenikaa) {
        const rawStudentId =
          dto.student_id !== undefined ? dto.student_id : current.student_id;
        const manualCohort =
          dto.cohort !== undefined ? dto.cohort : current.cohort;

        const { studentId, cohort, requiresFourSkills } =
          this.resolvePhenikaaIdentity(rawStudentId, user.email ?? '', manualCohort);

        if (studentId) {
          await this.ensureUniqueStudentId(studentId, user.id);
        }

        const rawFacultyId =
          dto.faculty_id !== undefined ? dto.faculty_id : current.faculty_id;
        const rawMajorId =
          dto.major_id !== undefined ? dto.major_id : current.major_id;

        const { facultyId, majorId } = await this.validateFacultyAndMajor(
          rawFacultyId,
          rawMajorId,
        );

        updatePayload.student_id = studentId;
        updatePayload.cohort = cohort;
        updatePayload.faculty_id = facultyId;
        updatePayload.major_id = majorId;
        updatePayload.requires_four_skills = requiresFourSkills;
      } else {
        updatePayload.student_id = null;
        updatePayload.cohort = null;
        updatePayload.faculty_id = null;
        updatePayload.major_id = null;
        updatePayload.requires_four_skills = false;
      }
    }

    const { error } = await db
      .from('profiles')
      .update(updatePayload)
      .eq('id', user.id);

    if (error) {
      if (error.code === '23505') {
        throw new ConflictException('Mã số sinh viên đã tồn tại trên hệ thống.');
      }
      throw new InternalServerErrorException(error.message);
    }

    return this.fetchEnrichedProfile(user.id);
  }

  /**
   * API-59: POST /api/v1/auth/avatar/upload-url
   * Generates a presigned PUT URL for avatar upload (image/* <= 2MB).
   * Uses Cloudflare R2 when configured; seamlessly falls back to Supabase Storage 'avatars' bucket.
   */
  async createAvatarUploadUrl(user: User, dto: AvatarUploadUrlDto) {
    const extMap: Record<string, string> = {
      'image/jpeg': 'jpg',
      'image/png': 'png',
      'image/webp': 'webp',
      'image/gif': 'gif',
    };
    const ext = extMap[dto.mime_type.toLowerCase()] ?? 'png';
    const relativePath = `${user.id}/${Date.now()}.${ext}`;

    if (this.r2Service.isConfigured()) {
      const key = `avatars/${relativePath}`;
      const command = new PutObjectCommand({
        Bucket: this.r2Service.getBucketName(),
        Key: key,
        ContentType: dto.mime_type,
        ContentLength: dto.size,
      });

      const upload_url = await getSignedUrl(this.r2Service.getClient(), command, {
        expiresIn: 300,
      });
      const baseUrl = this.r2Service.getPublicUrl();
      const public_url = baseUrl ? `${baseUrl}/${key}` : upload_url.split('?')[0];

      return {
        provider: 'cloudflare-r2',
        key,
        upload_url,
        public_url,
      };
    }

    // Fallback to Supabase Storage 'avatars' bucket created in T-03
    const storage = this.supabaseService.getAdminClient().storage.from('avatars');
    const { data, error } = await storage.createSignedUploadUrl(relativePath, {
      upsert: true,
    });

    if (error || !data) {
      throw new InternalServerErrorException(
        error?.message || 'Không thể tạo đường dẫn tải ảnh đại diện.',
      );
    }

    const { data: pub } = storage.getPublicUrl(relativePath);

    return {
      provider: 'supabase-storage',
      key: `avatars/${relativePath}`,
      upload_url: data.signedUrl,
      token: data.token,
      public_url: pub.publicUrl,
    };
  }
}
