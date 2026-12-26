import {
  GA4_PARTIAL_JOURNAL_RUNS,
  SeoMonitoringRunsService,
  runtimeIdentity,
  summarizeGa4PartialDates,
} from './seo-monitoring-runs.service';

describe('runtimeIdentity — git_sha journalisé', () => {
  const SHA_A = 'a'.repeat(40);
  const SHA_B = 'b'.repeat(40);
  const KEYS = ['GIT_SHA', 'SOURCE_COMMIT'] as const;
  const saved = Object.fromEntries(KEYS.map((k) => [k, process.env[k]]));

  const identityWith = (gitSha?: string, sourceCommit?: string) => {
    if (gitSha === undefined) delete process.env.GIT_SHA;
    else process.env.GIT_SHA = gitSha;
    if (sourceCommit === undefined) delete process.env.SOURCE_COMMIT;
    else process.env.SOURCE_COMMIT = sourceCommit;
    return runtimeIdentity();
  };

  afterEach(() => {
    for (const k of KEYS) {
      if (saved[k] === undefined) delete process.env[k];
      else process.env[k] = saved[k];
    }
  });

  it.each([
    ['GIT_SHA', SHA_A, undefined],
    ['SOURCE_COMMIT', undefined, SHA_A],
  ])('SHA complet déclaré par %s : journalisé', (_l, gitSha, sourceCommit) => {
    expect(identityWith(gitSha, sourceCommit).git_sha).toBe(SHA_A);
  });

  it.each([
    ['absente', undefined, undefined],
    ['abrégée', 'abc1234', undefined],
    ['nom de branche', 'main', undefined],
    ['divergente', SHA_A, SHA_B],
  ])('déclaration %s : null, valeur reçue non recopiée', (_l, g, s) => {
    const identity = identityWith(g, s);
    expect(identity.git_sha).toBeNull();
    expect(JSON.stringify(identity)).not.toMatch(/abc1234|"main"/);
  });

  it('garde les autres champs de la trace', () => {
    expect(identityWith(SHA_A)).toEqual(
      expect.objectContaining({
        hostname: expect.any(String),
        pid: process.pid,
        git_sha: SHA_A,
      }),
    );
  });
});

describe('dates GA4 partielles lues au journal', () => {
  // Passage quotidien du 19 déc. : ancre J-3 = 16 déc. ; demain : 17 déc.
  const ctx = {
    todayUtc: '2026-12-19',
    rollingDays: 1,
    lookbackDays: 120,
    floorDate: '2026-06-01',
  };
  const run = (
    created_at: string,
    run_id: string,
    dates: Record<string, unknown>,
  ) => ({ created_at, payload: { source: 'ga4', run_id, dates } });
  const DRY =
    'node dist/modules/seo-monitoring/cli/run-ingestion-backfill.js --source ga4';

  it('date partielle hors fenêtre glissante : « à reprendre par la CLI », commande à blanc exacte', () => {
    const out = summarizeGa4PartialDates(
      [
        run('2026-12-19T04:00:00Z', 'r-19', {
          ingested: ['2026-12-16'],
          partial: ['2026-12-16'],
        }),
      ],
      ctx,
    );
    expect(out).toEqual([
      {
        date: '2026-12-16',
        run_id: 'r-19',
        seen_at: '2026-12-19T04:00:00Z',
        resume: 'cli',
        resume_label: 'à reprendre par la CLI',
        dry_run_command: `${DRY} --from 2026-12-16 --to 2026-12-16 --refresh`,
      },
    ]);
    expect(out[0].dry_run_command).not.toContain('--apply');
  });

  it('date encore dans la fenêtre du prochain passage : aucune commande, relue par le job', () => {
    const out = summarizeGa4PartialDates(
      [
        run('2026-12-19T04:00:00Z', 'r-19', {
          partial: ['2026-12-16', '2026-12-15'],
        }),
      ],
      { ...ctx, rollingDays: 2 },
    );
    expect(out.map((d) => [d.date, d.resume, d.dry_run_command])).toEqual([
      ['2026-12-16', 'rolling_window', null],
      ['2026-12-15', 'cli', expect.stringContaining('--from 2026-12-15')],
    ]);
    expect(out[0].resume_label).toBe(
      'relue par la fenêtre glissante du job quotidien',
    );
  });

  it('le run le plus récent décide : relecture propre = date sortie, échec du jour = état gardé', () => {
    const older = run('2026-12-10T04:00:00Z', 'r-10', {
      ingested: ['2026-12-07', '2026-12-06'],
      partial: ['2026-12-07', '2026-12-06', '2026-12-05'],
    });
    const out = summarizeGa4PartialDates(
      [
        // 05 : relue en échec le 12, non relue → reste partielle.
        run('2026-12-12T04:00:00Z', 'r-12', {
          ingested: [],
          partial: [],
          failed: [{ date: '2026-12-05', error_class: 'network' }],
        }),
        // 07 : relue sans collision le 11 → sortie. 06 : relue vide, rien
        // d'écrit ni de supprimé → reste partielle, citée par le run du 10.
        run('2026-12-11T09:00:00Z', 'r-cli', {
          ingested: ['2026-12-07'],
          empty: ['2026-12-06'],
          partial: [],
        }),
        older,
      ],
      ctx,
    );
    expect(out.map((d) => [d.date, d.run_id])).toEqual([
      ['2026-12-06', 'r-10'],
      ['2026-12-05', 'r-10'],
    ]);
    // Relue et de nouveau partielle : c'est le run récent qui est cité.
    const again = summarizeGa4PartialDates(
      [
        run('2026-12-11T09:00:00Z', 'r-cli', { partial: ['2026-12-07'] }),
        older,
      ],
      ctx,
    );
    expect(again.find((d) => d.date === '2026-12-07')?.run_id).toBe('r-cli');
  });

  it('relecture vide : l’état partiel antérieur tient, seule une relecture complète réécrite le lève', () => {
    const partialRun = run('2026-12-10T04:00:00Z', 'r-10', {
      ingested: ['2026-12-07'],
      partial: ['2026-12-07'],
    });
    const emptyReread = run('2026-12-11T04:00:00Z', 'r-11', {
      refresh: ['2026-12-07'],
      ingested: [],
      empty: ['2026-12-07'],
      partial: [],
    });
    expect(
      summarizeGa4PartialDates([emptyReread, partialRun], ctx).map((d) => [
        d.date,
        d.run_id,
      ]),
    ).toEqual([['2026-12-07', 'r-10']]);
    // Vide deux fois de suite : toujours partielle.
    expect(
      summarizeGa4PartialDates(
        [
          { ...emptyReread, created_at: '2026-12-12T04:00:00Z' },
          emptyReread,
          partialRun,
        ],
        ctx,
      ),
    ).toHaveLength(1);
    const fullReread = run('2026-12-12T04:00:00Z', 'r-12', {
      ingested: ['2026-12-07'],
      partial: [],
    });
    expect(
      summarizeGa4PartialDates([fullReread, emptyReread, partialRun], ctx),
    ).toEqual([]);
  });

  it('date partielle sans ligne écrite, planifiée en rattrapage : « relue par le rattrapage », sans commande, dans la limite du lookback', () => {
    // 01 : absente de la base (rattrapage), toutes ses clés en collision.
    // 02 : rattrapage aussi, mais des lignes écrites → présente en base.
    const event = run('2026-12-18T04:00:00Z', 'r-18', {
      refresh: ['2026-12-15'],
      backfill: ['2026-12-01', '2026-12-02'],
      ingested: ['2026-12-15', '2026-12-02'],
      partial: ['2026-12-01', '2026-12-02'],
    });
    const out = summarizeGa4PartialDates([event], ctx);
    expect(out).toEqual([
      expect.objectContaining({
        date: '2026-12-02',
        resume: 'cli',
        resume_label: 'à reprendre par la CLI',
        dry_run_command: expect.stringContaining('--from 2026-12-02'),
      }),
      {
        date: '2026-12-01',
        run_id: 'r-18',
        seen_at: '2026-12-18T04:00:00Z',
        resume: 'backfill',
        resume_label:
          'relue par le rattrapage du job quotidien (date absente de la base)',
        dry_run_command: null,
      },
    ]);
    const resumeOf = (c: typeof ctx, events = [event]) =>
      summarizeGa4PartialDates(events, c).find((d) => d.date === '2026-12-01')
        ?.resume;
    // Demain : ancre 17 déc. Lookback 17 → fenêtre du 1er au 17 ; 16 → du 2.
    expect(resumeOf({ ...ctx, lookbackDays: 17 })).toBe('backfill');
    expect(resumeOf({ ...ctx, lookbackDays: 16 })).toBe('cli');
    // Sous le plancher : jamais replanifiée.
    expect(resumeOf({ ...ctx, floorDate: '2026-12-02' })).toBe('cli');
    // Sans preuve d'absence (date non planifiée en rattrapage) : CLI.
    expect(
      resumeOf(ctx, [
        run('2026-12-18T04:00:00Z', 'r-18', { partial: ['2026-12-01'] }),
      ]),
    ).toBe('cli');
    // Un run par segment plus récent a pu écrire la date : preuve caduque.
    expect(
      resumeOf(ctx, [
        run('2026-12-18T09:00:00Z', 'r-seg', {
          segment: ['2026-12-01'],
          ingested: [],
          empty: [],
          partial: [],
        }),
        event,
      ]),
    ).toBe('cli');
  });

  describe('écriture en échec : l’absence en base n’est plus prouvée → « à reprendre par la CLI »', () => {
    const DATE = '2026-12-01';
    const failed = [{ date: DATE, error_class: 'db_constraint' }];
    const proof = { backfill: [DATE], ingested: [], partial: [DATE] };
    const cli = {
      date: DATE,
      run_id: 'r-18',
      seen_at: '2026-12-18T04:00:00Z',
      resume: 'cli',
      resume_label: 'à reprendre par la CLI',
      dry_run_command: `${DRY} --from ${DATE} --to ${DATE} --refresh`,
    };

    it('date dans `failed` du run qui décide', () => {
      // Lot 1 écrit, lot 2 en échec : planifiée en rattrapage, pas « ingérée ».
      expect(
        summarizeGa4PartialDates(
          [run('2026-12-18T04:00:00Z', 'r-18', { ...proof, failed })],
          ctx,
        ),
      ).toEqual([cli]);
    });

    it('date dans `failed` d’un run plus récent que la preuve ; un échec plus ancien ne la retire pas', () => {
      const proven = run('2026-12-18T04:00:00Z', 'r-18', {
        ...proof,
        failed: [],
      });
      const failure = (created_at: string) =>
        run(created_at, 'r-ko', {
          backfill: [DATE],
          ingested: [],
          partial: [],
          failed,
        });
      expect(
        summarizeGa4PartialDates(
          [failure('2026-12-19T04:00:00Z'), proven],
          ctx,
        ),
      ).toEqual([cli]);
      // Échec du 17, puis base relue le 18 : absente, la preuve tient.
      expect(
        summarizeGa4PartialDates(
          [proven, failure('2026-12-17T04:00:00Z')],
          ctx,
        ).map((d) => d.resume),
      ).toEqual(['backfill']);
    });
  });

  it('run limité à des segments de pages : ne lève jamais un état partiel, même s’il a écrit des lignes', () => {
    const partialRun = run('2026-12-10T04:00:00Z', 'r-10', {
      ingested: ['2026-12-07'],
      partial: ['2026-12-07'],
    });
    const listed = (events: Parameters<typeof summarizeGa4PartialDates>[0]) =>
      summarizeGa4PartialDates(events, ctx).map((d) => [d.date, d.run_id]);
    // Forme journalisée par le collecteur : ni « ingérée » ni « vide ».
    expect(
      listed([
        run('2026-12-11T09:00:00Z', 'r-seg', {
          segment: ['2026-12-07'],
          ingested: [],
          empty: [],
          partial: [],
        }),
        partialRun,
      ]),
    ).toEqual([['2026-12-07', 'r-10']]);
    // Même si la date figurait dans `ingested`, `segment` l'emporte.
    expect(
      listed([
        run('2026-12-11T09:00:00Z', 'r-seg', {
          segment: ['2026-12-07'],
          ingested: ['2026-12-07'],
          partial: [],
        }),
        partialRun,
      ]),
    ).toEqual([['2026-12-07', 'r-10']]);
    // Un segment peut en revanche rendre une date partielle.
    expect(
      listed([
        run('2026-12-11T09:00:00Z', 'r-seg', {
          segment: ['2026-12-08'],
          ingested: [],
          partial: ['2026-12-08'],
        }),
      ]),
    ).toEqual([['2026-12-08', 'r-seg']]);
  });

  it('charges anciennes ou mal formées (sans dates, listes non conformes) : ignorées sans erreur', () => {
    const out = summarizeGa4PartialDates(
      [
        { created_at: '2026-12-19T04:00:00Z', payload: null },
        { created_at: '2026-12-18T04:00:00Z', payload: { source: 'ga4' } },
        run('2026-12-17T04:00:00Z', 'r-17', { partial: 'oui', ingested: [3] }),
      ],
      ctx,
    );
    expect(out).toEqual([]);
  });

  const supabaseReturning = (reply: { data: unknown; error: unknown }) => {
    const calls: Array<[string, ...unknown[]]> = [];
    const chain: Record<string, unknown> = {};
    for (const m of ['from', 'select', 'in', 'eq', 'order']) {
      chain[m] = (...args: unknown[]) => {
        calls.push([m, ...args]);
        return chain;
      };
    }
    chain.limit = (...args: unknown[]) => {
      calls.push(['limit', ...args]);
      return Promise.resolve(reply);
    };
    return { client: chain as never, calls };
  };

  it('getGa4PartialDates : lecture bornée des runs GA4 terminés, aucune écriture', async () => {
    const { client, calls } = supabaseReturning({
      data: [
        run('2026-12-19T04:00:00Z', 'r-19', { partial: ['2026-12-16'] }),
        run('2026-12-18T04:00:00Z', 'r-18', { ingested: ['2026-12-15'] }),
      ],
      error: null,
    });
    const state = await new SeoMonitoringRunsService().getGa4PartialDates(
      client,
      ctx,
    );
    expect(calls).toEqual([
      ['from', '__seo_event_log'],
      ['select', 'created_at, payload'],
      ['in', 'event_type', ['ingestion_run_completed', 'ingestion_run_failed']],
      ['eq', 'payload->>source', 'ga4'],
      ['order', 'created_at', { ascending: false }],
      ['limit', GA4_PARTIAL_JOURNAL_RUNS],
    ]);
    expect(state).toMatchObject({
      state: 'READ',
      runs_read: 2,
      runs_limit: GA4_PARTIAL_JOURNAL_RUNS,
      truncated: false,
      oldest_run_at: '2026-12-18T04:00:00Z',
      rolling_days: 1,
      dates: [{ date: '2026-12-16', resume: 'cli' }],
    });
    expect(state.state === 'READ' && state.note).toContain(
      'Aucune reprise automatique hors du job quotidien',
    );
    expect(state.state === 'READ' && state.note).toContain(
      '120 derniers jours, les dates absentes de la base',
    );
  });

  it('journal illisible : UNAVAILABLE avec la raison, jamais une liste vide', async () => {
    const { client } = supabaseReturning({
      data: null,
      error: { message: 'permission denied' },
    });
    await expect(
      new SeoMonitoringRunsService().getGa4PartialDates(client, ctx),
    ).resolves.toEqual({
      state: 'UNAVAILABLE',
      reason: 'journal GA4 illisible : permission denied',
      dates: null,
    });
  });
});
