import { test } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { join } from 'node:path';
import { tmpdir } from 'node:os';
import { mkdtempSync, readFileSync, writeFileSync, renameSync, rmSync } from 'node:fs';
import { renderRequestSchema } from '../src/types/contract';
import { renderVideo } from '../src/lib/render-video';
import { resolveShort } from '../src/lib/short-media';

const dir = process.env.RENDER_TEST_OUT || mkdtempSync(join(tmpdir(), 'short-mp4-'));
const base = {
  briefId: 'synthetic',
  executionLogId: 1,
  vertical: 'test',
  videoType: 'short',
  templateId: 'sequences-courtes',
  composition: 'SequencesCourtes',
  resolution: { width: 1080, height: 1920 },
  fps: 30,
};
function ff(...args: string[]) {
  return execFileSync('ffmpeg', ['-v', 'error', '-threads', '2', '-y', ...args], {
    cwd: dir,
    timeout: 30000,
    maxBuffer: 32 * 1024 * 1024,
  });
}
function manifest(executionLogId: number) {
  const value = {
    briefId: base.briefId,
    executionLogId,
    scope: 'private-preview',
    assetRefs: ['fixe.png', 'mobile.mp4'].map((ref) => ({
      key: ref.split('.')[0],
      ref,
      source: 'synthetic FFmpeg',
      rights: 'verified',
      sha256: createHash('sha256')
        .update(readFileSync(join(dir, ref)))
        .digest('hex'),
    })),
  };
  writeFileSync(join(dir, 'manifest.json'), JSON.stringify(value));
}
function positions(file: string) {
  // Central 900x120 strip only. No titles, overlay or progress bar.
  const data = ff(
    '-i',
    file,
    '-vf',
    'crop=900:120:90:620,scale=450:60',
    '-pix_fmt',
    'rgb24',
    '-f',
    'rawvideo',
    '-',
  );
  const stride = 450 * 60 * 3;
  assert.equal(data.length, 150 * stride);
  return Array.from({ length: 150 }, (_, n) => {
    let sum = 0,
      count = 0,
      blue = 0;
    for (let i = 0; i < stride; i += 3) {
      const p = n * stride + i;
      if (data[p + 2] > 180 && data[p] < 70 && data[p + 1] < 70) blue++;
      if (data[p + 1] > 180 && data[p] < 70 && data[p + 2] < 70) {
        sum += 2 * ((i / 3) % 450) + 1;
        count++;
      }
    }
    assert.ok(n < 60 ? blue > 25000 : blue < 50, 'blue cut at ' + n);
    return count > 120 ? sum / count : null;
  });
}

test('real MP4: local frame zero, cut 59/60 and two jobs with the same filename', async () => {
  try {
    const still = { startSec: 0, endSec: 2, imageKey: 'fixe' };
    const moving = { startSec: 2, endSec: 5, videoKey: 'mobile' };
    for (const [name, plan] of [
      ['texte', { startSec: 0, endSec: 1, title: 'Essai' }],
      ['image', still],
    ] as const) {
      if (name === 'image')
        ff('-f', 'lavfi', '-i', 'color=blue:s=900x640', '-frames:v', '1', 'fixe.png');
      const req = renderRequestSchema.parse({ ...base, compositionProps: { sequences: [plan] } });
      if (name === 'image') {
        ff('-f', 'lavfi', '-i', 'color=black:s=900x640:r=30:d=3', '-c:v', 'libx264', 'mobile.mp4');
        manifest(1);
      }
      const out = await renderVideo(req, 120000, dir);
      renameSync(out.localPath, join(dir, name + '.mp4'));
    }
    for (const id of [1, 2]) {
      const x = id === 1 ? '40+8*(n-1)' : '752-8*(n-1)';
      ff(
        '-f',
        'lavfi',
        '-i',
        'color=black:s=900x640:r=30:d=3',
        '-f',
        'lavfi',
        '-i',
        'color=lime:s=48x48:r=30:d=3',
        '-filter_complex',
        'overlay=x=' + x + ':y=296',
        '-threads',
        '2',
        '-c:v',
        'libx264',
        'mobile.mp4',
      );
      manifest(id);
      const req = renderRequestSchema.parse({
        ...base,
        executionLogId: id,
        compositionProps: { sequences: [still, moving] },
      });
      assert.throws(() => resolveShort({ ...req, briefId: 'other' }, dir, dir));
      const out = await renderVideo(req, 120000, dir);
      const path = join(dir, 'cut-' + id + '.mp4');
      renameSync(out.localPath, path);
      const actual = positions(path);
      writeFileSync(path + '.json', JSON.stringify(actual));
      console.log(
        'cut',
        id,
        [59, 60, 105, 149].map((i) => actual[i]),
      );
      assert.ok(actual.slice(0, 60).every((x) => x === null));
      for (let i = 0; i < 90; i++) {
        const expected = id === 1 ? 64 + i * 8 : 776 - i * 8;
        assert.ok(Math.abs((actual[i + 60] ?? -100) - expected) < 4, 'marker at frame ' + (i + 60));
      }
      writeFileSync(join(dir, 'mobile.mp4'), 'truncated');
      assert.throws(() => resolveShort(req, dir, dir), /checksum/);
      manifest(id);
      assert.throws(() => resolveShort(req, dir, dir), /ffprobe/);
    }
  } finally {
    if (!process.env.RENDER_TEST_OUT) rmSync(dir, { recursive: true, force: true });
  }
});
