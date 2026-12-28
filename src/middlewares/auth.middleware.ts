import type { Request, Response, NextFunction } from 'express';
import type { User } from '@supabase/supabase-js';
import { getSupabaseAnonClient } from '../config/supabase';

export interface AuthenticatedRequest extends Request {
  user?: User;
}

export async function requireAuth(
  req: AuthenticatedRequest,
  res: Response,
  next: NextFunction
): Promise<void> {
  try {
    const authHeader = req.headers.authorization;
    if (!authHeader?.startsWith('Bearer ')) {
      res.status(401).json({ success: false, message: 'Unauthorized: Missing Bearer token' });
      return;
    }

    const token = authHeader.slice(7);
    const supabase = getSupabaseAnonClient();
    const { data, error } = await supabase.auth.getUser(token);

    if (error || !data.user) {
      res.status(401).json({ success: false, message: 'Unauthorized: Invalid or expired token' });
      return;
    }

    req.user = data.user;
    next();
  } catch (err) {
    next(err);
  }
}

export async function optionalAuth(
  req: AuthenticatedRequest,
  _res: Response,
  next: NextFunction
): Promise<void> {
  try {
    const authHeader = req.headers.authorization;
    if (authHeader?.startsWith('Bearer ')) {
      const token = authHeader.slice(7);
      const supabase = getSupabaseAnonClient();
      const { data } = await supabase.auth.getUser(token);
      if (data.user) {
        req.user = data.user;
      }
    }
    next();
  } catch {
    next();
  }
}
