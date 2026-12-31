import { Body, Controller, Get, Param, Post, Query } from '@nestjs/common';
import { PortalService } from './portal.service';
import { GuestSubmitDto } from './dto/guest-submit.dto';

@Controller('portal')
export class PortalController {
  constructor(private readonly service: PortalService) {}

  /**
   * GET /api/v1/portal/articles?category=guide|faq (Guest / Public)
   */
  @Get('articles')
  async listArticles(@Query('category') category?: string) {
    const data = await this.service.listArticles(category);
    return { success: true, data };
  }

  /**
   * GET /api/v1/portal/articles/:slug (Guest / Public)
   */
  @Get('articles/:slug')
  async getArticle(@Param('slug') slug: string) {
    const data = await this.service.getArticleBySlug(slug);
    return { success: true, data };
  }

  /**
   * GET /api/v1/portal/exams?exam_type=... (Guest / Public)
   */
  @Get('exams')
  async listExams(@Query('exam_type') examType?: string) {
    const data = await this.service.listExams(examType);
    return { success: true, data };
  }

  /**
   * GET /api/v1/portal/exams/:slug/guest-session (Guest / Public - KHÔNG lộ đáp án)
   */
  @Get('exams/:slug/guest-session')
  async getGuestExamSession(@Param('slug') slug: string) {
    const data = await this.service.getGuestExamSession(slug);
    return { success: true, data };
  }

  /**
   * POST /api/v1/portal/exams/:slug/guest-submit (Guest / Public - chấm server-side)
   */
  @Post('exams/:slug/guest-submit')
  async submitGuestExam(@Param('slug') slug: string, @Body() dto: GuestSubmitDto) {
    const data = await this.service.submitGuestExam(slug, dto);
    return { success: true, data };
  }

  /**
   * GET /api/v1/portal/score-conversions (Guest / Public)
   */
  @Get('score-conversions')
  async getScoreConversions() {
    const data = await this.service.getScoreConversions();
    return { success: true, data };
  }
}
