import * as fs from 'fs';
import * as path from 'path';

import {
  analyzeCycle,
  main,
  ownUrls,
  rates,
  type ProbePrompt,
  type ProbeRow,
} from '../../../../scripts/analytics/ai-probe-cycle';
import { parseCsv } from '../../../../scripts/analytics/local-files';

const PROBE = path.resolve(__dirname, '../../../../workspaces/ai-probe');
const SITE = 'https://www.automecanik.com';
const R1 = SITE + '/pieces/filtre-a-huile-7.html';

// Relevés SYNTHÉTIQUES, à l'en-tête des anciens cycles (12 colonnes).
const LEGACY = [
  'date,prompt,r_role,provider,brand_mentioned,url_cited,type_de_contenu_cite,concurrents_co_cites,sentiment,source_vue,gsc_present,notes',
  '2026-01-05,Q1,R3,chatgpt,O,,,"Oscaro, Autodoc",neutre,,,',
  '2026-01-05,Q2,R2,chatgpt,O,' + R1 + ',R2,,,,,',
  '2026-01-05,Q3,R5,chatgpt,N,,,,,,,',
  '2026-01-05,Q4,R5,chatgpt,,,,,,,,moteur indisponible',
  '2026-01-05,Q1,R3,perplexity,,,,,,,,',
].join('\n');
const row = (over: ProbeRow): ProbeRow => ({
  prompt: 'Q1',
  provider: 'chatgpt',
  r_role: 'R3',
  brand_mentioned: 'N',
  url_cited: '',
  ...over,
});
const prompt = (over: Partial<ProbePrompt>): ProbePrompt => ({
  prompt: 'Q1',
  intent: 'advice',
  r_role: 'R3',
  target_url: null,
  ...over,
});

describe('sonde IA : taux et dénominateurs', () => {
  it('sort la réponse manquante du dénominateur et la compte comme manquante', () => {
    const { par_moteur } = analyzeCycle(parseCsv(LEGACY), []);
    expect(par_moteur.chatgpt).toEqual({
      attendues: 4,
      valides: 3,
      manquantes: 1,
      mentions: 2,
      mentions_sans_lien: 1,
      citations: 1,
      taux_mention: 66.7,
      taux_citation: 33.3,
    });
    expect(par_moteur.perplexity).toMatchObject({
      valides: 0,
      manquantes: 1,
      taux_mention: null,
    });
  });

  it('une réponse déclarée inexploitable n’est pas un « non »', () => {
    expect(rates([row({ reponse_exploitable: 'N' })])).toMatchObject({
      valides: 0,
      taux_mention: null,
    });
  });

  it('ne compte comme citation qu’une URL exacte du site', () => {
    expect(ownUrls('automecanik.com')).toEqual([]);
    expect(ownUrls('https://automecanik.com.exemple.test/a')).toEqual([]);
    expect(ownUrls(R1 + ' ; https://exemple.test/b')).toEqual([R1]);
  });

  it('écarte la copie, exclut et nomme la contradiction', () => {
    const copy = analyzeCycle([row({}), row({})], []);
    expect(copy).toMatchObject({
      doublons: 1,
      par_moteur: { chatgpt: { valides: 1 } },
    });
    const clash = analyzeCycle([row({}), row({ brand_mentioned: 'O' })], []);
    expect(clash.contradictions_exclues).toEqual(['chatgpt : Q1']);
    expect(clash.par_moteur).toEqual({});
  });

  it('compare à panel constant, ancien cycle sans langue compris', () => {
    const old = [row({}), row({ prompt: 'Q2', brand_mentioned: 'O' })];
    const now = [
      row({ brand_mentioned: 'O', langue: 'fr', marche: 'FR' }),
      row({ prompt: 'Q3', brand_mentioned: 'O', langue: 'fr', marche: 'FR' }),
    ];
    expect(analyzeCycle(now, [], old).panel_constant).toMatchObject({
      paires: 1,
      avant: { chatgpt: { taux_mention: 0 } },
      apres: { chatgpt: { taux_mention: 100 } },
    });
  });
});

describe('sonde IA : cibles, visites et ventes', () => {
  it('signale l’ancienne cible R5 et la cible absente, sans perdre l’observation', () => {
    const old = SITE + '/symptomes-auto/turbo-hs/1-5-dci';
    const cycle = [row({ r_role: 'R5', brand_mentioned: 'O', url_cited: old })];
    const before = JSON.stringify(cycle);
    const report = analyzeCycle(cycle, [
      prompt({ r_role: 'R5', target_url: old }),
      prompt({ prompt: 'Q2' }),
      prompt({ prompt: 'Q3', r_role: 'R1', target_url: R1 }),
    ]);
    expect(report.cibles.map((c) => c.exclue)).toEqual([true, true, false]);
    expect(report.cibles[0]).toMatchObject({
      motif: 'rôle R5 sans page de destination',
      target_url: old,
    });
    expect(report.citations).toHaveLength(1);
    expect(JSON.stringify(cycle)).toBe(before);
  });

  it('isole les visites référées par une IA, sans les confondre avec des ventes', () => {
    const report = analyzeCycle([], [], undefined, [
      { source: 'chatgpt.com', sessions: '3' },
      { source: 'google', sessions: '900' },
      { source: '(not set)', sessions: '8' },
      { source: 'perplexity.ai', sessions: '' },
    ]);
    expect(report.visites_referees).toEqual({ chatgpt: 3 });
    expect(report.ventes).toMatch(/non attribuées/);
    expect(analyzeCycle([], []).visites_referees).toBe('indisponible');
  });
});

describe('sonde IA : fichiers du dépôt', () => {
  it('le modèle vierge reste lisible et ne produit aucun taux', () => {
    const report = JSON.parse(
      main(['--cycle', path.join(PROBE, 'template.csv')]),
    );
    for (const r of Object.values<{ valides: number; taux_mention: null }>(
      report.par_moteur,
    )) {
      expect(r).toMatchObject({ valides: 0, taux_mention: null });
    }
    expect(report.cibles).toHaveLength(20);
    expect(report.cibles.every((c: { exclue: boolean }) => c.exclue)).toBe(
      true,
    );
  });

  it('le modèle garde les 12 colonnes d’origine en tête', () => {
    const header = fs
      .readFileSync(path.join(PROBE, 'template.csv'), 'utf8')
      .split('\n')[0];
    expect(header.startsWith(LEGACY.split('\n')[0])).toBe(true);
    expect(header).toContain(
      'langue,marche,reponse_exploitable,qualite_factuelle',
    );
  });

  it('refuse une cible réseau', () => {
    expect(() => main(['--cycle', 'https://exemple.test/c.csv'])).toThrow(
      /réseau/,
    );
  });
});
