import * as fs from 'fs';
import * as os from 'os';
import * as path from 'path';

import {
  analyzeCycle,
  main,
  ownUrls,
  rates,
  type ProbeRow,
} from '../../../../scripts/analytics/ai-probe-cycle';
import type { ProbePrompt } from '../../../../scripts/analytics/ai-probe-registry';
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
  r_role: 'R3',
  target_url: null,
  refus: [],
  ...over,
});

describe('sonde IA : taux et dénominateurs', () => {
  it('sort la réponse manquante du dénominateur et la compte comme manquante', () => {
    const { par_moteur } = analyzeCycle(parseCsv(LEGACY), []);
    expect(par_moteur.chatgpt).toEqual({
      couples: 4,
      attendues: 4,
      valides: 3,
      manquantes: 1,
      conflictuelles: 0,
      mentions: 2,
      mentions_sans_lien: 1,
      citations: 1,
      concurrents_cites: 1,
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
    expect(clash.par_moteur.chatgpt).toMatchObject({
      attendues: 1,
      valides: 0,
      manquantes: 0,
      conflictuelles: 1,
      taux_mention: null,
    });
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

describe('sonde IA : trois essais par question et par moteur', () => {
  const trial = (essai: string, over: ProbeRow = {}): ProbeRow =>
    row({ essai, essais_prevus: '3', date: '2027-01-04', ...over });
  const cited = { brand_mentioned: 'O', url_cited: R1 };

  it('dit « 1 citation sur 2 réponses valides, 1 manquante »', () => {
    const noAnswer = { brand_mentioned: '', reponse_exploitable: 'N' };
    const { par_couple } = analyzeCycle(
      [trial('1', cited), trial('2'), trial('3', noAnswer)],
      [],
    );
    expect(par_couple).toHaveLength(1);
    expect(par_couple[0]).toMatchObject({
      attendues: 3,
      valides: 2,
      manquantes: 1,
      taux_citation: 50,
      essais_divergents: true,
      lecture: '1 citation sur 2 réponses valides, 1 manquante',
    });
  });

  it('compte comme manquant un essai prévu dont la ligne n’existe pas', () => {
    expect(analyzeCycle([trial('1')], []).par_couple[0]).toMatchObject({
      attendues: 3,
      valides: 1,
      manquantes: 2,
      essais_divergents: null,
    });
  });

  it('garde trois essais identiques, ignore la copie d’un même essai', () => {
    const report = analyzeCycle(
      [trial('1'), trial('2'), trial('3'), trial('2')],
      [],
    );
    expect(report.doublons).toBe(1);
    expect(report.par_couple[0]).toMatchObject({
      valides: 3,
      essais_divergents: false,
    });
  });

  it('isole le seul essai contradictoire et garde les autres', () => {
    const report = analyzeCycle(
      [trial('1', cited), trial('2'), trial('2', cited), trial('3')],
      [],
    );
    expect(report.contradictions_exclues).toEqual(['chatgpt : Q1 (essai 2)']);
    expect(report.par_couple[0]).toMatchObject({
      attendues: 3,
      valides: 2,
      manquantes: 0,
      conflictuelles: 1,
    });
  });

  it('donne le même poids à une question répétée et à une question simple', () => {
    const rows = [
      trial('1', cited),
      trial('2', cited),
      trial('3', cited),
      row({ prompt: 'Q2', essai: '1' }),
    ];
    // 3 citations sur 4 réponses, mais une question citée sur deux.
    expect(analyzeCycle(rows, []).par_moteur.chatgpt).toMatchObject({
      couples: 2,
      citations: 3,
      valides: 4,
      taux_citation: 50,
    });
  });

  it('ne compare pas un cycle à trois essais avec un cycle à un essai', () => {
    const now = [trial('1'), trial('2'), trial('3')];
    expect(analyzeCycle(now, [], [row({})]).panel_constant).toMatchObject({
      paires: 0,
      paires_ecartees: [{ prompt: 'Q1', provider: 'chatgpt' }],
    });
    expect(analyzeCycle(now, [], now).panel_constant).toMatchObject({
      paires: 1,
      paires_ecartees: [],
    });
  });

  it('sépare les modes de recherche et tient Google IA à part', () => {
    const report = analyzeCycle(
      [
        trial('1', { mode_recherche: 'web' }),
        trial('1', { mode_recherche: 'sans' }),
        trial('1', { provider: 'google-ia', ...cited }),
      ],
      [],
    );
    expect(report.par_couple).toHaveLength(3);
    expect(report.assistants_hors_google_ia).toMatchObject({
      couples: 2,
      citations: 0,
    });
  });

  it('refuse un numéro d’essai hors de 1 à 3 et deux cycles mélangés', () => {
    expect(() => analyzeCycle([trial('4')], [])).toThrow(/essai invalide/);
    expect(() =>
      analyzeCycle(
        [trial('1', { cycle: '2027-01' }), trial('2', { cycle: '2027-02' })],
        [],
      ),
    ).toThrow(/un seul cycle/);
  });

  it('refuse « oui » au lieu de le compter comme réponse manquante', () => {
    expect(() =>
      analyzeCycle([trial('1'), trial('2', { brand_mentioned: 'oui' })], []),
    ).toThrow(/ligne 2, brand_mentioned/);
    expect(() =>
      analyzeCycle([trial('1', { reponse_exploitable: 'non' })], []),
    ).toThrow(/ligne 1, reponse_exploitable/);
  });

  it('rend le même résultat quel que soit l’ordre des lignes d’essai', () => {
    const rows = [trial('1', cited), trial('2'), trial('3')];
    const back = [...rows].reverse();
    expect(analyzeCycle(back, [])).toEqual(analyzeCycle(rows, []));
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
    expect(report.rapprochement_cibles).toBe('1 cible admissible sur 3');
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
    expect(report.rapprochement_cibles).toMatch(/^indisponible/);
    expect(report.questions_hors_registre).toEqual([]);
    expect(report.par_couple).toHaveLength(80);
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

  it.each([
    ['non qualifiée', '/exemple-fictif', '/exemple-fictif'],
    ['autre site', 'https://exemple.invalid/exemple-fictif', '/exemple-fictif'],
    [
      'bonne forme et bon rôle, sans verdict',
      '/blog-pieces-auto/conseils/filtre-a-air',
      '/blog-pieces-auto/conseils/filtre-a-air',
    ],
  ])(
    'par la commande, cible %s : rien ne lui est crédité, la citation reste',
    (_, target, cited) => {
      const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'probe-'));
      const question = 'Quand changer la distribution sur une 207 1.4 HDI ?';
      const registre = path.join(dir, 'prompts.yaml');
      const cycle = path.join(dir, 'cycle.csv');
      const source = fs.readFileSync(path.join(PROBE, 'prompts.yaml'), 'utf8');
      const at = source.indexOf(question);
      fs.writeFileSync(
        registre,
        source.slice(0, at) +
          source
            .slice(at)
            .replace('target_url: null', 'target_url: "' + target + '"'),
      );
      fs.writeFileSync(
        cycle,
        'prompt,provider,r_role,brand_mentioned,url_cited\n' +
          [question, 'chatgpt', 'R3', 'O', SITE + cited].join(','),
      );
      const report = JSON.parse(
        main(['--cycle', cycle, '--registre', registre]),
      );
      fs.rmSync(dir, { recursive: true });
      const seen = report.cibles.find(
        (c: { prompt: string }) => c.prompt === question,
      );
      expect(seen).toMatchObject({
        target_url: target,
        exclue: true,
        citations_de_la_cible: null,
      });
      expect(report.rapprochement_cibles).toMatch(/^indisponible/);
      expect(report.citations).toHaveLength(1);
      expect(report.par_moteur.chatgpt).toMatchObject({ taux_citation: 100 });
    },
  );

  it('refuse une cible réseau', () => {
    expect(() => main(['--cycle', 'https://exemple.test/c.csv'])).toThrow(
      /réseau/,
    );
  });
});
