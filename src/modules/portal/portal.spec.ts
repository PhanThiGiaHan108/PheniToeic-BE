import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  stripSensitiveGroupFields,
  stripSensitiveQuestionFields,
} from './portal.service';

test('stripSensitiveQuestionFields removes correct_option, explanation_vi, evidence_quote', () => {
  const raw = {
    id: 'q-1',
    group_id: 'g-1',
    part: 5,
    question_number: 9,
    stem: 'All applicants are required ______ the form.',
    options_json: { A: 'complete', B: 'to complete', C: 'completing', D: 'completed' },
    correct_option: 'B',
    explanation_vi: 'be required + to V',
    evidence_quote: 'required to complete',
    difficulty: 1,
  };

  const safe = stripSensitiveQuestionFields(raw) as unknown as Record<string, unknown>;
  assert.equal(safe.id, 'q-1');
  assert.equal(safe.part, 5);
  assert.equal(safe.question_number, 9);
  assert.equal('correct_option' in safe, false);
  assert.equal('explanation_vi' in safe, false);
  assert.equal('evidence_quote' in safe, false);
});

test('stripSensitiveGroupFields removes transcript_en, transcript_vi, passage_vi', () => {
  const raw = {
    id: 'g-1',
    part: 3,
    group_order: 1,
    audio_url: 'https://cdn.example.com/p3.mp3',
    audio_start_sec: 10,
    audio_end_sec: 45,
    image_urls: [],
    passage_en: 'Sample memo text',
    passage_vi: 'Bản dịch đoạn văn',
    transcript_en: 'W: Hi Mark...',
    transcript_vi: 'Nữ: Chào Mark...',
  };

  const safe = stripSensitiveGroupFields(raw) as unknown as Record<string, unknown>;
  assert.equal(safe.id, 'g-1');
  assert.equal(safe.passage_en, 'Sample memo text');
  assert.equal('transcript_en' in safe, false);
  assert.equal('transcript_vi' in safe, false);
  assert.equal('passage_vi' in safe, false);
});
