/**
 * registry-threshold-read.ts — lit les indicateurs des seuils évaluables du
 * registre (mandat BZ, décision 9) pour le rapport du matin.
 *
 * Une entrée par `kpi_input` qu'un seuil `threshold.eval` lit : la valeur vient
 * du producteur cité dans le registre (`kpi_input.producer`), par sa méthode
 * publique, sans réécrire sa règle. Lecture impossible ⇒ `unmeasured` + raison,
 * jamais zéro.
 *
 * Usage (depuis backend/, pour ses décorateurs et ses paquets) :
 *   ../node_modules/.bin/tsx ../scripts/governance/registry-threshold-read.ts <sortie.json>
 * Env : SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, lus par le producteur, jamais
 * écrits dans la sortie. La sortie est un fichier : les journaux du producteur
 * vont sur stdout.
 *
 * Le producteur est chargé dans le `try` de son indicateur (import dynamique) :
 * un paquet interne non construit (`@repo/*` sans `dist/`, cas d'un
 * `npm ci --ignore-scripts` seul) donne `unmeasured` + raison, pas une sortie
 * en erreur. Les paquets se construisent par
 * `npx turbo run build --filter='@fafa/backend^...' --filter='!@fafa/frontend'`.
 *
 * Sortie : {"read_at": ISO, "indicators": {<kpi_input id>: Reading},
 *           "kpis": {<kpi id>: KpiState}}
 *   Reading  = {producer, status, value, certified, window_days}
 *            | {producer, unmeasured: "<raison>"}
 *   KpiState = {producer, measured: true, certified, window_days}
 *            | {producer, unmeasured: "<cause>"}
 * `value` reste interne : le rapport, publié sur un dépôt public, ne la publie pas.
 * `kpis` (mandat LA) ne porte aucune valeur : l'état de chaque mesure du
 * producteur, pour la ligne du département dont elle est le KPI du contrat.
 */
import { writeFileSync } from 'node:fs';

import type { LiveKpiMeasure } from '../../backend/src/modules/admin/services/command-center-action-rules/live-kpi';

const KPI_PRODUCER =
  'backend/src/modules/admin/services/command-center-kpi.service.ts';

export type Reading =
  | {
      producer: string;
      status: 'OK' | 'WARNING' | 'CRITICAL';
      value: number | null;
      certified: boolean;
      window_days: number;
    }
  | { producer: string; unmeasured: string };

export type KpiState =
  | { producer: string; measured: true; certified: boolean; window_days: number }
  | { producer: string; unmeasured: string };

/**
 * Raison sûre d'une erreur : nom, code système (`MODULE_NOT_FOUND`…) et, pour un
 * module introuvable, le seul nom du paquet. Jamais le message brut : il peut
 * citer une URL, une clé ou un chemin.
 */
export function safeReason(e: unknown): string {
  if (!(e instanceof Error)) return typeof e;
  const parts = [/^[A-Za-z]{1,40}$/.test(e.name) ? e.name : 'Error'];
  const code = (e as { code?: unknown }).code;
  if (typeof code === 'string' && /^[A-Z][A-Z0-9_]{1,40}$/.test(code)) parts.push(code);
  if (code === 'MODULE_NOT_FOUND' || code === 'ERR_MODULE_NOT_FOUND') {
    const pkg = /node_modules\/((?:@[a-z0-9._-]+\/)?[a-z0-9._-]+)/i.exec(e.message);
    if (pkg) parts.push(pkg[1]);
  }
  return parts.join(' ');
}

const failure = (step: string, e: unknown): string =>
  `${step} du producteur en échec (${safeReason(e)})`;

/**
 * Mesures du producteur, lues une fois par passage par computeLiveKpis('full') ;
 * chargement ou lecture en échec → raison filtrée, aucune mesure.
 */
async function readMeasures(now: Date): Promise<LiveKpiMeasure[] | { unmeasured: string }> {
  let mods;
  try {
    mods = await Promise.all([
      import('@nestjs/config'),
      import('../../backend/src/modules/admin/services/command-center-kpi.service'),
      import('../../backend/src/modules/analytics/tracking-integrity/tracking-integrity.service'),
    ]);
  } catch (e) {
    return { unmeasured: failure('chargement', e) };
  }
  const [{ ConfigService }, { CommandCenterKpiService }, { TrackingIntegrityService }] = mods;
  try {
    const config = new ConfigService();
    const kpis = new CommandCenterKpiService(
      config,
      new TrackingIntegrityService(config),
    );
    return await kpis.computeLiveKpis('full', now);
  } catch (e) {
    return { unmeasured: failure('lecture', e) };
  }
}

/** sales.payments-kept : verdict de toPaymentsKeptKpi. */
function cancelledAfterPayment(read: LiveKpiMeasure[] | { unmeasured: string }): Reading {
  if (!Array.isArray(read)) return { producer: KPI_PRODUCER, unmeasured: read.unmeasured };
  const m = read.find((x) => x.kpi.id === 'payments_kept');
  if (!m) {
    return { producer: KPI_PRODUCER, unmeasured: 'indicateur payments_kept absent de la réponse du producteur' };
  }
  if (m.kpi.status === 'UNKNOWN') {
    return { producer: KPI_PRODUCER, unmeasured: 'le producteur répond UNKNOWN (lecture des commandes impossible ou incomplète)' };
  }
  return {
    producer: KPI_PRODUCER,
    status: m.kpi.status,
    value: m.kpi.value,
    certified: m.kpi.certified,
    window_days: m.window_days,
  };
}

/** Cause d'une mesure sans valeur, en mots fixes : jamais un message du client de base. */
const READ_FAILURE_WORDS: Record<string, string> = {
  access_denied: 'accès refusé à la source',
  read_failed: 'lecture de la source en échec',
  incomplete: 'lecture incomplète de la source',
  completeness_unverified: 'complétude de la lecture non vérifiable',
};

/**
 * État de chaque mesure du producteur, par identifiant de KPI : lue ou non,
 * jamais sa valeur. Le rapport s'en sert pour le KPI du contrat d'un département
 * dont le registre déclare ce producteur (`contract.kpi.producer`).
 */
export function kpiStates(read: LiveKpiMeasure[] | { unmeasured: string }): Record<string, KpiState> {
  if (!Array.isArray(read)) return {};
  return Object.fromEntries(
    read.map((m): [string, KpiState] => [
      m.kpi.id,
      m.kpi.value === null
        ? {
            producer: KPI_PRODUCER,
            unmeasured: READ_FAILURE_WORDS[m.read_failure ?? ''] ?? 'donnée absente ou illisible',
          }
        : { producer: KPI_PRODUCER, measured: true, certified: m.kpi.certified, window_days: m.window_days },
    ]),
  );
}

async function main(): Promise<void> {
  const out = process.argv[2];
  if (!out) throw new Error('usage : registry-threshold-read.ts <sortie.json>');
  const now = new Date();
  const read = await readMeasures(now);
  const indicators: Record<string, Reading> = {
    cancelled_after_payment: cancelledAfterPayment(read),
  };
  writeFileSync(out, JSON.stringify({ read_at: now.toISOString(), indicators, kpis: kpiStates(read) }));
}

main().then(
  () => process.exit(0),
  (e) => {
    console.error(`registry-threshold-read : échec (${safeReason(e)})`);
    process.exit(1);
  },
);
