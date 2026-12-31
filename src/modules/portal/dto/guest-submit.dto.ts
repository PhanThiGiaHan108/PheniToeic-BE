import { IsObject, IsOptional, IsInt, Min } from 'class-validator';

export class GuestSubmitDto {
  /**
   * Map questionId (uuid) -> selected option ('A' | 'B' | 'C' | 'D')
   */
  @IsObject()
  answers!: Record<string, string>;

  @IsOptional()
  @IsInt()
  @Min(0)
  time_spent_sec?: number;
}
