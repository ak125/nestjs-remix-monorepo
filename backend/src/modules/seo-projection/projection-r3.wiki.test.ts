import { createHash } from 'node:crypto';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { verifyR3Wiki } from './projection-r3.wiki';
import { SeoProjectionGateService } from './seo-projection-gate.service';
import type { SeoProjectionExport } from './seo-projection.types';

const role = 'R3_CONSEILS';
const cid = 'sha256:' + '1'.repeat(64);
const entry = { content_md: 'Conseil relu', source_ids: ['oem:preuve'] };
const source = {
  slug: 'preuve',
  status: 'active',
  archived_at: 'automecanik-raw/sources/a.md',
  raw_ref: { repo: 'automecanik-raw', expected_sha256: cid },
};
const doc = {
  id: 'gamme:filtre',
  slug: 'filtre',
  entity_type: 'gamme',
  review_status: 'approved',
  exportable: { seo: true },
  source_refs: [{ kind: 'raw', path: 'sources/a.md', cid }],
  entity_data: { editorial: { function: entry } },
};
describe('Provenance WIKI R3 avant projection', () => {
  let root: string, exportsRoot: string, exp: SeoProjectionExport;
  const put = (path: string, data: unknown) =>
    writeFileSync(join(root, path), JSON.stringify(data));
  function fiche(meta: typeof doc) {
    const md = '---\n' + JSON.stringify(meta) + '\n---\n';
    writeFileSync(join(root, exp.wiki_path), md);
    exp.content_hash =
      'sha256:' + createHash('sha256').update(md).digest('hex');
    put('exports/seo/gamme/filtre.json', exp);
  }
  beforeEach(() => {
    root = mkdtempSync(join(tmpdir(), 'r3-proof-'));
    exportsRoot = join(root, 'exports/seo');
    for (const d of ['wiki/gamme', 'exports/seo/gamme', '_meta'])
      mkdirSync(join(root, d), { recursive: true });
    exp = {
      entity_id: doc.id,
      entity_type: 'gamme',
      source_wiki_commit: 'a'.repeat(40),
      schema_version: '2.0.0',
      projection_contract_version: '1.0.0',
      wiki_path: 'wiki/gamme/filtre.md',
      content_hash: '',
      generated_at: '2026-12-15',
      facts: [],
      sources: [],
      roles_allowed: [role, 'R4_REFERENCE'],
      consumers_allowed: ['seo'],
      blocks: [
        {
          ...entry,
          role,
          section: 'function',
          truth_level: 'editorial',
          usefulness_target: 'function',
        },
      ],
    };
    fiche(doc);
    put('_meta/source-catalog.yaml', { sources: [source] });
  });
  afterEach(() => rmSync(root, { recursive: true, force: true }));
  it('exige la preuve en mono-rôle R3 et en lot, sans bloquer R4 isolé', async () => {
    const gate = new SeoProjectionGateService();
    expect(gate.evaluate(exp).ok).toBe(false);
    expect(gate.evaluate(exp, role).ok).toBe(false);
    expect(gate.evaluate(exp, 'R4_REFERENCE').ok).toBe(true);
    const proof = await verifyR3Wiki(exp, exportsRoot);
    expect(proof).toEqual([]);
    expect(gate.evaluate(exp, role, proof).ok).toBe(true);
  });
  it.each(
    [
      [],
      [source, source],
      [{ ...source, status: 'inactive' }],
      [
        {
          ...source,
          raw_ref: {
            ...source.raw_ref,
            expected_sha256: 'sha256:' + '0'.repeat(64),
          },
        },
      ],
    ].map((sources) => ({ sources })),
  )(
    'refuse catalogue absent, ambigu, inactif ou CID différent %#',
    async (catalog) => {
      put('_meta/source-catalog.yaml', catalog);
      expect(await verifyR3Wiki(exp, exportsRoot)).toEqual(['WIKI_SOURCE']);
    },
  );
  it.each([
    { review_status: 'draft' },
    { exportable: { seo: false } },
    { id: 'gamme:autre' },
  ])('refuse une fiche hors contrat %#', async (patch) => {
    fiche({ ...doc, ...patch });
    expect(await verifyR3Wiki(exp, exportsRoot)).toEqual(['WIKI_APPROVAL']);
  });
  it('ne fait pas confiance au JSON même à son emplacement canonique', async () => {
    exp.blocks[0].content_md = 'substitution';
    put('exports/seo/gamme/filtre.json', exp);
    expect(await verifyR3Wiki(exp, exportsRoot)).toEqual(['WIKI_BLOCK']);
  });
  it('bloque en absence de montage', async () => {
    expect(await verifyR3Wiki(exp, join(root, 'absent/exports/seo'))).toEqual([
      'WIKI_UNAVAILABLE',
    ]);
  });
});
