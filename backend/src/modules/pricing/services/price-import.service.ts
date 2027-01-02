/**
 * L3 — Price import lifecycle (NestJS orchestration).
 *
 * Wires RAW persistence, profile resolution (L0.5), the pure dry-run core, and
 * the chunked atomic commit / LIFO rollback (server-side functions). All DB I/O
 * goes through PricingRepository; the computation stays in the pure modules.
 *
 * Logs carry correlation IDs (batchId/rawId) per the observability contract.
 */
import {
  BadRequestException,
  ConflictException,
  Injectable,
  Logger,
} from '@nestjs/common';
import { createHash } from 'node:crypto';
import { centsToEur } from './pricing-formula.service';
import {
  resolveCanonicalInputs,
  resolveProfile,
  ProfileError,
} from './supplier-profile.service';
import {
  APPROVABLE_REASONS,
  computeDryRun,
  type ApprovedDelta,
  type CatalogPiece,
  type DryRunOptions,
  type DryRunReport,
  type DryRunRow,
  type ExistingPriceRow,
  type ImportLine,
} from './price-import.dry-run';
import {
  computeStrategyVenteHt,
  type PricingRule,
} from './pricing-strategy.service';
import {
  PricingRepository,
  type CommitChunkResult,
  type CommitRowPayload,
} from './pricing.repository';
import {
  DEFAULT_DELTA_MAX_PCT,
  DEFAULT_MAX_MARGE_PCT,
} from './pricing-invariants.service';
import { countInvariantRejections } from './price-guard-signal.core';
import { normalizeSupplierReference } from '../utils/normalize-supplier-reference';
import { SupplierTruthRepository } from '../../supplier-truth';

const CHUNK_SIZE = 5000;
const UNPARSED_KEY = '(unparsed)';

export interface ImportRequest {
  supplierId: string;
  /** Brand (pri_pm_id) the file targets — the matching scope. */
  brandPmId: string;
  sourceFile?: string;
  fileRows: Record<string, string>[];
  operator?: string;
  options?: DryRunOptions;
  /**
   * Commercial activation gate (owner doctrine 2026-06-04). Default false = PENDING:
   * the commit puts the cost in base but does NOT make pieces sellable
   * (INSERT → pri_dispo='0' + pending_stock_check; UPDATE → dispo preserved).
   * true = activate (pri_dispo='1') — only for portal-CONFIRMED refs, owner-gated.
   * See supplier-brand-price-load-procedure.md §Garde-fou storefront.
   */
  activate?: boolean;
  /**
   * Effective date of the supplier tariff (`YYYY-MM-DD`). Required by
   * {@link PriceImportService.commit}: it is written to `pieces_price.pri_date_from`
   * on each committed row, with the real supplier (`pri_frs`). Rows outside the
   * commit are not touched. Ignored by the dry-run.
   */
  tariffDate?: string;
}

/** One price change above the limit, as shown by the dry-run. */
export interface DeltaApprovalLine extends ApprovedDelta {
  pieceIdI: number;
}

/**
 * Owner agreement to go past the 30 % limit. It names the exact lines and the
 * exact simulation (`batchId` of the commit + `projectionChecksum`): any change in
 * the file, the options or the prices in base voids it. The service checks this
 * link; that the agreement was really given is attested by the operator, and
 * `approvedBy` / `reference` are kept on the batch.
 */
export interface DeltaApproval {
  approvedBy: string;
  /** Where the agreement can be read (date and place of the owner's message). */
  reference: string;
  projectionChecksum: string;
  lines: DeltaApprovalLine[];
}

const TARIFF_DATE_RE = /^(\d{4})-(\d{2})-(\d{2})$/;

/**
 * `YYYY-MM-DD` → `YYYY-MM-DDT00:00:00.000Z` (format of the historical
 * `pri_date_from` values). Throws on a missing or impossible date: the commit
 * never invents a tariff date.
 */
export function toPriDateFrom(tariffDate: string | undefined): string {
  const m = TARIFF_DATE_RE.exec((tariffDate ?? '').trim());
  if (!m) {
    throw new BadRequestException(
      'tariffDate (YYYY-MM-DD) is required to commit an import',
    );
  }
  const iso = `${m[1]}-${m[2]}-${m[3]}T00:00:00.000Z`;
  const d = new Date(iso);
  if (Number.isNaN(d.getTime()) || d.toISOString() !== iso) {
    throw new BadRequestException(
      `tariffDate ${tariffDate} is not a valid date`,
    );
  }
  return iso;
}

/** Refuses request options that would loosen a price guard (stricter ones are fine). */
export function assertNoLoosenedGuard(options: DryRunOptions = {}): void {
  const inv = options.invariants ?? {};
  const above = (v: unknown, max: number) =>
    v != null && !(typeof v === 'number' && v >= 0 && v <= max);
  const refused = [
    inv.allowDeltaOverride ? 'allowDeltaOverride' : null,
    above(inv.deltaMaxPct, DEFAULT_DELTA_MAX_PCT) ? 'deltaMaxPct' : null,
    above(inv.maxMargePct, DEFAULT_MAX_MARGE_PCT) ? 'maxMargePct' : null,
    inv.tvaWhitelist != null ? 'tvaWhitelist' : null,
  ].filter((o) => o !== null);
  if (refused.length > 0) {
    throw new BadRequestException(
      `options.invariants.${refused.join(', ')}: a price guard cannot be loosened by an option. ` +
        'Above the variation limit, commit with deltaApproval (exact lines of the simulation)',
    );
  }
}

const isApprovable = (r: DryRunRow): boolean =>
  r.rejected === true &&
  (r.rejectReason ?? '')
    .split(',')
    .every((c) => APPROVABLE_REASONS.includes(c));

/** Pure: the lines only an owner agreement can let through. */
export function linesNeedingApproval(
  report: Pick<DryRunReport, 'rows'>,
): DeltaApprovalLine[] {
  return report.rows.filter(isApprovable).map((r) => ({
    pieceIdI: r.priPieceIdI!,
    oldVenteHtCents: r.oldVenteHtCents!,
    newVenteHtCents: r.newVenteHtCents!,
  }));
}

/** Pure: fingerprint of everything a simulation would write or refuse. */
export function projectionChecksum(
  report: Pick<DryRunReport, 'rows'>,
  activate: boolean,
): string {
  const rows = report.rows.map((r) => [
    r.key,
    r.priPieceIdI ?? null,
    r.operation ?? null,
    r.achatHtCents ?? null,
    r.grosHtCents ?? null,
    r.remisePct ?? null,
    r.appliedMargePct ?? null,
    r.oldVenteHtCents ?? null,
    r.newVenteHtCents ?? null,
    r.newVenteTtcCents ?? null,
    r.rejectReason ?? null,
    r.skippedState ?? null,
    r.duplicate ?? false,
  ]);
  return createHash('sha256')
    .update(JSON.stringify({ activate, rows }))
    .digest('hex');
}

/**
 * Pure: the approved changes, or a refusal. The simulation must be the approved
 * one and each line must be one that needs the approval, at the same amounts.
 */
export function resolveApprovedDeltas(
  base: Pick<DryRunReport, 'rows'>,
  checksum: string,
  approval: DeltaApproval,
): Map<number, ApprovedDelta> {
  if (approval.projectionChecksum !== checksum) {
    throw new ConflictException(
      'deltaApproval: prices, file or options changed since the approved simulation. Run a new dry-run',
    );
  }
  const needed = new Map(
    linesNeedingApproval(base).map((l) => [l.pieceIdI, l]),
  );
  const approved = new Map<number, ApprovedDelta>();
  for (const l of approval.lines) {
    const n = needed.get(l.pieceIdI);
    if (
      !n ||
      n.oldVenteHtCents !== l.oldVenteHtCents ||
      n.newVenteHtCents !== l.newVenteHtCents
    ) {
      throw new ConflictException(
        `deltaApproval: piece ${l.pieceIdI} does not match a line of the simulation awaiting approval`,
      );
    }
    approved.set(l.pieceIdI, n);
  }
  return approved;
}

/**
 * Pure: committable dry-run rows → RPC payloads, each stamped with the tariff's
 * real supplier and date. Rejected, unmatched, repeated and state-skipped rows are
 * left out. Every value comes from the validated row itself.
 */
export function buildCommitPayloads(
  report: DryRunReport,
  brandPmId: string,
  stamp: { frs: string; dateFrom: string },
): CommitRowPayload[] {
  const payloads: CommitRowPayload[] = [];
  for (const r of report.rows) {
    if (
      !r.matched ||
      r.rejected ||
      r.skippedState ||
      r.duplicate ||
      r.newVenteHtCents == null ||
      r.operation == null ||
      r.achatHtCents == null ||
      r.priPieceIdI == null
    )
      continue;
    payloads.push({
      piece_id_i: r.priPieceIdI,
      pri_type: '0',
      operation: r.operation,
      pm_id: brandPmId,
      gros_ht: centsToEur(r.grosHtCents ?? 0),
      remise: r.remisePct ?? 0,
      achat_ht: centsToEur(r.achatHtCents),
      marge: r.appliedMargePct ?? 0,
      vente_ht: centsToEur(r.newVenteHtCents),
      vente_ttc: centsToEur(r.newVenteTtcCents ?? 0),
      frs: stamp.frs,
      date_from: stamp.dateFrom,
      ...(r.operation === 'UPDATE' ? { expected: r.expected } : {}),
    });
  }
  return payloads;
}

@Injectable()
export class PriceImportService {
  private readonly logger = new Logger(PriceImportService.name);

  constructor(
    private readonly repo: PricingRepository,
    /** Only reader of `___xtr_supplier` (ast-grep commerce-no-direct-supplier-read). */
    private readonly supplierTruth: SupplierTruthRepository,
  ) {}

  /**
   * Label written to `pieces_price.pri_frs` (`___xtr_supplier.spl_name` of
   * `spl_id = supplierId`), via the supplier directory of SupplierTruthModule.
   * Null when the id is unknown: the commit is refused, no default label.
   */
  private async supplierLabel(supplierId: string): Promise<string | null> {
    const directory = await this.supplierTruth.getSupplierDirectory();
    for (const entry of directory.values()) {
      if (entry.splId === supplierId.trim()) return entry.nom;
    }
    return null;
  }

  private hashRows(rows: Record<string, string>[]): string {
    return createHash('sha256').update(JSON.stringify(rows)).digest('hex');
  }

  private async buildLines(req: ImportRequest): Promise<ImportLine[]> {
    const profiles = await this.repo.fetchProfiles(req.supplierId);
    const profile = resolveProfile(profiles, { supplierId: req.supplierId });
    if (!profile) {
      throw new BadRequestException(
        `No active supplier_price_profile for supplier "${req.supplierId}" (author one before import)`,
      );
    }
    return req.fileRows.map((row): ImportLine => {
      const sourceSignature = JSON.stringify(
        Object.entries(row).sort(([a], [b]) => (a < b ? -1 : 1)),
      );
      try {
        const c = resolveCanonicalInputs(row, profile);
        return {
          sourceSignature,
          key: profile.keyField === 'EAN' && c.ean ? c.ean : c.ref || c.ean,
          matchedBy: profile.keyField === 'EAN' && c.ean ? 'EAN' : 'REF',
          achatHtCents: c.achatHtCents,
          margePct: c.margePct,
          grosHtCents: c.grosHtCents,
          remisePct: c.remisePct,
          confidence: c.confidence,
          derivation: profile.derivation,
        };
      } catch (e) {
        const reason = e instanceof ProfileError ? e.message : 'parse error';
        const rawRef = row[profile.columnMapping.ref?.column ?? ''];
        return {
          sourceSignature,
          // normalized like a readable line: it must be recognized as the same piece
          key: normalizeSupplierReference(rawRef) || rawRef || UNPARSED_KEY,
          matchedBy: 'REF',
          achatHtCents: 0,
          confidence: 'AMBIGUOUS_MAPPING',
          derivation: profile.derivation,
          parseError: reason,
        };
      }
    });
  }

  /** L4 grid resolver → floored/capped vente_HT for a cost, or null if no rule. */
  private makeGridResolver(
    rules: PricingRule[],
  ): (costCents: number) => number | null {
    return (costCents: number) => {
      const res = computeStrategyVenteHt(rules, {
        costCents,
        customerType: 'B2C',
      });
      return res ? res.venteHtCents : null;
    };
  }

  /**
   * Match + compute the report. Fetches the brand catalog ONLY when some lines
   * are not found among existing price rows (recovery/INSERT case) — avoids a
   * 200K+ row catalog scan for a pure re-price (e.g. Bosch).
   *
   * A line found only through the catalog is a first offer ONLY if the piece has
   * no price row. The price row can carry another reference than the catalog, and
   * the commit writes by piece id: without this lookup, a live price would be
   * replaced as an INSERT, without the delta guard, the existing margin, the fees
   * or the protected states.
   */
  private async computeReport(
    req: ImportRequest,
    lines: ImportLine[],
    approval?: DeltaApproval,
  ): Promise<DryRunReport> {
    const existing = await this.repo.fetchExistingByBrand(req.brandPmId);
    const needCatalog = lines.some(
      (l) => l.key !== UNPARSED_KEY && !existing.has(l.key),
    );
    const catalog: ReadonlyMap<string, CatalogPiece> = needCatalog
      ? await this.repo.fetchCatalogByBrand(req.brandPmId)
      : new Map();
    await this.linkPricedCatalogPieces(lines, existing, catalog);
    const rules = await this.repo.fetchRules();
    const opts: DryRunOptions = {
      ...req.options,
      activate: req.activate ?? false, // preview reflects the activation mode (default PENDING)
      resolveGridVenteHt: this.makeGridResolver(rules),
      approvedDeltas: undefined, // never taken from the request
    };
    const base = computeDryRun(lines, existing, catalog, opts);
    if (!approval) return base;
    const approvedDeltas = resolveApprovedDeltas(
      base,
      projectionChecksum(base, opts.activate ?? false),
      approval,
    );
    return computeDryRun(lines, existing, catalog, { ...opts, approvedDeltas });
  }

  /**
   * Adds to `existing` the price row of every line matched by catalog reference
   * whose piece is already priced, so the dry-run handles it as an UPDATE.
   */
  private async linkPricedCatalogPieces(
    lines: ImportLine[],
    existing: Map<string, ExistingPriceRow>,
    catalog: ReadonlyMap<string, CatalogPiece>,
  ): Promise<void> {
    const pieceIdByKey = new Map<string, number>();
    for (const l of lines) {
      if (existing.has(l.key)) continue;
      const piece = catalog.get(l.key);
      if (piece) pieceIdByKey.set(l.key, piece.priPieceIdI);
    }
    if (pieceIdByKey.size === 0) return;
    const priced = await this.repo.fetchExistingByPieceIds([
      ...new Set(pieceIdByKey.values()),
    ]);
    let linked = 0;
    for (const [key, pieceId] of pieceIdByKey) {
      const row = priced.get(pieceId);
      if (!row) continue;
      existing.set(key, row);
      linked++;
    }
    if (linked > 0) {
      this.logger.log(
        `[PRICING_IMPORT] ${linked} catalog-matched line(s) already priced under another reference: handled as UPDATE`,
      );
    }
  }

  /**
   * The approval must name the batch of its own simulation: same supplier, same
   * file, not committed yet, same projection. Nothing is written before this check.
   */
  private async checkApproval(
    batchId: string,
    req: ImportRequest,
    approval: DeltaApproval,
  ): Promise<void> {
    const filled = (v: unknown) => typeof v === 'string' && v.trim() !== '';
    if (
      !filled(approval.approvedBy) ||
      !filled(approval.reference) ||
      !filled(approval.projectionChecksum) ||
      !Array.isArray(approval.lines) ||
      approval.lines.length === 0
    ) {
      throw new BadRequestException(
        'deltaApproval requires approvedBy, reference, projectionChecksum and lines',
      );
    }
    const batch = await this.repo.getBatchSummary(batchId);
    if (
      !batch ||
      batch.status !== 'DRY_RUN_OK' ||
      batch.supplierId !== req.supplierId ||
      batch.sourceFileHash !== this.hashRows(req.fileRows) ||
      batch.checksum !== approval.projectionChecksum
    ) {
      throw new ConflictException(
        `deltaApproval: batch ${batchId} is not the approved simulation of this file`,
      );
    }
  }

  /** Dry-run: persist RAW, open a batch, compute the report. No price writes. */
  async dryRun(req: ImportRequest): Promise<{
    batchId: string;
    report: DryRunReport;
    /** To quote in `deltaApproval`, with the approved lines. */
    projectionChecksum: string;
    needingApproval: DeltaApprovalLine[];
  }> {
    assertNoLoosenedGuard(req.options);
    const sourceHash = this.hashRows(req.fileRows);
    const lines = await this.buildLines(req);
    const rawId = await this.repo.insertRaw({
      supplierId: req.supplierId,
      sourceFile: req.sourceFile ?? null,
      sourceHash,
      rawPayload: null,
      rowCount: req.fileRows.length,
    });
    const batchId = await this.repo.createBatch({
      supplierId: req.supplierId,
      rawId,
      sourceFile: req.sourceFile ?? null,
      sourceFileHash: sourceHash,
      operator: req.operator ?? null,
    });
    const report = await this.computeReport(req, lines);
    const checksum = projectionChecksum(report, req.activate ?? false);
    const needingApproval = linesNeedingApproval(report);
    // failed_rows = lignes refusées par le garde-fou des prix : état lu par le
    // producteur du rapport du matin (price-guard-signal.core, mandat EI).
    await this.repo.setBatchStatus(batchId, 'DRY_RUN_OK', {
      checksum, // the file itself is identified by source_file_hash
      failed_rows: countInvariantRejections(report),
    });
    this.logger.log(
      `[PRICING_IMPORT] dry-run batchId=${batchId} rawId=${rawId} matched=${report.matchedCount} ` +
        `(insert=${report.insertedCount} update=${report.updatedCount}) unmatched=${report.unmatchedCount} ` +
        `rejected=${report.rejectedCount} outliers=${report.outlierCount} divergent=${report.divergentCount} duplicates=${report.duplicateCount} needingApproval=${needingApproval.length} activated=${report.activatedCount} ` +
        `ΔventeHT_cents=${report.totalDeltaVenteHtCents} ΔCA_cents=${report.estimatedRevenueDeltaCents}`,
    );
    return { batchId, report, projectionChecksum: checksum, needingApproval };
  }

  /** Commit: chunked atomic upsert under the COMMITTING mutex. */
  async commit(
    batchId: string,
    req: ImportRequest & { deltaApproval?: DeltaApproval },
  ): Promise<CommitChunkResult> {
    assertNoLoosenedGuard(req.options);
    // Tariff date and real supplier are written on every committed row: refuse
    // the commit before any write when either is missing (no default value).
    const dateFrom = toPriDateFrom(req.tariffDate);
    const frs = await this.supplierLabel(req.supplierId);
    if (!frs) {
      throw new BadRequestException(
        `supplier ${req.supplierId} has no label in ___xtr_supplier: commit refused`,
      );
    }

    const approval = req.deltaApproval;
    if (approval) await this.checkApproval(batchId, req, approval);

    const lines = await this.buildLines(req);
    const report = await this.computeReport(req, lines, approval);

    const payloads = buildCommitPayloads(report, req.brandPmId, {
      frs,
      dateFrom,
    });
    await this.repo.assertCommitChecksDeployed(req.supplierId);

    // Acquire the per-supplier mutex (partial unique index rejects a concurrent one).
    // An approval is recorded on the batch before the first price is written.
    const approvalTrace = approval
      ? `dérogation variation : ${approval.approvedBy.trim()} (${approval.reference.trim()}), ${approval.lines.length} pièce(s)`
      : null;
    await this.repo.setBatchStatus(
      batchId,
      'COMMITTING',
      approvalTrace
        ? {
            operator: [req.operator, approvalTrace].filter(Boolean).join(' | '),
          }
        : {},
    );
    if (approvalTrace) {
      this.logger.warn(`[PRICING_IMPORT] batchId=${batchId} ${approvalTrace}`);
    }
    const totals = { committed: 0, skipped: 0, missing: 0, conflicts: 0 };
    try {
      for (let seq = 0, i = 0; i < payloads.length; i += CHUNK_SIZE, seq++) {
        const slice = payloads.slice(i, i + CHUNK_SIZE);
        const chunkId = await this.repo.createChunk(
          batchId,
          seq,
          i,
          i + slice.length,
        );
        const res = await this.repo.commitChunk({
          batchId,
          chunkId,
          supplier: req.supplierId,
          operator: req.operator ?? null,
          rows: slice,
          activate: req.activate ?? false, // default PENDING: cost only, not sellable
        });
        totals.committed += res.committed;
        totals.skipped += res.skipped;
        totals.missing += res.missing;
        totals.conflicts += res.conflicts;
      }
      await this.repo.setBatchStatus(batchId, 'COMMITTED', {
        committed_rows: totals.committed,
        failed_rows: countInvariantRejections(report),
        completed_at: new Date().toISOString(),
      });
      this.logger.log(
        `[PRICING_IMPORT] commit batchId=${batchId} frs=${frs} dateFrom=${dateFrom} committed=${totals.committed} skipped=${totals.skipped} missing=${totals.missing} conflicts=${totals.conflicts}`,
      );
      if (totals.conflicts > 0) {
        this.logger.warn(
          `[PRICING_IMPORT] batchId=${batchId} ${totals.conflicts} row(s) refused: the price in base is not the one used for the computation. Run a new dry-run before retrying`,
        );
      }
    } catch (e) {
      await this.repo.setBatchStatus(batchId, 'FAILED', {
        completed_at: new Date().toISOString(),
      });
      this.logger.error(
        `[PRICING_IMPORT] commit FAILED batchId=${batchId}: ${(e as Error).message}`,
      );
      throw e;
    }
    return totals;
  }

  async rollback(
    batchId: string,
    supplierId: string,
  ): Promise<{ restored: number; superseded: number }> {
    const res = await this.repo.rollbackBatch(batchId, supplierId);
    this.logger.log(
      `[PRICING_ROLLBACK] batchId=${batchId} restored=${res.restored} superseded=${res.superseded}`,
    );
    return res;
  }
}
