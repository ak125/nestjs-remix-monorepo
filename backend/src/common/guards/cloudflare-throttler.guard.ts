import {
  Injectable,
  Inject,
  Optional,
  type ExecutionContext,
} from '@nestjs/common';
import { SearchQuotaService } from '../../modules/bot-guard/search-quota.service';
import { SSR_DOCUMENT } from '../../modules/bot-guard/search-policy';
import { ThrottlerGuard } from '@nestjs/throttler';

/**
 * Throttler guard qui clé le rate-limit sur la VRAIE IP client.
 *
 * Contexte runtime : Cloudflare → Caddy → NestJS. La clé par défaut de
 * `ThrottlerGuard` (`req.ips[0] ?? req.ip`) dépend de `trust proxy` +
 * `X-Forwarded-For`. Si le proxy forwarde l'IP du pair immédiat (edge
 * Cloudflare, partagée par des milliers de clients d'un même PoP) au lieu de
 * la vraie IP client, TOUS ces clients partagent un seul bucket → 429
 * « Trop de requêtes » sur les routes no-cache qui tapent toujours l'origine
 * (/cart, /checkout, /account, /api/*).
 *
 * On lit en priorité `Cf-Connecting-Ip`, normalisé par Caddy en PROD :
 * le proxy accepte la valeur Cloudflare uniquement depuis ses plages fiables
 * et remplace les trois en-têtes IP par {client_ip}, y compris pour un accès
 * direct à l'origine. Cette garantie dépend de la configuration Caddy et de
 * l'absence de port applicatif publié. Hors Caddy (DEV / PREPROD / tests),
 * repli déterministe sur `X-Real-IP` puis la pile IP d'Express.
 *
 * Pas de fallback silencieux : la clé est toujours définie et déterministe.
 */
@Injectable()
export class CloudflareThrottlerGuard extends ThrottlerGuard {
  @Optional()
  @Inject(SearchQuotaService)
  private readonly searchQuota?: SearchQuotaService;

  override async canActivate(context: ExecutionContext): Promise<boolean> {
    if (
      this.searchQuota &&
      context.getType() === 'http' &&
      this.reflector.get<boolean>(SSR_DOCUMENT, context.getHandler())
    ) {
      const http = context.switchToHttp();
      if (await this.searchQuota.admit(http.getRequest(), http.getResponse()))
        return true;
    }
    return super.canActivate(context);
  }

  protected async getTracker(req: Record<string, any>): Promise<string> {
    const headers: Record<string, unknown> = req?.headers ?? {};

    // 1) Cloudflare authoritative client IP (PROD).
    const cfIp = this.firstIp(headers['cf-connecting-ip']);
    if (cfIp) return cfIp;

    // 2) X-Real-IP posé par Caddy ({client_ip}) en l'absence de CF.
    const realIp = this.firstIp(headers['x-real-ip']);
    if (realIp) return realIp;

    // 3) Repli : pile Express (respecte `trust proxy`).
    const expressIp =
      Array.isArray(req?.ips) && req.ips.length ? req.ips[0] : req?.ip;
    return typeof expressIp === 'string' && expressIp ? expressIp : 'unknown';
  }

  /** Première IP d'un en-tête, trimée. Accepte une valeur simple ou une liste. */
  private firstIp(value: unknown): string | undefined {
    if (typeof value !== 'string') return undefined;
    const first = value.split(',')[0]?.trim();
    return first ? first : undefined;
  }
}
