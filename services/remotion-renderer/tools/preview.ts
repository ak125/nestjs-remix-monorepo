// Private CLI only. No worker, HTTP route, storage client or publishing credentials.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import {
  lstatSync,
  existsSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  readdirSync,
  renameSync,
  rmSync,
  writeFileSync,
} from 'node:fs';
import { join, resolve } from 'node:path';
import { z } from 'zod';
import { checkFrames, resolveShort } from '../src/lib/short-media';
import { renderVideo } from '../src/lib/render-video';
import { renderRequestSchema } from '../src/types/contract';

const digest = (data: string | Buffer) => createHash('sha256').update(data).digest('hex');
const hashFile = (p: string) => digest(readFileSync(p));

export async function cached(
  dir: string,
  key: string,
  build: (tmp: string) => Promise<void>,
  validate: (p: string) => void,
) {
  const dest = join(dir, key);
  const lock = dest + '.lock';
  if (!/^[a-f0-9]{64}$/.test(key)) throw Error('Invalid cache key');
  const valid = () => {
    if (!lstatSync(dest).isDirectory() || !lstatSync(join(dest, 'checksums.json')).isFile())
      throw Error('Corrupt cache: directory or index');
    const manifest = z
      .record(z.string(), z.string().regex(/^[a-f0-9]{64}$/))
      .parse(JSON.parse(readFileSync(join(dest, 'checksums.json'), 'utf8')));
    const names = readdirSync(dest).filter((n) => n !== 'checksums.json');
    if (!names.length || names.length !== Object.keys(manifest).length)
      throw Error('Corrupt cache: inventory');
    for (const name of names) {
      const file = join(dest, name);
      if (
        !Object.hasOwn(manifest, name) ||
        !lstatSync(file).isFile() ||
        hashFile(file) !== manifest[name]
      )
        throw Error('Corrupt cache: ' + name);
    }
    validate(dest);
    return dest;
  };
  if (existsSync(dest)) return valid();
  mkdirSync(lock, { mode: 0o700 });
  try {
    if (existsSync(dest)) return valid();
    const staging = mkdtempSync(join(lock, 'stage-'));
    await build(staging);
    validate(staging);
    const sums = Object.fromEntries(
      readdirSync(staging).map((n) => [n, hashFile(join(staging, n))]),
    );
    writeFileSync(join(staging, 'checksums.json'), JSON.stringify(sums));
    renameSync(staging, dest);
    return dest;
  } finally {
    rmSync(lock, { recursive: true, force: true });
  }
}

export async function makeShot(dir: string, gap: number, blender: string, timeout = 720000) {
  z.number().min(0.35).max(1.15).parse(gap);
  const script = join(__dirname, 'disc-contact.py');
  const version = execFileSync(blender, ['--version'], {
    encoding: 'utf8',
    timeout: 5000,
  });
  if (!version.startsWith('Blender 4.5.18')) throw Error('Expected Blender 4.5.18 LTS');
  // Only inputs that can change pixels or the native scene belong to the shot key.
  const engine = [
    '--background',
    '--factory-startup',
    '--disable-autoexec',
    '-t',
    '3',
    '--python-exit-code',
    '1',
  ];
  const input = ['-nostdin', '-v', 'error', '-framerate', '30'];
  const output = ['-threads', '3', '-pix_fmt', 'yuv420p', '-c:v', 'libx264', '-crf', '15'];
  const key = digest(
    JSON.stringify([
      hashFile(script),
      gap,
      version,
      engine,
      input,
      output,
      execFileSync('ffmpeg', ['-version'], { encoding: 'utf8' }).split('\n')[0],
    ]),
  );
  return cached(
    dir,
    key,
    async (tmp) => {
      const frames = join(tmp, 'frames');
      mkdirSync(frames);
      execFileSync(
        blender,
        [...engine, '--python', script, '--', '--out', frames, '--gap', String(gap)],
        { timeout, killSignal: 'SIGKILL', stdio: 'inherit' },
      );
      renameSync(join(frames, 'contact.blend'), join(tmp, 'contact.blend'));
      execFileSync(
        'ffmpeg',
        [...input, '-i', join(frames, 'shot-%04d.png'), ...output, join(tmp, 'contact.mp4')],
        { timeout: 60000 },
      );
      for (const [f, name] of [
        ['0001', 'open'],
        ['0090', 'closed'],
      ])
        renameSync(join(frames, 'shot-' + f + '.png'), join(tmp, name + '.png'));
      rmSync(frames, { recursive: true, force: true });
      writeFileSync(
        join(tmp, 'parameters.json'),
        JSON.stringify({ gap, version, scriptSha256: hashFile(script) }),
      );
    },
    (p) => {
      for (const name of ['parameters.json', 'contact.blend', 'open.png', 'closed.png'])
        hashFile(join(p, name));
      checkFrames(join(p, 'contact.mp4'), 90);
    },
  );
}

export async function montage(dir: string) {
  if (!lstatSync(dir).isDirectory()) throw Error('Private job required');
  const input = (name: string) => {
    const p = join(dir, name);
    const stat = lstatSync(p);
    if (!stat.isFile() || stat.size > 4 * 1024 * 1024) throw Error('Invalid private input');
    return readFileSync(p);
  };
  const payload = input('render-payload.json');
  const req = renderRequestSchema.parse(JSON.parse(payload.toString('utf8')));
  if (req.composition !== 'SequencesCourtes') throw Error('Short preview only');
  const scratch = mkdtempSync(join(dir, '.verify-'));
  try {
    const payloadSha256 = digest(payload);
    const usesAssets =
      req.compositionProps?.sequences &&
      Array.isArray(req.compositionProps.sequences) &&
      req.compositionProps.sequences.some((s) => s.imageKey || s.videoKey);
    const provenance = () => (usesAssets ? digest(input('manifest.json')) : null);
    const assetManifestSha256 = provenance();
    const props = resolveShort(req, scratch, dir);
    const binding = {
      payloadSha256,
      assetManifestSha256,
      approval: 'SCENARIO_APPROVAL_UNBOUND',
      canPublish: false,
    };

    const src = join(__dirname, '..', 'src');
    const files = readdirSync(src, { recursive: true, withFileTypes: true })
      .filter((e) => e.isFile())
      .map((e) => join(e.parentPath, e.name))
      .sort();
    const key = digest(
      JSON.stringify([
        binding,
        props,
        files.map(hashFile),
        hashFile(join(__dirname, '../package-lock.json')),
      ]),
    );
    const frames = Math.round(props.sequences.at(-1)!.endSec * 30);
    return await cached(
      dir,
      key,
      async (tmp) => {
        const result = await renderVideo(req, 240000, dir);
        const file = join(tmp, 'preview.mp4');
        renameSync(result.localPath, file);
        writeFileSync(
          join(tmp, 'manifest.json'),
          JSON.stringify(
            {
              ...result,
              localPath: 'preview.mp4',
              key,
              ...binding,
              renderStatus: 'RENDER_CANDIDATE',
              voice: false,
              assetRefs: props.sequences,
            },
            null,
            2,
          ),
        );
      },
      (p) => {
        const meta = JSON.parse(readFileSync(join(p, 'manifest.json'), 'utf8'));
        const video = join(p, 'preview.mp4');
        if (
          meta.key !== key ||
          meta.renderStatus !== 'RENDER_CANDIDATE' ||
          meta.checksumSha256 !== hashFile(video) ||
          Object.entries(binding).some(([k, v]) => meta[k] !== v) ||
          digest(input('render-payload.json')) !== payloadSha256 ||
          provenance() !== assetManifestSha256 ||
          JSON.stringify(meta.assetRefs) !== JSON.stringify(props.sequences)
        )
          throw Error('Stale preview manifest');
        checkFrames(video, frames, false, true);
      },
    );
  } finally {
    rmSync(scratch, { recursive: true, force: true });
  }
}

if (require.main === module) {
  const dir = resolve(process.argv[2]);
  const mode = z.enum(['shot', 'montage']).parse(process.argv[3]);
  const task =
    mode === 'shot'
      ? makeShot(dir, Number(process.argv[4] ?? 1.05), process.env.BLENDER ?? 'blender')
      : montage(dir);
  task
    .then((result) => console.log('ARTIFACT', result))
    .catch((err) => {
      console.error(err);
      process.exitCode = 1;
    });
}
