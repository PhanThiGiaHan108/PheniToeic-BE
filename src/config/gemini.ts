import { GoogleGenAI } from '@google/genai';
import { env } from './env';

export function getGeminiClient(): GoogleGenAI {
  if (!env.geminiApiKey) {
    throw new Error('Missing GEMINI_API_KEY in environment variables.');
  }
  return new GoogleGenAI({ apiKey: env.geminiApiKey });
}
