/**
 * Issues d'un passage de synchronisation : fonctions pures, sans I/O.
 *
 * Trois niveaux restent séparés :
 *  - le résultat d'un fournisseur (`SupplierOutcome`) ;
 *  - l'état du lot (`BatchStatus`), déduit des résultats ;
 *  - le résultat du job Bull, qui garde son contrat : `RunSummary`, ou
 *    `SupplierSyncSkipped` quand la synchronisation est désactivée.
 */

/** Étape où le passage d'un fournisseur s'est interrompu. */
export type SyncStage = 'brand_lookup' | 'connector_init' | 'login' | 'sync';

/** Compteurs d'un fournisseur, y compris ceux acquis avant une interruption. */
export interface SyncCounts {
  observations: number;
  offersInserted: number;
  unresolved: number;
  /** Observations `parseError` : lecture impossible OU référence absente du portail. */
  unreadable: number;
}

export type SupplierOutcome =
  /** Au moins une référence lue. */
  | { kind: 'succeeded'; counts: SyncCounts }
  /**
   * Connexion faite, aucune référence lue. Les connecteurs ne distinguent pas
   * ici un portail en panne de références toutes absentes : ce n'est la preuve
   * ni d'une panne, ni d'une rupture.
   */
  | { kind: 'unreadable'; counts: SyncCounts }
  /** Passage interrompu par une erreur ; `offersInserted` a pu avancer avant. */
  | {
      kind: 'failed';
      stage: SyncStage;
      error: string;
      offersInserted: number;
    }
  /** Fournisseur non éligible à ce passage. */
  | { kind: 'skipped'; reason: 'no_credentials' | 'no_carried_brand' };

export type BatchStatus =
  | 'succeeded'
  | 'partial'
  | 'failed'
  | 'no_eligible_target';

/** Compteurs publics du lot, déduits des résultats (contrat `RunSummary`). */
export function tally(outcomes: readonly SupplierOutcome[]) {
  const counters = {
    suppliersRun: 0,
    suppliersFailed: 0,
    suppliersSkipped: 0,
    offersInserted: 0,
  };
  for (const outcome of outcomes) {
    switch (outcome.kind) {
      case 'succeeded':
      case 'unreadable':
        counters.suppliersRun++;
        counters.offersInserted += outcome.counts.offersInserted;
        break;
      case 'failed':
        counters.suppliersFailed++;
        counters.offersInserted += outcome.offersInserted;
        break;
      case 'skipped':
        counters.suppliersSkipped++;
        break;
      default:
        assertNever(outcome);
    }
  }
  return counters;
}

/** Une variante non traitée est une erreur de compilation, pas un cas par défaut. */
export function assertNever(value: never): never {
  throw new Error(`variante non traitée : ${JSON.stringify(value)}`);
}

export function classifyCounts(counts: SyncCounts): SupplierOutcome {
  return counts.unreadable === counts.observations
    ? { kind: 'unreadable', counts }
    : { kind: 'succeeded', counts };
}

/**
 * État du lot. Les fournisseurs non éligibles ne comptent pas ; s'il n'en reste
 * aucun, le lot n'avait pas de cible. Des offres écrites avant une interruption
 * sont un résultat partiel, pas un échec total.
 */
export function batchStatus(outcomes: readonly SupplierOutcome[]): BatchStatus {
  let succeeded = 0;
  let broken = 0;
  let interruptedWithOffers = 0;
  for (const outcome of outcomes) {
    switch (outcome.kind) {
      case 'succeeded':
        succeeded++;
        break;
      case 'failed':
        broken++;
        if (outcome.offersInserted > 0) interruptedWithOffers++;
        break;
      case 'unreadable':
        broken++;
        break;
      case 'skipped':
        break;
      default:
        assertNever(outcome);
    }
  }
  if (succeeded + broken === 0) return 'no_eligible_target';
  if (broken === 0) return 'succeeded';
  return succeeded + interruptedWithOffers > 0 ? 'partial' : 'failed';
}

/**
 * Message d'erreur publiable dans les logs et événements. Playwright ajoute à
 * ses erreurs un « Call log » qui recopie la valeur saisie par `fill()` et
 * l'URL complète appelée : il est retiré, et tout secret restant masqué.
 */
export function publicErrorMessage(
  message: string,
  secrets: readonly (string | undefined)[] = [],
): string {
  let out = message.split(/\r?\nCall log:/, 1)[0] ?? '';
  for (const secret of secrets) {
    if (!secret) continue;
    out = out.split(secret).join('***');
    out = out.split(encodeURIComponent(secret)).join('***');
  }
  return out;
}
