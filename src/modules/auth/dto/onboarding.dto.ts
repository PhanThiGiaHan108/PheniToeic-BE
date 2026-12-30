import {
  IsBoolean,
  IsDateString,
  IsInt,
  IsOptional,
  IsString,
  IsUUID,
  Max,
  MaxLength,
  Min,
} from 'class-validator';

export class OnboardingDto {
  @IsBoolean()
  is_phenikaa: boolean;

  @IsOptional()
  @IsString()
  @MaxLength(120)
  full_name?: string;

  @IsOptional()
  @IsString()
  @MaxLength(32)
  student_id?: string;

  // Fallback chọn Khóa thủ công khi MSSV bất thường (FN-04 / QT-01)
  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(50)
  cohort?: number;

  @IsOptional()
  @IsUUID()
  faculty_id?: string;

  @IsOptional()
  @IsUUID()
  major_id?: string;

  @IsOptional()
  @IsInt()
  @Min(10)
  @Max(990)
  target_lr_score?: number;

  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(400)
  target_sw_score?: number;

  @IsOptional()
  @IsDateString()
  target_exam_date?: string;
}
