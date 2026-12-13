/**
 * inoshop (DistriCash) connector — Layer 1 I/O adapter.
 *
 * WHY Playwright (not raw HTTP + cheerio): empirically the inoshop search is
 * STATEFUL and JS-driven — login is form-POST-able, but the results page is only
 * rendered after the autocomplete→select→submit flow (a bare `GET /search?query_search`
 * 302-redirects to home). Replaying that multi-step flow over raw HTTP is brittle
 * (bricolage-prone) and more bot-detectable. A headless browser drives the exact
 * working flow and is gentler on anti-automation. Business logic stays in the pure,
 * tested `articleToObservation` mapper — this class only logs in + extracts DOM fields.
 *
 * ⚠️ Requires `playwright` (declared in package.json) + `npx playwright install chromium`.
 * Selectors below are from the live capture (ELH4261); they MUST be verified on a first
 * real run. Any extraction failure degrades to `parseError` (never a false in-stock).
 *
 * Anti-ban: one warm browser context, per-supplier rate profile + jitter, working-set
 * refs only (enforced by the scheduler), never a full-catalog crawl.
 */

import { Logger } from '@nestjs/common';
import { getErrorMessage } from '@common/utils/error.utils';
import { publicErrorMessage } from '../domain/sync-outcome';
import type { Browser, BrowserContext, Page } from 'playwright';
import {
  type SupplierConnector,
  type SupplierCredentials,
  type SupplierObservation,
} from './supplier-connector.interface';
import { articleToObservation, type InoshopArticle } from './inoshop-parse';
import { parseSearchHtml, type SearchRow } from './inoshop-search-parse';
import {
  assertReadOnlyRequest,
  installReadOnlyGuard,
} from './portal-read-only-guard';

export interface InoshopConnectorOptions {
  supplierId: string;
  baseUrl: string;
  /** Min delay between reference searches (anti-ban). */
  minRequestIntervalMs?: number;
  navigationTimeoutMs?: number;
}

const DEFAULTS = { minRequestIntervalMs: 1500, navigationTimeoutMs: 20000 };

export class InoshopConnector implements SupplierConnector {
  readonly platform = 'inoshop';
  readonly supplierId: string;
  private readonly logger = new Logger(InoshopConnector.name);
  private readonly baseUrl: string;
  private readonly opts: Required<InoshopConnectorOptions>;
  private browser?: Browser;
  private context?: BrowserContext;
  private loggedIn = false;

  constructor(options: InoshopConnectorOptions) {
    this.supplierId = options.supplierId;
    this.baseUrl = options.baseUrl.replace(/\/$/, '');
    this.opts = {
      ...DEFAULTS,
      ...options,
    } as Required<InoshopConnectorOptions>;
  }

  async login(creds: SupplierCredentials): Promise<void> {
    // A re-login (classifier session recovery) must not leak the previous browser.
    await this.close();
    const { chromium } = await import('playwright');
    this.browser = await chromium.launch({ headless: true });
    this.context = await this.browser.newContext({
      locale: 'fr-FR',
      userAgent:
        'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36',
    });
    // Lecture seule : toute écriture panier/commande de la page est avortée.
    await installReadOnlyGuard(this.context, (method, path) =>
      this.logger.warn(
        `inoshop : écriture panier/commande avortée (${method} ${path})`,
      ),
    );
    const page = await this.context.newPage();
    page.setDefaultNavigationTimeout(this.opts.navigationTimeoutMs);

    await page.goto(`${this.baseUrl}/login`, { waitUntil: 'domcontentloaded' });
    await page.fill('input[name="login"]', creds.user);
    await page.fill('input[name="password"]', creds.password);
    await page.click('button[type="submit"], [type="submit"]');

    // The portal authenticates, then boots its SPA asynchronously (transient
    // "Loading…" title), so the logout affordance renders a moment LATER than
    // `networkidle`. Wait for a DETERMINISTIC authenticated state — off the
    // /login route AND the logout link present — instead of checking too early
    // (which yielded a false "no authenticated session"). LIVE_VERIFY 2026-06-02.
    let authed = false;
    try {
      await page.waitForFunction(
        () =>
          !window.location.pathname.includes('/login') &&
          document.querySelector('a[href*="logout"]') != null,
        undefined,
        { timeout: this.opts.navigationTimeoutMs },
      );
      authed = true;
    } catch {
      authed = false;
    }
    await page.close();
    if (!authed) {
      throw new Error('inoshop login failed (no authenticated session)');
    }
    this.loggedIn = true;
    this.logger.log(`✅ inoshop login ok (supplier ${this.supplierId})`);
  }

  async fetchAvailability(refs: string[]): Promise<SupplierObservation[]> {
    if (!this.loggedIn || !this.context) {
      throw new Error('fetchAvailability called before login');
    }
    const out: SupplierObservation[] = [];
    const page = await this.context.newPage();
    page.setDefaultNavigationTimeout(this.opts.navigationTimeoutMs);
    try {
      for (const ref of refs) {
        try {
          out.push(...(await this.searchOne(page, ref)));
        } catch (e) {
          this.logger.warn(
            `inoshop fetch '${ref}' failed: ${publicErrorMessage(getErrorMessage(e))}`,
          );
          // safe degradation: emit a parseError observation, never a false in-stock
          out.push(
            articleToObservation({
              supplierId: this.supplierId,
              rawRef: ref,
              codeArticle: null,
              stock: null,
              dispoType: null,
              bestIcon: null,
            }),
          );
        }
        await this.jitterDelay();
      }
    } finally {
      await page.close();
    }
    return out;
  }

  /** Drive the stateful search via the autocomplete (the working browser flow). */
  private async searchOne(
    page: Page,
    ref: string,
  ): Promise<SupplierObservation[]> {
    await page.goto(`${this.baseUrl}/`, { waitUntil: 'domcontentloaded' });
    // The reference field is a tagsinput widget whose <input> is HIDDEN — you
    // click the styled invoker, type the ref, Tab to commit the tag, Enter to
    // submit, which NAVIGATES to /search where the .ARTICLE rows render.
    // (The old `input.fill()` hit the hidden node → "element not visible" → no
    // rows → every ref degraded to parseError.) LIVE_VERIFY 2026-06-02.
    await page.locator('#autocompletion-invoker').click();
    await page.keyboard.type(ref);
    await page.keyboard.press('Tab');
    await page.keyboard.press('Enter');
    await page
      .waitForURL((u) => u.toString().includes('/search'), {
        timeout: this.opts.navigationTimeoutMs,
      })
      .catch(() => undefined);
    await page
      .waitForLoadState('networkidle', {
        timeout: this.opts.navigationTimeoutMs,
      })
      .catch(() => undefined);

    // extract each rendered .ARTICLE row's data attributes (verified-on-first-run)
    const articles = (await page.$$eval('.ARTICLE', (nodes) =>
      nodes.map((n) => {
        const ds = (k: string) => n.getAttribute(k);
        // Net purchase price (achat HT) is a data-attribute, not row text.
        const priceText = ds('data-filtreprixachat') ?? ds('data-prix') ?? '';
        const icon =
          n.querySelector('img[src*="/stock/"]')?.getAttribute('src') ?? null;
        return {
          // supplier/searched ref (e.g. 314772), not the internal code (SBS314772)
          rawRef:
            ds('data-filtrecodearticlefournisseur') ||
            ds('data-filtrecodearticle') ||
            ds('data-ref') ||
            '',
          codeArticle: ds('data-filtrecodearticle'),
          stockRaw: ds('data-stock'),
          dispoType: ds('data-dispo-type'),
          icon,
          priceText,
        };
      }),
    )) as {
      rawRef: string;
      codeArticle: string | null;
      stockRaw: string | null;
      dispoType: string | null;
      icon: string | null;
      priceText: string;
    }[];

    if (articles.length === 0) {
      // no rows rendered → unresolved/parse-degraded for this ref (safe)
      return [
        articleToObservation({
          supplierId: this.supplierId,
          rawRef: ref,
          codeArticle: null,
          stock: null,
          dispoType: null,
          bestIcon: null,
        }),
      ];
    }

    return articles.map((a) => {
      const article: InoshopArticle = {
        supplierId: this.supplierId,
        rawRef: a.rawRef || ref,
        codeArticle: a.codeArticle,
        stock: a.stockRaw != null ? Number.parseInt(a.stockRaw, 10) : null,
        dispoType: a.dispoType,
        bestIcon: a.icon,
        priceBuyHt: parsePriceHt(a.priceText),
      };
      return articleToObservation(article);
    });
  }

  /**
   * BULK route (captured 2026-06-05): the Symfony search form's CSRF token, read
   * from the home page. Required by `POST /search`. Re-fetchable to recover from a
   * stale token without a full re-login.
   */
  async getCsrfToken(): Promise<string> {
    if (!this.context) throw new Error('getCsrfToken before login');
    const res = await this.context.request.get(`${this.baseUrl}/`);
    const html = await res.text();
    const token =
      html.match(/name="_token"[^>]*value="([^"]+)"/i)?.[1] ??
      html.match(/value="([^"]+)"[^>]*name="_token"/i)?.[1];
    if (!token) throw new Error('CSRF _token not found on home page');
    return token;
  }

  /**
   * BULK route: one `POST /search` with a MULTI-REF `reference_input` array returns
   * the full results HTML for ALL refs at once (~0.2s/ref vs ~17s/ref page render).
   * Replays the captured form over the logged-in context's cookies — no browser
   * render. Returns deduped product rows; the caller brand/EAN-locks per feed ref.
   * Throws on non-200 (session/CSRF expiry) so the caller can refresh + retry.
   */
  async fetchSearchRows(refs: string[], token: string): Promise<SearchRow[]> {
    return (await this.fetchSearchRaw(refs, token)).rows;
  }

  /** Same as {@link fetchSearchRows} but also returns the raw HTML (diagnostics/cache). */
  async fetchSearchRaw(
    refs: string[],
    token: string,
    timeoutMs = 60000,
  ): Promise<{ html: string; rows: SearchRow[] }> {
    if (!this.context) throw new Error('fetchSearchRaw before login');
    // Appel direct hors navigateur : la garde de route ne le voit pas.
    assertReadOnlyRequest('POST', `${this.baseUrl}/search`);
    const res = await this.context.request.post(`${this.baseUrl}/search`, {
      // the portal can be slow generating large multi-ref result sets — give it room
      // (default Playwright request timeout is 30s, which 504/timeouts the big batches)
      timeout: timeoutMs,
      form: {
        _token: token,
        reference_input: JSON.stringify(
          refs.map((r) => ({
            code: r,
            label: r,
            type: 'reference',
            noUpdateSource: false,
          })),
        ),
        tyre_inputs: JSON.stringify({
          pneu_larg: '',
          pneu_haut: '',
          pneu_diam: '',
          pneu_indc: '',
          pneu_indv: '',
        }),
        quantite: '1',
        user_filters: '{}',
        searchTypeDefaut: 'recherche_standard',
      },
    });
    if (res.status() !== 200) {
      throw new Error(`POST /search status ${res.status()}`);
    }
    const html = await res.text();
    return { html, rows: parseSearchHtml(html) };
  }

  private async jitterDelay(): Promise<void> {
    const base = this.opts.minRequestIntervalMs;
    const ms = base + Math.floor(Math.random() * base);
    await new Promise((r) => setTimeout(r, ms));
  }

  async close(): Promise<void> {
    try {
      await this.context?.close();
    } finally {
      await this.browser?.close();
      this.browser = undefined;
      this.context = undefined;
      this.loggedIn = false;
    }
  }
}

/** Parse "10,60 €" / "10.60€" → 10.6; null when absent. */
export function parsePriceHt(text: string): number | null {
  const m = (text || '').match(/(\d+)[.,](\d{2})/);
  if (!m) return null;
  return Number.parseFloat(`${m[1]}.${m[2]}`);
}
