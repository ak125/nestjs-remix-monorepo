/**
 * PriceImportService — commit stamps the tariff's real supplier and date.
 *
 * Constat du 2026-11-17 (mandat AS) : pricing_commit_chunk n'écrivait ni
 * pri_frs ni pri_date_from, et la charge utile du commit ne les portait pas.
 * Ces tests fixent le contrat côté TS : chaque ligne envoyée porte `frs` et
 * `date_from`, et un commit sans date de tarif ou sans fournisseur connu est
 * refusé avant toute écriture (pas de valeur par défaut).
 */
import { BadRequestException } from '@nestjs/common';
import {
  PriceImportService,
  buildCommitPayloads,
  toPriDateFrom,
  type ImportRequest,
} from './price-import.service';
import type {
  DryRunReport,
  ExistingPriceRow,
  ImportLine,
} from './price-import.dry-run';
import type { PricingRepository } from './pricing.repository';
import type { SupplierTruthRepository } from '../../supplier-truth';

const line = (key: string, achatHtCents: number): ImportLine => ({
  key,
  matchedBy: 'REF',
  achatHtCents,
  confidence: 'HIGH_CONFIDENCE',
  derivation: 'DIRECT_NET',
});

const row = (over: Record<string, unknown>) =>
  ({
    key: 'A1',
    priPieceIdI: 101,
    matched: true,
    operation: 'UPDATE',
    appliedMargePct: 40,
    achatHtCents: 1000,
    newVenteHtCents: 1400,
    newVenteTtcCents: 1680,
    rejected: false,
    skippedState: null,
    ...over,
  }) as unknown as DryRunReport['rows'][number];

const report = (rows: DryRunReport['rows']): DryRunReport =>
  ({ rows }) as unknown as DryRunReport;

describe('toPriDateFrom', () => {
  it('formats a tariff date like the historical pri_date_from values', () => {
    expect(toPriDateFrom('2026-11-01')).toBe('2026-11-01T00:00:00.000Z');
  });

  it.each([undefined, '', '01/11/2026', '2026-11-1', '2026-02-30'])(
    'refuses %p (no invented date)',
    (value) => {
      expect(() => toPriDateFrom(value)).toThrow(BadRequestException);
    },
  );
});

describe('buildCommitPayloads', () => {
  const stamp = { frs: 'DCA', dateFrom: '2026-11-01T00:00:00.000Z' };

  it('stamps every committed row with the real supplier and the tariff date', () => {
    const payloads = buildCommitPayloads(
      report([
        row({ key: 'A1' }),
        row({ key: 'B2', priPieceIdI: 202, operation: 'INSERT' }),
      ]),
      '4200',
      stamp,
    );
    expect(payloads).toHaveLength(2);
    for (const p of payloads) {
      expect(p.frs).toBe('DCA');
      expect(p.date_from).toBe('2026-11-01T00:00:00.000Z');
      expect(p.pm_id).toBe('4200');
    }
    expect(payloads[0]).toMatchObject({
      piece_id_i: 101,
      operation: 'UPDATE',
      achat_ht: 10,
      vente_ht: 14,
      vente_ttc: 16.8,
    });
  });

  it('leaves out rejected, unmatched and state-skipped rows (they are not written)', () => {
    const payloads = buildCommitPayloads(
      report([
        row({ rejected: true }),
        row({ matched: false }),
        row({ skippedState: 'FROZEN' }),
        row({ duplicate: true }),
      ]),
      '4200',
      stamp,
    );
    expect(payloads).toEqual([]);
  });
});

describe('PriceImportService.commit', () => {
  const baseReq: ImportRequest = {
    supplierId: '71',
    brandPmId: '4200',
    fileRows: [{ ref: 'A1', achat_ht: '10.00' }],
    operator: 'test',
  };

  function makeRepo(_label?: string | null) {
    return {
      assertCommitChecksDeployed: jest.fn().mockResolvedValue(undefined),
      setBatchStatus: jest.fn().mockResolvedValue(undefined),
      createChunk: jest.fn().mockResolvedValue('chunk-1'),
      commitChunk: jest.fn().mockResolvedValue({
        committed: 1,
        skipped: 0,
        missing: 0,
        conflicts: 0,
      }),
    };
  }

  function makeSupplierTruth(label: string | null) {
    const directory = new Map<string, { splId: string; nom: string }>([
      ['CAL', { splId: '19', nom: 'CAL' }],
    ]);
    if (label) directory.set(label, { splId: '71', nom: label });
    return {
      getSupplierDirectory: jest.fn().mockResolvedValue(directory),
    };
  }

  function makeService(
    repo: ReturnType<typeof makeRepo>,
    label: string | null = 'DCA',
  ) {
    const svc = new PriceImportService(
      repo as unknown as PricingRepository,
      makeSupplierTruth(label) as unknown as SupplierTruthRepository,
    );
    jest
      .spyOn(svc as never, 'buildLines' as never)
      .mockResolvedValue([line('A1', 1000)] as never);
    jest
      .spyOn(svc as never, 'computeReport' as never)
      .mockResolvedValue(report([row({})]) as never);
    return svc;
  }

  it('refuses a commit without tariffDate before any write', async () => {
    const repo = makeRepo('DCA');
    await expect(makeService(repo).commit('batch-1', baseReq)).rejects.toThrow(
      BadRequestException,
    );
    expect(repo.setBatchStatus).not.toHaveBeenCalled();
    expect(repo.commitChunk).not.toHaveBeenCalled();
  });

  it('refuses a commit whose supplier has no label, before any write', async () => {
    const repo = makeRepo(null);
    await expect(
      makeService(repo, null).commit('batch-1', {
        ...baseReq,
        tariffDate: '2026-11-01',
      }),
    ).rejects.toThrow(BadRequestException);
    expect(repo.setBatchStatus).not.toHaveBeenCalled();
    expect(repo.commitChunk).not.toHaveBeenCalled();
  });

  it('sends the supplier label and tariff date with each row to pricing_commit_chunk', async () => {
    const repo = makeRepo('DCA');
    await makeService(repo).commit('batch-1', {
      ...baseReq,
      tariffDate: '2026-11-01',
    });
    expect(repo.commitChunk).toHaveBeenCalledTimes(1);
    const sent = repo.commitChunk.mock.calls[0][0];
    expect(sent.supplier).toBe('71');
    expect(sent.activate).toBe(false);
    expect(sent.rows).toEqual([
      expect.objectContaining({
        piece_id_i: 101,
        frs: 'DCA',
        date_from: '2026-11-01T00:00:00.000Z',
      }),
    ]);
  });
});

/**
 * Mandat EI : chaque déclenchement du garde-fou des prix (ligne refusée par
 * validatePriceChain) est persisté dans `price_import_batches.failed_rows`, état
 * lu par le producteur du rapport du matin (price-guard-signal.core). Avant ce
 * mandat, le refus n'était qu'écrit dans le journal.
 */
describe('PriceImportService persists guard-rail triggers (failed_rows)', () => {
  const req: ImportRequest = {
    supplierId: '71',
    brandPmId: '4200',
    fileRows: [{ ref: 'A1', achat_ht: '10.00' }],
    operator: 'test',
    tariffDate: '2026-11-01',
  };
  const guarded = report([
    row({ key: 'A1' }),
    row({ key: 'B1', rejected: true, rejectReason: 'VENTE_BELOW_ACHAT' }),
    row({
      key: 'C1',
      rejected: true,
      rejectReason: 'MARGE_EXCEEDS_MAX,DELTA_EXCEEDS_MAX',
    }),
    // Refus hors garde-fou : non comptés.
    row({ key: 'D1', rejected: true, rejectReason: 'NO_GRID_RULE' }),
    row({ key: 'E1', matched: false, rejected: true, rejectReason: 'PARSE' }),
  ]);

  function makeService() {
    const repo = {
      insertRaw: jest.fn().mockResolvedValue(7),
      createBatch: jest.fn().mockResolvedValue('batch-1'),
      assertCommitChecksDeployed: jest.fn().mockResolvedValue(undefined),
      setBatchStatus: jest.fn().mockResolvedValue(undefined),
      createChunk: jest.fn().mockResolvedValue('chunk-1'),
      commitChunk: jest.fn().mockResolvedValue({
        committed: 1,
        skipped: 0,
        missing: 0,
        conflicts: 0,
      }),
    };
    const truth = {
      getSupplierDirectory: jest
        .fn()
        .mockResolvedValue(new Map([['DCA', { splId: '71', nom: 'DCA' }]])),
    };
    const svc = new PriceImportService(
      repo as unknown as PricingRepository,
      truth as unknown as SupplierTruthRepository,
    );
    jest
      .spyOn(svc as never, 'buildLines' as never)
      .mockResolvedValue([line('A1', 1000)] as never);
    jest
      .spyOn(svc as never, 'computeReport' as never)
      .mockResolvedValue(guarded as never);
    return { svc, repo };
  }

  it('dry-run writes the guard-rail rejections as failed_rows', async () => {
    const { svc, repo } = makeService();
    await svc.dryRun(req);
    expect(repo.setBatchStatus).toHaveBeenCalledWith(
      'batch-1',
      'DRY_RUN_OK',
      expect.objectContaining({ failed_rows: 2 }),
    );
  });

  it('commit writes the guard-rail rejections as failed_rows', async () => {
    const { svc, repo } = makeService();
    await svc.commit('batch-1', req);
    expect(repo.setBatchStatus).toHaveBeenCalledWith(
      'batch-1',
      'COMMITTED',
      expect.objectContaining({ failed_rows: 2, committed_rows: 1 }),
    );
  });
});

/**
 * Constat du 2027-01-02 : les prix existants sont cherchés par référence ou EAN de
 * la ligne de prix, l'écriture se fait par numéro de pièce. Une ligne reconnue
 * seulement par la référence du catalogue était classée première offre et
 * remplaçait un prix en vente sans contrôle de variation.
 */
describe('PriceImportService — piece priced under another reference', () => {
  const PIECE_ID = 7001;
  const req: ImportRequest = {
    supplierId: '71',
    brandPmId: '380',
    fileRows: [{ ref: 'CAT1' }],
    tariffDate: '2027-01-01',
  };
  const priced = (over: Partial<ExistingPriceRow> = {}): ExistingPriceRow => ({
    priPieceIdI: PIECE_ID,
    priType: '0',
    achatHtCents: 1000,
    margePct: 50,
    venteHtCents: 1500,
    venteTtcCents: 1920,
    fraisPortHtCents: 100,
    fraisSuppHtCents: 0,
    tvaRate: 0.2,
    pricingState: 'ACTIVE',
    qtySold12m: 0,
    dispo: '1',
    expected: {
      achat_ht: 10,
      marge: 50,
      vente_ht: 15,
      frais_port_ht: 1,
      frais_supp_ht: null,
      tva: 0.2,
    },
    ...over,
  });

  function setup(lines: ImportLine[], byPieceId: ExistingPriceRow[]) {
    const repo = {
      insertRaw: jest.fn().mockResolvedValue(1),
      createBatch: jest.fn().mockResolvedValue('batch-1'),
      assertCommitChecksDeployed: jest.fn().mockResolvedValue(undefined),
      setBatchStatus: jest.fn().mockResolvedValue(undefined),
      createChunk: jest.fn().mockResolvedValue('chunk-1'),
      commitChunk: jest.fn().mockResolvedValue({
        committed: 1,
        skipped: 0,
        missing: 0,
        conflicts: 0,
      }),
      fetchRules: jest.fn().mockResolvedValue([]),
      // the price row carries reference "TARIF1", the catalog "CAT1"
      fetchExistingByBrand: jest
        .fn()
        .mockResolvedValue(new Map([['TARIF1', priced()]])),
      fetchCatalogByBrand: jest
        .fn()
        .mockResolvedValue(new Map([['CAT1', { priPieceIdI: PIECE_ID }]])),
      fetchExistingByPieceIds: jest
        .fn()
        .mockResolvedValue(new Map(byPieceId.map((r) => [r.priPieceIdI, r]))),
    };
    const svc = new PriceImportService(
      repo as unknown as PricingRepository,
      {
        getSupplierDirectory: jest
          .fn()
          .mockResolvedValue(new Map([['DCA', { splId: '71', nom: 'DCA' }]])),
      } as unknown as SupplierTruthRepository,
    );
    jest
      .spyOn(svc as never, 'buildLines' as never)
      .mockResolvedValue(lines as never);
    return { svc, repo };
  }

  it('handles it as an UPDATE: existing margin and fees kept', async () => {
    const { svc, repo } = setup([line('CAT1', 1100)], [priced()]);
    const { report: r } = await svc.dryRun(req);
    expect(repo.fetchExistingByPieceIds).toHaveBeenCalledWith([PIECE_ID]);
    expect(r).toMatchObject({ insertedCount: 0, updatedCount: 1 });
    expect(r.rows[0]).toMatchObject({
      operation: 'UPDATE',
      marginSource: 'existing',
      oldVenteHtCents: 1500,
      newVenteHtCents: 1650,
      newVenteTtcCents: 2100, // (1650 + 100 port) x 1.2
    });
  });

  it('rejects a change over 30 % and sends nothing to the database', async () => {
    const big = { ...line('CAT1', 3000), margePct: 50 };
    const { svc, repo } = setup([big], [priced()]);
    const { report: r } = await svc.dryRun(req);
    expect(r.rows[0].rejected).toBe(true);
    expect(r.rows[0].rejectReason).toContain('DELTA_EXCEEDS_MAX');
    await svc.commit('batch-1', req);
    expect(repo.commitChunk).not.toHaveBeenCalled();
  });

  it.each(['FROZEN', 'MANUAL_OVERRIDE'])(
    'leaves a %s price alone',
    async (s) => {
      const { svc } = setup(
        [line('CAT1', 1100)],
        [priced({ pricingState: s })],
      );
      const { report: r } = await svc.dryRun(req);
      expect(r.rows[0].skippedState).toBe(s);
    },
  );

  it('still creates a real first offer (piece without any price)', async () => {
    const { svc, repo } = setup([{ ...line('CAT1', 1000), margePct: 50 }], []);
    await svc.commit('batch-1', req);
    expect(repo.commitChunk.mock.calls[0][0].rows).toEqual([
      expect.objectContaining({ operation: 'INSERT', piece_id_i: PIECE_ID }),
    ]);
  });

  it('does not query by piece when every line matches a price row', async () => {
    const { svc, repo } = setup([line('TARIF1', 1100)], []);
    await svc.dryRun(req);
    expect(repo.fetchExistingByPieceIds).not.toHaveBeenCalled();
  });

  it('stops the import when the lookup by piece fails', async () => {
    const { svc, repo } = setup([line('CAT1', 1100)], []);
    repo.fetchExistingByPieceIds.mockRejectedValue(new Error('read failed'));
    await expect(svc.commit('batch-1', req)).rejects.toThrow('read failed');
    expect(repo.commitChunk).not.toHaveBeenCalled();
  });

  it('reports first offers refused by the database', async () => {
    const { svc, repo } = setup([{ ...line('CAT1', 1000), margePct: 50 }], []);
    repo.commitChunk.mockResolvedValue({
      committed: 0,
      skipped: 0,
      missing: 0,
      conflicts: 1,
    });
    await expect(svc.commit('batch-1', req)).resolves.toMatchObject({
      committed: 0,
      conflicts: 1,
    });
  });

  it('sends the price state used for the computation with an UPDATE only', async () => {
    const { svc, repo } = setup([line('CAT1', 1100)], [priced()]);
    await svc.commit('batch-1', req);
    expect(repo.commitChunk.mock.calls[0][0].rows).toEqual([
      expect.objectContaining({
        operation: 'UPDATE',
        expected: priced().expected,
      }),
    ]);
    const created = setup([{ ...line('CAT1', 1000), margePct: 50 }], []);
    await created.svc.commit('batch-1', req);
    expect(
      created.repo.commitChunk.mock.calls[0][0].rows[0],
    ).not.toHaveProperty('expected');
  });

  it('stops before any write when the database does not check the rows', async () => {
    const { svc, repo } = setup([line('CAT1', 1100)], [priced()]);
    repo.assertCommitChecksDeployed.mockRejectedValue(new Error('not applied'));
    await expect(svc.commit('batch-1', req)).rejects.toThrow('not applied');
    expect(repo.setBatchStatus).not.toHaveBeenCalled();
    expect(repo.commitChunk).not.toHaveBeenCalled();
  });

  // +25 % then -25 % around 15.00: each line alone is under the limit.
  it.each([
    ['low then high', [750, 1250]],
    ['high then low', [1250, 750]],
  ])(
    'two references of one piece that disagree: nothing written (%s)',
    async (_, [x, y]) => {
      const { svc, repo } = setup(
        [line('TARIF1', x), line('CAT1', y)],
        [priced()],
      );
      const { report: r } = await svc.dryRun(req);
      expect(r).toMatchObject({ divergentCount: 2, updatedCount: 0 });
      await svc.commit('batch-1', req);
      expect(repo.commitChunk).not.toHaveBeenCalled();
    },
  );

  it('detects the divergence across two chunks (5000 rows apart)', async () => {
    const filler = Array.from({ length: 5001 }, (_, i) => line(`F${i}`, 1100));
    const { svc, repo } = setup(
      [line('TARIF1', 750), ...filler, line('CAT1', 1250)],
      [priced()],
    );
    repo.fetchExistingByBrand.mockResolvedValue(
      new Map([
        ['TARIF1', priced()],
        ...filler.map((l, i): [string, ExistingPriceRow] => [
          l.key,
          priced({ priPieceIdI: 10_000 + i }),
        ]),
      ]),
    );
    await svc.commit('batch-1', req);
    const sent = repo.commitChunk.mock.calls.flatMap((c) => c[0].rows);
    expect(repo.commitChunk).toHaveBeenCalledTimes(2);
    expect(sent).toHaveLength(5001);
    expect(
      sent.some((p: { piece_id_i: number }) => p.piece_id_i === PIECE_ID),
    ).toBe(false);
  });

  it('a strict repetition is written once', async () => {
    const { svc, repo } = setup(
      [line('CAT1', 1100), line('CAT1', 1100)],
      [priced()],
    );
    await svc.commit('batch-1', req);
    expect(repo.commitChunk.mock.calls[0][0].rows).toHaveLength(1);
  });
});

/** Above 30 %, only the exact lines of the approved simulation go through. */
describe('PriceImportService — owner approval of a price change above 30 %', () => {
  const PIECE = 42;
  const fileRows = [{ ref: 'A1', achat: '180' }];
  const req: ImportRequest = {
    supplierId: '71',
    brandPmId: '380',
    fileRows,
    operator: 'op',
    tariffDate: '2027-01-01',
  };

  function setup(venteHtCents = 10000) {
    const batches = new Map<string, Record<string, unknown>>();
    const current = { venteHtCents };
    const repo = {
      insertRaw: jest.fn().mockResolvedValue(1),
      createBatch: jest.fn(
        async (b: { supplierId: string; sourceFileHash: string }) => {
          batches.set('b1', { ...b, batchId: 'b1', status: 'UPLOADED' });
          return 'b1';
        },
      ),
      setBatchStatus: jest.fn(
        async (
          id: string,
          status: string,
          extra: Record<string, unknown> = {},
        ) => {
          batches.set(id, { ...batches.get(id), status, ...extra });
        },
      ),
      getBatchSummary: jest.fn(async (id: string) => batches.get(id) ?? null),
      assertCommitChecksDeployed: jest.fn().mockResolvedValue(undefined),
      createChunk: jest.fn().mockResolvedValue('c1'),
      commitChunk: jest.fn().mockResolvedValue({
        committed: 1,
        skipped: 0,
        missing: 0,
        conflicts: 0,
      }),
      fetchRules: jest.fn().mockResolvedValue([]),
      fetchProfiles: jest.fn(),
      fetchExistingByBrand: jest.fn(
        async () =>
          new Map([
            [
              'A1',
              {
                priPieceIdI: PIECE,
                priType: '0',
                achatHtCents: 10000,
                margePct: 0,
                venteHtCents: current.venteHtCents,
                venteTtcCents: 12000,
                fraisPortHtCents: 0,
                fraisSuppHtCents: 0,
                tvaRate: 0.2,
                pricingState: 'ACTIVE',
                qtySold12m: 0,
                dispo: '1',
                expected: {} as ExistingPriceRow['expected'],
              },
            ],
          ]),
      ),
    };
    const svc = new PriceImportService(
      repo as unknown as PricingRepository,
      {
        getSupplierDirectory: jest
          .fn()
          .mockResolvedValue(new Map([['DCA', { splId: '71', nom: 'DCA' }]])),
      } as unknown as SupplierTruthRepository,
    );
    jest
      .spyOn(svc as never, 'buildLines' as never)
      .mockResolvedValue([line('A1', 18000)] as never);
    return { svc, repo, batches, current };
  }

  const approve = (d: Awaited<ReturnType<PriceImportService['dryRun']>>) => ({
    approvedBy: 'owner',
    reference: 'message du 2027-01-02',
    projectionChecksum: d.projectionChecksum,
    lines: d.needingApproval,
  });

  it.each([
    { allowDeltaOverride: true },
    { deltaMaxPct: 100 },
    { deltaMaxPct: '100' as unknown as number },
    { deltaMaxPct: NaN },
    { maxMargePct: 10000 },
    { tvaWhitelist: [0.5] },
  ])('refuses the option %p, in simulation and commit', async (invariants) => {
    const { svc, repo } = setup();
    const loose = { ...req, options: { invariants } };
    await expect(svc.dryRun(loose)).rejects.toThrow(BadRequestException);
    await expect(svc.commit('b1', loose)).rejects.toThrow(BadRequestException);
    expect(repo.insertRaw).not.toHaveBeenCalled();
    expect(repo.commitChunk).not.toHaveBeenCalled();
  });

  it('ignores approved changes smuggled in the options', async () => {
    const { svc } = setup();
    const { report: r } = await svc.dryRun({
      ...req,
      options: {
        approvedDeltas: new Map([
          [PIECE, { oldVenteHtCents: 10000, newVenteHtCents: 18000 }],
        ]),
      },
    });
    expect(r.rows[0].rejectReason).toBe('DELTA_EXCEEDS_MAX');
  });

  it('writes nothing without approval, and the approved line with it', async () => {
    const { svc, repo } = setup();
    const d = await svc.dryRun(req);
    expect(d.needingApproval).toEqual([
      { pieceIdI: PIECE, oldVenteHtCents: 10000, newVenteHtCents: 18000 },
    ]);
    await svc.commit('b1', { ...req, deltaApproval: approve(d) });
    expect(repo.commitChunk.mock.calls[0][0].rows).toEqual([
      expect.objectContaining({ piece_id_i: PIECE, vente_ht: 180 }),
    ]);
    expect(repo.setBatchStatus).toHaveBeenCalledWith('b1', 'COMMITTING', {
      operator: expect.stringContaining('owner (message du 2027-01-02)'),
    });

    const without = setup();
    await without.svc.dryRun(req);
    await without.svc.commit('b1', req);
    expect(without.repo.commitChunk).not.toHaveBeenCalled();
  });

  it('a price at 0 needs the approval too', async () => {
    const { svc } = setup(0);
    const d = await svc.dryRun(req);
    expect(d.report.rows[0].rejectReason).toBe('PREVIOUS_PRICE_ZERO');
    expect(d.needingApproval).toHaveLength(1);
  });

  it('is void when the price in base changed since the simulation', async () => {
    const { svc, repo, current } = setup();
    const d = await svc.dryRun(req);
    current.venteHtCents = 9000;
    await expect(
      svc.commit('b1', { ...req, deltaApproval: approve(d) }),
    ).rejects.toThrow('changed since the approved simulation');
    expect(repo.commitChunk).not.toHaveBeenCalled();
  });

  it('is refused for another file, supplier, batch, amount or piece', async () => {
    const { svc, repo } = setup();
    const d = await svc.dryRun(req);
    const ok = approve(d);
    const line0 = ok.lines[0];
    const tries: Array<[string, ImportRequest, typeof ok]> = [
      ['b1', { ...req, fileRows: [{ ref: 'A1', achat: '181' }] }, ok],
      ['b1', { ...req, supplierId: '19' }, ok],
      ['other', req, ok],
      ['b1', req, { ...ok, lines: [{ ...line0, newVenteHtCents: 20000 }] }],
      ['b1', req, { ...ok, lines: [{ ...line0, pieceIdI: 43 }] }],
      ['b1', req, { ...ok, lines: [] }],
      ['b1', req, { ...ok, approvedBy: ' ' }],
      ['b1', req, { ...ok, reference: '' }],
    ];
    for (const [batch, r, deltaApproval] of tries) {
      await expect(
        svc.commit(batch, { ...r, deltaApproval }),
      ).rejects.toThrow();
    }
    expect(repo.commitChunk).not.toHaveBeenCalled();
  });
});
