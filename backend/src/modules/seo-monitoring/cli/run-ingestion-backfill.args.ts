/**
 * Arguments + garde-fous du rattrapage GSC / GA4 — module PUR (testable sans DI).
 *
 * Par défaut : PLAN SEUL (0 écriture, journal compris). `--apply` = écriture
 * réelle sur la base partagée → décision owner (GO explicite), refusée si
 * READ_ONLY=true ou si le monitoring est désactivé.
 *
 *   --source gsc|ga4  --from YYYY-MM-DD  --to YYYY-MM-DD  [--refresh]  [--apply]
 *
 * `--refresh` (GA4 seul) : relit toutes les dates de la plage, y compris
 * celles qui ont déjà des lignes. Sans lui, seuls les jours absents sont
 * planifiés : une date GA4 partielle, déjà écrite en partie, serait ignorée.
 */
import { addDaysIso, enumerateDatesIso, isIsoDate } from '@repo/seo-types';

/** Nb max de jours par exécution (1 mois = 1 partition à vérifier). */
export const BACKFILL_CLI_MAX_DAYS_ENV = 'SEO_INGEST_BACKFILL_CLI_MAX_DAYS';
export const BACKFILL_CLI_MAX_DAYS_DEFAULT = 31;

export interface BackfillArgs {
  source: 'gsc' | 'ga4';
  from: string;
  to: string;
  apply: boolean;
  /** Relire aussi les dates déjà présentes en base (GA4 seul). */
  refresh: boolean;
  rangeDays: number;
}

/** Point d'entrée compilé, relatif à `backend/`. */
const BACKFILL_CLI_ENTRY =
  'dist/modules/seo-monitoring/cli/run-ingestion-backfill.js';

/**
 * Commande à blanc qui planifie la relecture d'une date GA4 déjà présente en
 * base (date partielle) : plan seul, aucun appel GA4, aucune écriture. À
 * lancer depuis `backend/`, sur le code compilé. L'écriture demande d'y
 * ajouter `--apply`, donc l'accord explicite de l'owner.
 */
export function ga4RereadDryRunCommand(date: string): string {
  return `node ${BACKFILL_CLI_ENTRY} --source ga4 --from ${date} --to ${date} --refresh`;
}

export interface BackfillGuardContext {
  /** Aujourd'hui UTC, YYYY-MM-DD. */
  todayUtc: string;
  env: Record<string, string | undefined>;
  /** Planchers gouvernés résolus (SEO_GSC/GA4_BACKFILL_FLOOR_DATE). */
  floors: { gsc: string; ga4: string };
}

export type BackfillParseResult =
  | { ok: true; args: BackfillArgs }
  | { ok: false; refusal: string };

function readFlag(argv: string[], name: string): string | undefined {
  const i = argv.indexOf(name);
  return i >= 0 ? argv[i + 1] : undefined;
}

export function parseBackfillArgs(
  argv: string[],
  ctx: BackfillGuardContext,
): BackfillParseResult {
  const refuse = (refusal: string): BackfillParseResult => ({
    ok: false,
    refusal,
  });
  const known = new Set(['--source', '--from', '--to', '--apply', '--refresh']);
  const unknown = argv.filter((a) => a.startsWith('--') && !known.has(a));
  if (unknown.length > 0)
    return refuse(`option(s) inconnue(s) : ${unknown.join(', ')}`);

  const source = readFlag(argv, '--source');
  if (source !== 'gsc' && source !== 'ga4') {
    return refuse('--source gsc|ga4 obligatoire');
  }
  const from = readFlag(argv, '--from');
  const to = readFlag(argv, '--to');
  if (!from || !to || !isIsoDate(from) || !isIsoDate(to)) {
    return refuse('--from et --to obligatoires au format YYYY-MM-DD');
  }
  if (from > to) return refuse(`--from ${from} postérieur à --to ${to}`);
  const refresh = argv.includes('--refresh');
  if (refresh && source !== 'ga4') {
    return refuse('--refresh réservé à --source ga4');
  }

  const floor = ctx.floors[source];
  if (from < floor) {
    return refuse(
      `--from ${from} antérieur au plancher gouverné ${source} ${floor}`,
    );
  }
  // GSC : la veille UTC n'est que la borne haute de PLANIFICATION. La fin effective
  // de la reprise suit la finalité démontrée par la sonde : jours >=
  // metadata.firstIncompleteDate → not_final, 0 écriture (capture 2026-09-11 :
  // firstIncompleteDate = J-2 UTC, dernier jour final J-3).
  // GA4 : pas de sonde de finalité → même ancre que le job quotidien (J-3), supposée.
  const maxTo = addDaysIso(ctx.todayUtc, source === 'gsc' ? -1 : -3);
  if (to > maxTo) {
    return refuse(`--to ${to} trop récent pour ${source} (max ${maxTo})`);
  }

  const rawMax = ctx.env[BACKFILL_CLI_MAX_DAYS_ENV];
  let maxDays = BACKFILL_CLI_MAX_DAYS_DEFAULT;
  if (rawMax != null && rawMax.trim() !== '') {
    if (!/^\d+$/.test(rawMax.trim()) || Number(rawMax) < 1) {
      return refuse(
        `${BACKFILL_CLI_MAX_DAYS_ENV}=${rawMax} invalide (entier ≥ 1)`,
      );
    }
    maxDays = Number(rawMax);
  }
  const rangeDays = enumerateDatesIso(from, to).length;
  if (rangeDays > maxDays) {
    return refuse(
      `plage de ${rangeDays} jours > ${maxDays} (${BACKFILL_CLI_MAX_DAYS_ENV}) — découper par mois`,
    );
  }

  const apply = argv.includes('--apply');
  if (ctx.env.SEO_MONITORING_ENABLED !== 'true') {
    return refuse(
      'SEO_MONITORING_ENABLED != true — aucun appel Google possible',
    );
  }
  if (apply && ctx.env.READ_ONLY === 'true') {
    return refuse('--apply refusé : READ_ONLY=true');
  }

  return { ok: true, args: { source, from, to, apply, refresh, rangeDays } };
}
