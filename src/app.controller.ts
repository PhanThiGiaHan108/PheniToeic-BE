import { Controller, Get } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

@Controller()
export class AppController {
  constructor(private readonly configService: ConfigService) {}

  @Get('health')
  healthCheck() {
    return {
      status: 'ok',
      service: 'phenitoeic-be',
      framework: 'NestJS',
      environment: this.configService.get<string>('NODE_ENV', 'development'),
      timestamp: new Date().toISOString(),
    };
  }

  @Get()
  getApiInfo() {
    return {
      success: true,
      service: 'PheniToeic-BE API v1 (NestJS)',
      modules: [
        'auth',
        'portal',
        'mock-tests',
        'practice',
        'vocabulary',
        'mistakes',
        'speaking-writing',
        'phenikaa-zone',
        'analytics',
        'community',
        'media',
        'admin',
      ],
    };
  }
}
