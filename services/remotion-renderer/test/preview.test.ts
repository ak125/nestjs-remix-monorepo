import { execFileSync } from 'node:child_process';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  symlinkSync,
  mkdtempSync,
  writeFileSync,
  readFileSync,
  rmSync,
  readdirSync,
} from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { cached, makeShot } from '../tools/preview';
import { renderRequestSchema } from '../src/types/contract';
import { renderVideo } from '../src/lib/render-video';

test('exclusive generation, independent identities, previous version survives failed validation', async () => {
  const d = mkdtempSync(join(tmpdir(), 'jobs-'));
  const job = (id: string) => join(d, id.repeat(64), 'file');
  let builds = 0;
  const run = (id: string, value: string) =>
    cached(
      d,
      id.repeat(64),
      async (tmp) => {
        builds++;
        await new Promise((ok) => setTimeout(ok, 15));
        writeFileSync(join(tmp, 'file'), value);
      },
      (p) => {
        assert.notEqual(readFileSync(join(p, 'file'), 'utf8'), 'bad');
      },
    );
  try {
    const both = await Promise.allSettled([run('a', '402'), run('a', 'duplicate')]);
    assert.deepEqual(
      both.map((x) => x.status),
      ['fulfilled', 'rejected'],
    );
    assert.equal((both[1] as PromiseRejectedResult).reason.code, 'EEXIST');
    await run('a', 'ignored');
    assert.equal(builds, 1);
    await assert.rejects(run('b', 'bad'));
    assert.deepEqual(readdirSync(d), ['a'.repeat(64)]);
    await run('c', '1145');
    assert.equal(readFileSync(job('a'), 'utf8'), '402');
    assert.equal(readFileSync(job('c'), 'utf8'), '1145');
    writeFileSync(job('c'), 'changed');
    await assert.rejects(run('c', '1145'), /Corrupt cache/);
    await assert.rejects(makeShot(d, 1, join(d, 'missing')), /ENOENT/);
    if (process.env.BLENDER) {
      await assert.rejects(makeShot(d, 0.5, process.env.BLENDER, 1), /ETIMEDOUT/);
      assert.equal(readdirSync(d).length, 2);
    }
  } finally {
    rmSync(d, { recursive: true, force: true });
  }
});
test('historical explicit composition works, no fallback for incomplete or unknown inputs', async () => {
  const r = {
    briefId: 'historical',
    executionLogId: 12,
    videoType: 'short',
    vertical: 'test',
    resolution: { width: 320, height: 180 },
  };
  for (const composition of ['PieceExpliquee', 'NeChangePasTropVite', 'SymptomeTroisCauses'])
    assert.ok(!renderRequestSchema.safeParse({ ...r, composition }).success);
  const req = renderRequestSchema.parse({ ...r, composition: 'TestCard' });
  const result = await renderVideo(req, 90000);
  try {
    assert.equal(result.compositionId, 'TestCard');
    const [video] = JSON.parse(
      execFileSync(
        'ffprobe',
        [
          '-v',
          'error',
          '-select_streams',
          'v:0',
          '-count_frames',
          '-show_streams',
          '-of',
          'json',
          result.localPath,
        ],
        { encoding: 'utf8' },
      ),
    ).streams;
    assert.equal(Number(video.nb_read_frames), 150);
    assert.equal(Number(video.duration), 5);
  } finally {
    rmSync(result.localPath);
  }
  await assert.rejects(renderVideo({ ...req, composition: 'NotRegistered' }, 30000), {
    code: 'COMPOSITION_NOT_FOUND',
  });
});

test('rejects missing cache files, links and undeclared files even when the video survives', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'inventory-'));
  const run = () =>
    cached(
      dir,
      'e'.repeat(64),
      async (p) => {
        writeFileSync(join(p, 'video'), 'pixels');
        writeFileSync(join(p, 'manifest.json'), '{}');
      },
      (p) => {
        readFileSync(join(p, 'video'));
      },
    );
  try {
    const dest = await run();
    const meta = join(dest, 'manifest.json');
    rmSync(meta);
    await assert.rejects(run(), /Corrupt cache/);
    const source = join(dir, 'outside');
    writeFileSync(source, '{}');
    symlinkSync(source, meta);
    await assert.rejects(run(), /Corrupt cache/);
    rmSync(meta);
    writeFileSync(meta, '{}');
    assert.equal(await run(), dest);
    writeFileSync(join(dest, 'extra'), '');
    await assert.rejects(run(), /Corrupt cache/);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});
