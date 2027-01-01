/**
 * ai-probe-cycle.ts — taux de mention et de citation d'un cycle de la sonde IA, HORS LIGNE.
 *
 * Lit un cycle rempli à la main (workspaces/ai-probe/README.md), un à trois essais par question
 * et par moteur. N'interroge aucun moteur, ne modifie aucun cycle, n'attribue aucune vente.
 *
 *   npx tsx scripts/analytics/ai-probe-cycle.ts --cycle workspaces/ai-probe/cycles/AAAA-MM.csv
 *     [--precedent <cycle.csv>] [--ga4 <sources.csv>] [--registre <questions.yaml>]
 */
import { type ProbePrompt, loadRegistry } from './ai-probe-registry';
import { Refusal, parseArgs, readCsv, runCli } from './local-files';
import { pageEntity } from './opportunity-lens.logic';

export type ProbeRow = Record<string, string>;
export interface Rates {
  couples: number;
  attendues: number;
  valides: number;
  manquantes: number;
  conflictuelles: number;
  mentions: number;
  mentions_sans_lien: number;
  citations: number;
  concurrents_cites: number;
  /** Moyenne des taux de chaque couple question et moteur : une question répétée ne pèse pas plus. */
  taux_mention: number | null;
  taux_citation: number | null;
}

const OWN_HOST = /^(www\.)?automecanik\.com$/i;
const AI_REFERRERS: [RegExp, string][] = [
  [/(^|\.)chatgpt\.com$|^chat\.openai\.com$/i, 'chatgpt'],
  [/(^|\.)perplexity\.ai$/i, 'perplexity'],
  [/^gemini\.google\.com$/i, 'gemini'],
  [/^claude\.ai$/i, 'claude'],
  [/^copilot\.microsoft\.com$/i, 'copilot'],
];
/** Réponses IA de Google : jamais mêlées aux assistants. */
const GOOGLE_AI = /google|ai[ -]?overview|ai[ -]?mode/i;
/** Rôles sans page de destination : l'observation est gardée, la cible est signalée. */
const NO_DESTINATION = new Set(['R4', 'R5', 'R6']);

export const ownUrls = (raw = ''): string[] =>
  (raw.match(/https?:\/\/[^\s,;|]+/gi) ?? []).filter(
    (u) => URL.canParse(u) && OWN_HOST.test(new URL(u).hostname),
  );

const isValid = (r: ProbeRow): boolean =>
  /^[on]$/i.test(r.brand_mentioned ?? '') &&
  !/^n$/i.test(r.reponse_exploitable ?? '');

/** « oui » lu comme « pas de réponse » fausserait le taux : toute autre valeur arrête la lecture. */
const checkAnswers = (r: ProbeRow, index: number): void => {
  for (const column of ['brand_mentioned', 'reponse_exploitable']) {
    if (/^[on]?$/i.test(r[column] ?? '')) continue;
    throw new Refusal(
      `ligne ${index + 1}, ${column} : « ${r[column]} » (attendu : O, N ou vide)`,
    );
  }
};

/** Trois essais au plus. Sans numéro (anciens relevés), la ligne est l'essai 1. */
const MAX_TRIALS = 3;
const trialNumber = (raw: string | undefined, column: string): number => {
  if (!raw) return 1;
  if (!/^[1-3]$/.test(raw)) {
    throw new Refusal(
      column + ' invalide : « ' + raw + ' » (attendu : 1 à ' + MAX_TRIALS + ')',
    );
  }
  return Number(raw);
};

/** Même question, même moteur, même langue, même marché, même mode de recherche. */
const pairKey = (r: ProbeRow): string =>
  JSON.stringify(
    ['prompt', 'provider', 'langue', 'marche', 'mode_recherche'].map(
      (k) => r[k] ?? '',
    ),
  );

/** Ce qui fait le résultat d'un essai. La date n'y entre que si l'essai est numéroté. */
const resultOf = (r: ProbeRow): string =>
  JSON.stringify([
    (r.brand_mentioned ?? '').toUpperCase(),
    ...[
      'url_cited',
      'reponse_exploitable',
      'concurrents_co_cites',
      'qualite_factuelle',
      'modele',
    ].map((k) => r[k] ?? ''),
    r.essai ? (r.date ?? '') : '',
  ]);

interface Pair {
  ref: ProbeRow;
  rows: ProbeRow[];
  attendues: number;
  conflits: number[];
  doublons: number;
}

/**
 * Regroupe les lignes par couple puis par essai. Un essai recopié compte une fois ; deux
 * résultats différents sous le même numéro ne comptent pas et sont nommés ; des essais
 * distincts qui divergent restent tous les deux : c'est de la variabilité.
 */
export function groupPairs(rows: ProbeRow[]): Pair[] {
  const pairs = new Map<string, Map<number, ProbeRow[]>>();
  for (const r of rows) {
    const trials = pairs.get(pairKey(r)) ?? new Map<number, ProbeRow[]>();
    const n = trialNumber(r.essai, 'essai');
    trials.set(n, [...(trials.get(n) ?? []), r]);
    pairs.set(pairKey(r), trials);
  }
  return [...pairs.values()].map((trials) => {
    const all = [...trials.values()].flat();
    const entries = [...trials.entries()].sort(([a], [b]) => a - b);
    const clean = entries.filter(
      ([, list]) => new Set(list.map(resultOf)).size === 1,
    );
    return {
      ref: all[0],
      rows: clean.map(([, list]) => list[0]),
      attendues: Math.max(
        ...trials.keys(),
        ...all.map((r) => trialNumber(r.essais_prevus, 'essais_prevus')),
      ),
      conflits: entries
        .filter((entry) => !clean.includes(entry))
        .map(([n]) => n),
      doublons: clean.reduce((sum, [, list]) => sum + list.length - 1, 0),
    };
  });
}

function count(pair: Pair) {
  const valid = pair.rows.filter(isValid);
  const mentioned = valid.filter((r) => /^o$/i.test(r.brand_mentioned));
  const cited = valid.filter((r) => ownUrls(r.url_cited).length > 0);
  return {
    attendues: pair.attendues,
    valides: valid.length,
    manquantes: pair.attendues - valid.length - pair.conflits.length,
    conflictuelles: pair.conflits.length,
    mentions: mentioned.length,
    mentions_sans_lien: mentioned.filter((r) => !ownUrls(r.url_cited).length)
      .length,
    citations: cited.length,
    concurrents_cites: valid.filter((r) => r.concurrents_co_cites).length,
  };
}

const percent = (share: number): number => Math.round(share * 1000) / 10;

function aggregate(pairs: Pair[]): Rates {
  const counts = pairs.map(count);
  const sum = (k: keyof ReturnType<typeof count>) =>
    counts.reduce((total, c) => total + c[k], 0);
  const measured = counts.filter((c) => c.valides > 0);
  const mean = (k: 'mentions' | 'citations') =>
    measured.length
      ? percent(
          measured.reduce((total, c) => total + c[k] / c.valides, 0) /
            measured.length,
        )
      : null;
  return {
    couples: pairs.length,
    attendues: sum('attendues'),
    valides: sum('valides'),
    manquantes: sum('manquantes'),
    conflictuelles: sum('conflictuelles'),
    mentions: sum('mentions'),
    mentions_sans_lien: sum('mentions_sans_lien'),
    citations: sum('citations'),
    concurrents_cites: sum('concurrents_cites'),
    taux_mention: mean('mentions'),
    taux_citation: mean('citations'),
  };
}

export const rates = (rows: ProbeRow[]): Rates => aggregate(groupPairs(rows));

const plural = (n: number, one: string, many: string): string =>
  n + ' ' + (n > 1 ? many : one);

function describePair(pair: Pair) {
  const c = count(pair);
  const valid = pair.rows.filter(isValid);
  const differs = (of: (r: ProbeRow) => unknown) =>
    new Set(valid.map(of)).size > 1;
  return {
    prompt: pair.ref.prompt,
    provider: pair.ref.provider,
    mode_recherche: pair.ref.mode_recherche || null,
    modeles: [...new Set(valid.map((r) => r.modele).filter(Boolean))],
    ...c,
    taux_mention: c.valides ? percent(c.mentions / c.valides) : null,
    taux_citation: c.valides ? percent(c.citations / c.valides) : null,
    qualite_factuelle: {
      juste: valid.filter((r) => r.qualite_factuelle === 'juste').length,
      erreur: valid.filter((r) => r.qualite_factuelle === 'erreur').length,
    },
    essais_divergents:
      valid.length < 2
        ? null
        : differs((r) => r.brand_mentioned.toUpperCase()) ||
          differs((r) => ownUrls(r.url_cited).length > 0),
    lecture: c.valides
      ? plural(c.citations, 'citation', 'citations') +
        ' sur ' +
        plural(c.valides, 'réponse valide', 'réponses valides') +
        (c.manquantes
          ? ', ' + plural(c.manquantes, 'manquante', 'manquantes')
          : '') +
        (c.conflictuelles
          ? ', ' + plural(c.conflictuelles, 'conflictuelle', 'conflictuelles')
          : '')
      : 'aucune réponse valide',
  };
}

const byProvider = (pairs: Pair[]): Record<string, Rates> =>
  Object.fromEntries(
    [...new Set(pairs.map((p) => p.ref.provider))]
      .sort()
      .map((name) => [
        name,
        aggregate(pairs.filter((p) => p.ref.provider === name)),
      ]),
  );

const isMeasured = (p: Pair): boolean => p.rows.some(isValid);

/** Un ancien cycle sans langue ni marché reste comparable ; un autre protocole, non. */
function comparePairs(now: Pair[], before: Pair[]) {
  const kept: { now: Pair; old: Pair }[] = [];
  const excluded: { prompt: string; provider: string; motif: string }[] = [];
  for (const pair of now.filter(isMeasured)) {
    const { ref } = pair;
    const same = before.filter(
      (o) =>
        isMeasured(o) &&
        o.ref.prompt === ref.prompt &&
        o.ref.provider === ref.provider &&
        ['langue', 'marche'].every(
          (k) => !o.ref[k] || !ref[k] || o.ref[k] === ref[k],
        ),
    );
    if (!same.length) continue;
    const old = same.find(
      (o) =>
        (o.ref.mode_recherche ?? '') === (ref.mode_recherche ?? '') &&
        o.attendues === pair.attendues,
    );
    if (old) kept.push({ now: pair, old });
    else {
      excluded.push({
        prompt: ref.prompt,
        provider: ref.provider,
        motif: 'mode de recherche ou nombre d’essais différent',
      });
    }
  }
  return {
    paires: kept.length,
    paires_ecartees: excluded,
    avant: byProvider(kept.map((p) => p.old)),
    apres: byProvider(kept.map((p) => p.now)),
  };
}

export function analyzeCycle(
  cycle: ProbeRow[],
  prompts: ProbePrompt[],
  previous?: ProbeRow[],
  ga4?: Record<string, string>[],
) {
  for (const rows of [cycle, previous ?? []]) {
    rows.forEach(checkAnswers);
    const names = new Set(rows.map((r) => r.cycle).filter(Boolean));
    if (names.size > 1) {
      throw new Refusal(
        'un fichier porte un seul cycle, trouvés : ' + [...names].join(', '),
      );
    }
  }
  const pairs = groupPairs(cycle);
  const kept = pairs.flatMap((p) => p.rows);
  const known = new Set(prompts.map((p) => p.prompt));
  const visits: Record<string, number> = {};
  for (const r of ga4 ?? []) {
    const engine = AI_REFERRERS.find(([re]) => re.test(r.source ?? ''))?.[1];
    const sessions = Number(r.sessions);
    if (engine && r.sessions && Number.isFinite(sessions)) {
      visits[engine] = (visits[engine] ?? 0) + sessions;
    }
  }
  const targets = prompts.map((p) => {
    const reasons = [
      ...(p.r_role && NO_DESTINATION.has(p.r_role)
        ? ['rôle ' + p.r_role + ' sans page de destination']
        : []),
      ...(p.target_url ? [] : ['aucune cible vérifiée']),
      ...p.refus,
    ];
    return {
      prompt: p.prompt,
      r_role: p.r_role,
      target_url: p.target_url,
      exclue: reasons.length > 0,
      motif: reasons.join(' ; ') || null,
      citations_de_la_cible: reasons.length
        ? null
        : kept.filter(
            (r) =>
              isValid(r) &&
              r.prompt === p.prompt &&
              ownUrls(r.url_cited).some(
                (u) =>
                  pageEntity(u).path ===
                  pageEntity(p.target_url as string).path,
              ),
          ).length,
    };
  });
  const admissible = targets.filter((t) => !t.exclue).length;
  return {
    doublons: pairs.reduce((sum, p) => sum + p.doublons, 0),
    contradictions_exclues: pairs.flatMap((p) =>
      p.conflits.map(
        (n) =>
          p.ref.provider +
          ' : ' +
          p.ref.prompt +
          (p.ref.essai ? ' (essai ' + n + ')' : ''),
      ),
    ),
    questions_hors_registre: prompts.length
      ? [...new Set(cycle.map((r) => r.prompt))].filter((q) => !known.has(q))
      : [],
    par_couple: pairs.map(describePair),
    par_moteur: byProvider(pairs),
    assistants_hors_google_ia: aggregate(
      pairs.filter((p) => !GOOGLE_AI.test(p.ref.provider)),
    ),
    citations: kept.filter(isValid).flatMap((r) =>
      ownUrls(r.url_cited).map((url) => ({
        prompt: r.prompt,
        provider: r.provider,
        url,
        role_reel: pageEntity(url).role,
        role_attendu: r.r_role || null,
      })),
    ),
    rapprochement_cibles: admissible
      ? plural(admissible, 'cible admissible', 'cibles admissibles') +
        ' sur ' +
        targets.length
      : 'indisponible : aucune cible admissible ; les autres mesures restent valables',
    cibles: targets,
    panel_constant: previous
      ? comparePairs(pairs, groupPairs(previous))
      : 'indisponible : aucun cycle précédent fourni',
    visites_referees: ga4 ? visits : 'indisponible',
    google_ia:
      'indisponible : à lire à part dans la Search Console, déjà compris dans les totaux Web, donc jamais ajouté ; une visite venue de Google IA ne se distingue pas dans GA4',
    ventes: 'non attribuées : une citation ne prouve pas une vente',
  };
}

export function main(argv: string[]): string {
  const args = parseArgs(argv, ['cycle', 'precedent', 'ga4', 'registre']);
  const [cycle] = args.get('cycle') ?? [];
  if (!cycle) throw new Refusal('--cycle est requis');
  const optional = (name: string) => {
    const [file] = args.get(name) ?? [];
    return file ? readCsv(file) : undefined;
  };
  return JSON.stringify(
    analyzeCycle(
      readCsv(cycle),
      loadRegistry(args.get('registre')?.[0]),
      optional('precedent'),
      optional('ga4'),
    ),
    null,
    2,
  );
}

if (require.main === module) runCli(main);
