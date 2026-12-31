import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { AppController } from './app.controller';
import { IntegrationsModule } from './config/integrations.module';
import { AuthModule } from './modules/auth/auth.module';
import { PhenikaaZoneModule } from './modules/phenikaa-zone/phenikaa-zone.module';
import { PortalModule } from './modules/portal/portal.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: '.env',
    }),
    IntegrationsModule,
    AuthModule,
    PhenikaaZoneModule,
    PortalModule,
  ],
  controllers: [AppController],
})
export class AppModule {}
