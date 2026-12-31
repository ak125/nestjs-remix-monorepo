/**
 * Rendu de `SequencesCourtes` : durée tirée des séquences, avertissement limité
 * à sa séquence, refus sans séquence.
 *
 * Usage : npx tsx --test test/sequences-courtes.render.test.ts
 * (Chrome headless de Remotion requis ; RENDER_TEST_OUT=<dossier> garde les PNG.)
 */
import { execFileSync } from 'node:child_process';
import { test, before } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, readFileSync } from 'fs';
import { tmpdir } from 'os';
import { join } from 'path';
import { bundle } from '@remotion/bundler';
import { renderStill, selectComposition } from '@remotion/renderer';
import {
  orderedSequences,
  sequenceAt,
  sequencesDurationInFrames,
  type SequenceCourte,
} from '../src/compositions/SequencesCourtes';
import { shortTextSize } from '../src/lib/short-layout';
import { shortProps } from '../src/types/short';

const OUT = process.env.RENDER_TEST_OUT || mkdtempSync(join(tmpdir(), 'sequences-courtes-'));

const PICTO =
  'data:image/svg+xml;utf8,' +
  encodeURIComponent(
    '<svg xmlns="http://www.w3.org/2000/svg" width="200" height="200"><circle cx="100" cy="100" r="80" fill="#F97316"/></svg>',
  );

const SEQUENCES: SequenceCourte[] = [
  { startSec: 2, endSec: 5, title: 'Étapes', items: ['Un', 'Deux', 'Trois'] },
  { startSec: 0, endSec: 2, items: ['Question ?'], imageUrl: PICTO },
];

let serveUrl: string;
const browserExecutable = process.env.CHROMIUM_PATH || undefined;

async function still(name: string, frame: number, inputProps: Record<string, unknown>) {
  const composition = await selectComposition({
    serveUrl,
    browserExecutable,
    id: 'SequencesCourtes',
    inputProps,
  });
  const output = join(OUT, `${name}-${frame}.png`);
  await renderStill({
    composition,
    serveUrl,
    browserExecutable,
    output,
    frame,
    inputProps,
  });
  return {
    png: readFileSync(output),
    durationInFrames: composition.durationInFrames,
  };
}

function grayBand(png: Buffer, y: number, height: number): Buffer {
  const filter = `crop=960:${height}:60:${y}`;
  return execFileSync(
    'ffmpeg',
    // prettier-ignore
    ['-nostdin', '-v', 'error', '-i', 'pipe:0', '-vf', filter, '-pix_fmt', 'gray', '-f', 'rawvideo', 'pipe:1'],
    { input: png, timeout: 15000 },
  );
}

before(async () => {
  // Même visuel que le montage privé : un fichier local de 900 x 640, calé en haut.
  const publicDir = mkdtempSync(join(tmpdir(), 'public-'));
  execFileSync(
    'ffmpeg',
    // prettier-ignore
    ['-v', 'error', '-f', 'lavfi', '-i', 'color=0x1D4ED8:s=900x640', '-frames:v', '1', join(publicDir, 'piece.png')],
    { timeout: 15000 },
  );
  serveUrl = await bundle({
    publicDir,
    entryPoint: join(__dirname, '..', 'src', 'compositions', 'index.tsx'),
  });
});

test('séquences : ordre, durée et séquence affichée', () => {
  assert.deepEqual(
    orderedSequences(SEQUENCES).map((s) => s.startSec),
    [0, 2],
  );
  assert.equal(orderedSequences([{ startSec: 3, endSec: 3 }]).length, 0);
  assert.equal(sequencesDurationInFrames(SEQUENCES, 30), 150);
  assert.equal(sequencesDurationInFrames(undefined, 30), 1);
  assert.equal(sequenceAt(SEQUENCES, 59, 30)?.startSec, 0);
  assert.equal(sequenceAt(SEQUENCES, 60, 30)?.startSec, 2);
  assert.equal(
    sequenceAt(
      [
        { startSec: 0, endSec: 1 },
        { startSec: 2, endSec: 3 },
      ],
      45,
      30,
    ),
    null,
  );
});

test('la durée rendue suit la dernière séquence ; un avertissement reste dans sa séquence', async () => {
  const withWarning = SEQUENCES.map((s) =>
    s.startSec === 2 ? { ...s, warning: 'Suivre la notice du véhicule.' } : s,
  );
  const base30 = await still('sans', 30, { sequences: SEQUENCES });
  assert.equal(base30.durationInFrames, 150);
  const warn30 = await still('avec', 30, { sequences: withWarning });
  assert.ok(base30.png.equals(warn30.png), 'séquence 0-2 s : pas d’avertissement');
  const base120 = await still('sans', 120, { sequences: SEQUENCES });
  const warn120 = await still('avec', 120, { sequences: withWarning });
  assert.ok(!base120.png.equals(warn120.png), 'séquence 2-5 s : avertissement affiché');
});

test('sans séquence, le rendu échoue au lieu d’afficher une valeur de démonstration', async () => {
  await assert.rejects(still('vide', 0, { sequences: [] }), /au moins une séquence/);
});

test('les commandes natives laissent les mentions lisibles à la pause', async () => {
  const { png } = await still('zones', 120, {
    sequences: [
      {
        startSec: 0,
        endSec: 5,
        title: 'Principe',
        warning: 'Écartement exagéré pour montrer le mouvement.',
      },
    ],
    disclaimer: 'Schéma de principe • Sans échelle • Étrier non représenté',
  });
  const region = (y: number, height: number) => grayBand(png, y, height);
  assert.ok(
    region(154, 184).some((x) => x > 190),
    'avertissement en haut',
  );
  assert.ok(
    region(1410, 126).some((x) => x > 190),
    'mention permanente',
  );
  assert.ok(!region(1536, 380).some((x) => x > 150), 'zone des commandes dégagée');
});

test('un sous-titre long se réduit sans passer sous la mention permanente', async () => {
  const long =
    'Avant de commander, comparez la forme, les dimensions et le témoin d’usure de vos anciennes plaquettes avec la fiche de la référence choisie pour votre véhicule.';
  const layout = { media: true, title: 'Avant de commander' };
  assert.equal(shortTextSize(['Comparez vos plaquettes.'], layout), 58);
  assert.ok(shortTextSize([long], layout)! < 58);
  assert.equal(shortTextSize([long, long], layout), null);
  const shot = {
    startSec: 0,
    endSec: 5,
    title: 'Avant de commander',
    items: [long],
  };
  assert.ok(shortProps.safeParse({ sequences: [{ ...shot, imageKey: 'piece' }] }).success);
  assert.ok(
    !shortProps.safeParse({
      sequences: [{ ...shot, items: [long, long], imageKey: 'piece' }],
    }).success,
  );
  // Sans mention permanente, sa bande doit rester vide : le texte s'arrête avant elle.
  const { png } = await still('long', 120, {
    sequences: [{ ...shot, imageFile: 'piece.png' }],
  });
  const band = grayBand(png, 1410, 126);
  assert.ok(!band.some((x) => x > 150), 'texte sous la mention permanente');
});

test('titre, alerte et mention : le plus long texte admis reste dans sa zone', async () => {
  const title = 'Avant de commander, comparez la forme et le témoin d’usure';
  const warning =
    'Écartement exagéré pour montrer le mouvement. L’étrier et le support ne sont pas représentés sur ce schéma.';
  const disclaimer =
    'Conseil informatif. Vérifiez la compatibilité avant achat. Fafa est un mécano IA.';
  const items = ['Comparez les contours et les dimensions avec la fiche de la référence.'];
  const shot = { startSec: 0, endSec: 5, title, warning, items };
  const parse = (change: object, mention = disclaimer) =>
    shortProps.safeParse({
      sequences: [{ ...shot, imageKey: 'piece', ...change }],
      disclaimer: mention,
    });
  assert.ok(parse({}).success, JSON.stringify(parse({}).error?.issues));
  const refused = (result: ReturnType<typeof parse>) =>
    result.error?.issues.map((issue) => issue.path.at(-1));
  const flood = 'EXEMPLE '.repeat(180);
  for (const long of [flood, 'X'.repeat(80)]) {
    assert.ok(refused(parse({ title: long }))?.includes('title'));
    assert.deepEqual(refused(parse({ warning: long })), ['warning']);
    assert.deepEqual(refused(parse({}, long)), ['disclaimer']);
  }
  assert.deepEqual(refused(parse({ warning: `${warning} ${warning}` })), ['warning']);
  assert.deepEqual(refused(parse({}, `${disclaimer} ${disclaimer}`)), ['disclaimer']);

  // Image fixe : les intervalles entre alerte, visuel, texte et mention restent vides.
  const { png } = await still('limites', 120, {
    sequences: [{ ...shot, imageFile: 'piece.png' }],
    disclaimer,
  });
  const lit = (y: number, height: number) => grayBand(png, y, height).some((x) => x > 100);
  assert.ok(lit(154, 180), 'alerte');
  assert.ok(!lit(346, 12), 'alerte sur le visuel');
  assert.ok(!lit(1402, 24), 'texte sur la mention');
  assert.ok(lit(1430, 106), 'mention');
  assert.ok(!lit(1540, 370), 'mention sous sa zone');
});

test('sans visuel, le bloc centré le plus haut reste entre alerte et mention', async () => {
  const phrase =
    'Comparez la forme, les dimensions et le témoin d’usure avec la fiche du véhicule.';
  const items = Array.from({ length: 12 }, () => phrase);
  while (shortTextSize(items, { media: false, title: 'Avant de commander' }) === null) items.pop();
  assert.ok(items.length >= 3);
  const { png } = await still('centre', 149, {
    sequences: [{ startSec: 0, endSec: 5, title: 'Avant de commander', items }],
  });
  assert.ok(!grayBand(png, 344, 90).some((x) => x > 100), 'trop haut');
  assert.ok(!grayBand(png, 1406, 130).some((x) => x > 60), 'trop bas');
});
