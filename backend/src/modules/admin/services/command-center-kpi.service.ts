import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { TABLES } from '@repo/database-types';
import { OrderStatus } from '@repo/domain-commerce';
import { SupabaseBaseService } from '../../../database/services/supabase-base.service';
import {
  TrackingIntegrityService,
  TrackingIntegrityVerdictV1Schema,
  type TrackingIntegrityVerdictV1,
} from '../../analytics';
import {
  countDiagnosticToProduct,
  countLinesWithoutSupplier,
  countPagesGeneratingAtc,
  countUnshipped,
  countWithoutInvoice,
  diagnosticQualificationNote,
  firstVisitBySession,
  HUMAN_TRAFFIC_CLASS,
  ORDER_ID_FORMAT,
  toBillingIntegrityKpi,
  toDelaysAndReturnsKpi,
  toDiagnosticToProductKpi,
  toGammeScoreAgeKpi,
  toLastPriceBatchAgeKpi,
  toLegalPagesLastChangeKpi,
  toMetricReliabilityKpi,
  toPagesGeneratingAtcKpi,
  toPaidLinesWithoutSupplierKpi,
  toPaidOrdersUnshippedKpi,
  unshippedNote,
  type DiagnosticToProductCounts,
  type InvoiceCounts,
  type InvoiceRow,
  type SessionEventRow,
  type SupplierLineCounts,
  type SupplierLineRow,
} from './command-center-action-rules/department-kpi.rules';
import type {
  KpiReadFailure,
  LiveExecutiveKpi,
  LiveKpiMeasure,
} from './command-center-action-rules/live-kpi';

/**
 * Indicateurs MESURÉS en base pour le Command Center (`executive_kpis`, source `db`).
 *
 * Le snapshot committé ne porte que des indicateurs structurels (source `canon`) ;
 * CommandCenterReaderService ajoute ceux-ci à la requête, en mode `full` seulement
 * (même règle que CommandCenterActionsService : light/disabled n'exposent rien).
 *
 * KPI primaires de département (.spec/00-canon/ai-registry/agent-operating-map.yaml,
 * `kpi_primary`), chacun sur 30 jours glissants + la fenêtre précédente :
 *   - `payments_kept` (Ventes) : définition reprise de audit/sales-funnel-scorecard.md,
 *     commandes passées, payées puis non annulées. Lecture seule de ___xtr_order,
 *     cinq colonnes d'état + le motif d'annulation (ni montant, ni client) ; les
 *     motifs des annulations après paiement deviennent le constat du rapport
 *     (summarizeCancelReasons) ;
 *   - `metric_reliability` (Data), `pages_generating_atc` (Pages & SEO),
 *     `diagnostic_to_product` (Produit) : règles et définitions dans
 *     command-center-action-rules/department-kpi.rules.ts. Lecture seule du verdict
 *     TrackingIntegrityService et de __seo_event_log (session, date, page source).
 *
 * Mesures de département sans seuil décidé (computeDepartmentMeasures ; fiches de
 * fiabilité dans department-kpi.rules.ts) : fournisseurs, logistique et finance sur
 * les commandes payées de la même fenêtre de 30 jours ; âges du dernier lot de
 * tarif validé, du dernier calcul du score des gammes et de la dernière
 * modification d'une page légale. Identifiants, états et dates seulement.
 *
 * Source indisponible → value null + status UNKNOWN + avertissement journalisé,
 * jamais un zéro fabriqué. En PREPROD le backend lit en anon (ADR-028) et
 * ___xtr_order n'a qu'une policy service_role : la lecture lève 42501 → UNKNOWN.
 */

/** Les seules colonnes lues. */
export interface OrderPaymentRow {
  ord_ords_id: string | null;
  ord_is_pay: string | null;
  ord_date_pay: string | null;
  payment_confirmed: boolean | null;
  ord_cancel_date: string | null;
  /**
   * Texte libre : saisi par l'admin (order-actions.service.ts) ou posé quand le
   * client annule depuis son espace (orders.controller.ts).
   */
  ord_cancel_reason: string | null;
}

export type OrderPaymentOutcome = 'unpaid' | 'kept' | 'cancelled_after_payment';

export interface PaymentsKeptCounts {
  orders: number;
  paid: number;
  kept: number;
  cancelledAfterPayment: number;
}

/** Statuts que seul le paiement pose : '3' (mark_order_paid_atomic), '4' qui le suit, '5'. */
const PAID_STATUSES: ReadonlySet<string> = new Set([
  OrderStatus.AWAITING_SHIPPING_FEE,
  OrderStatus.SHIPPING_FEE_RECEIVED,
  OrderStatus.PAID,
]);

/**
 * '6' = annulation admin (order-actions.service.ts), hors canon @repo/domain-commerce
 * mais présent en base sur des commandes payées puis annulées (relevé du 2026-10-04).
 * L'ignorer les compterait comme gardées.
 */
const ADMIN_CANCELLED_STATUS = '6';

/**
 * « Payée » croise quatre signaux, aucun ne suffit seul (des commandes réellement
 * payées gardent ord_is_pay='0') : drapeau, date de paiement, payment_confirmed
 * (projection payment_truth de .spec/00-canon/commerce-runtime/authority-graph.yaml)
 * et statut posé par le paiement. « Annulée » : statut '2' ou '6', ou date d'annulation.
 */
export function classifyOrderPayment(
  row: OrderPaymentRow,
): OrderPaymentOutcome {
  const paid =
    row.ord_is_pay === '1' ||
    (row.ord_date_pay != null && row.ord_date_pay.trim() !== '') ||
    row.payment_confirmed === true ||
    (row.ord_ords_id != null && PAID_STATUSES.has(row.ord_ords_id));
  if (!paid) return 'unpaid';
  const cancelled =
    row.ord_ords_id === OrderStatus.CANCELLED ||
    row.ord_ords_id === ADMIN_CANCELLED_STATUS ||
    row.ord_cancel_date != null;
  return cancelled ? 'cancelled_after_payment' : 'kept';
}

export function countPaymentsKept(
  rows: readonly OrderPaymentRow[],
): PaymentsKeptCounts {
  const counts: PaymentsKeptCounts = {
    orders: rows.length,
    paid: 0,
    kept: 0,
    cancelledAfterPayment: 0,
  };
  for (const row of rows) {
    const outcome = classifyOrderPayment(row);
    if (outcome === 'unpaid') continue;
    counts.paid += 1;
    if (outcome === 'kept') counts.kept += 1;
    else counts.cancelledAfterPayment += 1;
  }
  return counts;
}

/**
 * Seuils repris du scorecard : aucune vente gardée = Critique ; une annulation
 * après paiement (argent encaissé puis rendu) = fuite → WARNING.
 */
export function toPaymentsKeptKpi(
  counts: PaymentsKeptCounts | null,
): LiveExecutiveKpi {
  const base = {
    id: 'payments_kept',
    label: `Ventes — paiements gardés / payés (${CommandCenterKpiService.WINDOW_DAYS} j)`,
    source: 'db' as const,
  };
  if (!counts) {
    return { ...base, value: null, status: 'UNKNOWN', certified: false };
  }
  const status =
    counts.kept === 0
      ? 'CRITICAL'
      : counts.cancelledAfterPayment > 0
        ? 'WARNING'
        : 'OK';
  return {
    ...base,
    value: counts.kept,
    unit: `/${counts.paid}`,
    status,
    certified: true,
  };
}

/** Motifs montrés au plus ; les suivants sont comptés, jamais tus. */
const MAX_CANCEL_REASONS = 3;

/**
 * Motif montrable : lettres, espaces, apostrophes, traits d'union, 60 caractères
 * au plus. Le motif est un texte libre et le rapport part dans le digest Hermes :
 * un chiffre, un « @ », un « / » ou toute autre ponctuation (numéro de commande,
 * téléphone, e-mail, lien) le rend non montrable — il est compté, pas montré.
 */
const SHOWABLE_REASON = /^[\p{L}'’ -]{1,60}$/u;

/** Regroupe les saisies qui ne diffèrent que par les espaces, la casse ou le point final. */
function normalizeCancelReason(raw: string | null): string {
  return (raw ?? '')
    .normalize('NFC')
    .replace(/\s+/g, ' ')
    .trim()
    .replace(/[.!…]+$/u, '')
    .trim()
    .toLowerCase();
}

/**
 * Motifs saisis sur les commandes annulées après paiement, du plus fréquent au
 * moins fréquent : « Annulations après paiement — motif saisi : « pas dispo » ×2,
 * sans motif ×1 ». null s'il n'y a aucune annulation après paiement. C'est un
 * constat (le motif tel que saisi), jamais une cause déduite.
 */
export function summarizeCancelReasons(
  rows: readonly OrderPaymentRow[],
): string | null {
  const counts = new Map<string, number>();
  let empty = 0;
  let masked = 0;
  for (const row of rows) {
    if (classifyOrderPayment(row) !== 'cancelled_after_payment') continue;
    const reason = normalizeCancelReason(row.ord_cancel_reason);
    if (reason === '') empty += 1;
    else if (!SHOWABLE_REASON.test(reason)) masked += 1;
    else counts.set(reason, (counts.get(reason) ?? 0) + 1);
  }
  if (counts.size === 0 && empty === 0 && masked === 0) return null;
  const ranked = [...counts].sort(
    ([a, x], [b, y]) => y - x || (a < b ? -1 : a > b ? 1 : 0),
  );
  const others = ranked
    .slice(MAX_CANCEL_REASONS)
    .reduce((sum, [, n]) => sum + n, 0);
  const parts = [
    ...ranked
      .slice(0, MAX_CANCEL_REASONS)
      .map(([reason, n]) => `« ${reason} » ×${n}`),
    ...(others ? [`autres motifs ×${others}`] : []),
    ...(empty ? [`sans motif ×${empty}`] : []),
    ...(masked ? [`motif masqué ×${masked}`] : []),
  ];
  return `Annulations après paiement — motif saisi : ${parts.join(', ')}`;
}

/** Réponse PostgREST réduite à ce que readAll contrôle. */
interface ReadResponse {
  data: unknown;
  error: { code?: string; message: string } | null;
  count: number | null;
}

type ReadOutcome<T> =
  | { data: T; failure?: never }
  | { data: null; failure: KpiReadFailure };

/** Applique `map` à une lecture réussie ; un échec garde sa cause. */
function mapOutcome<T, U>(
  read: ReadOutcome<T>,
  map: (data: T) => U,
): ReadOutcome<U> {
  return read.failure === undefined
    ? { data: map(read.data as T) }
    : { data: null, failure: read.failure };
}

function readFailures(
  current: ReadOutcome<unknown>,
  previous: ReadOutcome<unknown>,
): Pick<LiveKpiMeasure, 'read_failure' | 'previous_read_failure'> {
  return {
    ...(current.failure ? { read_failure: current.failure } : {}),
    ...(previous.failure ? { previous_read_failure: previous.failure } : {}),
  };
}

/**
 * Mesure de département sans seuil décidé : plus bas = mieux, aucune comparaison
 * avec une période précédente (un stock ou un âge n'a pas de fenêtre précédente
 * comparable).
 */
function departmentMeasure(
  kpi: LiveExecutiveKpi,
  windowDays: number,
  read: ReadOutcome<unknown>,
  observedCause: string | null = null,
): LiveKpiMeasure {
  return {
    ...measure(kpi, null, windowDays, observedCause),
    better: 'lower',
    ...(read.failure ? { read_failure: read.failure } : {}),
  };
}

/** Commande payée et gardée : les colonnes lues pour les mesures de département. */
interface PaidOrderRow {
  ord_id: string | null;
  ord_ords_id: string | null;
  ord_is_pay: string | null;
  ord_date_pay: string | null;
  payment_confirmed: boolean | null;
  ord_cancel_date: string | null;
  ord_date_ship: string | null;
}

function measure(
  kpi: LiveExecutiveKpi,
  previous: number | null,
  windowDays: number,
  observedCause: string | null = null,
): LiveKpiMeasure {
  return {
    kpi,
    window_days: windowDays,
    previous_value: kpi.value == null ? null : previous,
    better: 'higher',
    ...(kpi.value != null && observedCause
      ? { observed_cause: observedCause }
      : {}),
  };
}

@Injectable()
export class CommandCenterKpiService extends SupabaseBaseService {
  protected readonly logger = new Logger(CommandCenterKpiService.name);

  static readonly WINDOW_DAYS = 30;
  /** Plafond PostgREST : au-delà, la lecture serait tronquée et la mesure fausse. */
  private static readonly MAX_ROWS = 1000;
  /** Lots `in(session_id, …)` : un UUID ≈ 37 caractères, l'URL PostgREST est bornée. */
  private static readonly SESSION_CHUNK = 100;
  /** Lots `in(…)` d'identifiants de commande, même borne d'URL. */
  private static readonly ORDER_CHUNK = 100;
  /** Les âges ne portent sur aucune fenêtre : 0, pas une durée inventée. */
  private static readonly NO_WINDOW = 0;
  private static readonly SESSION_COLUMNS =
    'session_id:payload->>session_id, created_at';

  constructor(
    configService: ConfigService,
    private readonly trackingIntegrity: TrackingIntegrityService,
  ) {
    super(configService);
  }

  // `mode` typé string comme CommandCenterActionsService : importer
  // CommandCenterMode du reader créerait un cycle reader ↔ kpi.
  async computeLiveKpis(
    mode: string,
    now: Date = new Date(),
  ): Promise<LiveKpiMeasure[]> {
    if (mode !== 'full') return [];
    const days = CommandCenterKpiService.WINDOW_DAYS;
    const windowMs = days * 86_400_000;
    const sinceDate = new Date(now.getTime() - windowMs);
    const since = sinceDate.toISOString();
    const previousSince = new Date(now.getTime() - 2 * windowMs).toISOString();
    const [
      payments,
      paymentsBefore,
      verdict,
      verdictBefore,
      pages,
      pagesBefore,
      diagnostic,
      diagnosticBefore,
      departmentMeasures,
    ] = await Promise.all([
      this.readPaymentsKept(since),
      this.readPaymentsKept(previousSince, since),
      this.readTrackingVerdict(now),
      this.readTrackingVerdict(sinceDate),
      this.readPagesGeneratingAtc(since),
      this.readPagesGeneratingAtc(previousSince, since),
      this.readDiagnosticToProduct(since),
      this.readDiagnosticToProduct(previousSince, since),
      this.computeDepartmentMeasures(since, now),
    ]);

    // Le verdict porte sa propre fenêtre : la comparaison n'a de sens que si la
    // précédente s'arrête exactement où commence la courante.
    const verdictDays = verdict?.window.days ?? days;
    const verdictsContiguous =
      verdict != null && verdictBefore?.window.to === verdict.window.from;

    return [
      measure(
        toPaymentsKeptKpi(payments && countPaymentsKept(payments)),
        paymentsBefore ? countPaymentsKept(paymentsBefore).kept : null,
        days,
        payments && summarizeCancelReasons(payments),
      ),
      measure(
        toMetricReliabilityKpi(verdict, verdictDays),
        verdictsContiguous
          ? toMetricReliabilityKpi(verdictBefore, verdictDays).value
          : null,
        verdictDays,
      ),
      {
        ...measure(
          toPagesGeneratingAtcKpi(pages.data, days),
          pagesBefore.data,
          days,
        ),
        ...readFailures(pages, pagesBefore),
      },
      {
        ...measure(
          toDiagnosticToProductKpi(diagnostic.data, days),
          // Période précédente non qualifiée : pas de comparaison.
          diagnosticBefore.data &&
            diagnosticBefore.data.sessions > 0 &&
            diagnosticQualificationNote(diagnosticBefore.data) == null
            ? diagnosticBefore.data.reachedProduct
            : null,
          days,
          diagnosticQualificationNote(diagnostic.data),
        ),
        ...(diagnostic.data ? { sample_size: diagnostic.data.sessions } : {}),
        ...readFailures(diagnostic, diagnosticBefore),
      },
      ...departmentMeasures,
    ];
  }

  /**
   * Mesures de département sans seuil décidé. Chaque lecture est complète ou la
   * mesure qui en dépend est « pas de mesure » ; l'échec de l'une n'efface pas
   * les autres.
   */
  private async computeDepartmentMeasures(
    since: string,
    now: Date,
  ): Promise<LiveKpiMeasure[]> {
    const days = CommandCenterKpiService.WINDOW_DAYS;
    const none = CommandCenterKpiService.NO_WINDOW;
    const latest = { ascending: false, nullsFirst: false };
    const [orders, batches, scores, legal] = await Promise.all([
      this.readPaidOrderMeasures(since),
      // Noms de table littéraux : l'inventaire db-usage les rattache à ce service.
      this.readLatest(
        'last_price_batch_age_days',
        'price_import_batches',
        this.supabase
          .from('price_import_batches')
          .select('completed_at, started_at')
          // Import de tarif validé : mêmes critères que price-guard-signal.core.ts.
          .is('operation', null)
          .eq('status', 'COMMITTED')
          // started_at est toujours renseigné ; completed_at peut manquer.
          .order('started_at', latest)
          .limit(1),
        (row) => row.completed_at ?? row.started_at,
      ),
      this.readLatest(
        'gamme_score_age_days',
        '__quality_gamme_scores',
        this.supabase
          .from('__quality_gamme_scores')
          .select('computed_at')
          .order('computed_at', latest)
          .limit(1),
        (row) => row.computed_at,
      ),
      this.readLatest(
        'legal_pages_last_change_days',
        '___legal_pages',
        this.supabase
          .from('___legal_pages')
          .select('updated_at')
          .order('updated_at', latest)
          .limit(1),
        (row) => row.updated_at,
      ),
    ]);
    const shipments = orders.paid.data && countUnshipped(orders.paid.data);
    return [
      departmentMeasure(
        toPaidLinesWithoutSupplierKpi(orders.lines.data, days),
        days,
        orders.lines,
      ),
      departmentMeasure(
        toPaidOrdersUnshippedKpi(shipments, days),
        days,
        orders.paid,
      ),
      departmentMeasure(
        toDelaysAndReturnsKpi(shipments, now, days),
        days,
        orders.paid,
        unshippedNote(shipments),
      ),
      departmentMeasure(
        toBillingIntegrityKpi(orders.invoices.data, days),
        days,
        orders.invoices,
      ),
      departmentMeasure(
        toLastPriceBatchAgeKpi(batches.data, now),
        none,
        batches,
      ),
      departmentMeasure(toGammeScoreAgeKpi(scores.data, now), none, scores),
      departmentMeasure(
        toLegalPagesLastChangeKpi(legal.data, now),
        none,
        legal,
      ),
    ];
  }

  /**
   * Commandes payées et gardées passées depuis `from`, puis leurs lignes et
   * leurs factures. Lecture séparée de readPaymentsKept : elle ajoute
   * l'identifiant et la date d'expédition, sans le motif d'annulation.
   */
  private async readPaidOrderMeasures(from: string): Promise<{
    paid: ReadOutcome<PaidOrderRow[]>;
    lines: ReadOutcome<SupplierLineCounts>;
    invoices: ReadOutcome<InvoiceCounts>;
  }> {
    const kpi = 'paid_orders_unshipped';
    const read = await this.readAll<PaidOrderRow>(
      kpi,
      TABLES.xtr_order,
      this.supabase
        .from(TABLES.xtr_order)
        .select(
          'ord_id, ord_ords_id, ord_is_pay, ord_date_pay, payment_confirmed, ord_cancel_date, ord_date_ship',
          { count: 'exact' },
        )
        .gte('ord_date', from)
        .limit(CommandCenterKpiService.MAX_ROWS),
    );
    if (read.data === null) {
      const failed: ReadOutcome<never> = { data: null, failure: read.failure };
      return { paid: failed, lines: failed, invoices: failed };
    }
    const paid = read.data.filter(
      (row) =>
        classifyOrderPayment({ ...row, ord_cancel_reason: null }) === 'kept',
    );
    const ids = paid.map((row) => row.ord_id ?? '');
    const offFormat = ids.filter((id) => !ORDER_ID_FORMAT.test(id)).length;
    if (offFormat > 0) {
      // Un identifiant hors format ne part pas dans un filtre ; sans lui le
      // décompte serait partiel : pas de mesure plutôt qu'un chiffre minoré.
      this.logger.warn(
        `[command-center-kpi] paid_lines_without_supplier et billing_integrity indisponibles — ${offFormat} commande(s) payée(s) à l'identifiant absent ou hors format`,
      );
      const failed: ReadOutcome<never> = {
        data: null,
        failure: 'completeness_unverified',
      };
      return { paid: { data: paid }, lines: failed, invoices: failed };
    }
    const max = CommandCenterKpiService.MAX_ROWS;
    const [lines, invoiced] = await Promise.all([
      this.readByOrder<SupplierLineRow>(
        'paid_lines_without_supplier',
        TABLES.xtr_order_line,
        ids,
        (chunk) =>
          this.supabase
            .from(TABLES.xtr_order_line)
            .select('orl_spl_id', { count: 'exact' })
            .in('orl_ord_id', chunk)
            .limit(max),
      ),
      this.readByOrder<InvoiceRow>(
        'billing_integrity',
        TABLES.xtr_invoice,
        ids,
        (chunk) =>
          this.supabase
            .from(TABLES.xtr_invoice)
            .select('inv_ord_id', { count: 'exact' })
            .in('inv_ord_id', chunk)
            .limit(max),
      ),
    ]);
    return {
      paid: { data: paid },
      lines: mapOutcome(lines, countLinesWithoutSupplier),
      invoices: mapOutcome(invoiced, (rows) => countWithoutInvoice(ids, rows)),
    };
  }

  /** Lignes rattachées aux commandes données, lues par lots ; aucune commande → aucune lecture. */
  private async readByOrder<T>(
    kpi: string,
    source: string,
    orderIds: readonly string[],
    query: (chunk: string[]) => PromiseLike<ReadResponse>,
  ): Promise<ReadOutcome<T[]>> {
    const rows: T[] = [];
    const size = CommandCenterKpiService.ORDER_CHUNK;
    for (let i = 0; i < orderIds.length; i += size) {
      const read = await this.readAll<T>(
        kpi,
        source,
        query(orderIds.slice(i, i + size)),
      );
      if (read.data === null) return read;
      rows.push(...read.data);
    }
    return { data: rows };
  }

  /**
   * Date de la ligne la plus récente d'une table : le tri est fait en base
   * (`order` décroissant, `limit(1)`), une seule ligne revient. Table vide →
   * aucune date, donc pas de mesure.
   */
  private async readLatest(
    kpi: string,
    source: string,
    query: PromiseLike<ReadResponse>,
    pick: (row: Record<string, string | null>) => string | null,
  ): Promise<ReadOutcome<(string | null)[]>> {
    const read = await this.readRows<Record<string, string | null>>(
      kpi,
      source,
      query,
    );
    return mapOutcome(read, ({ rows }) => rows.map(pick));
  }

  /** Commandes passées dans [from, to) ; `to` absent = jusqu'à maintenant. */
  private async readPaymentsKept(
    from: string,
    to?: string,
  ): Promise<OrderPaymentRow[] | null> {
    // ord_date est un texte ISO-8601 UTC (100 % des lignes au 2026-10-04) : l'ordre
    // lexical est l'ordre chronologique.
    let query = this.supabase
      .from(TABLES.xtr_order)
      .select(
        'ord_ords_id, ord_is_pay, ord_date_pay, payment_confirmed, ord_cancel_date, ord_cancel_reason',
        { count: 'exact' },
      )
      .gte('ord_date', from);
    if (to) query = query.lt('ord_date', to);
    const result = await this.readAll<OrderPaymentRow>(
      'payments_kept',
      TABLES.xtr_order,
      query.limit(CommandCenterKpiService.MAX_ROWS),
    );
    return result.data;
  }

  /** Verdict Data → Ventes à la date `at` ; hors contrat ou en échec → null. */
  private async readTrackingVerdict(
    at: Date,
  ): Promise<TrackingIntegrityVerdictV1 | null> {
    try {
      const parsed = TrackingIntegrityVerdictV1Schema.safeParse(
        await this.trackingIntegrity.evaluate(at),
      );
      if (parsed.success) return parsed.data;
      this.logger.warn(
        `[command-center-kpi] metric_reliability indisponible — verdict hors contrat (${parsed.error.issues.map((i) => i.message).join(' ; ')})`,
      );
    } catch (e) {
      this.logger.warn(
        `[command-center-kpi] metric_reliability indisponible — ${e instanceof Error ? e.message : String(e)}`,
      );
    }
    return null;
  }

  private async readPagesGeneratingAtc(
    from: string,
    to?: string,
  ): Promise<ReadOutcome<number>> {
    const rows = await this.readEvents<{ source_url: string | null }>(
      'pages_generating_atc',
      'r2_add_to_cart',
      'source_url:payload->>source_url',
      from,
      to,
    );
    return rows.data === null
      ? { data: null, failure: rows.failure }
      : { data: countPagesGeneratingAtc(rows.data) };
  }

  /**
   * Sessions humaines seulement (`traffic_class = 'human'`, posé à la réception
   * par FunnelEventsController). Les visites sans classe de la période sont
   * comptées à part : elles rendent la période « non qualifiée ».
   */
  private async readDiagnosticToProduct(
    from: string,
    to?: string,
  ): Promise<ReadOutcome<DiagnosticToProductCounts>> {
    const unclassified = await this.countUnclassified(
      'diagnostic_to_product',
      'diag_hub_view',
      from,
      to,
    );
    if (unclassified.data === null)
      return { data: null, failure: unclassified.failure };
    const visits = await this.readEvents<SessionEventRow>(
      'diagnostic_to_product',
      'diag_hub_view',
      CommandCenterKpiService.SESSION_COLUMNS,
      from,
      to,
      undefined,
      true,
    );
    if (visits.data === null) return { data: null, failure: visits.failure };
    const { firstVisit, malformedSessions } = firstVisitBySession(visits.data);
    if (malformedSessions > 0) {
      this.logger.warn(
        `[command-center-kpi] diagnostic_to_product — ${malformedSessions} session(s) écartée(s) : identifiant hors du format de l'émetteur`,
      );
    }
    const sessions = [...firstVisit.keys()];
    const views: SessionEventRow[] = [];
    const chunk = CommandCenterKpiService.SESSION_CHUNK;
    // Budget cumulé, pas par lot : chaque lecture n'a droit qu'aux lignes
    // restantes ; au-delà elle est incomplète, donc UNKNOWN (readAll). Les
    // sessions viennent d'une lecture bornée à MAX_ROWS : au plus
    // MAX_ROWS / SESSION_CHUNK lectures.
    for (let i = 0; i < sessions.length; i += chunk) {
      const rows = await this.readEvents<SessionEventRow>(
        'diagnostic_to_product',
        'r2_view',
        CommandCenterKpiService.SESSION_COLUMNS,
        from,
        to,
        {
          sessions: sessions.slice(i, i + chunk),
          budget: CommandCenterKpiService.MAX_ROWS - views.length,
        },
        true,
      );
      if (rows.data === null) return { data: null, failure: rows.failure };
      views.push(...rows.data);
    }
    return {
      data: {
        ...countDiagnosticToProduct(firstVisit, views),
        unclassifiedVisits: unclassified.data,
      },
    };
  }

  /** Nombre exact d'événements `eventType` de [from, to) sans classe de trafic. */
  private async countUnclassified(
    kpi: string,
    eventType: string,
    from: string,
    to?: string,
  ): Promise<ReadOutcome<number>> {
    const source = `__seo_event_log (${eventType}, sans classe)`;
    let query = this.supabase
      .from('__seo_event_log')
      .select('id', { count: 'exact', head: true })
      .eq('event_type', eventType)
      .gte('created_at', from)
      .is('payload->>traffic_class', null);
    if (to) query = query.lt('created_at', to);
    try {
      const { error, count } = await query;
      if (error) {
        this.logger.warn(
          `[command-center-kpi] ${kpi} indisponible — lecture ${source} en échec (${error.code ?? 'sans code'} : ${error.message})`,
        );
        return {
          data: null,
          failure: error.code === '42501' ? 'access_denied' : 'read_failed',
        };
      }
      if (count == null || !Number.isSafeInteger(count)) {
        this.logger.warn(
          `[command-center-kpi] ${kpi} indisponible — lecture ${source} sans compte exact`,
        );
        return { data: null, failure: 'completeness_unverified' };
      }
      return { data: count };
    } catch {
      this.logger.warn(
        `[command-center-kpi] ${kpi} indisponible — lecture ${source} rejetée (read_failed)`,
      );
      return { data: null, failure: 'read_failed' };
    }
  }

  /**
   * Événements `eventType` créés dans [from, to). `bySession` restreint aux
   * sessions données, dans la limite du budget de lignes restant ; `humanOnly`
   * aux événements classés humains à la réception.
   */
  private readEvents<T>(
    kpi: string,
    eventType: string,
    columns: string,
    from: string,
    to?: string,
    bySession?: { sessions: string[]; budget: number },
    humanOnly = false,
  ): Promise<ReadOutcome<T[]>> {
    let query = this.supabase
      // Nom littéral : l'inventaire db-usage (build-db-usage-map.js) le rattache à ce service.
      .from('__seo_event_log')
      .select(columns, { count: 'exact' })
      .eq('event_type', eventType)
      .gte('created_at', from);
    if (to) query = query.lt('created_at', to);
    if (bySession) query = query.in('payload->>session_id', bySession.sessions);
    if (humanOnly)
      query = query.eq('payload->>traffic_class', HUMAN_TRAFFIC_CLASS);
    return this.readAll<T>(
      kpi,
      `__seo_event_log (${eventType})`,
      query.limit(bySession?.budget ?? CommandCenterKpiService.MAX_ROWS),
    );
  }

  /**
   * Lecture complète ou rien : erreur, ou `count` exact ≠ lignes reçues (plafond
   * PostgREST) → cause typée et avertissement, jamais une mesure partielle.
   */
  private async readAll<T>(
    kpi: string,
    source: string,
    query: PromiseLike<ReadResponse>,
  ): Promise<ReadOutcome<T[]>> {
    const read = await this.readRows<T>(kpi, source, query);
    if (read.data === null) return { data: null, failure: read.failure };
    const { rows, count } = read.data;
    if (count !== rows.length) {
      this.logger.warn(
        `[command-center-kpi] ${kpi} indisponible — lecture ${source} incomplète (${rows.length} lignes reçues sur ${count ?? 'un total inconnu'})`,
      );
      return {
        data: null,
        failure:
          count != null && Number.isSafeInteger(count) && count > rows.length
            ? 'incomplete'
            : 'completeness_unverified',
      };
    }
    return { data: rows };
  }

  /** Lignes et total d'une lecture ; erreur ou rejet → cause typée et avertissement. */
  private async readRows<T>(
    kpi: string,
    source: string,
    query: PromiseLike<ReadResponse>,
  ): Promise<ReadOutcome<{ rows: T[]; count: number | null }>> {
    let response: ReadResponse;
    try {
      response = await query;
    } catch (cause: unknown) {
      // A rejected read must not discard the other KPI/window results.
      const failure: KpiReadFailure =
        cause !== null &&
        typeof cause === 'object' &&
        'code' in cause &&
        cause.code === '42501'
          ? 'access_denied'
          : 'read_failed';
      this.logger.warn(
        `[command-center-kpi] ${kpi} indisponible — lecture ${source} rejetée (${failure})`,
      );
      return { data: null, failure };
    }
    const { data, error, count } = response;
    if (error) {
      this.logger.warn(
        `[command-center-kpi] ${kpi} indisponible — lecture ${source} en échec (${error.code ?? 'sans code'} : ${error.message})`,
      );
      return {
        data: null,
        failure: error.code === '42501' ? 'access_denied' : 'read_failed',
      };
    }
    return { data: { rows: (data ?? []) as T[], count } };
  }
}
