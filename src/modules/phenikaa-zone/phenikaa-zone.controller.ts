import { Body, Controller, Get, Post, Query } from '@nestjs/common';
import { PhenikaaZoneService } from './phenikaa-zone.service';
import { ScoreCalculatorDto } from './dto/score-calculator.dto';

@Controller('phenikaa-zone')
export class PhenikaaZoneController {
  constructor(private readonly service: PhenikaaZoneService) {}

  /**
   * API-07: GET /api/v1/phenikaa-zone/standards (Guest / Public)
   */
  @Get('standards')
  async getStandards(
    @Query('faculty_id') facultyId?: string,
    @Query('major_id') majorId?: string,
    @Query('cohort') cohortRaw?: string,
  ) {
    const parsedCohort = cohortRaw ? Number(cohortRaw) : undefined;
    const cohort =
      parsedCohort && Number.isFinite(parsedCohort) && parsedCohort > 0
        ? Math.floor(parsedCohort)
        : undefined;

    const data = await this.service.getStandards({
      faculty_id: facultyId,
      major_id: majorId,
      cohort,
    });

    return {
      success: true,
      data,
    };
  }

  /**
   * API-08: POST /api/v1/phenikaa-zone/score-calculator (Guest / Public)
   */
  @Post('score-calculator')
  async calculateScore(@Body() dto: ScoreCalculatorDto) {
    const data = await this.service.calculateScore(dto);
    return {
      success: true,
      data,
    };
  }

  /**
   * API-09: GET /api/v1/phenikaa-zone/documents (Guest / Public)
   */
  @Get('documents')
  async getDocuments(@Query('doc_type') docType?: string) {
    const data = await this.service.getDocuments(docType);
    return {
      success: true,
      data,
    };
  }

  /**
   * FN-34: Bảng quy đổi chứng chỉ tương đương Phụ lục 2 QĐ 1010/QĐ-ĐHP-ĐT
   */
  @Get('equivalents')
  getEquivalents() {
    return {
      success: true,
      data: this.service.getEquivalenceMatrix(),
    };
  }
}
