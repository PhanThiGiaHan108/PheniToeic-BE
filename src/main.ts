import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { ValidationPipe } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AppModule } from './app.module';
import { AllExceptionsFilter } from './common/filters/http-exception.filter';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);
  const configService = app.get(ConfigService);

  const corsOrigin = configService.get<string>('CORS_ORIGIN', 'http://localhost:3000');
  app.enableCors({
    origin: corsOrigin.split(',').map((origin) => origin.trim()),
    credentials: true,
  });

  // Giữ prefix /api/v1 để khớp với PheniToeic-FE (NEXT_PUBLIC_API_URL)
  app.setGlobalPrefix('api/v1', {
    exclude: ['health'],
  });

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );

  app.useGlobalFilters(new AllExceptionsFilter());

  const port = Number(configService.get<string>('PORT', '4000'));
  await app.listen(port);
  console.log(`[PheniToeic-BE / NestJS] Server running on http://localhost:${port}`);
  console.log(`[PheniToeic-BE / NestJS] Health check: http://localhost:${port}/health`);
  console.log(`[PheniToeic-BE / NestJS] API v1 base:  http://localhost:${port}/api/v1`);
}

bootstrap();
