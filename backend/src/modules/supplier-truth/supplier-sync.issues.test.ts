import { Logger } from '@nestjs/common';
import type { ConfigService } from '@nestjs/config';
import { Socket } from 'node:net';
import { SupplierSyncJobProcessor } from './supplier-sync.job.processor';
import { SupplierSyncProcessor } from './supplier-sync.processor';
import { SupplierSyncRunner } from './supplier-sync.runner';
import type {
  OfferSnapshotInsert,
  SupplierTruthRepository,
} from './supplier-truth.repository';
import type {
  SupplierConnector,
  SupplierObservation,
} from './connectors/supplier-connector.interface';

/**
 * Issues d'un passage de synchronisation, de la file au dépôt : job processor,
 * runner et processor réels ; seuls les connecteurs et le dépôt sont des
 * doubles. Données synthétiques, aucun portail, aucune base.
 */

const DCA = '71';
const CAL = '19';
const PASSWORD = 'mot-de-passe-synthetique';

// Toute ouverture de socket (HTTP, Supabase, Redis, navigateur) fait échouer la suite.
const connect = jest
  .spyOn(Socket.prototype, 'connect')
  .mockImplementation(() => {
    throw new Error('réseau interdit dans cette suite');
  });

let logs: string[];
beforeEach(() => {
  jest.useFakeTimers({ now: new Date('2026-12-13T09:00:00Z') });
  logs = [];
  for (const level of ['log', 'warn', 'error'] as const) {
    jest
      .spyOn(Logger.prototype, level)
      .mockImplementation((...args: unknown[]) => {
        logs.push(`${level} ${String(args[0])}`);
      });
  }
});
afterEach(() => {
  jest.useRealTimers();
  expect(connect).not.toHaveBeenCalled();
});
afterAll(() => connect.mockRestore());

const lu = (
  supplierId: string,
  rawRef: string,
  o: Partial<SupplierObservation> = {},
): SupplierObservation => ({
  supplierId,
  rawRef,
  available: true,
  delayDays: null,
  sourceVerifiedAt: null,
  freshnessProvenance: 'CONNECTOR_FETCHED',
  parseError: false,
  priceBuyHt: 10,
  priceBaseHt: 20,
  remisePct: 50,
  ...o,
});
/** Ce que les connecteurs émettent quand une référence n'a pas pu être lue. */
const illisible = (supplierId: string, rawRef: string) =>
  lu(supplierId, rawRef, {
    available: false,
    parseError: true,
    priceBuyHt: null,
    priceBaseHt: null,
    remisePct: null,
  });

function connecteur(
  supplierId: string,
  o: Partial<SupplierConnector> = {},
): SupplierConnector {
  return {
    supplierId,
    platform: supplierId === DCA ? 'inoshop' : 'cal',
    login: jest.fn(async () => {}),
    fetchAvailability: jest.fn(async (refs: string[]) =>
      refs.map((ref) => lu(supplierId, ref)),
    ),
    close: jest.fn(async () => {}),
    ...o,
  };
}

const rejette = (error: unknown) =>
  jest.fn(async () => {
    throw error;
  });

interface Montage {
  connecteurs?: Record<string, SupplierConnector>;
  refs?: string[];
  marques?: (supplierId: string) => number[];
  actif?: boolean;
  creds?: boolean;
  insertOffer?: (offer: OfferSnapshotInsert) => Promise<void>;
  getWorkingSet?: () => Promise<{ ref: string; pmId: number }[]>;
}

function monter(m: Montage = {}) {
  const connecteurs = m.connecteurs ?? {
    [DCA]: connecteur(DCA),
    [CAL]: connecteur(CAL),
  };
  const offres: OfferSnapshotInsert[] = [];
  const evenements: { name: string; payload: Record<string, unknown> }[] = [];
  const emit = (name: string, payload: Record<string, unknown>) => {
    evenements.push({ name, payload });
  };
  const repo = {
    getWorkingSet: jest.fn(
      m.getWorkingSet ??
        (async () =>
          (m.refs ?? ['REF1', 'REF2']).map((ref) => ({ ref, pmId: 59 }))),
    ),
    getSupplierLinkedBrands: jest.fn(async (id: string) =>
      m.marques ? m.marques(id) : [59],
    ),
    resolveRefToPieceIds: jest.fn(async (ref: string) => [
      Number(ref.replace(/\D/g, '')),
    ]),
    insertOffer: jest.fn(async (offer: OfferSnapshotInsert) => {
      await m.insertOffer?.(offer);
      offres.push(offer);
    }),
  };
  const fabrique = jest.fn(
    (cfg: { supplierId: string }) => connecteurs[cfg.supplierId],
  );
  const depot = repo as unknown as SupplierTruthRepository;
  const runner = new SupplierSyncRunner(
    depot,
    new SupplierSyncProcessor(depot, emit),
    fabrique,
    () => (m.creds === false ? null : { user: 'u', password: PASSWORD }),
    emit,
    50,
  );
  const config = {
    get: () => (m.actif === false ? 'false' : 'true'),
  } as unknown as ConfigService;
  return {
    job: new SupplierSyncJobProcessor(runner, config),
    repo,
    fabrique,
    connecteurs,
    offres,
    evenements,
    noms: () => evenements.map((e) => e.name),
  };
}

describe('synchronisation fournisseurs : issues d’un passage', () => {
  it('1. désactivée, job déjà en file : aucun connecteur, aucune lecture, aucune écriture', async () => {
    const t = monter({ actif: false });
    await expect(t.job.handle()).resolves.toEqual({
      skipped: 'SUPPLIER_TRUTH_SYNC_ENABLED!=true',
    });
    expect(t.fabrique).not.toHaveBeenCalled();
    expect(t.repo.getWorkingSet).not.toHaveBeenCalled();
    expect(t.repo.insertOffer).not.toHaveBeenCalled();
  });

  it.each([
    ['aucune référence', { refs: [] }, 0, 0],
    ['aucune marque portée', { marques: () => [] }, 2, 2],
    ['aucun identifiant', { creds: false }, 2, 2],
  ] as [string, Montage, number, number][])(
    '2. aucune cible éligible (%s) : compteurs à zéro, aucun échec',
    async (_cas, montage, refs, suppliersSkipped) => {
      const t = monter(montage);
      await expect(t.job.handle()).resolves.toEqual({
        suppliersRun: 0,
        suppliersFailed: 0,
        suppliersSkipped,
        refs,
        offersInserted: 0,
      });
      expect(t.fabrique).not.toHaveBeenCalled();
      expect(t.evenements).toEqual([]);
      expect(logs.join('\n')).toContain('"status":"no_eligible_target"');
    },
  );

  it('3. deux succès : compteurs et format de RunSummary', async () => {
    const t = monter();
    await expect(t.job.handle()).resolves.toEqual({
      suppliersRun: 2,
      suppliersFailed: 0,
      suppliersSkipped: 0,
      refs: 2,
      offersInserted: 4,
    });
    expect(t.evenements).toEqual([]);
    expect(logs.join('\n')).toContain('"status":"succeeded"');
  });

  it('4. un succès et un délai dépassé : succès conservé, aucune fausse rupture', async () => {
    const t = monter({
      connecteurs: {
        [DCA]: connecteur(DCA),
        [CAL]: connecteur(CAL, {
          fetchAvailability: rejette(new Error('Timeout 30000ms exceeded.')),
        }),
      },
    });
    await expect(t.job.handle()).resolves.toEqual({
      suppliersRun: 1,
      suppliersFailed: 1,
      suppliersSkipped: 0,
      refs: 2,
      offersInserted: 2,
    });
    expect(t.offres.map((o) => [o.supplier_id, o.available])).toEqual([
      [DCA, true],
      [DCA, true],
    ]);
    expect(t.evenements.at(-1)).toMatchObject({
      name: 'supplier.sync.run_partial',
      payload: {
        status: 'partial',
        outcomes: [
          { supplierId: DCA, kind: 'succeeded' },
          { supplierId: CAL, kind: 'failed', stage: 'sync' },
        ],
      },
    });
  });

  it('5. tous les connecteurs échouent : un événement par fournisseur, le job se termine', async () => {
    const t = monter({
      connecteurs: {
        [DCA]: connecteur(DCA, { login: rejette(new Error('portail 503')) }),
        [CAL]: connecteur(CAL, { login: rejette(new Error('portail 503')) }),
      },
    });
    await expect(t.job.handle()).resolves.toMatchObject({
      suppliersRun: 0,
      suppliersFailed: 2,
      offersInserted: 0,
    });
    expect(
      t.noms().filter((n) => n === 'supplier.sync.connector_failed'),
    ).toHaveLength(2);
    expect(t.noms().at(-1)).toBe('supplier.sync.run_failed');
    expect(t.offres).toEqual([]);
  });

  it('5 bis. portail muet après connexion : compteurs inchangés, lot signalé en échec, aucune rupture affirmée', async () => {
    const muet = (id: string) =>
      connecteur(id, {
        fetchAvailability: async (refs) => refs.map((r) => illisible(id, r)),
      });
    const t = monter({ connecteurs: { [DCA]: muet(DCA), [CAL]: muet(CAL) } });
    await expect(t.job.handle()).resolves.toMatchObject({
      suppliersRun: 2,
      suppliersFailed: 0,
      offersInserted: 4,
    });
    expect(t.offres.every((o) => o.parse_confidence === 'UNKNOWN')).toBe(true);
    expect(t.evenements).toMatchObject([
      {
        name: 'supplier.sync.run_failed',
        payload: { outcomes: [{ kind: 'unreadable' }, { kind: 'unreadable' }] },
      },
    ]);
  });

  it('6. authentification refusée : une seule tentative', async () => {
    const t = monter({
      connecteurs: {
        [DCA]: connecteur(DCA),
        [CAL]: connecteur(CAL, { login: rejette(new Error('login refusé')) }),
      },
    });
    await t.job.handle();
    expect(t.connecteurs[CAL].login).toHaveBeenCalledTimes(1);
    expect(t.connecteurs[CAL].fetchAvailability).not.toHaveBeenCalled();
    expect(t.evenements).toMatchObject([
      {
        name: 'supplier.sync.connector_failed',
        payload: { supplierId: CAL, stage: 'login', error: 'login refusé' },
      },
      { name: 'supplier.sync.run_partial' },
    ]);
  });

  it('6 bis. réponse mal formée : cause visible, aucune relance', async () => {
    const fetchAvailability = rejette(new Error('réponse invalide : marq'));
    const t = monter({
      connecteurs: {
        [DCA]: connecteur(DCA),
        [CAL]: connecteur(CAL, { fetchAvailability }),
      },
    });
    await t.job.handle();
    expect(fetchAvailability).toHaveBeenCalledTimes(1);
    expect(t.evenements[0]).toMatchObject({
      payload: { stage: 'sync', error: 'réponse invalide : marq' },
    });
  });

  it('6 ter. le mot de passe recopié par Playwright ne part ni dans les logs ni dans les événements', async () => {
    const fuite = new Error(
      `locator.fill: Timeout 1500ms exceeded (${PASSWORD})\nCall log:\n  - fill("${PASSWORD}")`,
    );
    const t = monter({
      connecteurs: {
        [DCA]: connecteur(DCA, { close: rejette(fuite) }),
        [CAL]: connecteur(CAL, { login: rejette(fuite) }),
      },
    });
    await t.job.handle();
    const trace = JSON.stringify([logs, t.evenements]);
    expect(trace).toContain('Timeout 1500ms exceeded');
    expect(trace).not.toContain(PASSWORD);
  });

  it('7. rupture confirmée et lecture en erreur restent distinctes dans l’offre écrite', async () => {
    const t = monter({
      connecteurs: {
        [DCA]: connecteur(DCA, {
          fetchAvailability: async () => [
            lu(DCA, 'REF1', { available: false }),
            illisible(DCA, 'REF2'),
          ],
        }),
        [CAL]: connecteur(CAL),
      },
      marques: (id) => (id === DCA ? [59] : []),
    });
    await t.job.handle();
    expect(t.offres.map((o) => [o.available, o.parse_confidence])).toEqual([
      [false, 'HIGH_CONFIDENCE'],
      [false, 'UNKNOWN'],
    ]);
  });

  it('8. rejeu du même lot : le journal append-only reçoit un second relevé identique', async () => {
    const t = monter();
    await t.job.handle();
    const premier = [...t.offres];
    await t.job.handle();
    expect(t.offres).toEqual([...premier, ...premier]);
  });

  it('9. base illisible au départ : l’erreur remonte à la file, rien n’est écrit', async () => {
    const t = monter({ getWorkingSet: rejette(new Error('base illisible')) });
    await expect(t.job.handle()).rejects.toThrow('base illisible');
    expect(t.fabrique).not.toHaveBeenCalled();
    expect(t.offres).toEqual([]);
  });

  it('9 bis. erreur inattendue chez un fournisseur : bilan conservé, cause visible, le job ne rejoue pas le lot', async () => {
    const t = monter({
      marques: (id) => {
        if (id === CAL) throw new Error('marques illisibles');
        return [59];
      },
    });
    await expect(t.job.handle()).resolves.toMatchObject({
      suppliersRun: 1,
      suppliersFailed: 1,
      offersInserted: 2,
    });
    expect(t.evenements[0]).toMatchObject({
      name: 'supplier.sync.connector_failed',
      payload: { stage: 'brand_lookup', error: 'marques illisibles' },
    });
  });

  it('9 quinquies. cause levée sans objet Error : conservée', async () => {
    const t = monter({
      connecteurs: {
        [DCA]: connecteur(DCA, { login: rejette('panne brute') }),
        [CAL]: connecteur(CAL),
      },
    });
    await t.job.handle();
    expect(t.evenements[0]).toMatchObject({
      payload: { error: 'panne brute' },
    });
  });

  it('9 ter. fermeture en erreur : signalée, le lot continue', async () => {
    const t = monter({
      connecteurs: {
        [DCA]: connecteur(DCA, { close: rejette(new Error('close KO')) }),
        [CAL]: connecteur(CAL),
      },
    });
    await expect(t.job.handle()).resolves.toMatchObject({ suppliersRun: 2 });
    expect(logs.join('\n')).toContain('close KO');
  });

  it('9 quater. écriture refusée en cours de lot : les offres déjà écrites restent au bilan', async () => {
    const t = monter({
      insertOffer: async (o) => {
        if (o.supplier_id === CAL && o.supplier_ref === 'REF2') {
          throw new Error('insertOffer failed: refus synthétique');
        }
      },
    });
    await expect(t.job.handle()).resolves.toMatchObject({
      suppliersRun: 1,
      suppliersFailed: 1,
      offersInserted: 3,
    });
    expect(t.offres).toHaveLength(3);
    expect(t.evenements.at(-1)).toMatchObject({
      name: 'supplier.sync.run_partial',
      payload: { outcomes: [{}, { kind: 'failed', offersInserted: 1 }] },
    });
  });
});
