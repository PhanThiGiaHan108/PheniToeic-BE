import { CanActivate, ExecutionContext, Injectable } from '@nestjs/common';
import { SupabaseService } from '../../config/supabase.service';
import type { AuthenticatedRequest } from './supabase-auth.guard';

@Injectable()
export class OptionalSupabaseAuthGuard implements CanActivate {
  constructor(private readonly supabaseService: SupabaseService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const authHeader = request.headers.authorization;

    if (authHeader?.startsWith('Bearer ')) {
      const token = authHeader.slice(7);
      try {
        const { data } = await this.supabaseService.getAnonClient().auth.getUser(token);
        if (data.user) {
          request.user = data.user;
        }
      } catch {
        // Ignore invalid/expired token on optional-auth Guest Mode endpoints
      }
    }

    return true;
  }
}
