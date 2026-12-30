import {
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { SupabaseService } from '../../config/supabase.service';
import type { AuthenticatedRequest } from './supabase-auth.guard';

@Injectable()
export class AdminGuard implements CanActivate {
  constructor(private readonly supabaseService: SupabaseService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const user = request.user;

    if (!user) {
      throw new UnauthorizedException('Unauthorized: Missing authenticated user');
    }

    // Verify role strictly from public.profiles in DB (never trust user_metadata)
    const { data: profile, error } = await this.supabaseService
      .getAdminClient()
      .from('profiles')
      .select('role')
      .eq('id', user.id)
      .single();

    if (error || !profile || profile.role !== 'admin') {
      throw new ForbiddenException('Forbidden: Admin privileges required');
    }

    return true;
  }
}
