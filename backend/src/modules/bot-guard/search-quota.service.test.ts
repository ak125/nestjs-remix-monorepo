import { Logger, type INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { APP_GUARD } from '@nestjs/core';
import { Test } from '@nestjs/testing';
import { ThrottlerModule } from '@nestjs/throttler';
import { randomUUID } from 'node:crypto';
import type { Request, Response } from 'express';
import Redis from 'ioredis';
import request from 'supertest';
import { CloudflareThrottlerGuard } from '../../common/guards/cloudflare-throttler.guard';
import { FeatureFlagsService } from '../../config/feature-flags.service';
import { THROTTLER_TIERS } from '../../config/throttler-tiers.config';
import { shouldSkipThrottling } from '../../config/throttler-skip.config';
import { RemixController } from '../../remix/remix.controller';
import { RemixService } from '../../remix/remix.service';
import { RemixApiService } from '../../remix/remix-api.service';
import { GlobalErrorFilter } from '../errors/filters/global-error.filter';
import { BotGuardMiddleware } from './bot-guard.middleware';
import { SearchQuotaService } from './search-quota.service';
import { CLAUDE_POLICY, SEARCH_ROOT } from './search-policy';
import { RESERVE, RELEASE } from './search-quota.lua';

jest.mock('@fafa/frontend', () => ({
  getServerBuild: async () => ({}),
  getCreateAppLoadContext: async () => () => ({}),
}));
jest.mock('../../remix/remix.service', () => ({ RemixService: class {} }));
jest.mock('../../remix/remix-api.service', () => ({
  RemixApiService: class {},
}));
jest.mock('@react-router/express', () => ({
  createRequestHandler: () => (_r: Request, res: Response) =>
    res
      .status(_r.headers['x-test-failure'] ? 503 : 200)
      .type('html')
      .send('<h1>Fixture R2</h1>'),
}));

const socket = process.env.BOT_GUARD_TEST_REDIS_SOCKET;
if (
  socket &&
  !/^\/tmp\/automecanik-botguard-[A-Za-z0-9]+\/redis\.sock$/.test(socket)
)
  throw new Error('Test Redis must use the private test socket');
const path = '/pieces/test-1/marque-2/modele-3/serie-4.html';
const capacity = SEARCH_ROOT + ':capacity';
const root = SEARCH_ROOT + ':ENFORCE';
const group = root + ':claude-search:pieces';
const snapshot = (patch: Record<string, unknown> = {}) =>
  JSON.stringify({
    provider: 'Claude-SearchBot',
    mode: 'ENFORCE',
    source: 'https://claude.com/crawling/bots.json',
    checkedAt: Date.now() - 2000,
    expiresAt: Date.now() + 60000,
    prefixes: ['203.0.113.0/24', '2001:db8::/48'],
    paths: [path],
    perSecond: 2,
    perMinute: 50,
    perHour: 2000,
    concurrency: 2,
    ...patch,
  });

(socket ? describe : describe.skip)(
  'Real Redis + Nest guard + BotGuard middleware + SSR controller + error filter',
  () => {
    let app: INestApplication;
    let redis: Redis, peer: Redis;
    let mode: string;
    let blocked = false;
    const mockLog = jest.fn().mockResolvedValue(undefined);
    const hit = (ip = '203.0.113.1', url = path, ua = 'Claude-SearchBot/1.0') =>
      request(app.getHttpServer())
        .get(url)
        .set('Host', 'www.automecanik.com')
        .set('Accept', 'text/html')
        .set('User-Agent', ua)
        .set('X-Forwarded-Proto', 'https')
        .set('CF-Connecting-IP', ip)
        .set('X-Real-IP', ip)
        .set('X-Forwarded-For', ip);
    beforeEach(async () => {
      mode = 'ENFORCE';
      blocked = false;
      const keyPrefix = 'test:quota:' + randomUUID() + ':';
      redis = new Redis({ path: socket, keyPrefix, maxRetriesPerRequest: 0 });
      peer = new Redis({ path: socket, keyPrefix, maxRetriesPerRequest: 0 });
      await redis.set(CLAUDE_POLICY, snapshot());
      await redis.set(capacity, 'normal');
      const config = {
        get: (k: string) =>
          k === 'SEARCH_CRAWLER_MODE'
            ? mode
            : k === 'SEARCH_CRAWLER_PROXY'
              ? '127.0.0.1'
              : undefined,
      };
      const mod = await Test.createTestingModule({
        imports: [
          ThrottlerModule.forRoot({
            throttlers: THROTTLER_TIERS,
            skipIf: shouldSkipThrottling,
          }),
        ],
        controllers: [RemixController],
        providers: [
          { provide: APP_GUARD, useClass: CloudflareThrottlerGuard },
          { provide: ConfigService, useValue: config },
          FeatureFlagsService,
          SearchQuotaService,
          { provide: RemixService, useValue: {} },
          {
            provide: RemixApiService,
            useValue: { createRequestPort: () => ({}) },
          },
        ],
      }).compile();
      Object.assign(mod.get(SearchQuotaService), { client: redis });
      app = mod.createNestApplication();
      const middleware = new BotGuardMiddleware(
        {
          isEnabled: () => true,
          isIpBlocked: async () => false,
          isVerifiedSearchEngine: async () => false,
          isCountryBlocked: async () => blocked,
          logBlocked: async () => {},
          getSuspicionThreshold: () => 80,
          calculateSuspicionScore: () => 0,
          trackAllowed: async () => {},
        } as never,
        { verify: () => false, isExemptEgressIp: () => false } as never,
      );
      app.use(middleware.use.bind(middleware));
      app.useGlobalFilters(
        new GlobalErrorFilter({ logError: mockLog } as never),
      );
      await app.listen(0, '127.0.0.1');
    });
    afterEach(async () => {
      await app?.close();
      redis?.disconnect();
      peer?.disconnect();
      jest.restoreAllMocks();
    });
    it('bounds mixed traffic and recovers without charging ordinary sessions', async () => {
      // Local Nest only. The renderer is a fixed test fixture, not a capacity forecast.
      const routes = [
        '/',
        '/recherche',
        path,
        '/fiche/demo',
        '/cart',
        '/login',
        '/checkout',
        '/contact',
      ];
      const mobile = 'Mozilla/5.0 (Linux; Android) Mobile';
      const desktop = 'Mozilla/5.0 (X11; Linux x86_64)';
      const scenarios = [
        'warm',
        'human',
        'legacy',
        'shadow',
        'dedicated',
        'multi',
        'pressure',
        'degraded',
        'off',
      ];
      for (const scenario of scenarios) {
        mode =
          scenario === 'shadow'
            ? 'OBSERVE'
            : ['dedicated', 'multi', 'pressure', 'degraded'].includes(scenario)
              ? 'ENFORCE'
              : 'OFF';
        await redis.set(CLAUDE_POLICY, snapshot({ mode }));
        await redis.set(
          capacity,
          scenario === 'pressure' ? 'reduced' : 'normal',
        );
        if (scenario === 'degraded') await redis.set(CLAUDE_POLICY, 'invalid');
        const times: number[] = [];
        const statuses: Record<string, number> = {};
        const start = performance.now();
        const cpu = process.cpuUsage();
        const rss = process.memoryUsage().rss;
        const batches = process.env.SEARCH_QUOTA_BENCH === '1' ? 16 : 2;
        for (let b = 0; b < batches; b++) {
          const width = 2 + 2 * (b % 4);
          const customers = Array.from({ length: width }, async (_, i) => {
            const t = performance.now();
            const res = await hit(
              '192.0.2.' + (b * 10 + i + 1),
              routes[(i + b) % routes.length],
              b % 2 ? mobile : desktop,
            )
              .set('Cookie', 'sid=synthetic')
              .expect(200);
            times.push(performance.now() - t);
            expect(res.headers['x-ratelimit-limit-long']).toBe('2000');
          });
          const bots = ['warm', 'human'].includes(scenario)
            ? []
            : Array.from({ length: 2 }, async (_, i) => {
                const name =
                  scenario === 'multi' && i === 0
                    ? 'OAI-SearchBot'
                    : 'Claude-SearchBot';
                const res = await hit(
                  '203.0.113.' + (b * 2 + i + 1),
                  path,
                  name,
                );
                expect([200, 429]).toContain(res.status);
                if (
                  name === 'OAI-SearchBot' ||
                  scenario === 'shadow' ||
                  scenario === 'degraded' ||
                  mode === 'OFF'
                ) {
                  expect(res.headers['x-ratelimit-limit-long']).toBe('2000');
                }
                const k = name + '-' + res.status;
                statuses[k] = (statuses[k] || 0) + 1;
              });
          await Promise.all([...customers, ...bots]);
          if (
            performance.now() - start > 8000 ||
            process.memoryUsage().rss - rss > 160 * 1024 * 1024
          )
            throw new Error('Stop: local benchmark time/memory limit');
        }
        times.sort((a, b) => a - b);
        const elapsed = performance.now() - start;
        const used = process.cpuUsage(cpu);
        if (process.env.SEARCH_QUOTA_BENCH === '1') {
          process.stdout.write(
            'S1_MEASURE ' +
              JSON.stringify({
                scenario,
                n: times.length,
                statuses,
                elapsed: Math.round(elapsed),
                cpuMs: Math.round((used.user + used.system) / 1000),
                rssMiB: Math.round(process.memoryUsage().rss / 1048576),
                ms: [0.5, 0.75, 0.95, 0.99].map((p) =>
                  Number(times[Math.ceil(p * times.length) - 1].toFixed(2)),
                ),
              }) +
              '\n',
          );
        }
      }
    }, 30000);
    it('stops on an enforced server failure until manual recovery, never on shadow traffic', async () => {
      mode = 'OBSERVE';
      await redis.set(CLAUDE_POLICY, snapshot({ mode }));
      await hit().set('X-Test-Failure', '1').expect(503);
      expect(await redis.get(capacity)).toBe('normal');
      mode = 'ENFORCE';
      await redis.set(CLAUDE_POLICY, snapshot());
      await hit().set('X-Test-Failure', '1').expect(503);
      expect(await redis.get(capacity)).toBe('paused');
      const ordinary = await hit().expect(200);
      expect(ordinary.headers['x-ratelimit-limit-long']).toBe('2000');
      expect(await redis.get(capacity)).toBe('paused');
    });
    it('retains no stale privilege when the same snapshot expires or is replaced', async () => {
      const now = Date.now();
      await redis.set(CLAUDE_POLICY, snapshot({ expiresAt: now + 30000 }));
      await hit().expect(200);
      const clock = jest.spyOn(Date, 'now').mockReturnValue(now + 31000);
      const after = await hit().expect(200);
      clock.mockRestore();
      expect(after.headers['x-ratelimit-limit-long']).toBe('2000');
      await redis.set(
        CLAUDE_POLICY,
        snapshot({ paths: [path.replace('serie', 'other')] }),
      );
      expect((await hit().expect(200)).headers['x-ratelimit-limit-long']).toBe(
        '2000',
      );
      expect(await redis.zcard(root + ':hits')).toBe(1);
    });
    it.each([
      [2, 1000],
      [50, 60000],
      [2000, 3600000],
    ])(
      'limits the real %i boundary with the correct wait',
      async (limit, window) => {
        const key = group + ':hits';
        const at = Date.now() - Math.floor(window / 2);
        const seed = redis.pipeline();
        for (let i = 0; i < limit; i++) seed.zadd(key, at, String(i));
        await seed.exec();
        const no = await hit().expect(429);
        const seconds = Number(no.headers['retry-after']);
        expect(seconds).toBeLessThanOrEqual(Math.ceil(window / 2000));
        expect(seconds).toBeGreaterThanOrEqual(
          Math.max(1, Math.floor(window / 2000) - 1),
        );
        expect(await redis.zcard(key)).toBe(limit);
        await redis.zadd(key, Date.now() - window - 1000, '0');
        await hit().expect(200);
        expect(await redis.zcard(root + ':hits')).toBe(1);
      },
    );
    it('OFF / unknown retain historical counts without Redis access', async () => {
      const spy = jest.spyOn(redis, 'getrange');
      for (const setting of ['OFF', 'INVALID']) {
        mode = setting;
        const res = await hit().expect(200);
        expect(res.headers['x-ratelimit-limit-long']).toBe('2000');
      }
      expect(spy).not.toHaveBeenCalled();
    });
    it('OBSERVE denies in shadow, no change to responses or historic counters', async () => {
      mode = 'OBSERVE';
      await redis.set(CLAUDE_POLICY, snapshot({ mode, perHour: 1 }));
      await hit().expect(200);
      const res = await hit().expect(200);
      expect(res.headers['x-ratelimit-remaining-long']).toBe('1998');
      expect(await redis.zcard(SEARCH_ROOT + ':OBSERVE:hits')).toBe(1);
      expect(await redis.zcard(root + ':hits')).toBe(0);
    });
    it('ENFORCE pools IPs, keeps 429 HTML with actual retry and restores ordinary counters on OFF', async () => {
      await redis.set(CLAUDE_POLICY, snapshot({ perHour: 1 }));
      const ok = await hit().expect(200);
      expect(ok.text).toContain('Fixture R2');
      expect(ok.headers['x-ratelimit-limit-long']).toBeUndefined();
      const no = await hit('2001:db8::1').expect(429);
      expect(+no.headers['retry-after']).toBeGreaterThan(3590);
      expect(no.headers['content-type']).toContain('text/html');
      expect(no.headers['x-robots-tag']).toContain('noindex');
      expect(await redis.scard(root + ':active')).toBe(0);
      await redis.del(CLAUDE_POLICY);
      expect(
        (await hit().expect(200)).headers['x-ratelimit-remaining-long'],
      ).toBe('1999');
      await redis.set(CLAUDE_POLICY, snapshot());
      await redis.set(capacity, 'off');
      expect(
        (await hit().expect(200)).headers['x-ratelimit-remaining-long'],
      ).toBe('1998');
    });
    it('does not promote other providers, sessions, expired data, non-approved pages or blocked traffic', async () => {
      const ordinary = [
        hit('192.0.2.6'),
        hit().set('Cookie', 'sid=test'),
        hit('203.0.113.2', path, 'OAI-SearchBot'),
        hit('203.0.113.3', path + '?x=1'),
        hit('203.0.113.4', path + '.data'),
        hit('203.0.113.5', path.replace('serie', 'alias')),
      ];
      for (const call of ordinary)
        expect((await call.expect(200)).headers['x-ratelimit-limit-long']).toBe(
          '2000',
        );
      blocked = true;
      await hit().set('CF-IPCountry', 'FR').expect(403);
      blocked = false;
      await redis.set(CLAUDE_POLICY, snapshot({ expiresAt: Date.now() - 1 }));
      await hit().expect(200);
      expect(await redis.zcard(root + ':hits')).toBe(0);
    });
    it('does not retry a failed admission on the ordinary quota; observation remains transparent', async () => {
      jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
      await redis.set(root + ':hits', 'wrong-type');
      await hit().expect(429);
      mode = 'OBSERVE';
      await redis.set(CLAUDE_POLICY, snapshot({ mode }));
      await redis.set(SEARCH_ROOT + ':OBSERVE:hits', 'wrong-type');
      expect(
        (await hit().expect(200)).headers['x-ratelimit-remaining-long'],
      ).toBe('1999');
      redis.disconnect();
      expect(
        (await hit().expect(200)).headers['x-ratelimit-remaining-long'],
      ).toBe('1998');
    });
    it('two independent clients share one atomic global ceiling, release and expire', async () => {
      const raw = snapshot();
      await redis.set(CLAUDE_POLICY, raw);
      const other = root + ':fixture';
      const reserve = (db: Redis, p: string, id: string) =>
        db.eval(
          RESERVE,
          7,
          CLAUDE_POLICY,
          capacity,
          p + ':hits',
          root + ':hits',
          p + ':active',
          root + ':active',
          p + ':metrics',
          raw,
          id,
          2,
          50,
          2000,
          2,
          Date.now() + 60000,
          Date.now() - 2000,
        );
      const attempts = await Promise.all(
        Array.from({ length: 12 }, (_, i) =>
          reserve(i % 2 ? redis : peer, i % 2 ? group : other, String(i)),
        ),
      );
      expect(
        attempts.filter((x) => Array.isArray(x) && x[0] === 'allowed'),
      ).toHaveLength(2);
      expect(await peer.scard(root + ':active')).toBe(2);
      await redis.del(root + ':hits', group + ':hits', other + ':hits');
      expect(await reserve(peer, other, 'full')).toEqual([
        expect.stringContaining('busy'),
        1,
      ]);
      for (let i = 0; i < 12; i++) {
        const p = i % 2 ? group : other;
        await redis.eval(
          RELEASE,
          4,
          p + ':active',
          root + ':active',
          p + ':metrics',
          capacity,
          String(i),
          '200',
          100,
          'ENFORCE',
        );
      }
      expect(await peer.scard(root + ':active')).toBe(0);
      await peer.zadd(group + ':hits', Date.now() - 3601000, 'expired');
      await peer.set(capacity, 'reduced');
      expect(await reserve(redis, group, 'next')).toEqual(['allowed', 0]);
      expect(await redis.zcard(group + ':hits')).toBe(1);
      expect(await reserve(peer, other, 'other')).toEqual([
        expect.stringContaining('global'),
        1,
      ]);
      await peer.set(CLAUDE_POLICY, snapshot({ perHour: 3 }));
      expect(await reserve(redis, group, 'race')).toEqual(['ordinary', 0]);
    });
    it('respects the medium window and recovers after expiry without another penalty', async () => {
      await redis.set(CLAUDE_POLICY, snapshot({ perMinute: 1 }));
      await hit().expect(200);
      const no = await hit().expect(429);
      expect(+no.headers['retry-after']).toBeGreaterThan(55);
      const [id] = await redis.zrange(group + ':hits', 0, 0);
      await redis.zadd(group + ':hits', Date.now() - 61000, id);
      await hit().expect(200);
    });
  },
);
