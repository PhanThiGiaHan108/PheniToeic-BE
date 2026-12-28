import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, type SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class SupabaseService {
  private adminClient: SupabaseClient | null = null;
  private anonClient: SupabaseClient | null = null;

  constructor(private readonly configService: ConfigService) {}

  getAdminClient(): SupabaseClient {
    if (!this.adminClient) {
      const url = this.configService.get<string>('SUPABASE_URL', '');
      const key = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY', '');
      if (!url || !key) {
        throw new Error(
          'Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY in environment variables.',
        );
      }
      this.adminClient = createClient(url, key, {
        auth: {
          autoRefreshToken: false,
          persistSession: false,
        },
      });
    }
    return this.adminClient;
  }

  getAnonClient(): SupabaseClient {
    if (!this.anonClient) {
      const url = this.configService.get<string>('SUPABASE_URL', '');
      const key = this.configService.get<string>('SUPABASE_ANON_KEY', '');
      if (!url || !key) {
        throw new Error(
          'Missing SUPABASE_URL or SUPABASE_ANON_KEY in environment variables.',
        );
      }
      this.anonClient = createClient(url, key);
    }
    return this.anonClient;
  }
}
