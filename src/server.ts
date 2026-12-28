import app from './app';
import { env } from './config/env';

app.listen(env.port, () => {
  console.log(`[PheniToeic-BE] Server running on http://localhost:${env.port}`);
  console.log(`[PheniToeic-BE] Health check: http://localhost:${env.port}/health`);
  console.log(`[PheniToeic-BE] API v1 base:  http://localhost:${env.port}/api/v1`);
});
