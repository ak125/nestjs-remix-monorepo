import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { tmpdir } from 'node:os';
import { resolveShort } from '../src/lib/short-media';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { renderRequestSchema } from '../src/types/contract';

const first = { startSec: 0, endSec: 2, title: 'Question' };
const second = { startSec: 2, endSec: 5, videoKey: 'mobile', warning: 'Essai' };
const request = {
  briefId: 'test',
  executionLogId: 10,
  videoType: 'short',
  vertical: 'test',
  composition: 'SequencesCourtes',
  templateId: 'sequences-courtes',
  resolution: { width: 1080, height: 1920 },
  fps: 30,
  compositionProps: { sequences: [first, second] },
};
test('strict short contract: no demo, contradictory media, identity or timing', () => {
  const parse = (change: object) =>
    renderRequestSchema.safeParse({ ...request, ...change }).success;
  assert.ok(parse({}));
  for (const change of [
    { composition: undefined },
    { composition: 'TestCard' },
    { videoType: 'film_socle' },
    { resolution: undefined },
    { fps: 24 },
    { durationSecs: 6 },
    { templateId: null },
    { compositionProps: null },
    { compositionProps: { ...request.compositionProps, briefId: 'other' } },
    { compositionProps: { ...request.compositionProps, executionLogId: 42 } },
  ])
    assert.equal(parse(change), false);
  for (const patch of [
    { startSec: 1 },
    { startSec: 2.1 },
    { endSec: 2.001 },
    { imageKey: 'both' },
    { videoKey: '../bad' },
    { videoKey: 'https://bad' },
    { imageUrl: 'https://bad' },
    { videoKey: undefined },
  ])
    assert.equal(
      parse({ compositionProps: { sequences: [first, { ...second, ...patch }] } }),
      false,
    );
});

test('non-breaking spaces count as part of their group in the four text zones', () => {
  const base = { title: 'Question', items: ['Texte'], warning: 'Essai', disclaimer: 'Mention' };
  const parse = (change: Partial<typeof base>) => {
    const { disclaimer, ...plan } = { ...base, ...change };
    return renderRequestSchema.safeParse({
      ...request,
      compositionProps: {
        sequences: [{ startSec: 0, endSec: 5, imageKey: 'piece', ...plan }],
        disclaimer,
      },
    });
  };
  for (const space of [' ', '\u00a0', '\u202f']) {
    const long = Array(6).fill('EXEMPLE').join(space);
    const short = `Quel témoin d’usure${space}?`;
    for (const field of ['title', 'items', 'warning', 'disclaimer'] as const) {
      const value = (text: string) => ({ [field]: field === 'items' ? [text] : text });
      const result = parse(value(long));
      assert.equal(result.success, space === ' ', `${field} U+${space.charCodeAt(0).toString(16)}`);
      if (!result.success)
        assert.deepEqual(
          result.error.issues.map((i) => i.path.at(-1)),
          [field],
        );
      assert.ok(parse(value(short)).success, `${field}, groupe court`);
    }
  }
  // Ces titres tiennent sur deux lignes dans le navigateur : une valeur garde son unité.
  for (const space of [' ', '\u00a0', '\u202f'])
    for (const title of [
      `Les disques ventilés arrière de 280${space}mm sont-ils adaptés à ma voiture ?`,
      `Les disques ventilés arrière de 280${space}mm sont-ils adaptés à ma voiture\u202f?`,
    ])
      assert.ok(parse({ title }).success, title);
  for (const title of [
    'Comparez les contours et les dimensions avec la fiche de la référence.',
    'Quels sont les témoins d’usure semi-métalliques et le diamètre du disque.',
  ])
    assert.ok(parse({ title }).success, title);
  // Une lettre accentuée décomposée compte comme la lettre composée.
  assert.ok(parse({ title: 'Étrier arrière déposé, repère à vérifier'.normalize('NFD') }).success);
});

test('private manifests require scoped, unique, local and licensed media', () => {
  const dir = mkdtempSync(join(tmpdir(), 'private-manifest-'));
  const r = renderRequestSchema.parse(request);
  const asset = {
    key: 'mobile',
    ref: 'mobile.mp4',
    rights: 'verified',
    source: 'fixture',
    sha256: '0'.repeat(64),
  };
  const base = {
    briefId: r.briefId,
    executionLogId: r.executionLogId,
    scope: 'private-preview',
    assetRefs: [asset],
  };
  try {
    assert.throws(() => resolveShort(r, dir), /Private job required/);
    for (const change of [
      { executionLogId: 0 },
      { scope: 'release' },
      { assetRefs: [] },
      { assetRefs: [asset, asset] },
      ...[
        { ref: '../mobile.mp4' },
        { ref: 'https://example.invalid/x.mp4' },
        { ref: 'mobile.png' },
        { rights: 'pending' },
        { source: '' },
        { sha256: 'missing' },
      ].map((patch) => ({ assetRefs: [{ ...asset, ...patch }] })),
    ]) {
      writeFileSync(join(dir, 'manifest.json'), JSON.stringify({ ...base, ...change }));
      assert.throws(
        () => resolveShort(r, dir, dir),
        (error: unknown) =>
          error instanceof Error &&
          (error.name === 'ZodError' || error.message === 'Wrong asset scope or type'),
      );
    }
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});
