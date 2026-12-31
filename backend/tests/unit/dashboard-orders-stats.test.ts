/**
 * Chiffres des commandes au-delà du plafond de lecture.
 *
 * Requêtes HTTP réelles sur `api/dashboard`, avec les vrais services, le vrai
 * cache HTTP et le vrai filtre d'erreurs. La base en mémoire imite PostgREST :
 * 1000 lignes au plus par lecture, et un ordre qui change d'une lecture à
 * l'autre tant qu'aucun tri n'est demandé. Commandes fictives.
 */
import { INestApplication } from '@nestjs/common';
import { CacheModule } from '@nestjs/cache-manager';
import { Test } from '@nestjs/testing';
import { TABLES } from '@repo/database-types';
import request from 'supertest';

import { PermissionsService } from '../../src/auth/permissions.service';
import { OrdersService } from '../../src/database/services/orders.service';
import { DashboardController } from '../../src/modules/dashboard/dashboard.controller';
import { DashboardService } from '../../src/modules/dashboard/dashboard.service';
import { GlobalErrorFilter } from '../../src/modules/errors/filters/global-error.filter';

type Row = Record<string, string | null>;
interface Read {
  head: boolean;
  from: number;
}

const ROW_CAP = 1000;
const DETAIL = 'detail-interne-test';

/** `paid` commandes payées à 10,50 €, mêlées à `unpaid` commandes impayées. */
function orders(paid: number, unpaid: number): Row[] {
  const rows = Array.from({ length: paid + unpaid }, (_, i) => ({
    ord_id: String(100000 + i),
    ord_cst_id: 'client-a',
    ord_is_pay: i < paid ? '1' : '0',
    ord_total_ttc: i < paid ? '10.50' : '99.00',
  }));
  // Mélange fixe : une page ne contient jamais que des commandes payées.
  return rows.sort((a, b) =>
    [...a.ord_id].reverse().join('') < [...b.ord_id].reverse().join('')
      ? -1
      : 1,
  );
}

function fakeDatabase() {
  const state = {
    orders: [] as Row[],
    /** Lectures des commandes, dans l'ordre. */
    reads: [] as Read[],
    fails: (_read: Read) => false,
    /** HEAD en 404 : le client Supabase ne rend ni erreur ni total. */
    noTotal: false,
  };
  const from = (table: string) => {
    const isOrders = table === TABLES.xtr_order;
    let rows = isOrders ? state.orders : [];
    let sorted = false;
    let window = [0, ROW_CAP - 1];
    let options: { count?: string; head?: boolean } = {};
    const result = () => {
      const read = { head: Boolean(options.head), from: window[0] };
      if (isOrders) {
        state.reads.push(read);
        if (state.fails(read))
          return { data: null, count: null, error: { message: DETAIL } };
        if (state.noTotal) return { data: null, count: null, error: null };
      }
      const turn = sorted ? 0 : (state.reads.length * 7) % (rows.length || 1);
      const seen = [...rows.slice(turn), ...rows.slice(0, turn)];
      const last = Math.min(window[1], window[0] + ROW_CAP - 1);
      return {
        data: options.head ? null : seen.slice(window[0], last + 1),
        count: options.count === 'exact' ? rows.length : null,
        error: null,
      };
    };
    const builder = {
      select: (_columns: string, asked: typeof options = {}) => {
        options = asked;
        return builder;
      },
      eq: (column: string, value: string) => {
        rows = rows.filter((row) => row[column] === value);
        return builder;
      },
      in: () => builder,
      order: (column: string) => {
        // Seule une clé unique donne des pages qui ne se recouvrent pas.
        sorted = column === 'ord_id';
        rows = [...rows].sort((a, b) =>
          String(a[column]) < String(b[column]) ? -1 : 1,
        );
        return builder;
      },
      range: (first: number, last: number) => {
        window = [first, last];
        return builder;
      },
      then: (resolve: (value: unknown) => unknown) => resolve(result()),
    };
    return builder;
  };
  return { state, supabase: { from } };
}

const silent = { log: jest.fn(), warn: jest.fn(), error: jest.fn() };

/** Sans le constructeur : il exige la configuration de la base. */
function bare<T>(type: { prototype: object }, fields: object): T {
  const instance = Object.create(type.prototype);
  for (const [key, value] of Object.entries({ logger: silent, ...fields })) {
    Object.defineProperty(instance, key, { value });
  }
  return instance as T;
}

describe('chiffres des commandes', () => {
  let app: INestApplication;
  let db: ReturnType<typeof fakeDatabase>;
  let ordersService: OrdersService;
  /** Cache Redis de DashboardService. */
  let stored: Map<string, unknown>;

  beforeEach(async () => {
    db = fakeDatabase();
    stored = new Map();
    const { supabase } = db;
    ordersService = bare<OrdersService>(OrdersService, { supabase });
    const cacheService = {
      getOrSet: async (key: string, fetcher: () => Promise<unknown>) => {
        if (!stored.has(key)) stored.set(key, await fetcher());
        return stored.get(key);
      },
    };
    const moduleRef = await Test.createTestingModule({
      imports: [CacheModule.register()],
      controllers: [DashboardController],
      providers: [
        PermissionsService,
        {
          provide: DashboardService,
          useValue: bare(DashboardService, {
            supabase,
            cacheService,
            ordersService,
          }),
        },
      ],
    }).compile();
    app = moduleRef.createNestApplication({ logger: false });
    app.use((req: object, _res: unknown, next: () => void) => {
      Object.assign(req, {
        isAuthenticated: () => true,
        user: { id: 'equipe', level: 7, isAdmin: true, authSource: 'admin' },
      });
      next();
    });
    app.useGlobalFilters(
      new GlobalErrorFilter({ logError: async () => undefined } as never),
    );
    await app.init();
  });

  afterEach(() => app.close());

  const get = (path: string) =>
    request(app.getHttpServer()).get(`/api/dashboard/${path}`);
  const pages = () => db.state.reads.filter((read) => !read.head);

  it('plus de 1000 commandes : toutes sont comptées et sommées', async () => {
    db.state.orders = orders(1300, 1200);

    const res = await get('stats');
    expect(res.status).toBe(200);
    expect(res.body).toMatchObject({
      success: true,
      totalOrders: 2500,
      completedOrders: 1300,
      pendingOrders: 1200,
      totalRevenue: 13650,
      avgOrderValue: 10.5,
      conversionRate: 52,
    });
  });

  it.each([
    [999, 1],
    [1000, 1],
    [1001, 2],
    [2000, 2],
  ])('%i commandes payées : %i page(s) lue(s)', async (paid, expected) => {
    db.state.orders = orders(paid, 3);

    expect((await get('stats')).body).toMatchObject({
      completedOrders: paid,
      totalRevenue: paid * 10.5,
    });
    expect(pages().map((read) => read.from)).toEqual(
      Array.from({ length: expected }, (_, i) => i * 1000),
    );
  });

  it('un indicateur de paiement vide reste compté en attente', async () => {
    db.state.orders = [
      ...orders(1, 1),
      { ord_id: '1', ord_is_pay: null, ord_total_ttc: '5.00' },
    ];
    expect((await get('stats')).body).toMatchObject({
      totalOrders: 3,
      completedOrders: 1,
      pendingOrders: 2,
    });
  });

  it('base vide : de vrais zéros', async () => {
    const res = await get('stats');
    expect(res.status).toBe(200);
    expect(res.body).toMatchObject({
      success: true,
      totalOrders: 0,
      completedOrders: 0,
      pendingOrders: 0,
      totalRevenue: 0,
    });
  });

  describe.each(['stats', 'orders', 'commercial'])('panne sur %s', (path) => {
    it.each<[string, (state: typeof db.state) => void]>([
      [
        'deuxième page en erreur',
        (state) => (state.fails = (read) => !read.head && read.from === 1000),
      ],
      ['comptage en erreur', (state) => (state.fails = (read) => read.head)],
      ['réponse sans total', (state) => (state.noTotal = true)],
    ])('%s : erreur 500, rien en cache', async (_label, breakIt) => {
      db.state.orders = orders(1300, 1200);
      breakIt(db.state);

      const failed = await get(path);
      expect(failed.status).toBe(500);
      expect(failed.body.message).toBe('Lecture des commandes impossible');
      expect(JSON.stringify(failed.body)).not.toMatch(
        /detail-interne|total|Revenue|xtr_/i,
      );
      expect(stored.size).toBe(0);

      // La lecture suivante repart de la base, pas d'un échec gardé.
      db.state.fails = () => false;
      db.state.noTotal = false;
      const repaired = await get(path);
      expect(repaired.status).toBe(200);
      expect(JSON.stringify(repaired.body)).toContain('"totalRevenue":13650');
    });
  });

  describe('OrdersService.getOrdersStats', () => {
    it('un client : ses seules commandes, au-delà de 1000 aussi', async () => {
      db.state.orders = [
        ...orders(1100, 50),
        {
          ord_id: '1',
          ord_cst_id: 'client-b',
          ord_is_pay: '1',
          ord_total_ttc: '20.00',
        },
        {
          ord_id: '2',
          ord_cst_id: 'client-b',
          ord_is_pay: null,
          ord_total_ttc: '5.00',
        },
      ];

      expect(await ordersService.getOrdersStats('client-a')).toEqual({
        totalOrders: 1150,
        paidOrders: 1100,
        pendingOrders: 50,
        totalRevenue: 11550,
        averageOrderValue: 10.5,
      });
      // En attente = « 0 » écrit, comme avant : un indicateur vide n'y est pas.
      expect(await ordersService.getOrdersStats('client-b')).toEqual({
        totalOrders: 2,
        paidOrders: 1,
        pendingOrders: 0,
        totalRevenue: 20,
        averageOrderValue: 20,
      });
    });

    it('page incomplète : erreur, jamais un total partiel', async () => {
      db.state.orders = orders(1300, 0);
      const { from } = db.supabase;
      const cut = {
        from: (table: string) => {
          const query = from(table);
          const { range } = query;
          query.range = (first, last) => range(first, first ? first - 1 : last);
          return query;
        },
      };
      const service = bare<OrdersService>(OrdersService, { supabase: cut });
      await expect(service.getOrdersStats()).rejects.toThrow('incomplète');
    });
  });
});
