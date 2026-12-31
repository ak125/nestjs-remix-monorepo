import { test } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdirSync, mkdtempSync, readFileSync, renameSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { renderRequestSchema } from '../src/types/contract';
import { resolveShort } from '../src/lib/short-media';
import { renderVideo } from '../src/lib/render-video';

// Le détail est un carré vert, excentré, sur une photo bleue : il se mesure sans lire le texte.
const focus = { x: 0.7, y: 0.4, width: 0.1, height: 0.15, zoom: 1.8 };
const plan = {
  startSec: 0,
  endSec: 5,
  title: 'Où regarder ?',
  items: ['Ici'],
  imageKey: 'piece',
};
const body = (change: object = {}, focusChange: object = {}) => ({
  briefId: 'synthetic',
  executionLogId: 1,
  vertical: 'test',
  videoType: 'short',
  templateId: 'sequences-courtes',
  composition: 'SequencesCourtes',
  resolution: { width: 1080, height: 1920 },
  fps: 30,
  compositionProps: {
    sequences: [{ ...plan, focus: { ...focus, ...focusChange }, ...change }],
  },
});
const ok = (value: object) => renderRequestSchema.safeParse(value).success;
const ff = (dir: string, ...args: string[]) =>
  execFileSync('ffmpeg', ['-v', 'error', '-threads', '2', '-y', ...args], {
    cwd: dir,
    timeout: 60000,
    maxBuffer: 256 * 1024 * 1024,
  });

function photo(dir: string, width: number, height: number) {
  const [x, y, w, h] = [
    focus.x * width,
    focus.y * height,
    focus.width * width,
    focus.height * height,
  ].map(Math.round);
  const draw = `drawbox=x=${x}:y=${y}:w=${w}:h=${h}:color=lime:t=fill`;
  ff(
    dir,
    '-f',
    'lavfi',
    '-i',
    `color=blue:s=${width}x${height}`,
    '-vf',
    draw,
    '-frames:v',
    '1',
    'piece.png',
  );
  const sha256 = createHash('sha256')
    .update(readFileSync(join(dir, 'piece.png')))
    .digest('hex');
  const assetRefs = [
    {
      key: 'piece',
      ref: 'piece.png',
      source: 'synthetic',
      rights: 'verified',
      sha256,
    },
  ];
  writeFileSync(
    join(dir, 'manifest.json'),
    JSON.stringify({
      briefId: 'synthetic',
      executionLogId: 1,
      scope: 'private-preview',
      assetRefs,
    }),
  );
}

/** Centre et largeur du carré vert, et présence de texte blanc sous l'image, par image décodée. */
function measure(dir: string, file: string) {
  const data = ff(
    dir,
    '-i',
    file,
    '-vf',
    'crop=1080:1060:0:350,scale=540:530:flags=neighbor',
    '-pix_fmt',
    'rgb24',
    '-f',
    'rawvideo',
    '-',
  );
  const stride = 540 * 530 * 3;
  return Array.from({ length: data.length / stride }, (_, n) => {
    let [count, sum, min, max, text, title] = [0, 0, 540, 0, 0, 0];
    for (let i = 0; i < stride; i += 3) {
      const [r, g, b] = data.subarray(n * stride + i, n * stride + i + 3);
      const x = (i / 3) % 540;
      const y = Math.floor(i / 3 / 540);
      if (y < 325 && g > 180 && r < 70 && b < 70) {
        count += 1;
        sum += x;
        min = Math.min(min, x);
        max = Math.max(max, x);
      }
      if (y > 335 && r > 200 && g > 200 && b > 200) text += 1;
      if (y > 335 && r > 200 && g > 80 && g < 150 && b < 70) title += 1;
    }
    return {
      x: count ? (sum / count) * 2 : null,
      width: (max - min + 1) * 2,
      text,
      title,
    };
  });
}

test('focus: le contrat refuse un détail hors image, sans image, ou sans temps de lecture', () => {
  assert.ok(ok(body()));
  for (const [change, focusChange] of [
    [{ imageKey: undefined }, {}],
    [{ imageKey: undefined, videoKey: 'clip' }, {}],
    [{ endSec: 4 }, {}],
    [{}, { x: 0.95 }],
    [{}, { width: 0 }],
    [{}, { zoom: 0.5 }],
    [{}, { zoom: 9 }],
    [{}, { label: 'inconnu' }],
  ])
    assert.equal(ok(body(change, focusChange)), false, JSON.stringify([change, focusChange]));
});

test('focus: la durée suit les lignes affichées et le dernier texte garde deux secondes pleines', () => {
  const lasts = (endSec: number, items: string[]) => ok(body({ endSec, items }));
  const two = ['Une première ligne', 'Une deuxième ligne'];
  assert.equal(lasts(4.5, ['Ici']), false); // le fondu mangeait la lecture : 50 images pleines
  assert.equal(lasts(146 / 30, ['Ici']), false);
  assert.ok(lasts(147 / 30, ['Ici']));
  assert.equal(lasts(4.5, two), false);
  assert.equal(lasts(218 / 30, two), false); // 6,5 s, accepté à tort, tombe ici aussi
  assert.ok(lasts(219 / 30, two));
  const wrapped = ['Le détail à regarder se trouve sur la tranche'];
  assert.equal(lasts(5.95, wrapped), false);
  assert.ok(lasts(6, wrapped));
});

test('focus: un zoom qui demanderait des pixels absents est refusé, le repère fixe reste possible', () => {
  const dir = mkdtempSync(join(tmpdir(), 'focus-'));
  try {
    photo(dir, 1000, 700);
    const resolve = (value: object) => resolveShort(renderRequestSchema.parse(value), dir, dir);
    assert.throws(() => resolve(body()), /too small for this zoom/);
    assert.ok(resolve(body({}, { zoom: 1 })));
    assert.throws(() => resolve(body({}, { zoom: 1, x: 0 })), /too close to the edge/);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});

test('focus: MP4 décodé au minimum admis, titre et dernier texte pleins pendant deux secondes', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'focus-min-'));
  try {
    photo(dir, 1800, 1280);
    const end = 219;
    const request = body({ endSec: end / 30, items: ['Un', 'Deux'] });
    const out = await renderVideo(renderRequestSchema.parse(request), 120000, dir);
    renameSync(out.localPath, join(dir, 'min.mp4'));
    const f = measure(dir, 'min.mp4');
    assert.equal(f.length, end);
    // Premier numéro d'image à partir duquel la quantité ne bouge plus : le fondu est fini.
    const full = (key: 'text' | 'title') => {
      let n = end - 1;
      while (n && Math.abs(f[n - 1][key] - f[end - 1][key]) <= f[end - 1][key] * 0.02) n -= 1;
      return n;
    };
    console.log('plein à partir de', { titre: full('title'), dernier: full('text') });
    assert.ok(f[end - 1].title > 100 && f[end - 1].text > 100);
    assert.ok(end - full('title') >= 60, 'titre');
    assert.ok(end - full('text') >= 60, 'dernier texte');
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});

test('focus: MP4 décodé, le détail se rapproche, s’arrête, puis le texte arrive', async () => {
  const dir = process.env.RENDER_TEST_OUT || mkdtempSync(join(tmpdir(), 'focus-mp4-'));
  mkdirSync(dir, { recursive: true });
  const check = (f: ReturnType<typeof measure>) => {
    assert.equal(f.length, 150);
    const at = (n: number) => f[n].x ?? -1;
    // Pièce entière et immobile, puis mouvement, puis arrêt.
    assert.ok(Math.abs(at(0) - at(29)) < 3, 'début immobile');
    assert.ok(Math.abs(f[149].width / f[0].width - focus.zoom) < 0.08, 'agrandissement');
    assert.ok(at(45) < at(29) - 20 && at(45) > at(60) + 20, 'milieu du mouvement');
    for (let n = 60; n < 150; n += 1) assert.ok(Math.abs(at(n) - at(60)) < 3, 'arrêt ' + n);
    // Ni titre ni texte avant l'arrêt et le repère.
    for (let n = 0; n < 75; n += 1) assert.ok(f[n].text < 20, 'texte trop tôt ' + n);
    for (let n = 0; n < 75; n += 1) assert.ok(f[n].title < 20, 'titre trop tôt ' + n);
    assert.ok(f[90].text > 100 && f[90].title > 100, 'titre et texte affichés');
  };
  try {
    photo(dir, 1800, 1280);
    const render = async (name: string, focusChange: object) => {
      const out = await renderVideo(renderRequestSchema.parse(body({}, focusChange)), 120000, dir);
      renameSync(out.localPath, join(dir, name));
      return measure(dir, name);
    };
    const moving = await render('focus.mp4', {});
    console.log(
      'repère',
      [0, 29, 45, 60, 149].map((n) => [n, moving[n].x, moving[n].width]),
    );
    check(moving);
    // Témoin volontairement figé : le même contrôle doit le refuser.
    const frozen = await render('focus-fige.mp4', { zoom: 1 });
    assert.throws(() => check(frozen), /agrandissement/);
    assert.ok(frozen.every((f) => Math.abs((f.x ?? -1) - (frozen[0].x ?? 0)) < 3));
  } finally {
    if (!process.env.RENDER_TEST_OUT) rmSync(dir, { recursive: true, force: true });
  }
});
