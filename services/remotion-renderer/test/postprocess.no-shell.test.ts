/**
 * POST /postprocess : aucune donnée de la requête n'atteint un shell.
 *
 * Usage : npx tsx --test test/postprocess.no-shell.test.ts
 * Hermétique : aws, ffmpeg et ffprobe sont remplacés par un faux binaire placé
 * en tête du PATH, S3 par un serveur HTTP local. Les fichiers de travail vont
 * dans /tmp/postprocess (chemin fixe du service) et sont retirés par la route.
 */
import { test, before, after, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync } from 'child_process';
import { chmodSync, existsSync, mkdtempSync, readFileSync, rmSync, symlinkSync, writeFileSync } from 'fs';
import { createServer, type Server } from 'http';
import type { AddressInfo } from 'net';
import { tmpdir } from 'os';
import { join } from 'path';
import Fastify, { type FastifyInstance } from 'fastify';
import { normalizeAudio } from '../src/lib/ffmpeg-postprocess';
import { postprocessRoute } from '../src/routes/postprocess';

const DIR = mkdtempSync(join(tmpdir(), 'postprocess-no-shell-'));
const CALLS = join(DIR, 'calls.jsonl');
const MARKER = join(DIR, 'marker');

// Fin de la sortie d'une passe de mesure loudnorm (ffmpeg 6.1.1, sinus 440 Hz de 2 s),
// précédée d'une ligne de métadonnées à accolades ajoutée pour le test : seules les
// 12 dernières lignes doivent être lues.
const LOUDNORM_STDERR = [
  '    Metadata:',
  '      title           : {"input_i" : "-99.00"}',
  'frame=   50 fps=0.0 q=-0.0 Lsize=N/A time=00:00:01.96 bitrate=N/A speed=33.8x    ',
  '[Parsed_loudnorm_0 @ 0x5a0afed01740] ',
  '{',
  '\t"input_i" : "-21.76",',
  '\t"input_tp" : "-17.69",',
  '\t"input_lra" : "0.00",',
  '\t"input_thresh" : "-31.76",',
  '\t"output_i" : "-14.05",',
  '\t"output_tp" : "-9.93",',
  '\t"output_lra" : "0.00",',
  '\t"output_thresh" : "-24.05",',
  '\t"normalization_type" : "linear",',
  '\t"target_offset" : "0.05"',
  '}',
  '',
].join('\n');

const FAKE_BIN = [
  '#!' + process.execPath,
  "const fs = require('fs');",
  "const path = require('path');",
  'const bin = path.basename(process.argv[1]);',
  'const args = process.argv.slice(2);',
  "fs.appendFileSync(process.env.PP_TEST_CALLS, JSON.stringify({ bin, args }) + '\\n');",
  "if (bin === 'aws') fs.writeFileSync(args[3], 'media');",
  "else if (bin === 'ffprobe') process.stdout.write(JSON.stringify({ format: { duration: '12.5' } }));",
  "else if (args.includes('null')) process.stderr.write(process.env.PP_TEST_LOUDNORM);",
  "else fs.writeFileSync(args[args.length - 1], 'media');",
  '',
].join('\n');

interface Call {
  bin: string;
  args: string[];
}

function calls(): Call[] {
  if (!existsSync(CALLS)) return [];
  return readFileSync(CALLS, 'utf-8')
    .split('\n')
    .filter(Boolean)
    .map((line) => JSON.parse(line) as Call);
}

function body(overrides: Record<string, unknown> = {}): Record<string, unknown> {
  return {
    briefId: 'brief-test',
    executionLogId: 990001,
    inputS3Key: 's3://automecanik-renders/renders/brief-test/990001/1765500000000.mp4',
    variants: [{ name: '1080p_vertical', width: 1080, height: 1920, codec: 'h264' }],
    ...overrides,
  };
}

let app: FastifyInstance;
let s3: Server;
let endpoint: string;
const savedPath = process.env.PATH;

before(async () => {
  const fake = join(DIR, 'fake-bin.js');
  writeFileSync(fake, FAKE_BIN);
  chmodSync(fake, 0o755);
  for (const name of ['aws', 'ffmpeg', 'ffprobe']) symlinkSync(fake, join(DIR, name));

  // Faux S3 : accepte tout envoi.
  s3 = createServer((req, res) => {
    req.resume();
    req.on('end', () => res.writeHead(200, { ETag: '"test"' }).end());
  });
  await new Promise<void>((resolve) => s3.listen(0, '127.0.0.1', resolve));
  endpoint = 'http://127.0.0.1:' + (s3.address() as AddressInfo).port;

  process.env.PATH = DIR + ':' + savedPath;
  process.env.PP_TEST_CALLS = CALLS;
  process.env.PP_TEST_LOUDNORM = LOUDNORM_STDERR;
  process.env.PP_TEST_MARKER = MARKER;
  process.env.S3_ENDPOINT = endpoint;
  process.env.S3_ACCESS_KEY = 'test';
  process.env.S3_SECRET_KEY = 'test';

  app = Fastify();
  await app.register(postprocessRoute);
});

after(async () => {
  await app.close();
  await new Promise((resolve) => s3.close(resolve));
  process.env.PATH = savedPath;
  rmSync(DIR, { recursive: true, force: true });
});

beforeEach(() => {
  rmSync(CALLS, { force: true });
  rmSync(MARKER, { force: true });
});

// Charge sans effet hors du dossier du test : si un shell l'interprète, il crée MARKER.
const SUBSHELL = '$(touch $PP_TEST_MARKER)';

const REFUSED: Array<[string, Record<string, unknown>]> = [
  ['nom de variante avec $(…)', { variants: [{ name: SUBSHELL, width: 1280, height: 720 }] }],
  ['nom de variante avec un guillemet', { variants: [{ name: '720p"h264', width: 1280, height: 720 }] }],
  ['nom de variante avec ../', { variants: [{ name: '../720p_h264', width: 1280, height: 720 }] }],
  ['nom de variante en majuscules', { variants: [{ name: '720P_H264', width: 1280, height: 720 }] }],
  ['nom de variante de 41 caractères', { variants: [{ name: 'a'.repeat(41), width: 1280, height: 720 }] }],
  ['nom de variante vide', { variants: [{ name: '', width: 1280, height: 720 }] }],
  ['clé vidéo avec $(…)', { inputS3Key: 's3://automecanik-renders/renders/' + SUBSHELL + '.mp4' }],
  ['clé vidéo avec un guillemet', { inputS3Key: 's3://automecanik-renders/renders/a".mp4' }],
  ['clé vidéo avec ../', { inputS3Key: 's3://automecanik-renders/renders/../autre/a.mp4' }],
  ['clé vidéo sans s3://', { inputS3Key: 'renders/brief-test/990001/a.mp4' }],
  ['clé audio avec $(…)', { audioS3Key: 's3://automecanik-renders/audio/' + SUBSHELL + '.mp3' }],
  ['clé audio avec un guillemet', { audioS3Key: 's3://automecanik-renders/audio/a".mp3' }],
  ['clé audio avec ../', { audioS3Key: 's3://automecanik-renders/audio/../../a.mp3' }],
];

for (const [label, overrides] of REFUSED) {
  test('refus en 400, sans lancer de commande : ' + label, async () => {
    const res = await app.inject({ method: 'POST', url: '/postprocess', payload: body(overrides) });
    assert.equal(existsSync(MARKER), false, 'la charge a été interprétée par un shell');
    assert.equal(res.statusCode, 400, res.body);
    assert.equal(res.json().status, 'failed');
    assert.deepEqual(calls(), []);
  });
}

test('les noms de variantes actuels passent, chaque commande reçoit une liste d’arguments', async () => {
  // Noms envoyés par backend/src/modules/media-factory/services/postprocess.service.ts
  const names = ['1080p_vertical', '720p_vertical', '1080p_h264', '720p_h264', 'vertical_h264'];
  const audioS3Key = 's3://automecanik-renders/audio/brief-test/voix.mp3';
  const res = await app.inject({
    method: 'POST',
    url: '/postprocess',
    payload: body({
      audioS3Key,
      variants: names.map((name) => ({ name, width: 1280, height: 720, codec: 'h264' })),
    }),
  });
  assert.equal(res.statusCode, 200, res.body);
  const json = res.json();
  assert.deepEqual(
    json.variants.map((v: { name: string }) => v.name),
    names,
  );
  assert.equal(json.variants[0].durationSecs, 12.5);
  assert.equal(
    json.variants[0].s3Path,
    's3://automecanik-renders/renders/brief-test/990001/variants/1080p_vertical.mp4',
  );

  const seen = calls();
  assert.deepEqual(
    seen.filter((c) => c.bin === 'aws').map((c) => c.args),
    [
      ['s3', 'cp', body().inputS3Key, '/tmp/postprocess/input-990001.mp4', '--endpoint-url', endpoint],
      ['s3', 'cp', audioS3Key, '/tmp/postprocess/audio-990001.mp3', '--endpoint-url', endpoint],
    ],
  );
  assert.deepEqual(
    seen.filter((c) => c.bin === 'ffprobe').map((c) => c.args),
    names.map((name) => [
      '-v', 'quiet', '-print_format', 'json', '-show_format',
      '/tmp/postprocess/exec-990001-' + name + '.mp4',
    ]),
  );
  assert.equal(existsSync(MARKER), false);
});

test('la mesure du volume sonore donne le même résultat que l’ancienne commande shell', () => {
  const input = join(DIR, 'mesure.mp4');
  writeFileSync(input, 'media');

  // Référence : la commande d'avant ce changement (deuxième passage, « 2>&1 | tail -12 »).
  const reference = execFileSync(
    'sh',
    ['-c', 'ffmpeg -y -i "$1" -af loudnorm=I=-14:TP=-1.5:LRA=11:print_format=json -f null - 2>&1 | tail -12', 'sh', input],
    { encoding: 'utf-8' },
  );
  const m = JSON.parse(reference.match(/\{[\s\S]*?\}/)![0]);
  assert.equal(m.input_i, '-21.76');
  rmSync(CALLS, { force: true });

  const output = normalizeAudio(input, -14, 'exec-990002');
  assert.equal(output, '/tmp/postprocess/exec-990002-normalized.mp4');
  rmSync(output, { force: true });

  const pass2 = calls().filter((c) => c.bin === 'ffmpeg' && !c.args.includes('null'));
  assert.equal(pass2.length, 1);
  assert.equal(
    pass2[0].args[pass2[0].args.indexOf('-af') + 1],
    'loudnorm=I=-14:TP=-1.5:LRA=11:measured_I=' + m.input_i + ':measured_TP=' + m.input_tp +
      ':measured_LRA=' + m.input_lra + ':measured_thresh=' + m.input_thresh + ':linear=true',
  );
});
