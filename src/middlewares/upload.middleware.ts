import multer from 'multer';

// Memory storage for uploading Audio/Images directly to Cloudflare R2
// and parsing Excel/CSV/JSON exam import files in-memory
export const uploadMemory = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: 50 * 1024 * 1024, // 50 MB max (for full TOEIC Listening audio files)
  },
});
