import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { S3Client } from '@aws-sdk/client-s3';

@Injectable()
export class R2Service {
  private client: S3Client | null = null;

  constructor(private readonly configService: ConfigService) {}

  isConfigured(): boolean {
    const accountId = this.configService.get<string>('R2_ACCOUNT_ID', '').trim();
    const accessKeyId = this.configService.get<string>('R2_ACCESS_KEY_ID', '').trim();
    const secretAccessKey = this.configService.get<string>('R2_SECRET_ACCESS_KEY', '').trim();

    return (
      Boolean(accountId && accessKeyId && secretAccessKey) &&
      !accountId.startsWith('your-') &&
      !accessKeyId.startsWith('your-') &&
      !secretAccessKey.startsWith('your-')
    );
  }

  getBucketName(): string {
    return this.configService.get<string>('R2_BUCKET_NAME', 'phenitoeic-media');
  }

  getPublicUrl(): string {
    return this.configService.get<string>('R2_PUBLIC_URL', '').replace(/\/$/, '');
  }

  getClient(): S3Client {
    if (!this.client) {
      const accountId = this.configService.get<string>('R2_ACCOUNT_ID', '');
      const accessKeyId = this.configService.get<string>('R2_ACCESS_KEY_ID', '');
      const secretAccessKey = this.configService.get<string>('R2_SECRET_ACCESS_KEY', '');
      if (!this.isConfigured()) {
        throw new Error(
          'Missing Cloudflare R2 credentials (R2_ACCOUNT_ID, R2_ACCESS_KEY_ID, R2_SECRET_ACCESS_KEY).',
        );
      }
      this.client = new S3Client({
        region: 'auto',
        endpoint: `https://${accountId}.r2.cloudflarestorage.com`,
        credentials: {
          accessKeyId,
          secretAccessKey,
        },
      });
    }
    return this.client;
  }
}
