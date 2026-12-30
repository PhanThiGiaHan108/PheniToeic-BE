import { IsInt, IsOptional, IsString, Matches, Max, MaxLength, Min } from 'class-validator';

export class AvatarUploadUrlDto {
  @IsString()
  @Matches(/^image\/(jpeg|png|webp|gif)$/i, {
    message: 'Chỉ chấp nhận định dạng ảnh JPEG, PNG, WebP hoặc GIF (image/*).',
  })
  mime_type: string;

  @IsInt()
  @Min(1)
  @Max(2 * 1024 * 1024, {
    message: 'Kích thước ảnh đại diện tối đa là 2MB.',
  })
  size: number;

  @IsOptional()
  @IsString()
  @MaxLength(120)
  file_name?: string;
}
