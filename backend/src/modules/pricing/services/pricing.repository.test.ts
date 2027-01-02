/**
 * PricingRepository — reads used to match a tariff against existing prices.
 * The fake client returns unordered rows when no order is requested, as the
 * database may do: a page read without an order can miss a row.
 */
import { COMMIT_CHECKS_VERSION, PricingRepository } from './pricing.repository';

type Row = Record<string, unknown>;

class FakeQuery implements PromiseLike<{ data: Row[]; error: null }> {
  private orderBy: string | null = null;
  constructor(private rows: Row[]) {}
  select() {
    return this;
  }
  eq(col: string, v: unknown) {
    this.rows = this.rows.filter((r) => r[col] === v);
    return this;
  }
  gt(col: string, v: string | number) {
    this.rows = this.rows.filter((r) => (r[col] as string | number) > v);
    return this;
  }
  in(col: string, vs: unknown[]) {
    this.rows = this.rows.filter((r) => vs.includes(r[col]));
    return this;
  }
  order(col: string) {
    this.orderBy = col;
    return this;
  }
  limit(n: number) {
    const col = this.orderBy;
    if (col) {
      this.rows = [...this.rows].sort((a, b) =>
        (a[col] as string | number) < (b[col] as string | number) ? -1 : 1,
      );
    }
    this.rows = this.rows.slice(0, n);
    return this;
  }
  then<A, B>(
    ok?: ((v: { data: Row[]; error: null }) => A | PromiseLike<A>) | null,
    ko?: ((e: unknown) => B | PromiseLike<B>) | null,
  ) {
    return Promise.resolve({ data: this.rows, error: null }).then(ok, ko);
  }
}

function makeRepo(tables: Record<string, Row[]>) {
  const repo = Object.create(PricingRepository.prototype) as PricingRepository;
  const from = jest.fn((t: string) => new FakeQuery(tables[t] ?? []));
  Object.defineProperty(repo, 'supabase', { value: { from } });
  return { repo, from };
}

const shuffled = <T>(a: T[]): T[] => a.map((_, i) => a[(i * 7919) % a.length]); // 7919 is prime: a permutation

const price = (id: number, over: Row = {}): Row => ({
  pri_piece_id: String(id),
  pri_piece_id_i: id,
  pri_type: '0',
  pri_pm_id: '380',
  pri_ref: `T-${id}`,
  pri_ean: null,
  pri_dispo: '1',
  pri_achat_ht_n: '10.00',
  pri_marge_n: 50,
  pri_vente_ht_n: '15.00',
  pri_vente_ttc_n: '18.00',
  pricing_state: 'ACTIVE',
  ...over,
});

describe('PricingRepository — existing prices', () => {
  const ids = Array.from({ length: 2500 }, (_, i) => i + 1);

  it('reads every price row of the brand across pages', async () => {
    const { repo, from } = makeRepo({
      pieces_price: shuffled([
        ...ids.map((i) => price(i)),
        price(9001, { pri_pm_id: '999' }),
        price(9002, { pri_type: '1' }),
      ]),
    });
    const map = await repo.fetchExistingByBrand('380');
    expect(from).toHaveBeenCalledTimes(3);
    expect(map.size).toBe(2500);
    expect(map.get('T2500')).toMatchObject({
      priPieceIdI: 2500,
      achatHtCents: 1000,
      venteHtCents: 1500,
      expected: { achat_ht: '10.00', marge: 50, vente_ht: '15.00' },
    });
  });

  it('reads every catalog piece of the brand across pages', async () => {
    const { repo } = makeRepo({
      pieces: shuffled(
        ids.map((i) => ({
          piece_id: i,
          piece_ref: `C.${i}`,
          piece_pm_id: 380,
        })),
      ),
    });
    const map = await repo.fetchCatalogByBrand('380');
    expect(map.size).toBe(2500);
  });

  it('finds a price by piece id whatever its reference or brand, type 0 only', async () => {
    const { repo, from } = makeRepo({
      pieces_price: [
        ...ids.map((i) => price(i, { pri_pm_id: '999' })),
        price(3000, { pri_type: '1' }),
      ],
    });
    const map = await repo.fetchExistingByPieceIds([
      ...ids.slice(0, 1200),
      3000,
    ]);
    expect(from).toHaveBeenCalledTimes(3);
    expect(map.size).toBe(1200);
    expect(map.has(3000)).toBe(false);
  });
});

describe('PricingRepository.commitChunk', () => {
  const input = {
    batchId: 'b',
    chunkId: 'c',
    supplier: '71',
    operator: null,
    rows: [],
  };
  const withRpc = (data: unknown) => {
    const { repo } = makeRepo({});
    Object.defineProperty(repo, 'callRpc', {
      value: jest.fn().mockResolvedValue({ data, error: null }),
    });
    return repo;
  };

  it('returns the refused first offers', async () => {
    const res = { committed: 1, skipped: 0, missing: 0, conflicts: 2 };
    await expect(
      withRpc({ ...res, checks: COMMIT_CHECKS_VERSION }).commitChunk(input),
    ).resolves.toEqual(res);
  });

  it.each([
    ['served before the migration', {}],
    ['draft that counted conflicts only', { conflicts: 0 }],
    ['another version', { conflicts: 0, checks: 'expected-price-state.v0' }],
  ])(
    'stops when the deployed function is not the expected one: %s',
    async (_, r) => {
      const old = withRpc({ committed: 0, skipped: 0, missing: 0, ...r });
      await expect(old.assertCommitChecksDeployed('71')).rejects.toThrow(
        'is not applied',
      );
      await expect(old.commitChunk(input)).rejects.toThrow('is not applied');
    },
  );
});
