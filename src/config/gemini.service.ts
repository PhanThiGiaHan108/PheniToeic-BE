import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { GoogleGenAI } from '@google/genai';

@Injectable()
export class GeminiService {
  private client: GoogleGenAI | null = null;

  constructor(private readonly configService: ConfigService) {}

  getClient(): GoogleGenAI {
    if (!this.client) {
      const apiKey = this.configService.get<string>('GEMINI_API_KEY', '');
      if (!apiKey) {
        throw new Error('Missing GEMINI_API_KEY in environment variables.');
      }
      this.client = new GoogleGenAI({ apiKey });
    }
    return this.client;
  }
}
