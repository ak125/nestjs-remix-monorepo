import type { Request } from 'express';
import {
  candidateAddress,
  eligible,
  parsePolicy,
  passedBotGuard,
  POLICY_MAX_BYTES,
} from './search-policy';

const path = '/pieces/test-1/marque-2/modele-3/serie-4.html';
const proxy = '127.0.0.1';
const policy = {
  provider: 'Claude-SearchBot',
  source: 'https://claude.com/crawling/bots.json',
  mode: 'OBSERVE',
  checkedAt: 1000,
  expiresAt: 100000,
  prefixes: ['203.0.113.0/24', '2001:db8::/48'],
  paths: [path],
  perSecond: 2,
  perMinute: 50,
  perHour: 2000,
  concurrency: 2,
};
const parse = (patch: Record<string, unknown>) =>
  parsePolicy(JSON.stringify({ ...policy, ...patch }), 2000);
function request() {
  const req = {
    url: path,
    originalUrl: path,
    method: 'GET',
    socket: { remoteAddress: proxy },
    headers: {
      host: 'www.automecanik.com',
      accept: 'text/html',
      'x-forwarded-proto': 'https',
      'user-agent':
        'Mozilla/5.0 (compatible; Claude-SearchBot/1.0; +https://claude.com/)',
      'cf-connecting-ip': '203.0.113.2',
      'x-real-ip': '203.0.113.2',
      'x-forwarded-for': '203.0.113.2',
    },
  } as unknown as Request;
  passedBotGuard.set(req, '203.0.113.2');
  return req;
}
describe('Search policy: anonymous canonical R2 documents only', () => {
  it('requires a verified chain, matching network and exact approved URL', () => {
    const p = parse({})!;
    expect(candidateAddress(request(), proxy)).toBe('203.0.113.2');
    expect(eligible(p, '203.0.113.2', path)).toBe(true);
    expect(eligible(p, '2001:db8::1', path)).toBe(true);
    expect(eligible(p, '2001:db9::1', path)).toBe(false);
    expect(eligible(p, '192.0.2.10', path)).toBe(false);
    expect(eligible(p, '203.0.113.1', path.replace('serie', 'alias'))).toBe(
      false,
    );
    expect(candidateAddress(request(), '127.0.0.2')).toBeUndefined();
    const mismatched = request();
    passedBotGuard.set(mismatched, '192.0.2.1');
    expect(candidateAddress(mismatched, proxy)).toBeUndefined();
    const unchecked = request();
    passedBotGuard.delete(unchecked);
    expect(candidateAddress(unchecked, proxy)).toBeUndefined();
  });
  it.each(['', '{', 'x'.repeat(POLICY_MAX_BYTES + 1)])(
    'rejects missing or malformed policy %#',
    (raw) => {
      expect(parsePolicy(raw, 2000)).toBeUndefined();
    },
  );
  it.each([
    { mode: 'OFF' },
    { provider: 'ClaudeBot' },
    { checkedAt: 3000 },
    { expiresAt: 2000 },
    { expiresAt: 300000000 },
    { prefixes: [] },
    { prefixes: ['::/0'] },
    { prefixes: ['127.0.0.1/33'] },
    { prefixes: ['bad/18'] },
    { prefixes: ['203.0.113.0/24', 'bad'] },
    { paths: ['/pieces/a.html'] },
    { paths: [path + '?x'] },
    { perHour: 2001 },
    { concurrency: 3 },
    { source: 'other' },
  ])('invalid snapshot %# gets no dedicated budget', (p) =>
    expect(parse(p)).toBeUndefined(),
  );
  it.each([
    '/',
    '/api/rum',
    '/contact',
    '/login',
    '/cart',
    '/checkout',
    '/admin',
    '/payment',
    '/search',
    '/pieces/foo.html',
    path + '.data',
    path + '?',
    path + '?x=1',
    path + '#x',
    path.replace('test', '%74est'),
  ])('excludes %s', (url) => {
    expect(
      candidateAddress(
        Object.assign(request(), { url, originalUrl: url }),
        proxy,
      ),
    ).toBeUndefined();
  });
  it.each([
    { method: 'POST' },
    { method: 'HEAD' },
    { user: { id: 1 } },
    { session: { cart: [] } },
    { isAuthenticated: () => true },
    { originalUrl: '/api/other' },
  ])('excludes personalized or non-document request %#', (patch) => {
    expect(
      candidateAddress(Object.assign(request(), patch), proxy),
    ).toBeUndefined();
  });
  it.each([
    ['cookie', 'sid=1'],
    ['authorization', 'Bearer test'],
    ['x-real-ip', '192.0.2.3'],
    ['x-forwarded-for', '203.0.113.2, 127.0.0.1'],
    ['host', 'other.test'],
    ['accept', 'application/json'],
    ['user-agent', 'ClaudeBot'],
    ['user-agent', 'Claude-User'],
    ['user-agent', 'Claude-SearchBot OAI-SearchBot'],
    ['user-agent', 'unknown'],
    ['x-forwarded-proto', 'http'],
    ['sec-fetch-dest', 'empty'],
  ])('excludes mismatched %s', (k, v) => {
    const r = request();
    r.headers[k] = v;
    expect(candidateAddress(r, proxy)).toBeUndefined();
  });
});
