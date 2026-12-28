import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import type { Request } from 'express';
import type { User } from '@supabase/supabase-js';
import { SupabaseService } from '../../config/supabase.service';

export interface AuthenticatedRequest extends Request {
  user?: User;
}

@Injectable()
export class SupabaseAuthGuard implements CanActivate {
  constructor(private readonly supabaseService: SupabaseService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const authHeader = request.headers.authorization;

    if (!authHeader?.startsWith('Bearer ')) {
      throw new UnauthorizedException('Unauthorized: Missing Bearer token');
    }

    const token = authHeader.slice(7);
    const { data, error } = await this.supabaseService.getAnonClient().auth.getUser(token);

    if (error || !data.user) {
      throw new UnauthorizedException('Unauthorized: Invalid or expired token');
    }

    request.user = data.user;
    return true;
  }
}
