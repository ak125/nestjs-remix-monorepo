/**
 * L3 — Dry-run orchestration (pure core), with UPSERT (recovery + re-price).
 *
 * Matches each parsed import line against (a) existing price rows → UPDATE, or
 * (b) catalog pieces with no price row → INSERT (recovery of lost/never-set
 * prices, e.g. the Valeo/Magneti regression). Recomputes the chain (L1),
 * validates it (L2), produces an explainable report. Pure — zero I/O.
 *
 * Margin resolution:
 *   - UPDATE, PRESERVE_EXISTING (default): keep the row's existing marge.
 *   - UPDATE/INSERT, marge from convention (MARGE_ON_NET) or APPLY_GRID line.
 *   - INSERT with no marge: fall back to the L4 grid (resolveGridMargePct); if
 *     no rule matches → explicit reject (NO_MARGIN_FOR_INSERT), never a default.
 *
 * One file, one write per piece: lines are grouped by resolved piece over the whole
 * file. Strictly identical occurrences are written once; any divergence sends the
 * piece to review (DIVERGENT_TARGET), whatever the order of the lines.
 *
 * MANUAL_OVERRIDE / FROZEN rows are never modified. A tariff activates the row
 * (pri_dispo→'1'); a recovered INSERT is active from the start.
 */
import {
  computeVenteHtCents,
  computeVenteTtcCents,
  computeMargePct,
  DEFAULT_TVA_RATE,
} from './pricing-formula.service';
import {
  validatePriceChain,
  type InvariantOptions,
} from './pricing-invariants.service';
import type { Derivation, ParseConfidence } from './supplier-profile.service';

export const PROTECTED_STATES = ['MANUAL_OVERRIDE', 'FROZEN'] as const;
export const DEFAULT_OUTLIER_PCT = 30;

export type MarginMode = 'PRESERVE_EXISTING' | 'APPLY_GRID';
export type Operation = 'INSERT' | 'UPDATE';

/** The piece is targeted by lines that do not say the same thing: nothing is written. */
export const DIVERGENT_TARGET = 'DIVERGENT_TARGET';
/** The current sale price is 0: a percentage is undefined, review in euros required. */
export const PREVIOUS_PRICE_ZERO = 'PREVIOUS_PRICE_ZERO';
/** Reject reasons an owner approval can lift, line by line (nothing else can). */
export const APPROVABLE_REASONS: readonly string[] = [
  'DELTA_EXCEEDS_MAX',
  PREVIOUS_PRICE_ZERO,
];

/**
 * Price state read for the computation, sent back with an UPDATE: the database
 * refuses the row if any of these values changed before the write.
 * Raw `pieces_price` values (euros, NULL kept), not the defaults used to compute.
 */
export interface ExpectedPriceState {
  achat_ht: number | string | null;
  marge: number | string | null;
  vente_ht: number | string | null;
  frais_port_ht: number | string | null;
  frais_supp_ht: number | string | null;
  tva: number | string | null;
}

/** One price change approved by the owner: this piece, from this price, to this one. */
export interface ApprovedDelta {
  oldVenteHtCents: number;
  newVenteHtCents: number;
}

export interface ImportLine {
  key: string;
  /** Full source row, to tell a strict repetition from a divergent line. */
  sourceSignature?: string;
  matchedBy: 'REF' | 'EAN';
  achatHtCents: number;
  margePct?: number;
  grosHtCents?: number;
  remisePct?: number;
  confidence: ParseConfidence;
  derivation: Derivation;
  parseError?: string;
}

/** Existing price row (UPDATE target). */
export interface ExistingPriceRow {
  priPieceIdI: number;
  priType: string;
  achatHtCents: number;
  margePct: number;
  venteHtCents: number;
  venteTtcCents: number;
  fraisPortHtCents: number;
  fraisSuppHtCents: number;
  tvaRate: number;
  pricingState: string;
  qtySold12m: number;
  dispo: string;
  expected: ExpectedPriceState;
}

/** Catalog piece with no price row (INSERT/recovery target). */
export interface CatalogPiece {
  priPieceIdI: number;
}

export interface DryRunRow {
  key: string;
  priPieceIdI?: number;
  matched: boolean;
  operation?: Operation;
  confidence: ParseConfidence;
  derivationUsed?: Derivation;
  marginSource?: 'existing' | 'import' | 'grid';
  appliedMargePct?: number;
  /** Values of THIS source line: the commit writes them, it never looks a line up again. */
  achatHtCents?: number;
  grosHtCents?: number;
  remisePct?: number;
  expected?: ExpectedPriceState;
  oldVenteHtCents?: number;
  newVenteHtCents?: number;
  oldVenteTtcCents?: number;
  newVenteTtcCents?: number;
  deltaVenteHtCents?: number;
  outlier?: boolean;
  willActivate?: boolean;
  rejected?: boolean;
  rejectReason?: string;
  skippedState?: string;
  /** Strict repetition of a line already kept for the same piece: not written again. */
  duplicate?: boolean;
  /** Change above the limit, accepted because the owner approved these exact amounts. */
  deltaApproved?: boolean;
}

export interface DryRunReport {
  marginMode: MarginMode;
  matchedCount: number;
  insertedCount: number;
  updatedCount: number;
  unmatchedCount: number;
  rejectedCount: number;
  outlierCount: number;
  skippedStateCount: number;
  duplicateCount: number;
  divergentCount: number;
  activatedCount: number;
  unmatchedKeys: string[];
  totalDeltaVenteHtCents: number;
  estimatedRevenueDeltaCents: number;
  rows: DryRunRow[];
}

export interface DryRunOptions {
  marginMode?: MarginMode;
  outlierPct?: number;
  invariants?: InvariantOptions;
  /**
   * Commercial activation mode for the eventual commit (owner doctrine 2026-06-04).
   * false (default) = PENDING: the commit puts cost only, pieces stay non-sellable
   * → willActivate is always false. true = activate (pri_dispo='1'). Makes the
   * preview's activatedCount truthful instead of always predicting activation.
   */
  activate?: boolean;
  /** Owner-approved changes by piece id. Set by the service only, never from a request. */
  approvedDeltas?: ReadonlyMap<number, ApprovedDelta>;
  /**
   * L4 grid resolver → the final floored/capped vente_HT (cents) for a cost, or
   * null if no rule matches. Used for APPLY_GRID and for INSERT rows lacking a
   * file marge. Returns the strategy result (floor + cap already applied).
   */
  resolveGridVenteHt?: (costCents: number) => number | null;
}

const lineSignature = (l: ImportLine): string =>
  JSON.stringify([
    l.key,
    l.achatHtCents,
    l.margePct ?? null,
    l.grosHtCents ?? null,
    l.remisePct ?? null,
    l.parseError ?? null,
    l.sourceSignature ?? null,
  ]);

/**
 * Pieces targeted by lines that are not strictly identical, over the whole file.
 * An unreadable line counts when its reference resolves to the piece.
 */
function findDivergentTargets(
  lines: readonly ImportLine[],
  pieceIdOf: (key: string) => number | undefined,
): Set<number> {
  const first = new Map<number, string>();
  const divergent = new Set<number>();
  for (const l of lines) {
    const pieceId = pieceIdOf(l.key);
    if (pieceId == null) continue;
    const signature = lineSignature(l);
    const known = first.get(pieceId);
    if (known === undefined) first.set(pieceId, signature);
    else if (known !== signature) divergent.add(pieceId);
  }
  return divergent;
}

export function computeDryRun(
  lines: readonly ImportLine[],
  existingByKey: ReadonlyMap<string, ExistingPriceRow>,
  catalogByKey: ReadonlyMap<string, CatalogPiece>,
  opts: DryRunOptions = {},
): DryRunReport {
  const marginMode = opts.marginMode ?? 'PRESERVE_EXISTING';
  const outlierPct = opts.outlierPct ?? DEFAULT_OUTLIER_PCT;
  const rows: DryRunRow[] = [];

  let matchedCount = 0;
  let insertedCount = 0;
  let updatedCount = 0;
  let rejectedCount = 0;
  let outlierCount = 0;
  let skippedStateCount = 0;
  let duplicateCount = 0;
  let divergentCount = 0;
  let activatedCount = 0;
  let totalDeltaVenteHtCents = 0;
  let estimatedRevenueDeltaCents = 0;
  const unmatchedKeys: string[] = [];
  const divergent = findDivergentTargets(
    lines,
    (key) => (existingByKey.get(key) ?? catalogByKey.get(key))?.priPieceIdI,
  );
  const seen = new Set<number>();

  for (const line of lines) {
    if (line.parseError) {
      rejectedCount++;
      rows.push({
        key: line.key,
        matched: false,
        confidence: line.confidence,
        rejected: true,
        rejectReason: line.parseError,
      });
      continue;
    }

    const existing = existingByKey.get(line.key);
    const catalog = existing ? undefined : catalogByKey.get(line.key);
    if (!existing && !catalog) {
      unmatchedKeys.push(line.key);
      rows.push({ key: line.key, matched: false, confidence: line.confidence });
      continue;
    }

    const operation: Operation = existing ? 'UPDATE' : 'INSERT';
    const priPieceIdI = existing ? existing.priPieceIdI : catalog!.priPieceIdI;

    if (
      existing &&
      (PROTECTED_STATES as readonly string[]).includes(existing.pricingState)
    ) {
      skippedStateCount++;
      rows.push({
        key: line.key,
        priPieceIdI,
        matched: true,
        operation,
        confidence: line.confidence,
        skippedState: existing.pricingState,
      });
      continue;
    }

    if (divergent.has(priPieceIdI)) {
      rejectedCount++;
      divergentCount++;
      rows.push({
        key: line.key,
        priPieceIdI,
        matched: true,
        operation,
        confidence: line.confidence,
        rejected: true,
        rejectReason: DIVERGENT_TARGET,
      });
      continue;
    }
    if (seen.has(priPieceIdI)) {
      duplicateCount++;
      rows.push({
        key: line.key,
        priPieceIdI,
        matched: true,
        operation,
        confidence: line.confidence,
        duplicate: true,
      });
      continue;
    }
    seen.add(priPieceIdI);

    const fraisPort = existing?.fraisPortHtCents ?? 0;
    const fraisSupp = existing?.fraisSuppHtCents ?? 0;
    const tvaRate = existing?.tvaRate || DEFAULT_TVA_RATE;
    const dispo = existing?.dispo ?? '0';

    // Resolve vente_HT per the margin policy.
    //   APPLY_GRID                          → grid (floor/cap applied by resolver)
    //   file marge (convention/import)       → marge from the line
    //   UPDATE, no file marge                → preserve existing marge
    //   INSERT, no file marge                → grid; else explicit reject
    let newVenteHtCents: number;
    let appliedMargePct: number;
    let marginSource: DryRunRow['marginSource'];
    const useGrid =
      marginMode === 'APPLY_GRID' ||
      (operation === 'INSERT' && line.margePct == null);

    if (useGrid) {
      const gridVente = opts.resolveGridVenteHt?.(line.achatHtCents) ?? null;
      if (gridVente == null) {
        rejectedCount++;
        rows.push({
          key: line.key,
          priPieceIdI,
          matched: true,
          operation,
          confidence: line.confidence,
          rejected: true,
          rejectReason:
            operation === 'INSERT' ? 'NO_MARGIN_FOR_INSERT' : 'NO_GRID_RULE',
        });
        continue;
      }
      newVenteHtCents = gridVente;
      appliedMargePct = computeMargePct(line.achatHtCents, gridVente);
      marginSource = 'grid';
    } else if (line.margePct != null) {
      appliedMargePct = line.margePct;
      marginSource = 'import';
      newVenteHtCents = computeVenteHtCents(line.achatHtCents, appliedMargePct);
    } else {
      appliedMargePct = existing!.margePct; // PRESERVE_EXISTING (UPDATE only — INSERT handled above)
      marginSource = 'existing';
      newVenteHtCents = computeVenteHtCents(line.achatHtCents, appliedMargePct);
    }

    const newVenteTtcCents = computeVenteTtcCents(
      newVenteHtCents,
      fraisPort,
      fraisSupp,
      tvaRate,
    );
    const deltaVenteHtCents = existing
      ? newVenteHtCents - existing.venteHtCents
      : newVenteHtCents;

    const approved = opts.approvedDeltas?.get(priPieceIdI);
    const deltaApproved =
      !!existing &&
      approved?.oldVenteHtCents === existing.venteHtCents &&
      approved.newVenteHtCents === newVenteHtCents;

    const reasons: string[] = validatePriceChain(
      {
        achatHtCents: line.achatHtCents,
        venteHtCents: newVenteHtCents,
        venteTtcCents: newVenteTtcCents,
        margePct: computeMargePct(line.achatHtCents, newVenteHtCents),
        tvaRate,
        // Delta guard only applies to UPDATE (an INSERT has no prior price).
        currentVenteHtCents: existing?.venteHtCents,
      },
      { ...opts.invariants, allowDeltaOverride: deltaApproved },
    ).map((v) => v.code);
    if (existing && existing.venteHtCents <= 0 && !deltaApproved) {
      reasons.push(PREVIOUS_PRICE_ZERO);
    }

    const outlier =
      !!existing &&
      existing.venteHtCents > 0 &&
      (Math.abs(deltaVenteHtCents) / existing.venteHtCents) * 100 > outlierPct;

    const row: DryRunRow = {
      key: line.key,
      priPieceIdI,
      matched: true,
      operation,
      confidence: line.confidence,
      derivationUsed: line.derivation,
      marginSource,
      appliedMargePct,
      achatHtCents: line.achatHtCents,
      grosHtCents: line.grosHtCents,
      remisePct: line.remisePct,
      expected: existing?.expected,
      deltaApproved,
      oldVenteHtCents: existing?.venteHtCents,
      newVenteHtCents,
      oldVenteTtcCents: existing?.venteTtcCents,
      newVenteTtcCents,
      deltaVenteHtCents,
      outlier,
      willActivate: (opts.activate ?? false) && dispo !== '1',
    };

    matchedCount++;
    if (outlier) outlierCount++;
    if (reasons.length > 0) {
      rejectedCount++;
      row.rejected = true;
      row.rejectReason = reasons.join(',');
    } else {
      if (operation === 'INSERT') insertedCount++;
      else updatedCount++;
      if (row.willActivate) activatedCount++;
      if (existing) {
        totalDeltaVenteHtCents += deltaVenteHtCents;
        estimatedRevenueDeltaCents +=
          (newVenteTtcCents - existing.venteTtcCents) * existing.qtySold12m;
      }
    }
    rows.push(row);
  }

  return {
    marginMode,
    matchedCount,
    insertedCount,
    updatedCount,
    unmatchedCount: unmatchedKeys.length,
    rejectedCount,
    outlierCount,
    skippedStateCount,
    duplicateCount,
    divergentCount,
    activatedCount,
    unmatchedKeys,
    totalDeltaVenteHtCents,
    estimatedRevenueDeltaCents,
    rows,
  };
}
