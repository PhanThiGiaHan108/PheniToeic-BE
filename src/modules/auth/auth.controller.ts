import { Body, Controller, Get, Patch, Post, UseGuards } from '@nestjs/common';
import type { User } from '@supabase/supabase-js';
import { SupabaseAuthGuard } from '../../common/guards/supabase-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { AuthService } from './auth.service';
import { OnboardingDto } from './dto/onboarding.dto';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { AvatarUploadUrlDto } from './dto/avatar-upload-url.dto';

@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  /**
   * Public catalog of Phenikaa Faculties, Majors & QĐ 1010 Output Standards
   * Used by Onboarding & Profile forms
   */
  @Get('catalog')
  async getCatalog() {
    const data = await this.authService.getPhenikaaCatalog();
    return {
      success: true,
      data,
    };
  }

  /**
   * API-01: GET /api/v1/auth/me
   */
  @Get('me')
  @UseGuards(SupabaseAuthGuard)
  async getMe(@CurrentUser() user: User) {
    const profile = await this.authService.getMe(user);
    return {
      success: true,
      data: profile,
    };
  }

  /**
   * API-02: POST /api/v1/auth/onboarding
   */
  @Post('onboarding')
  @UseGuards(SupabaseAuthGuard)
  async completeOnboarding(
    @CurrentUser() user: User,
    @Body() dto: OnboardingDto,
  ) {
    const profile = await this.authService.completeOnboarding(user, dto);
    return {
      success: true,
      message: 'Hoàn tất thiết lập hồ sơ học tập.',
      data: profile,
    };
  }

  /**
   * API-03: PATCH /api/v1/auth/profile
   */
  @Patch('profile')
  @UseGuards(SupabaseAuthGuard)
  async updateProfile(
    @CurrentUser() user: User,
    @Body() dto: UpdateProfileDto,
  ) {
    const profile = await this.authService.updateProfile(user, dto);
    return {
      success: true,
      message: 'Đã cập nhật hồ sơ cá nhân.',
      data: profile,
    };
  }

  /**
   * API-59: POST /api/v1/auth/avatar/upload-url
   */
  @Post('avatar/upload-url')
  @UseGuards(SupabaseAuthGuard)
  async createAvatarUploadUrl(
    @CurrentUser() user: User,
    @Body() dto: AvatarUploadUrlDto,
  ) {
    const uploadInfo = await this.authService.createAvatarUploadUrl(user, dto);
    return {
      success: true,
      data: uploadInfo,
    };
  }
}
