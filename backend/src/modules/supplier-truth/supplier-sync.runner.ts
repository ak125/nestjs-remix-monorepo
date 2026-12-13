import { Injectable, Logger } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { getErrorMessage } from '@common/utils/error.utils';
import {
  assertNever,
  batchStatus,
  classifyCounts,
  publicErrorMessage,
  tally,
  type SupplierOutcome,
  type SyncStage,
} from './domain/sync-outcome';
import {
  SupplierTruthRepository,
  type WorkingSetRef,
} from './supplier-truth.repository';
import {
  SupplierSyncProcessor,
  SyncInterruptedError,
  type EventSink,
  noopSink,
} from './supplier-sync.processor';
import {
  listConnectableSuppliers,
  type SupplierConnectorConfig,
} from './connectors/supplier-registry';
import type {
  SupplierConnector,
  SupplierCredentials,
} from './connectors/supplier-connector.interface';
import { InoshopConnector } from './connectors/inoshop.connector';
import { CalConnector } from './connectors/cal.connector';

/**
 * Orchestrates one full sync cycle: bounded working-set → each connectable
 * supplier → connector login → processor.syncRefs. Connector factory and
 * credential resolver are injected so this is unit-testable without HTTP/env.
 *
 * Anti-ban: refs come from the bounded working-set only (never full catalog).
 */

export type ConnectorFactory = (
  cfg: SupplierConnectorConfig,
) => SupplierConnector;
export type CredResolver = (
  cfg: SupplierConnectorConfig,
) => SupplierCredentials | null;

/** Default factory: real connectors per platform. */
export const defaultConnectorFactory: ConnectorFactory = (cfg) => {
  switch (cfg.platform) {
    case 'inoshop':
      return new InoshopConnector({
        supplierId: cfg.supplierId,
        baseUrl: cfg.baseUrl,
      });
    case 'cal':
      return new CalConnector({
        supplierId: cfg.supplierId,
        baseUrl: cfg.baseUrl,
      });
    default:
      throw new Error(`No connector for platform ${cfg.platform}`);
  }
};

/** Default resolver: read credentials from env by the registry's env var NAMES. */
export const envCredResolver: CredResolver = (cfg) => {
  const user = process.env[cfg.credEnv.userKey];
  const password = process.env[cfg.credEnv.passKey];
  return user && password ? { user, password } : null;
};

/**
 * Per-supplier refs cap per run — anti-ban guard bounding how many references a
 * single run queries against a supplier portal (each ref = one authenticated
 * portal query). Env-overridable via `SUPPLIER_SYNC_MAX_REFS_PER_RUN`; the
 * working-set is already bounded upstream, this caps the per-supplier slice so a
 * large overlap can't hammer a portal in one pass (refs cycle across runs via TTL).
 */
const DEFAULT_MAX_REFS_PER_RUN = 50;
export function envMaxRefsPerRun(): number {
  const raw = Number(process.env.SUPPLIER_SYNC_MAX_REFS_PER_RUN);
  return Number.isInteger(raw) && raw > 0 ? raw : DEFAULT_MAX_REFS_PER_RUN;
}

export interface RunSummary {
  suppliersRun: number;
  /** Supplier pass threw (brand lookup, connector, auth, site down, write) — NOT idle. */
  suppliersFailed: number;
  /** Benign skip: no credentials configured, or none of the working-set brands carried. */
  suppliersSkipped: number;
  refs: number;
  /** Rows appended to the canonical `supplier_offer_snapshot` this run. */
  offersInserted: number;
}

type IdentifiedOutcome = SupplierOutcome & { supplierId: string };

@Injectable()
export class SupplierSyncRunner {
  private readonly logger = new Logger(SupplierSyncRunner.name);

  constructor(
    private readonly repo: SupplierTruthRepository,
    private readonly processor: SupplierSyncProcessor,
    private readonly connectorFactory: ConnectorFactory = defaultConnectorFactory,
    private readonly credResolver: CredResolver = envCredResolver,
    private readonly emit: EventSink = noopSink,
    private readonly maxRefsPerRun: number = envMaxRefsPerRun(),
  ) {}

  async runSync(): Promise<RunSummary> {
    const runId = randomUUID();
    const workingSet = await this.repo.getWorkingSet();
    const outcomes: IdentifiedOutcome[] = [];
    if (workingSet.length > 0) {
      for (const cfg of listConnectableSuppliers()) {
        const outcome = await this.syncSupplier(cfg, workingSet, runId);
        outcomes.push({ supplierId: cfg.supplierId, ...outcome });
      }
    }
    this.reportBatch(runId, outcomes);
    return { refs: workingSet.length, ...tally(outcomes) };
  }

  /** Un fournisseur en erreur ne doit ni arrêter les suivants ni perdre le bilan. */
  private async syncSupplier(
    cfg: SupplierConnectorConfig,
    workingSet: WorkingSetRef[],
    runId: string,
  ): Promise<SupplierOutcome> {
    const creds = this.credResolver(cfg);
    if (!creds) {
      this.logger.warn(
        `skip ${cfg.supplierName} (${cfg.supplierId}): no credentials in env`,
      );
      return { kind: 'skipped', reason: 'no_credentials' };
    }

    let stage: SyncStage = 'brand_lookup';
    let connector: SupplierConnector | undefined;
    try {
      // Only query this supplier for the brands it actually carries
      // (DistriCash does not sell every brand/family/piece — ___xtr_supplier_link_pm).
      const carriedBrands = new Set(
        await this.repo.getSupplierLinkedBrands(cfg.supplierId),
      );
      const carriedRefs = [
        ...new Set(
          workingSet
            .filter((w) => w.pmId != null && carriedBrands.has(w.pmId))
            .map((w) => w.ref),
        ),
      ];
      // Anti-ban: cap the per-supplier portal queries for this run; the rest
      // refresh on subsequent runs (TTL-driven). No silent drop — logged.
      const refs = carriedRefs.slice(0, this.maxRefsPerRun);
      if (carriedRefs.length > refs.length) {
        this.logger.log(
          `${cfg.supplierName}: capping ${carriedRefs.length} carried refs to ${refs.length} this run (SUPPLIER_SYNC_MAX_REFS_PER_RUN=${this.maxRefsPerRun})`,
        );
      }
      if (refs.length === 0) {
        this.logger.log(
          `skip ${cfg.supplierName}: none of the working-set brands are carried`,
        );
        return { kind: 'skipped', reason: 'no_carried_brand' };
      }

      stage = 'connector_init';
      connector = this.connectorFactory(cfg);
      stage = 'login';
      await connector.login(creds);
      stage = 'sync';
      const res = await this.processor.syncRefs(connector, refs);
      this.logger.log(
        `synced ${cfg.supplierName}: ${res.offersInserted} offers, ${res.unresolved} unresolved`,
      );
      return classifyCounts(res);
    } catch (e) {
      const error = publicErrorMessage(getErrorMessage(e), [creds.password]);
      const offersInserted =
        e instanceof SyncInterruptedError ? e.counts.offersInserted : 0;
      this.logger.error(
        `sync failed for ${cfg.supplierName} (${stage}): ${error}`,
      );
      // A broken connector must be observable, NOT conflated into the benign
      // suppliersSkipped counter (no silent fallback). Distinct count + event.
      this.emit('supplier.sync.connector_failed', {
        supplierId: cfg.supplierId,
        supplierName: cfg.supplierName,
        connector: cfg.platform,
        error,
        runId,
        stage,
      });
      return { kind: 'failed', stage, error, offersInserted };
    } finally {
      await this.closeQuietly(cfg, connector, creds);
    }
  }

  /** Une fermeture en erreur est signalée ; elle ne change pas l'issue du passage. */
  private async closeQuietly(
    cfg: SupplierConnectorConfig,
    connector: SupplierConnector | undefined,
    creds: SupplierCredentials,
  ): Promise<void> {
    try {
      await connector?.close?.();
    } catch (e) {
      this.logger.warn(
        `close failed for ${cfg.supplierName}: ${publicErrorMessage(getErrorMessage(e), [creds.password])}`,
      );
    }
  }

  /**
   * Publie l'état du lot. Le job Bull se termine même en échec total : c'est cet
   * événement, au niveau ERROR du sink, qui le rend visible.
   */
  private reportBatch(
    runId: string,
    outcomes: readonly IdentifiedOutcome[],
  ): void {
    const status = batchStatus(outcomes);
    const payload = { runId, status, outcomes };
    switch (status) {
      case 'failed':
        this.emit('supplier.sync.run_failed', payload);
        break;
      case 'partial':
        this.emit('supplier.sync.run_partial', payload);
        break;
      case 'succeeded':
      case 'no_eligible_target':
        this.logger.log(`supplier.sync.run ${JSON.stringify(payload)}`);
        break;
      default:
        assertNever(status);
    }
  }
}
