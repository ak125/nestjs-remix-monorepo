import * as fs from 'fs';
import * as os from 'os';
import * as path from 'path';

import {
  buildFile,
  catalogueRows,
  main,
  readSuivi,
  type WorkFile,
} from '../../../../scripts/analytics/dossiers-seo';
import {
  anchorWindows,
  buildReport,
  type LensExport,
  type QueryRow,
} from '../../../../scripts/analytics/opportunity-lens.logic';

// Mesures et suivi SYNTHÉTIQUES ; les fiches sortent de la vraie lentille.
const SUIVI = `# Suivi
| page | statut |
|---|---|
| R0 | commune |

| famille | gamme | pg_id | mots-clés (Ads, suggestions) |
|---|---|---|---|
| Filtres | [filtre-a-huile](filtre-a-huile/00-existant.md) | 7 | Ads : 1 CSV (x) |
| Freinage | \`servo-frein\` | 74 | aucun fichier |
| Freinage | \`disque-de-frein\` | 82 | Ads : 2 CSV (x) |
| Direction | \`bras-de-suspension\` | 273 | Ads : 1 CSV reçu, pas encore versé dans RAW |
`;
const W = anchorWindows(['2026-03-31']);
const host = 'https://exemple.test/pieces/';
const row = (page: string, query: string, over = {}): QueryRow => ({
  page: host + page,
  query,
  device: 'mobile',
  window: 'current',
  impressions: 500,
  clicks: 5,
  position: 8,
  ...over,
});
const report = (rows: QueryRow[]) => {
  const input: LensExport = {
    version: 1,
    source: {
      id: 'essai',
      kind: 'synthetique',
      extracted_at: '2026-04-01T00:00:00Z',
    },
    scope: { country: 'fra', search_type: 'web', timezone: null },
    windows: { current: { ...W.current, days_present: 28 } },
    query_rows: rows,
    page_rows: [],
  };
  return buildReport([input]);
};
const HUILE = row('filtre-a-huile-7.html', 'filtre à huile');
const DISQUE = row('disque-de-frein-82.html', 'disque de frein', {
  impressions: 90000,
});
const suivi = readSuivi(SUIVI);
const build = (rows: QueryRow[], previous?: WorkFile) =>
  buildFile([report(rows)], suivi, previous);
const slugs = (f: WorkFile) =>
  f.dossiers.filter((d) => d.fiches.length).map((d) => d.slug);

describe('file de travail par gamme', () => {
  it('prend l’ordre du catalogue porté par le rapport, refuse deux catalogues', () => {
    const g = (rank: number, pg_id: number, slug: string, ads: object[]) =>
      ({ rank, pg_id, slug, family: 'Filtres', ads, cards: [] }) as never;
    const one = {
      dossiers: [
        g(1, 7, 'filtre-a-huile', [{}]),
        g(2, 424, 'filtre-d-habitacle', []),
      ],
    };
    expect(catalogueRows([one]).map((r) => [r.pg_id, r.ads])).toEqual([
      [7, 'versé'],
      [424, 'absent'],
    ]);
    expect(() => catalogueRows([{ dossiers: [] }])).toThrow(/suivi/);
    expect(() =>
      catalogueRows([one, { dossiers: one.dossiers.slice(1) }]),
    ).toThrow(/différent/);
  });

  it('garde visible, hors dossier, une intention sans page de gamme', () => {
    const r = report([HUILE]);
    r.decisions[0].intent_role = 'R6';
    const f = buildFile([r], suivi);
    expect(f.dossiers[0].fiches).toEqual([]);
    expect(f.hors_suivi[0].motif).toMatch(/intention R6/);
  });

  it('lit l’ordre, les identifiants et l’état Ads dans SUIVI.md', () => {
    expect(suivi.map((r) => [r.slug, r.pg_id, r.ads])).toEqual([
      ['filtre-a-huile', 7, 'versé'],
      ['servo-frein', 74, 'absent'],
      ['disque-de-frein', 82, 'versé'],
      ['bras-de-suspension', 273, 'reçu, non versé'],
    ]);
    expect(() => readSuivi('# vide')).toThrow(/sans gamme/);
  });

  it('garde l’ordre du catalogue même si le potentiel dit l’inverse', () => {
    const file = build([DISQUE, HUILE]);
    expect(slugs(file)).toEqual(['filtre-a-huile', 'disque-de-frein']);
    expect(file.prochain).toMatch(/^1\. filtre-a-huile \(7\)/);
    expect(file.dossiers[0]).toMatchObject({
      dossier: 'docs/gammes/filtre-a-huile/',
      manque: [],
    });
    expect(file.dossiers[0].fiches).toHaveLength(1);
    expect(file.dossiers[0].fiches[0].proprietaire).toMatch(/^\d\d$/);
  });

  it('une gamme sans Ads garde sa fiche, dit son manque et n’arrête pas la file', () => {
    const file = build([row('servo-frein-74.html', 'servo frein'), DISQUE]);
    expect(file.dossiers[1].fiches).toHaveLength(1);
    expect(file.dossiers[1].manque).toEqual(['fichier Ads absent']);
    expect(file.prochain).toMatch(/^3\. disque-de-frein/);
  });

  it('écarte la gamme inconnue et l’identifiant contraire, sans rien inventer', () => {
    const file = build([
      row('turbo-2234.html', 'turbo'),
      row('disque-de-frein-99.html', 'disque de frein'),
    ]);
    expect(slugs(file)).toEqual([]);
    expect(file.hors_suivi.map((h) => h.motif).sort()).toEqual([
      'gamme sans ligne au suivi',
      'pg_id observé 99, suivi 82',
    ]);
  });

  it('une motorisation ambiguë ne suspend que son attribution', () => {
    const clio = 'filtre-a-huile-7/renault-140/clio-iii-140004/1-5-dci-';
    const file = build([
      HUILE,
      row(clio + '19052.html', 'filtre à huile clio 3 1.5 dci'),
      row(clio + '19053.html', 'filtre à huile clio 3 1.5 dci'),
    ]);
    const [oil] = file.dossiers;
    expect(oil.fiches.length).toBeGreaterThan(1);
    const held = oil.fiches.filter((i) => i.attribution_suspendue);
    expect(held).toHaveLength(1);
    expect(held[0].requetes).toEqual(['filtre à huile clio 3 1.5 dci']);
  });
});

describe('reprise de la file', () => {
  it('deux passages identiques rendent la même file, l’état du département est gardé', () => {
    const first = build([HUILE, DISQUE]);
    expect(build([DISQUE, HUILE], first)).toEqual(first);
    first.dossiers[0].fiches[0].etat = 'reçue';
    const again = build([HUILE, DISQUE], first);
    expect(again.dossiers[0].fiches[0].etat).toBe('reçue');
    expect(again.prochain).toMatch(/^3\. disque-de-frein/);
  });

  it('une décision changée ne rouvre que sa fiche et garde la mesure initiale', () => {
    const first = build([HUILE, DISQUE]);
    for (const d of first.dossiers) for (const i of d.fiches) i.etat = 'reçue';
    const next = build([{ ...HUILE, position: 25 }, DISQUE], first);
    expect(next.dossiers[0].fiches[0]).toMatchObject({
      etat: 'à revoir',
      etat_precedent: 'reçue',
      mesure_initiale: first.dossiers[0].fiches[0].mesure_initiale,
    });
    expect(next.dossiers[2].fiches[0].etat).toBe('reçue');
  });

  it('garde une fiche disparue du rapport, et celles d’une gamme non relue', () => {
    const first = build([HUILE, DISQUE]);
    const next = build([{ ...HUILE, position: 1.2, clicks: 200 }], first);
    expect(next.dossiers[0].fiches[0].sans_mesure_recente).toBe(true);
    expect(next.dossiers[2]).toEqual(first.dossiers[2]);
  });

  it('refuse un rapport tronqué par la lentille', () => {
    expect(() =>
      buildFile([{ ...report([HUILE]), omitted: 12 }], suivi),
    ).toThrow(/gamme par gamme/);
  });

  it('par la commande : relance sans effet, dépôt refusé', () => {
    const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'file-seo-'));
    const at = (name: string) => path.join(dir, name);
    fs.writeFileSync(at('decisions.json'), JSON.stringify(report([HUILE])));
    fs.writeFileSync(at('SUIVI.md'), SUIVI);
    const argv = (file: string) => [
      ...['--decisions', at('decisions.json'), '--suivi', at('SUIVI.md')],
      ...['--file', file],
    ];
    expect(main(argv(at('file.json')))).toContain('file mise à jour');
    const written = fs.readFileSync(at('file.json'), 'utf8');
    expect(main(argv(at('file.json')))).toContain('aucun changement');
    expect(fs.readFileSync(at('file.json'), 'utf8')).toBe(written);
    expect(() => main(argv(path.join(__dirname, 'f.json')))).toThrow(/public/);
    fs.rmSync(dir, { recursive: true });
  });
});
