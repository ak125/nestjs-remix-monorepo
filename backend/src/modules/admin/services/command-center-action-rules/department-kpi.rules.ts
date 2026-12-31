/**
 * KPI primaires mesurés des départements Data, Pages & SEO et Produit
 * (`kpi_primary` de .spec/00-canon/ai-registry/agent-operating-map.yaml) —
 * règles pures. Les lectures vivent dans CommandCenterKpiService.
 *
 *   - `metric_reliability` (Data) : reprend le verdict
 *     `tracking-integrity-verdict.v1`, le rapport que la carte des départements
 *     attribue à Data (audit/automecanik-departments-map.md, Vue 6). Aucune
 *     seconde mesure de fiabilité.
 *   - `pages_generating_atc` (Pages & SEO) : pages SEO distinctes d'où part au
 *     moins un `r2_add_to_cart`. La page vient de `payload.source_url` ; « page
 *     SEO » = un rôle connu de getPageRoleFromUrl (la recherche n'en est pas une).
 *     Le ratio vue→panier du scorecard n'est pas repris : `r2_view` compte une
 *     session par vue depuis juillet (~33 000 vues pour 32 700 sessions sur 30 j,
 *     relevé du 2026-10-05), un dénominateur qui ne mesure plus des visiteurs.
 *   - `diagnostic_to_product` (Produit, porteur de l'outil de diagnostic depuis
 *     l'organisation du 2026-11-04 ; l'Expertise technique automobile n'a pas de
 *     KPI propre) : sessions passées par le diagnostic
 *     (`diag_hub_view`) qui voient ensuite une page produit (`r2_view`, même
 *     `session_id`, après la première visite du diagnostic). Sessions humaines
 *     seulement (`payload.traffic_class = 'human'`, posé à la réception depuis
 *     le mandat AT, décisions 36 et 68) : une période qui contient des visites
 *     sans classe (historique antérieur au classement) n'est pas recalculée,
 *     elle est marquée « non qualifiée » (UNKNOWN, non certifiée).
 *
 * Statut : `pages_generating_atc` et `diagnostic_to_product` n'ont aucune cible
 * déclarée. Une mesure positive reste UNKNOWN avec sa valeur ; zéro conserve
 * l'alerte CRITICAL, sauf `diagnostic_to_product` sans session exploitable :
 * UNKNOWN, échantillon vide.
 * Qualifier leur performance exige un critère validé par l'owner. Data reste
 * évalué par ses contrôles de fiabilité. `certified` qualifie la lecture, pas
 * la performance. La tendance passe par la fenêtre précédente (« Évolution »).
 */
import type { TrackingIntegrityVerdictV1 } from '../../../analytics';
import { getPageRoleFromUrl } from '../../../seo/types/page-role.types';
import type { LiveExecutiveKpi } from './live-kpi';

/** Une ligne d'événement réduite à sa session et à sa date. */
export interface SessionEventRow {
  session_id: string | null;
  created_at: string;
}

export interface DiagnosticToProductCounts {
  sessions: number;
  reachedProduct: number;
  /**
   * Visites du diagnostic de la période sans classe de trafic (antérieures au
   * classement humain/robot) : >0 ⇒ période non qualifiée. Absent = 0.
   */
  unclassifiedVisits?: number;
}

/** Classe de trafic retenue par les KPI du parcours (payload.traffic_class). */
export const HUMAN_TRAFFIC_CLASS = 'human';

/** Constat d'une période non qualifiée ; null si toutes les visites sont classées. */
export function diagnosticQualificationNote(
  counts: DiagnosticToProductCounts | null,
): string | null {
  const n = counts?.unclassifiedVisits ?? 0;
  if (n <= 0) return null;
  return `Non qualifié : ${n} visite(s) du diagnostic de la période sont antérieures au classement humain/robot ; historique non recalculé, seules les sessions humaines classées sont comptées.`;
}

export interface DiagnosticVisits {
  /** Première visite du diagnostic de chaque session (ms epoch). */
  firstVisit: Map<string, number>;
  /** Sessions distinctes écartées : identifiant hors du format de l'émetteur. */
  malformedSessions: number;
}

/**
 * Format des identifiants que produit l'émetteur (generateSessionId,
 * frontend/app/utils/funnel-beacon.ts) : UUID, 32 hexadécimaux ou
 * `s_<horodatage>`. L'ingestion n'exige qu'une chaîne non vide
 * (FunnelEventInputSchema) : un autre format vient d'un client hors émetteur.
 * Il n'entre ni dans la mesure ni dans un filtre `in(...)`, où postgrest-js
 * entoure de guillemets les valeurs à `,()` sans échapper `"`. Relevé du
 * 2026-10-07 sur 60 jours : aucun identifiant hors format.
 */
const SESSION_ID_FORMAT = /^[A-Za-z0-9_-]{1,64}$/;

function unknownKpi(id: string, label: string): LiveExecutiveKpi {
  return {
    id,
    label,
    value: null,
    status: 'UNKNOWN',
    source: 'db',
    certified: false,
  };
}

export function toMetricReliabilityKpi(
  verdict: TrackingIntegrityVerdictV1 | null,
  windowDays: number,
): LiveExecutiveKpi {
  const id = 'metric_reliability';
  const label = `Data — contrôles de la mesure des commandes réussis (${windowDays} j)`;
  // UNKNOWN = lecture en échec ou aucune donnée à contrôler : rien n'est certifié.
  if (!verdict || verdict.status === 'UNKNOWN') return unknownKpi(id, label);
  const passed = verdict.checks.filter((c) => c.status === 'PASS').length;
  const status =
    verdict.status === 'CERTIFIED'
      ? 'OK'
      : passed === 0
        ? 'CRITICAL'
        : 'WARNING';
  return {
    id,
    label,
    value: passed,
    unit: `/${verdict.checks.length}`,
    status,
    source: 'db',
    certified: true,
  };
}

/** Chemin sans requête ni ancre ; null si `source_url` n'est pas un chemin. */
function pagePath(sourceUrl: string | null): string | null {
  const path = sourceUrl?.trim().split(/[?#]/, 1)[0];
  return path && path.startsWith('/') ? path : null;
}

export function countPagesGeneratingAtc(
  rows: readonly { source_url: string | null }[],
): number {
  const pages = new Set<string>();
  for (const row of rows) {
    const path = pagePath(row.source_url);
    if (path && getPageRoleFromUrl(path) != null) pages.add(path);
  }
  return pages.size;
}

export function toPagesGeneratingAtcKpi(
  pages: number | null,
  windowDays: number,
): LiveExecutiveKpi {
  const id = 'pages_generating_atc';
  const label = `Pages & SEO — pages SEO ayant généré un ajout au panier (${windowDays} j)`;
  if (pages == null) return unknownKpi(id, label);
  return {
    id,
    label,
    value: pages,
    status: pages === 0 ? 'CRITICAL' : 'UNKNOWN',
    source: 'db',
    certified: true,
  };
}

/** Première visite du diagnostic de chaque session au format de l'émetteur. */
export function firstVisitBySession(
  rows: readonly SessionEventRow[],
): DiagnosticVisits {
  const first = new Map<string, number>();
  const malformed = new Set<string>();
  for (const row of rows) {
    const at = Date.parse(row.created_at);
    if (!row.session_id || Number.isNaN(at)) continue;
    if (!SESSION_ID_FORMAT.test(row.session_id)) {
      malformed.add(row.session_id);
      continue;
    }
    const known = first.get(row.session_id);
    if (known == null || at < known) first.set(row.session_id, at);
  }
  return { firstVisit: first, malformedSessions: malformed.size };
}

export function countDiagnosticToProduct(
  firstVisit: ReadonlyMap<string, number>,
  productViews: readonly SessionEventRow[],
): DiagnosticToProductCounts {
  const reached = new Set<string>();
  for (const view of productViews) {
    const session = view.session_id;
    if (!session) continue;
    const visit = firstVisit.get(session);
    if (visit != null && Date.parse(view.created_at) > visit) {
      reached.add(session);
    }
  }
  return { sessions: firstVisit.size, reachedProduct: reached.size };
}

export function toDiagnosticToProductKpi(
  counts: DiagnosticToProductCounts | null,
  windowDays: number,
): LiveExecutiveKpi {
  const id = 'diagnostic_to_product';
  const label = `Produit — sessions du diagnostic qui voient ensuite un produit (${windowDays} j)`;
  if (!counts) return unknownKpi(id, label);
  const qualified = (counts.unclassifiedVisits ?? 0) === 0;
  return {
    id,
    label,
    value: counts.reachedProduct,
    unit: `/${counts.sessions}`,
    // Période non qualifiée : aucune alerte tirée d'une mesure partielle.
    status:
      qualified && counts.sessions > 0 && counts.reachedProduct === 0
        ? 'CRITICAL'
        : 'UNKNOWN',
    source: 'db',
    certified: qualified,
  };
}

// ─── Mesures de département lues en base (mandat LA, 2026-12-22) ─────────────
//
// Fiches de fiabilité (décision 8 : définition, source, recoupement, limites,
// confiance). Aucune de ces mesures n'a de seuil décidé : une valeur lue reste
// UNKNOWN (« performance non évaluée »), `certified` qualifie la lecture. Une
// lecture en échec, tronquée ou sans date lisible donne « pas de mesure », jamais
// zéro. Aucun montant, aucune donnée de client n'est lu. « Commande payée » =
// payée et non annulée, au sens de classifyOrderPayment
// (command-center-kpi.service.ts), passée dans la fenêtre glissante du service.
//
// `paid_lines_without_supplier` — Fournisseurs (12), décision 50.
//   Définition : lignes des commandes payées de la fenêtre sans fournisseur
//     enregistré (`orl_spl_id` absent, vide ou '0' : même règle que
//     fournisseurPose, order-line-supplier.service.ts ; égalité tenue par test).
//   Source : ___xtr_order (état, dates) puis ___xtr_order_line.orl_spl_id.
//   Recoupement : même décompte en SQL sur les deux tables, même fenêtre.
//   Limites : « enregistré » n'est pas « confirmé par le fournisseur » ; les
//     ruptures après commande et les équivalences de la décision 50 ne sont pas
//     mesurées ; plus de 1000 commandes dans la fenêtre → pas de mesure.
//   Confiance : moyenne. La colonne est écrite à la commande
//     (order-line-supplier.service.ts) ; les lignes antérieures ne l'ont pas.
//
// `paid_orders_unshipped` et `delays_and_returns` — Logistique (15), décision 27.
//   Définition : commandes payées de la fenêtre sans date d'expédition, et âge en
//     jours, depuis le paiement, de la plus ancienne ; 0 si aucune n'attend.
//   Source : ___xtr_order.ord_date_ship, ord_date_pay.
//   Recoupement : même décompte en SQL ; comparer l'âge à min(ord_date_pay) des
//     commandes payées sans ord_date_ship.
//   Limites : une commande expédiée sans que le back-office pose la date compte
//     comme en attente ; une commande plus ancienne que la fenêtre sort de la
//     mesure ; les retours ne sont pas mesurés ; une commande en attente sans
//     date de paiement lisible n'entre pas dans l'âge (mesure alors non certifiée).
//   Confiance : moyenne. ord_date_ship n'a qu'un écrivain
//     (order-actions.service.ts, passage à « expédiée »).
//
// `billing_integrity` — Finance (17), décision 26.
//   Définition : commandes payées de la fenêtre sans aucune ligne de facture.
//   Source : ___xtr_order puis ___xtr_invoice.inv_ord_id.
//   Recoupement : anti-jointure SQL des commandes payées sur ___xtr_invoice.
//   Limites : présence d'une facture seulement, ni son montant ni sa conformité ;
//     le paiement lui-même n'est pas rapproché d'un relevé bancaire.
//   Confiance : haute pour le décompte (lecture complète ou rien).
//
// `last_price_batch_age_days` — Pricing (16), décision 51.
//   Définition : jours écoulés depuis le dernier lot d'import de tarif validé
//     (status COMMITTED, operation absente : price-guard-signal.core.ts).
//   Source : price_import_batches, lot validé au started_at le plus récent (tri
//     en base, une ligne lue) ; sa date = completed_at, à défaut started_at.
//   Recoupement : coalesce(completed_at, started_at) du lot validé trié par
//     started_at décroissant, première ligne, en SQL.
//   Limites : dit l'âge du dernier lot, pas la part du catalogue qu'il couvre ni
//     le fournisseur ; « dernier » = démarré en dernier, pas terminé en dernier.
//   Confiance : haute.
//
// `gamme_score_age_days` — Stratégie (03), décision 39.
//   Définition : jours écoulés depuis le dernier calcul du score des gammes.
//   Source : __quality_gamme_scores.computed_at le plus récent (tri en base, une
//     ligne lue).
//   Recoupement : max(computed_at) en SQL.
//   Limites : l'âge seulement ; le score n'est pas qualifié et n'est pas lu.
//   Confiance : haute pour l'âge.
//
// `legal_pages_last_change_days` — Juridique (18), décision 38. Information.
//   Définition : jours écoulés depuis la dernière modification enregistrée d'une
//     page légale.
//   Source : ___legal_pages.updated_at le plus récent (tri en base, une ligne lue).
//   Recoupement : max(updated_at) en SQL.
//   Limites : aucun code du backend n'écrit cette table ; rien ne prouve que
//     updated_at suit une modification faite à la main en base. Une page jamais
//     modifiée (updated_at absent) n'entre pas dans la mesure.
//   Confiance : basse tant que l'écriture de updated_at n'est pas établie.

/** Identifiant de commande admis dans un filtre `in(…)` (même forme que SESSION_ID_FORMAT). */
export const ORDER_ID_FORMAT = /^[A-Za-z0-9_-]{1,64}$/;

const DAY_MS = 86_400_000;

// Date ISO-8601 ou rendu texte de Postgres (« 2026-12-22 15:50:07.918123+00 »).
const INSTANT_FORMAT =
  /^(\d{4}-\d{2}-\d{2})(?:[T ](\d{2}:\d{2})(?::(\d{2})(?:\.(\d+))?)?\s*(Z|[+-]\d{2}(?::?\d{2})?)?)?$/;

/**
 * Instant (ms) d'une date en texte ; null si elle n'est pas lisible. Une date
 * sans fuseau est lue en UTC : Date.parse la lirait dans le fuseau de l'hôte.
 */
export function parseInstant(value: unknown): number | null {
  if (typeof value !== 'string') return null;
  const m = INSTANT_FORMAT.exec(value.trim());
  if (!m) return null;
  const [, date, time = '00:00', seconds = '00', fraction = '', zone = 'Z'] = m;
  const digits = zone === 'Z' ? '' : zone.slice(1).replace(':', '');
  const offset =
    zone === 'Z'
      ? 'Z'
      : `${zone[0]}${digits.slice(0, 2)}:${digits.slice(2) || '00'}`;
  const millis = `${fraction}000`.slice(0, 3);
  const instant = Date.parse(`${date}T${time}:${seconds}.${millis}${offset}`);
  return Number.isNaN(instant) ? null : instant;
}

/** Jours entiers écoulés ; une date future vaut 0. */
export function ageInDays(instant: number, now: Date): number {
  return Math.max(0, Math.floor((now.getTime() - instant) / DAY_MS));
}

/** Plus récent instant lisible ; null si aucune date n'est lisible. */
export function latestInstant(values: readonly unknown[]): number | null {
  let latest: number | null = null;
  for (const value of values) {
    const instant = parseInstant(value);
    if (instant != null && (latest == null || instant > latest))
      latest = instant;
  }
  return latest;
}

/** Même règle que fournisseurPose (order-line-supplier.service.ts). */
export function supplierRecorded(splId: string | null | undefined): boolean {
  return splId != null && splId.trim() !== '' && splId.trim() !== '0';
}

export interface SupplierLineRow {
  orl_spl_id: string | null;
}

export interface SupplierLineCounts {
  lines: number;
  withoutSupplier: number;
}

export function countLinesWithoutSupplier(
  rows: readonly SupplierLineRow[],
): SupplierLineCounts {
  return {
    lines: rows.length,
    withoutSupplier: rows.filter((r) => !supplierRecorded(r.orl_spl_id)).length,
  };
}

export interface ShipmentRow {
  ord_date_pay: string | null;
  ord_date_ship: string | null;
}

export interface UnshippedCounts {
  /** Commandes payées de la fenêtre. */
  orders: number;
  unshipped: number;
  /** Paiement le plus ancien parmi les commandes en attente ; null si aucun n'est lisible. */
  oldestPaidAt: number | null;
  /** Commandes en attente sans date de paiement lisible. */
  undated: number;
}

export function countUnshipped(rows: readonly ShipmentRow[]): UnshippedCounts {
  const counts: UnshippedCounts = {
    orders: rows.length,
    unshipped: 0,
    oldestPaidAt: null,
    undated: 0,
  };
  for (const row of rows) {
    if (row.ord_date_ship != null && row.ord_date_ship.trim() !== '') continue;
    counts.unshipped += 1;
    const paidAt = parseInstant(row.ord_date_pay);
    if (paidAt == null) counts.undated += 1;
    else if (counts.oldestPaidAt == null || paidAt < counts.oldestPaidAt)
      counts.oldestPaidAt = paidAt;
  }
  return counts;
}

/** Constat d'un âge calculé sur une partie des commandes en attente ; null sinon. */
export function unshippedNote(counts: UnshippedCounts | null): string | null {
  if (!counts || counts.undated === 0) return null;
  return `${counts.undated} commande(s) payée(s) en attente d'expédition sans date de paiement lisible : âge calculé sur les autres`;
}

/** Mesure lue, sans seuil décidé : valeur, statut UNKNOWN. */
function unqualifiedKpi(
  id: string,
  label: string,
  value: number,
  unit: string,
  certified = true,
): LiveExecutiveKpi {
  return { id, label, value, unit, status: 'UNKNOWN', source: 'db', certified };
}

export function toPaidLinesWithoutSupplierKpi(
  counts: SupplierLineCounts | null,
  windowDays: number,
): LiveExecutiveKpi {
  const id = 'paid_lines_without_supplier';
  const label = `Fournisseurs — lignes de commandes payées sans fournisseur enregistré (${windowDays} j)`;
  if (!counts) return unknownKpi(id, label);
  return unqualifiedKpi(id, label, counts.withoutSupplier, `/${counts.lines}`);
}

export function toPaidOrdersUnshippedKpi(
  counts: UnshippedCounts | null,
  windowDays: number,
): LiveExecutiveKpi {
  const id = 'paid_orders_unshipped';
  const label = `Logistique — commandes payées sans date d'expédition (${windowDays} j)`;
  if (!counts) return unknownKpi(id, label);
  return unqualifiedKpi(id, label, counts.unshipped, `/${counts.orders}`);
}

export function toDelaysAndReturnsKpi(
  counts: UnshippedCounts | null,
  now: Date,
  windowDays: number,
): LiveExecutiveKpi {
  const id = 'delays_and_returns';
  const label = `Logistique — âge de la plus ancienne commande payée non expédiée (${windowDays} j)`;
  if (!counts) return unknownKpi(id, label);
  if (counts.unshipped === 0) return unqualifiedKpi(id, label, 0, ' j');
  // Aucune date de paiement lisible parmi les commandes en attente : pas d'âge.
  if (counts.oldestPaidAt == null) return unknownKpi(id, label);
  return unqualifiedKpi(
    id,
    label,
    ageInDays(counts.oldestPaidAt, now),
    ' j',
    counts.undated === 0,
  );
}

export interface InvoiceRow {
  inv_ord_id: string | null;
}

export interface InvoiceCounts {
  orders: number;
  withoutInvoice: number;
}

/** Commandes sans aucune ligne de facture, parmi les identifiants donnés. */
export function countWithoutInvoice(
  orderIds: readonly string[],
  invoices: readonly InvoiceRow[],
): InvoiceCounts {
  const invoiced = new Set(invoices.map((row) => row.inv_ord_id));
  return {
    orders: orderIds.length,
    withoutInvoice: orderIds.filter((id) => !invoiced.has(id)).length,
  };
}

export function toBillingIntegrityKpi(
  counts: InvoiceCounts | null,
  windowDays: number,
): LiveExecutiveKpi {
  const id = 'billing_integrity';
  const label = `Finance — commandes payées sans facture (${windowDays} j)`;
  if (!counts) return unknownKpi(id, label);
  return unqualifiedKpi(id, label, counts.withoutInvoice, `/${counts.orders}`);
}

/** Âge de la plus récente date lue ; lecture absente ou aucune date lisible → pas de mesure. */
function ageKpi(
  id: string,
  label: string,
  dates: readonly unknown[] | null,
  now: Date,
): LiveExecutiveKpi {
  const latest = dates && latestInstant(dates);
  if (latest == null) return unknownKpi(id, label);
  return unqualifiedKpi(id, label, ageInDays(latest, now), ' j');
}

export function toLastPriceBatchAgeKpi(
  dates: readonly unknown[] | null,
  now: Date,
): LiveExecutiveKpi {
  const id = 'last_price_batch_age_days';
  return ageKpi(id, 'Pricing — âge du dernier lot de tarif validé', dates, now);
}

export function toGammeScoreAgeKpi(
  dates: readonly unknown[] | null,
  now: Date,
): LiveExecutiveKpi {
  const id = 'gamme_score_age_days';
  return ageKpi(
    id,
    'Stratégie — âge du dernier calcul du score des gammes',
    dates,
    now,
  );
}

export function toLegalPagesLastChangeKpi(
  dates: readonly unknown[] | null,
  now: Date,
): LiveExecutiveKpi {
  const id = 'legal_pages_last_change_days';
  return ageKpi(
    id,
    'Juridique — dernière modification enregistrée d’une page légale',
    dates,
    now,
  );
}
