import { shortProps } from './short';
import { z } from 'zod';

// ── Request schema (POST /render) ──

export const renderRequestSchema = z
  .object({
    schemaVersion: z.string().default('1.0.0'),
    briefId: z.string().min(1, 'briefId is required'),
    executionLogId: z.number().int().min(0, 'executionLogId must be >= 0'),
    videoType: z.enum(['film_socle', 'film_gamme', 'short']),
    vertical: z.string().min(1, 'vertical is required'),
    templateId: z.string().nullish().default(null),
    composition: z.string().trim().min(1),
    compositionProps: z.record(z.string(), z.unknown()).nullish().default(null), // P8
    outputFormat: z.enum(['mp4', 'webm']).default('mp4'),
    resolution: z
      .object({
        width: z.number().int().positive(),
        height: z.number().int().positive(),
      })
      .default({ width: 1920, height: 1080 }),
    fps: z.number().int().min(1).max(60).default(30),
    durationSecs: z.number().positive().nullish().default(null),
  })
  .superRefine((r, ctx) => {
    // Studio demos are never defaults for a submitted Fafa request.
    const mandatory = new Map([
      [
        'NeChangePasTropVite',
        ['hook', 'symptom', 'pieceWrong', 'causes', 'advice', 'cta', 'disclaimer'],
      ],
      ['SymptomeTroisCauses', ['symptom', 'causes', 'cta', 'disclaimer']],
      [
        'PieceExpliquee',
        ['piece', 'pieceFunction', 'location', 'wearSigns', 'whenToChange', 'cta', 'disclaimer'],
      ],
    ]);
    for (const field of mandatory.get(r.composition) ?? []) {
      const value = r.compositionProps?.[field];
      if (
        ['causes', 'wearSigns'].includes(field)
          ? !Array.isArray(value) || !value.length
          : typeof value !== 'string' || !value.trim()
      )
        ctx.addIssue({ code: 'custom', message: 'Missing explicit content: ' + field });
    }
    const fail = (message: string) => ctx.addIssue({ code: 'custom', message });
    for (const k of [
      'briefId',
      'executionLogId',
      'videoType',
      'vertical',
      'templateId',
      'compositionId',
    ] as const) {
      if (
        r.compositionProps &&
        Object.hasOwn(r.compositionProps, k) &&
        r.compositionProps[k] !== (k === 'compositionId' ? r.composition : r[k])
      )
        fail('Conflicting ' + k);
    }
    if (r.composition !== 'SequencesCourtes' && r.templateId !== 'sequences-courtes') {
      if (r.compositionProps && Object.hasOwn(r.compositionProps, 'sequences'))
        fail('Unexpected sequences');
      return;
    }
    if (
      r.composition !== 'SequencesCourtes' ||
      r.templateId !== 'sequences-courtes' ||
      r.videoType !== 'short' ||
      r.fps !== 30 ||
      r.outputFormat !== 'mp4' ||
      r.resolution.width !== 1080 ||
      r.resolution.height !== 1920
    )
      fail('Invalid short profile');
    const parsed = shortProps.safeParse(r.compositionProps);
    if (!parsed.success) {
      for (const { message, path } of parsed.error.issues)
        ctx.addIssue({ code: 'custom', message, path: [...path] });
    } else if (
      r.durationSecs != null &&
      Math.round(r.durationSecs * 30) !== Math.round(parsed.data.sequences.at(-1)!.endSec * 30)
    )
      fail('Duration mismatch');
  });

export type RenderRequest = z.infer<typeof renderRequestSchema>;

// ── Response schema ──

export const renderResponseSchema = z.object({
  schemaVersion: z.literal('1.0.0'),
  status: z.enum(['success', 'failed']),
  outputPath: z.string().nullable(),
  durationMs: z.number().int().min(0),
  metadata: z
    .object({
      codec: z.string(),
      resolution: z.string(),
      fps: z.number(),
      fileSizeBytes: z.number(),
      remotionVersion: z.string(),
      ffmpegVersion: z.string(),
      compositionId: z.string(),
      durationSecs: z.number().nullable(),
      checksumSha256: z.string(),
    })
    .nullable(),
  errorMessage: z.string().nullable(),
  errorCode: z
    .enum([
      'INVALID_REQUEST',
      'COMPOSITION_NOT_FOUND',
      'RENDER_PROCESS_FAILED',
      'RENDER_TIMEOUT',
      'S3_UPLOAD_FAILED',
      'OUTPUT_EMPTY',
      'OUTPUT_INVALID',
    ])
    .nullable(),
});

export type RenderResponse = z.infer<typeof renderResponseSchema>;

// ── Error codes ──

export type RenderErrorCode = NonNullable<RenderResponse['errorCode']>;

// ── Health response ──

export interface HealthResponse {
  status: 'ok' | 'degraded' | 'error';
  schemaVersion: '1.0.0';
  ffmpegAvailable: boolean;
  chromiumAvailable: boolean;
  s3Connected: boolean;
  timestamp: string;
}
