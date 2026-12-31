import { IsInt, IsOptional, IsUUID, Max, Min } from 'class-validator';

export class ScoreCalculatorDto {
  @IsUUID()
  major_id: string;

  @IsInt()
  @Min(1)
  @Max(50)
  cohort: number;

  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(990)
  lr_score?: number;

  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(495)
  listening_score?: number;

  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(495)
  reading_score?: number;

  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(200)
  speaking_score?: number;

  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(200)
  writing_score?: number;
}
