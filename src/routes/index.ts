import { Router } from 'express';
import type { Request, Response } from 'express';

const apiRouter = Router();

apiRouter.get('/', (_req: Request, res: Response) => {
  res.json({
    success: true,
    service: 'PheniToeic-BE API v1',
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
  });
});

export default apiRouter;
