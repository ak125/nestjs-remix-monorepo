import { Injectable, Logger, type OnModuleDestroy } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Request, Response } from 'express';
import Redis from 'ioredis';
import { randomUUID } from 'node:crypto';
import { redisConnectionOptions } from '../../config/app.config';
import { FeatureFlagsService } from '../../config/feature-flags.service';
import {
  candidateAddress,
  eligible,
  parsePolicy,
  CLAUDE_POLICY,
  SEARCH_ROOT,
  POLICY_MAX_BYTES,
} from './search-policy';
import { RESERVE, RELEASE } from './search-quota.lua';
import { SearchQuotaExceeded } from '@common/guards/search-quota-exceeded';

@Injectable()
export class SearchQuotaService implements OnModuleDestroy {
  private readonly logger = new Logger(SearchQuotaService.name);
  private client?: Redis;
  private lastWarning = 0;
  // One bounded parsed snapshot, including invalid input. Always re-read the
  // authoritative bytes. Never extend the validity window on a cache hit.
  private snapshot?: { raw: string; policy: ReturnType<typeof parsePolicy> };

  private currentPolicy(raw: string, now: number) {
    if (this.snapshot?.raw !== raw)
      this.snapshot = { raw, policy: parsePolicy(raw, now) };
    const policy = this.snapshot.policy;
    return policy && policy.checkedAt <= now && policy.expiresAt > now
      ? policy
      : undefined;
  }

  constructor(
    private readonly flags: FeatureFlagsService,
    private readonly config: ConfigService,
  ) {}

  private async connection(): Promise<Redis> {
    if (!this.client) {
      if (!this.config.get('REDIS_URL'))
        throw new Error('Missing Redis target');
      this.client = new Redis({
        ...redisConnectionOptions((key) => this.config.get<string>(key)),
        lazyConnect: true,
        enableOfflineQueue: false,
        autoResendUnfulfilledCommands: false,
        maxRetriesPerRequest: 0,
        commandTimeout: 150,
        connectTimeout: 500,
      });
      this.client.on('error', () => this.warn('connection'));
      await this.client.connect();
    }
    return this.client;
  }

  onModuleDestroy() {
    this.client?.disconnect();
  }

  private warn(reason: string) {
    if (Date.now() - this.lastWarning >= 60000) {
      this.lastWarning = Date.now();
      this.logger.warn('Search quota: ' + reason);
    }
  }

  // true => one dedicated admission. false => run the full historic guard.
  // A dedicated refusal throws; it must never enter the ordinary bucket.
  async admit(req: Request, res: Response): Promise<boolean> {
    const mode = this.flags.searchCrawlerMode;
    if (mode === 'OFF') return false;
    const ip = candidateAddress(
      req,
      this.config.get<string>('SEARCH_CRAWLER_PROXY') ?? '',
    );
    if (!ip) return false;
    let redis: Redis;
    let raw: string;
    try {
      redis = await this.connection();
      raw = await redis.getrange(CLAUDE_POLICY, 0, POLICY_MAX_BYTES);
    } catch {
      this.warn('snapshot unavailable; ordinary limits');
      return false;
    }
    const policy = this.currentPolicy(raw, Date.now());
    if (!policy) {
      if (raw) this.warn('invalid or expired snapshot; ordinary limits');
      return false;
    }
    if (mode !== policy.mode || !eligible(policy, ip, req.url)) return false;

    const id = randomUUID();
    const root = SEARCH_ROOT + ':' + mode;
    const group = root + ':claude-search:pieces';
    const active = [group + ':active', root + ':active'];
    const metrics = group + ':metrics';
    const started = performance.now();
    let finished = false;
    const finish = () => {
      if (finished) return;
      finished = true;
      const status = res.writableFinished ? String(res.statusCode) : 'aborted';
      void redis
        .eval(
          RELEASE,
          4,
          ...active,
          metrics,
          SEARCH_ROOT + ':capacity',
          id,
          status,
          Math.ceil(performance.now() - started),
          mode,
        )
        .catch(() => this.warn('release failed; reconcile active slots'));
    };
    try {
      const result = await redis.eval(
        RESERVE,
        7,
        CLAUDE_POLICY,
        SEARCH_ROOT + ':capacity',
        group + ':hits',
        root + ':hits',
        ...active,
        metrics,
        raw,
        id,
        policy.perSecond,
        policy.perMinute,
        policy.perHour,
        policy.concurrency,
        policy.expiresAt,
        policy.checkedAt,
      );
      if (
        !Array.isArray(result) ||
        result.length !== 2 ||
        !Number.isInteger(result[1])
      ) {
        throw new Error('Invalid reservation response');
      }
      if (result[0] === 'ordinary') return false;
      if (result[0] !== 'allowed') {
        if (mode === 'ENFORCE')
          throw new SearchQuotaExceeded(Math.max(1, result[1]));
        return false;
      }
      res.once('finish', finish);
      res.once('close', finish);
      if (res.destroyed || res.writableFinished) finish();
      return mode === 'ENFORCE';
    } catch (error) {
      if (error instanceof SearchQuotaExceeded) throw error;
      // Ambiguous write: do not retry the reservation or grant a second chance.
      this.warn('reservation unavailable');
      finish();
      if (mode === 'ENFORCE') throw new SearchQuotaExceeded(1);
      return false;
    }
  }
}
