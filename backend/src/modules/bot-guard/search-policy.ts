import type { Request } from 'express';
import { isIP, BlockList } from 'node:net';
import { z } from 'zod';
import { ThrottlerException } from '@nestjs/throttler';

// Only the embedded SSR handler and the successful, ordinary BotGuard path
// can opt in. Neither identity is inferred from a request header.
export const SSR_DOCUMENT = Symbol('SSR_DOCUMENT');
export const passedBotGuard: WeakMap<Request, string> = new WeakMap();

export class SearchQuotaExceeded extends ThrottlerException {
  constructor(readonly seconds: number) {
    super();
  }
}

export const SEARCH_ROOT = 'bot-guard:{search-quota}:v1';
export const CLAUDE_POLICY = SEARCH_ROOT + ':claude-search:pieces:policy';
export const POLICY_MAX_BYTES = 64 * 1024;
const hour = 3600000;
const pathPattern =
  /^\/pieces(?:\/[a-z0-9]+(?:-[a-z0-9]+)*-[1-9][0-9]*){4}\.html$/;
const manifest = z
  .object({
    provider: z.literal('Claude-SearchBot'),
    source: z.literal('https://claude.com/crawling/bots.json'),
    mode: z.enum(['OBSERVE', 'ENFORCE']),
    checkedAt: z.number().int().positive(),
    expiresAt: z.number().int().positive(),
    prefixes: z.array(z.string().max(52)).min(1).max(256),
    // Operator-reviewed canonical, public, anonymous R2 HTML documents only.
    paths: z.array(z.string().max(512).regex(pathPattern)).min(1).max(500),
    perSecond: z.number().int().min(1).max(2),
    perMinute: z.number().int().min(1).max(50),
    perHour: z.number().int().min(1).max(2000),
    concurrency: z.number().int().min(1).max(2),
  })
  .strict();

export function parsePolicy(raw: string, now: number) {
  if (!raw || Buffer.byteLength(raw) > POLICY_MAX_BYTES) return;
  try {
    const policy = manifest.parse(JSON.parse(raw));
    if (
      policy.checkedAt > now ||
      policy.expiresAt <= now ||
      policy.expiresAt - policy.checkedAt > 72 * hour
    )
      return;
    const networks = new BlockList();
    for (const range of policy.prefixes) {
      const match = /^([^/%]+)\/([1-9][0-9]{0,2})$/.exec(range);
      if (!match) return;
      const family = isIP(match[1]);
      const bits = Number(match[2]);
      // Reject overly broad updates, including default routes.
      if (!family || bits < (family === 4 ? 16 : 32)) return;
      networks.addSubnet(match[1], bits, family === 4 ? 'ipv4' : 'ipv6');
    }
    return { ...policy, networks };
  } catch {
    return;
  }
}

export type SearchPolicy = NonNullable<ReturnType<typeof parsePolicy>>;

export function candidateAddress(
  req: Request,
  proxy: string,
): string | undefined {
  const h = req.headers;
  if (
    !passedBotGuard.has(req) ||
    req.method !== 'GET' ||
    req.originalUrl !== req.url ||
    req.url.length > 512 ||
    !pathPattern.test(req.url) ||
    h.host !== 'www.automecanik.com' ||
    !/^https$/i.test(h['x-forwarded-proto'] as string) ||
    !h.accept
      ?.split(',')
      .some((part) => part.trim().toLowerCase() === 'text/html') ||
    /json/i.test(h.accept) ||
    req.user ||
    req.isAuthenticated?.() ||
    (req.session && Object.keys(req.session).some((k) => k !== 'cookie')) ||
    [
      'cookie',
      'authorization',
      'proxy-authorization',
      'range',
      'x-requested-with',
      'x-react-router-data',
      'x-remix-request',
      'x-user-id',
      'x-api-key',
      'transfer-encoding',
      'content-length',
      'content-type',
      'x-http-method-override',
    ].some((k) => h[k] !== undefined) ||
    (h['sec-fetch-dest'] !== undefined && h['sec-fetch-dest'] !== 'document')
  )
    return;
  const ua = h['user-agent'] ?? '';
  if (
    !/(?:^|[ (;])Claude-SearchBot(?:\/[0-9.]+)?(?:[ ;)]|$)/i.test(ua) ||
    /ClaudeBot|Claude-User|Googlebot|Bingbot|GPTBot|OAI-SearchBot|Perplexity|ChatGPT-User/i.test(
      ua,
    )
  )
    return;
  const peer = req.socket.remoteAddress?.replace(/^::ffff:/i, '');
  const ip = h['cf-connecting-ip'];
  if (
    !isIP(proxy) ||
    peer !== proxy ||
    typeof ip !== 'string' ||
    passedBotGuard.get(req) !== ip ||
    !isIP(ip) ||
    ip.includes('%') ||
    ip !== h['x-real-ip'] ||
    ip !== h['x-forwarded-for']
  )
    return;
  return ip;
}

export function eligible(policy: SearchPolicy, ip: string, path: string) {
  return (
    policy.paths.includes(path) &&
    policy.networks.check(ip, isIP(ip) === 4 ? 'ipv4' : 'ipv6')
  );
}
