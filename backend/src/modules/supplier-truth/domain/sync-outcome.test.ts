import {
  assertNever,
  batchStatus,
  classifyCounts,
  publicErrorMessage,
  tally,
  type SupplierOutcome,
} from './sync-outcome';

const counts = (o: Partial<Parameters<typeof classifyCounts>[0]> = {}) => ({
  observations: 2,
  offersInserted: 2,
  unresolved: 0,
  unreadable: 0,
  ...o,
});
const ok: SupplierOutcome = { kind: 'succeeded', counts: counts() };
const muet: SupplierOutcome = {
  kind: 'unreadable',
  counts: counts({ unreadable: 2 }),
};
const ko = (offersInserted = 0): SupplierOutcome => ({
  kind: 'failed',
  stage: 'sync',
  error: 'x',
  offersInserted,
});
const ignore: SupplierOutcome = { kind: 'skipped', reason: 'no_credentials' };

describe('classifyCounts', () => {
  it.each([
    [counts(), 'succeeded'],
    [counts({ unreadable: 1 }), 'succeeded'],
    [counts({ unreadable: 2 }), 'unreadable'],
    [counts({ observations: 0, offersInserted: 0 }), 'unreadable'],
  ])('%j → %s', (c, kind) => {
    expect(classifyCounts(c).kind).toBe(kind);
  });
});

describe('batchStatus', () => {
  it.each([
    ['aucun fournisseur', [], 'no_eligible_target'],
    ['tous non éligibles', [ignore, ignore], 'no_eligible_target'],
    ['succès et non éligible', [ok, ignore], 'succeeded'],
    ['succès et échec', [ok, ko()], 'partial'],
    ['succès et portail muet', [ok, muet], 'partial'],
    ['échec après des écritures', [ko(1)], 'partial'],
    ['échecs', [ko(), ko()], 'failed'],
    ['échec et non éligible', [ko(), ignore], 'failed'],
    ['portails muets', [muet, muet], 'failed'],
  ] as [string, SupplierOutcome[], string][])(
    '%s',
    (_cas, outcomes, status) => {
      expect(batchStatus(outcomes)).toBe(status);
    },
  );
});

it('tally : compteurs publics', () => {
  expect(tally([ok, muet, ko(1), ignore])).toEqual({
    suppliersRun: 2,
    suppliersFailed: 1,
    suppliersSkipped: 1,
    offersInserted: 5,
  });
});

it('assertNever lève si une variante inconnue arrive à l’exécution', () => {
  expect(() => assertNever({ kind: 'inconnu' } as never)).toThrow('inconnu');
});

describe('publicErrorMessage', () => {
  it('retire le Call log et masque le secret, brut ou encodé', () => {
    expect(
      publicErrorMessage(
        'goto https://x/?p=a%26b : a&b refusé\nCall log:\n  - fill("a&b")',
        ['a&b', undefined, ''],
      ),
    ).toBe('goto https://x/?p=*** : *** refusé');
  });
  it('laisse intact un message sans secret', () => {
    expect(publicErrorMessage('login refusé')).toBe('login refusé');
  });
});
