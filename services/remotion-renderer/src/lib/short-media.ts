import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { lstatSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { z } from 'zod';
import { assertFocus } from './short-focus';
import { shortProps } from '../types/short';
import type { RenderRequest } from '../types/contract';

const manifestSchema = z
  .object({
    briefId: z.string(),
    executionLogId: z.number().int(),
    scope: z.literal('private-preview'),
    assetRefs: z.array(
      z
        .object({
          key: z.string().regex(/^[a-zA-Z0-9_-]+$/),
          ref: z.string().regex(/^[a-zA-Z0-9_-]+\.(png|mp4)$/),
          sha256: z.string().regex(/^[a-f0-9]{64}$/),
          rights: z.literal('verified'),
          source: z.string().trim().min(1),
        })
        .strict(),
    ),
  })
  .strict();

function readLocal(dir: string, name: string) {
  const path = join(dir, name);
  const st = lstatSync(path);
  if (!st.isFile() || st.size > 128 * 1024 * 1024) throw Error('Invalid private asset');
  return readFileSync(path);
}

export function checkFrames(file: string, frames: number, image = false, output = false) {
  const args = ['-v', 'error', '-protocol_whitelist', 'file', '-f', image ? 'png_pipe' : 'mov'];
  const { streams } = JSON.parse(
    execFileSync('ffprobe', [...args, '-count_frames', '-show_streams', '-of', 'json', file], {
      timeout: 30000,
      encoding: 'utf8',
    }),
  );
  const v = streams[0];
  if (
    !v ||
    streams.length !== 1 ||
    Number(v.nb_read_frames) !== frames ||
    (output && (v.width !== 1080 || v.height !== 1920)) ||
    (image
      ? v.codec_name !== 'png'
      : v.codec_name !== 'h264' ||
        v.avg_frame_rate !== '30/1' ||
        v.r_frame_rate !== '30/1' ||
        Math.abs(Number(v.duration) * 30 - frames) > 0.01 ||
        !Number.isFinite(Number(v.duration)))
  ) {
    throw Error(
      'Invalid codec, cadence or duration: ' +
        JSON.stringify(
          streams.map(
            ({
              codec_name,
              width,
              height,
              nb_read_frames,
              r_frame_rate,
              avg_frame_rate,
              duration,
            }: Record<string, unknown>) => ({
              codec_name,
              width,
              height,
              nb_read_frames,
              r_frame_rate,
              avg_frame_rate,
              duration,
            }),
          ),
        ),
    );
  }
  execFileSync('ffmpeg', [...args, '-xerror', '-threads', '2', '-i', file, '-f', 'null', '-'], {
    timeout: 30000,
  });
  return { width: Number(v.width), height: Number(v.height) };
}

// The job directory comes from the local caller, never from HTTP or a brief.
// Only immutable, verified bytes are copied into the ephemeral public directory.
export function resolveShort(request: RenderRequest, publicDir: string, jobDir?: string) {
  const props = shortProps.parse(request.compositionProps);
  let manifest: z.infer<typeof manifestSchema> | undefined;
  const sequences = props.sequences.map(({ imageKey, videoKey, ...s }) => {
    const key = imageKey ?? videoKey;
    if (!key) return s;
    if (!jobDir || !lstatSync(jobDir).isDirectory()) throw Error('Private job required');
    manifest ??= manifestSchema.parse(JSON.parse(readLocal(jobDir, 'manifest.json').toString()));
    const matches = manifest.assetRefs.filter((a) => a.key === key);
    const a = matches[0];
    const ext = imageKey ? '.png' : '.mp4';
    if (
      manifest.briefId !== request.briefId ||
      manifest.executionLogId !== request.executionLogId ||
      matches.length !== 1 ||
      !a.ref.endsWith(ext)
    )
      throw Error('Wrong asset scope or type');
    const bytes = readLocal(jobDir, a.ref);
    if (createHash('sha256').update(bytes).digest('hex') !== a.sha256)
      throw Error('Asset checksum mismatch');
    const name = a.sha256 + ext;
    const file = join(publicDir, name);
    writeFileSync(file, bytes);
    const size = checkFrames(
      file,
      imageKey ? 1 : Math.round(s.endSec * 30) - Math.round(s.startSec * 30),
      !!imageKey,
    );
    if (s.focus) {
      assertFocus(size, s.focus);
      return { ...s, imageFile: name, imageSize: size };
    }
    return imageKey ? { ...s, imageFile: name } : { ...s, videoFile: name };
  });
  return { ...props, sequences };
}
