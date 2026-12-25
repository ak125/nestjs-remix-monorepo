/**
 * ai-probe-cycle.ts — taux de mention et de citation d'un cycle de la sonde IA, HORS LIGNE.
 *
 * Lit un cycle rempli à la main (workspaces/ai-probe/README.md). N'interroge aucun moteur,
 * ne modifie aucun cycle, n'attribue aucune vente.
 *
 *   npx tsx scripts/analytics/ai-probe-cycle.ts --cycle workspaces/ai-probe/cycles/AAAA-MM.csv
 *     [--precedent <cycle.csv>] [--ga4 <sources.csv>]
 */
import * as fs from 'node:fs';
import * as path from 'node:path';
import * as yaml from 'js-yaml';

import {
  REPO,
  Refusal,
  localPath,
  parseArgs,
  readCsv,
  runCli,
} from './local-files';
import { pageEntity } from './opportunity-lens.logic';

export type ProbeRow = Record<string, string>;
export interface ProbePrompt {
  prompt: string;
  intent: string;
  r_role: string | null;
  target_url: string | null;
}
export interface Rates {
  attendues: number;
  valides: number;
  manquantes: number;
  mentions: number;
  mentions_sans_lien: number;
  citations: number;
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
/** Rôles sans page de destination : l'observation est gardée, la cible est signalée. */
const NO_DESTINATION = new Set(['R4', 'R5', 'R6']);

export const ownUrls = (raw = ''): string[] =>
  (raw.match(/https?:\/\/[^\s,;|]+/gi) ?? []).filter((u) =>
    OWN_HOST.test(new URL(u).hostname),
  );

const isValid = (r: ProbeRow): boolean =>
  /^[on]$/i.test(r.brand_mentioned ?? '') &&
  !/^n$/i.test(r.reponse_exploitable ?? '');

export function rates(rows: ProbeRow[]): Rates {
  const valid = rows.filter(isValid);
  const mentioned = valid.filter((r) => /^o$/i.test(r.brand_mentioned));
  const cited = valid.filter((r) => ownUrls(r.url_cited).length > 0);
  const share = (n: number) =>
    valid.length ? Math.round((n * 1000) / valid.length) / 10 : null;
  return {
    attendues: rows.length,
    valides: valid.length,
    manquantes: rows.length - valid.length,
    mentions: mentioned.length,
    mentions_sans_lien: mentioned.filter((r) => !ownUrls(r.url_cited).length)
      .length,
    citations: cited.length,
    taux_mention: share(mentioned.length),
    taux_citation: share(cited.length),
  };
}

const samePanel = (a: ProbeRow, b: ProbeRow): boolean =>
  a.prompt === b.prompt &&
  a.provider === b.provider &&
  ['langue', 'marche'].every((k) => !a[k] || !b[k] || a[k] === b[k]);

const byProvider = (rows: ProbeRow[]): Record<string, Rates> =>
  Object.fromEntries(
    [...new Set(rows.map((r) => r.provider))]
      .sort()
      .map((p) => [p, rates(rows.filter((r) => r.provider === p))]),
  );

/** Une ligne recopiée compte une fois ; deux relevés contradictoires ne comptent pas. */
function dedupe(rows: ProbeRow[]) {
  const seen = new Map<string, ProbeRow[]>();
  for (const r of rows) {
    const key = [r.prompt, r.provider, r.langue, r.marche].join('|');
    seen.set(key, [...(seen.get(key) ?? []), r]);
  }
  const kept: ProbeRow[] = [];
  const conflicts: string[] = [];
  let duplicates = 0;
  for (const list of seen.values()) {
    if (
      new Set(list.map((r) => r.brand_mentioned + '|' + r.url_cited)).size > 1
    ) {
      conflicts.push(list[0].provider + ' : ' + list[0].prompt);
    } else {
      kept.push(list[0]);
      duplicates += list.length - 1;
    }
  }
  return { kept, conflicts, duplicates };
}

export function analyzeCycle(
  cycle: ProbeRow[],
  prompts: ProbePrompt[],
  previous?: ProbeRow[],
  ga4?: Record<string, string>[],
) {
  const { kept, conflicts, duplicates } = dedupe(cycle);
  const before = previous ? dedupe(previous).kept : [];
  const pairs = kept
    .filter(isValid)
    .map((now) => ({
      now,
      old: before.find((o) => isValid(o) && samePanel(o, now)),
    }))
    .filter((p): p is { now: ProbeRow; old: ProbeRow } => p.old !== undefined);
  const visits: Record<string, number> = {};
  for (const r of ga4 ?? []) {
    const engine = AI_REFERRERS.find(([re]) => re.test(r.source ?? ''))?.[1];
    const sessions = Number(r.sessions);
    if (engine && r.sessions && Number.isFinite(sessions)) {
      visits[engine] = (visits[engine] ?? 0) + sessions;
    }
  }
  return {
    doublons: duplicates,
    contradictions_exclues: conflicts,
    par_moteur: byProvider(kept),
    citations: kept.filter(isValid).flatMap((r) =>
      ownUrls(r.url_cited).map((url) => ({
        prompt: r.prompt,
        provider: r.provider,
        url,
        role_reel: pageEntity(url).role,
        role_attendu: r.r_role || null,
      })),
    ),
    cibles: prompts.map((p) => {
      const reasons = [
        ...(p.r_role && NO_DESTINATION.has(p.r_role)
          ? ['rôle ' + p.r_role + ' sans page de destination']
          : []),
        ...(p.target_url ? [] : ['aucune cible vérifiée']),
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
    }),
    panel_constant: previous
      ? {
          paires: pairs.length,
          avant: byProvider(pairs.map((p) => p.old)),
          apres: byProvider(pairs.map((p) => p.now)),
        }
      : 'indisponible : aucun cycle précédent fourni',
    visites_referees: ga4 ? visits : 'indisponible',
    google_ia:
      'indisponible : à lire à part dans la Search Console, déjà compris dans les totaux Web, donc jamais ajouté ; une visite venue de Google IA ne se distingue pas dans GA4',
    ventes: 'non attribuées : une citation ne prouve pas une vente',
  };
}

export function main(argv: string[]): string {
  const args = parseArgs(argv, ['cycle', 'precedent', 'ga4']);
  const [cycle] = args.get('cycle') ?? [];
  if (!cycle) throw new Refusal('--cycle est requis');
  const optional = (name: string) => {
    const [file] = args.get(name) ?? [];
    return file ? readCsv(file) : undefined;
  };
  const prompts = yaml.load(
    fs.readFileSync(
      localPath(path.join(REPO, 'workspaces/ai-probe/prompts.yaml')),
      'utf8',
    ),
  ) as ProbePrompt[];
  return JSON.stringify(
    analyzeCycle(
      readCsv(cycle),
      prompts,
      optional('precedent'),
      optional('ga4'),
    ),
    null,
    2,
  );
}

if (require.main === module) runCli(main);
