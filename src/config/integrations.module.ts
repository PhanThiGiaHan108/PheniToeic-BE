import { Global, Module } from '@nestjs/common';
import { SupabaseService } from './supabase.service';
import { R2Service } from './r2.service';
import { GeminiService } from './gemini.service';

@Global()
@Module({
  providers: [SupabaseService, R2Service, GeminiService],
  exports: [SupabaseService, R2Service, GeminiService],
})
export class IntegrationsModule {}
