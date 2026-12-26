/**
 * Recette de l'incident panier du 13 déc. 2026 (mandat JB) : ajout au panier,
 * revalidation du loader racine et manifeste React Router périmé.
 *
 * À lancer sur DEV seulement, un seul worker, sans reprise :
 *   E2E_INCIDENT_PANIER=true PLAYWRIGHT_BASE_URL=http://localhost:3000 \
 *     npx playwright test tests/e2e/incident-panier-manifeste.spec.ts \
 *     --project=chromium --workers=1 --retries=0 --repeat-each=10
 *
 * Familles : A application saine, B page au manifeste périmé, C diagnostic
 * causal. La famille D (défaillances vues par la sonde) vit avec la sonde, dans
 * tests/unit/purchase-probe-trace.test.ts.
 *
 * La page périmée est obtenue en réécrivant, dans le seul document de la page
 * produit, la version du manifeste embarqué : le serveur réel répond alors 204 +
 * X-Remix-Reload-Document à /__manifest, comme après une mise en production
 * quand un cache sert encore l'ancien HTML. Rien d'autre n'est simulé.
 *
 * Écritures : seul POST /api/cart/items part (panier dans le Redis local). Les
 * balises et les autres écritures sont neutralisées dans la page, selon
 * .claude/skills/web-vitals-audit/references/lab-probe-protocol.md. Jamais
 * contre la PROD ni la PREPROD : saut hors localhost et sans E2E_INCIDENT_PANIER.
 */

import { type BrowserContext, type Page, type Route } from '@playwright/test';
import { test, expect } from './fixtures';

// Page produit par défaut de la sonde du parcours d'achat (purchase-path.probe.ts).
const PRODUCT_PATH = '/pieces/plaquette-de-frein-402/chevrolet-44/cruze-iii-j305-44088/1-6-57414.html';
const PRODUCT_URL = PRODUCT_PATH + '?cb=lab-jb-incident-panier';
const PIECE_CARD = /^Voir .+ —/;
const ADD_BUTTON = /Ajouter au panier|Panier/;
const CART_OPENER = /^(Panier|Ouvrir le panier)/;

const STALE_VERSION = 'jb-version-perimee';
const VERSION_STORAGE_KEY = 'react-router-manifest-version';
const RELOAD_TEXT = 'Detected manifest version mismatch, reloading...';
const EAGER_TEXT = 'Detected a manifest version mismatch during eager route discovery';
const UNABLE_TEXT = 'Unable to discover routes due to manifest version mismatch.';
const CART_UPDATED_KEY = 'jb-cart-updated';
// Délai de l'écouteur cart:updated de root.tsx avant revalidator.revalidate().
const REVALIDATE_DEBOUNCE_MS = 300;
// Fenêtre d'observation pour conclure qu'aucun rechargement n'est annoncé.
const QUIET_WINDOW_MS = 2_000;

const viewports = {
  iphone: { width: 390, height: 844 },
  desktop: { width: 1440, height: 900 },
};

type Staleness = 'jamais' | 'une-fois' | 'toujours';
type EntryKind =
  | 'ajout_entetes'
  | 'ajout_corps_lu'
  | 'annonce_rechargement'
  | 'ecart_sans_rechargement'
  | 'decouverte_impossible'
  | 'document_demande'
  | 'document_recu'
  | 'document_echoue'
  | 'document_affiche'
  | 'manifeste_navigation'
  | 'manifeste_anticipe'
  | 'manifeste_reponse'
  | 'donnees_demandees'
  | 'donnees_recues';
type Entry = { t: number; kind: EntryKind; path?: string; status?: number; error?: string };
type Session = { journal: Entry[]; blocked: string[]; staleDocuments: () => number };
type Added = { productId: string; quantity: number; status: number };

const isCartAdd = (method: string, url: URL) => method === 'POST' && url.pathname === '/api/cart/items';

/** Bouchon du protocole de sonde labo, ouvert au seul POST d'ajout au panier. */
function pageStub(withoutRevalidation: boolean): string {
  return `(() => {
    Object.defineProperty(Navigator.prototype, 'sendBeacon', { configurable: true, value: () => true });
    const nativeFetch = window.fetch.bind(window);
    window.fetch = (input, init) => {
      const req = input instanceof Request ? input : null;
      const method = String((init && init.method) || (req ? req.method : 'GET')).toUpperCase();
      const keepalive = Boolean((init && init.keepalive) || (req && req.keepalive));
      const url = new URL(req ? req.url : String(input), location.href);
      const cartAdd = method === 'POST' && url.origin === location.origin && url.pathname === '/api/cart/items';
      return !cartAdd && (keepalive || (method !== 'GET' && method !== 'HEAD'))
        ? Promise.resolve(new Response(null, { status: 204 }))
        : nativeFetch(input, init);
    };
    window.addEventListener('cart:updated', (event) => {
      try {
        const seen = JSON.parse(sessionStorage.getItem('${CART_UPDATED_KEY}') || '[]');
        sessionStorage.setItem('${CART_UPDATED_KEY}', JSON.stringify([...seen, Date.now()]));
      } catch {}
      if (${withoutRevalidation}) event.stopImmediatePropagation();
    }, true);
  })();`;
}

function withStaleManifest(html: string): string {
  const at = html.indexOf('__reactRouterManifest');
  if (at < 0) throw new Error('manifeste embarqué introuvable dans le document');
  const tail = html.slice(at);
  const stale = tail.replace(/("version":\s*")[^"]+(")/, `$1${STALE_VERSION}$2`);
  if (stale === tail) throw new Error('version du manifeste introuvable dans le document');
  return html.slice(0, at) + stale;
}

/** Garde d'écriture, réécriture éventuelle du document produit, journal des événements. */
async function openSession(
  context: BrowserContext,
  page: Page,
  baseURL: string | undefined,
  options: { stale: Staleness; withoutRevalidation?: boolean },
): Promise<Session> {
  const origin = new URL(baseURL ?? '').origin;
  const journal: Entry[] = [];
  const blocked: string[] = [];
  let staleDocuments = 0;

  await context.addInitScript({ content: pageStub(options.withoutRevalidation === true) });
  await context.route('**/*', async (route: Route) => {
    const request = route.request();
    const url = new URL(request.url());
    if (url.origin !== origin) return route.abort('blockedbyclient');
    const method = request.method();
    if (isCartAdd(method, url)) return route.continue();
    if (method !== 'GET' && method !== 'HEAD' && method !== 'OPTIONS') {
      blocked.push(`${method} ${url.pathname}`);
      return route.abort('blockedbyclient');
    }
    const rewrite =
      request.isNavigationRequest() &&
      url.pathname === PRODUCT_PATH &&
      (options.stale === 'toujours' || (options.stale === 'une-fois' && staleDocuments === 0));
    if (!rewrite) return route.continue();
    const response = await route.fetch();
    staleDocuments += 1;
    return route.fulfill({ response, body: withStaleManifest(await response.text()) });
  });

  await page.goto('about:blank');
  const stubbed = await page.evaluate(() => [navigator.sendBeacon, window.fetch].map(String));
  expect(stubbed.join(' '), 'bouchon des écritures actif dans la page').not.toContain('[native code]');

  const local = (raw: string) => {
    const url = new URL(raw);
    return url.origin === origin ? url : null;
  };
  page.on('console', (message) => {
    const text = message.text();
    if (text.includes(RELOAD_TEXT)) journal.push({ t: Date.now(), kind: 'annonce_rechargement' });
    else if (text.includes(EAGER_TEXT)) journal.push({ t: Date.now(), kind: 'ecart_sans_rechargement' });
    else if (text.includes(UNABLE_TEXT)) journal.push({ t: Date.now(), kind: 'decouverte_impossible' });
  });
  page.on('request', (request) => {
    const url = local(request.url());
    if (!url) return;
    if (request.isNavigationRequest() && request.frame() === page.mainFrame()) {
      journal.push({ t: Date.now(), kind: 'document_demande', path: url.pathname });
    } else if (url.pathname === '/__manifest') {
      // Découverte par navigation ou revalidation : un chemin et ses ancêtres.
      const paths = (url.searchParams.get('paths') ?? '').split(',');
      const longest = paths.reduce((a, b) => (b.length > a.length ? b : a), '');
      const chain = paths.every((p) => longest.startsWith(p));
      journal.push(
        chain
          ? { t: Date.now(), kind: 'manifeste_navigation', path: longest }
          : { t: Date.now(), kind: 'manifeste_anticipe' },
      );
    } else if (url.pathname.endsWith('.data')) {
      journal.push({ t: Date.now(), kind: 'donnees_demandees', path: url.pathname });
    }
  });
  page.on('response', (response) => {
    const url = local(response.url());
    if (!url) return;
    const t = Date.now();
    const request = response.request();
    if (request.isNavigationRequest() && request.frame() === page.mainFrame()) {
      journal.push({ t, kind: 'document_recu', path: url.pathname, status: response.status() });
    } else if (isCartAdd(request.method(), url)) {
      journal.push({ t, kind: 'ajout_entetes', status: response.status() });
      void response.finished().then(() => journal.push({ t: Date.now(), kind: 'ajout_corps_lu' }));
    } else if (url.pathname === '/__manifest') {
      journal.push({ t, kind: 'manifeste_reponse', status: response.status() });
    } else if (url.pathname.endsWith('.data')) {
      journal.push({ t, kind: 'donnees_recues', path: url.pathname, status: response.status() });
    }
  });
  page.on('requestfailed', (request) => {
    const url = local(request.url());
    if (url && request.isNavigationRequest() && request.frame() === page.mainFrame()) {
      journal.push({
        t: Date.now(),
        kind: 'document_echoue',
        path: url.pathname,
        error: request.failure()?.errorText,
      });
    }
  });
  page.on('framenavigated', (frame) => {
    const url = frame === page.mainFrame() && frame.url().startsWith('http') ? local(frame.url()) : null;
    if (url) journal.push({ t: Date.now(), kind: 'document_affiche', path: url.pathname });
  });

  return { journal, blocked, staleDocuments: () => staleDocuments };
}

const first = (journal: Entry[], kind: EntryKind, after = 0, path?: string) =>
  journal.find((e) => e.kind === kind && e.t >= after && (path === undefined || e.path === path));
const count = (journal: Entry[], kind: EntryKind) => journal.filter((e) => e.kind === kind).length;

async function waitFor(journal: Entry[], kind: EntryKind, after = 0, path?: string): Promise<Entry> {
  await expect
    .poll(() => first(journal, kind, after, path) !== undefined, { message: `événement ${kind}` })
    .toBe(true);
  return first(journal, kind, after, path)!;
}

/** Ouvre la page produit, la fiche de la première pièce, et rend la main dès les en-têtes du POST. */
async function addPiece(page: Page): Promise<Added> {
  if (new URL(page.url()).pathname !== PRODUCT_PATH) await page.goto(PRODUCT_URL, { timeout: 60_000 });
  const card = page.getByRole('button', { name: PIECE_CARD }).filter({ visible: true }).first();
  const addButton = page
    .getByRole('dialog')
    .getByRole('button', { name: ADD_BUTTON })
    .filter({ visible: true })
    .first();
  // Avant l'hydratation, le clic n'ouvre rien : on le réessaie tant que la fiche est fermée.
  await expect(async () => {
    if (!(await addButton.isVisible())) await card.click({ timeout: 3_000 });
    await expect(addButton).toBeVisible({ timeout: 2_000 });
  }).toPass({ timeout: 45_000 });
  const [response] = await Promise.all([
    page.waitForResponse((r) => isCartAdd(r.request().method(), new URL(r.url()))),
    addButton.click(),
  ]);
  const posted = response.request().postDataJSON() as { product_id: number; quantity: number };
  expect(response.status(), 'POST /api/cart/items').toBeLessThan(300);
  return { productId: String(posted.product_id), quantity: posted.quantity, status: response.status() };
}

const line = (added: Added, times = 1) => `${added.productId} x ${added.quantity * times}`;

async function cartLines(context: BrowserContext): Promise<string[]> {
  const response = await context.request.get('/api/cart');
  expect(response.status(), 'GET /api/cart').toBe(200);
  const cart = (await response.json()) as { items?: Array<{ product_id: string; quantity: number }> };
  return (cart.items ?? []).map((item) => `${item.product_id} x ${item.quantity}`);
}

async function expectCartPage(page: Page, timeout = 15_000) {
  await expect(page.getByRole('link', { name: /Continuer vers la livraison/ })).toBeVisible({ timeout });
  await expect(page.locator('main')).not.toContainText(/panier est vide/i);
}

/**
 * Chemin réel du client vers le lien « Voir mon panier ». Depuis #2388, l'ajout ferme la fiche
 * et ouvre le tiroir du panier. Après un rechargement, le tiroir est fermé : le client passe par
 * le bouton panier de l'en-tête, qui bascule le tiroir (ne pas le cliquer si l'ajout l'ouvre).
 */
async function openCartByLink(page: Page, drawer: 'ouvert-par-ajout' | 'bouton-en-tete') {
  const link = page.getByRole('link', { name: /Voir mon panier/ });
  if (drawer === 'bouton-en-tete') {
    const opener = page.getByRole('button', { name: CART_OPENER }).filter({ visible: true }).first();
    await expect(async () => {
      if (!(await link.isVisible())) await opener.click({ timeout: 3_000 });
      await expect(link).toBeVisible({ timeout: 2_000 });
    }).toPass({ timeout: 30_000 });
  }
  await link.click();
  await expect(page).toHaveURL(/\/cart$/);
}

/** Rechargement de version complet : annonce, page produit redemandée après l'ajout, reçue, puis affichée. */
async function waitForReload(
  page: Page,
  journal: Entry[],
): Promise<{ announced: Entry; reasked: Entry; shown: Entry }> {
  const added = await waitFor(journal, 'ajout_entetes');
  const announced = await waitFor(journal, 'annonce_rechargement', added.t);
  const reasked = await waitFor(journal, 'document_demande', added.t, PRODUCT_PATH);
  const received = await waitFor(journal, 'document_recu', reasked.t, PRODUCT_PATH);
  expect(received.status, 'page produit rechargée').toBe(200);
  const shown = await waitFor(journal, 'document_affiche', received.t, PRODUCT_PATH);
  await page.waitForLoadState('load');
  return { announced, reasked, shown };
}

const storedVersion = (page: Page) => page.evaluate((key) => sessionStorage.getItem(key), VERSION_STORAGE_KEY);
const manifestVersion = (page: Page) =>
  page.evaluate(
    () => (window as unknown as { __reactRouterManifest?: { version?: string } }).__reactRouterManifest?.version,
  );
const cartUpdatedTimes = (page: Page) =>
  page.evaluate((key) => JSON.parse(sessionStorage.getItem(key) ?? '[]') as number[], CART_UPDATED_KEY);

test.describe('Incident panier du 13 déc. 2026 — manifeste périmé et revalidation', () => {
  test.skip(
    ({ baseURL }) =>
      process.env.E2E_INCIDENT_PANIER !== 'true' ||
      !baseURL ||
      !['localhost', '127.0.0.1'].includes(new URL(baseURL).hostname),
    'Écrit un panier : DEV local uniquement, sur demande (E2E_INCIDENT_PANIER=true)',
  );
  test.describe.configure({ timeout: 120_000 });

  test.afterEach(async ({ context }) => {
    const cleared = await context.request.delete('/api/cart');
    expect(cleared.status(), 'DELETE /api/cart').toBeLessThan(300);
    expect(await cartLines(context), 'panier vidé après le test').toEqual([]);
  });

  const report = (session: Session, extra: Record<string, unknown> = {}) => {
    const t0 = session.journal[0]?.t ?? 0;
    test.info().annotations.push({
      type: 'mesures',
      description: JSON.stringify({
        ...extra,
        documents_perimes: session.staleDocuments(),
        ecritures_refusees: session.blocked.length,
        journal: session.journal.map((e) => ({
          ...e,
          t: e.t - t0,
          path: e.path?.startsWith(PRODUCT_PATH) ? e.path.replace(PRODUCT_PATH, 'produit') : e.path,
        })),
      }),
    });
  };

  test.describe('A — application saine, même build', () => {
    for (const [name, size] of Object.entries(viewports)) {
      test(`[${name}] A1 ajout puis ouverture immédiate de /cart`, async ({ context, page, baseURL }) => {
        await page.setViewportSize(size);
        const session = await openSession(context, page, baseURL, { stale: 'jamais' });
        const added = await addPiece(page);
        const response = await page.goto('/cart');
        expect(response?.status(), 'GET /cart').toBe(200);
        await expectCartPage(page);
        expect(await cartLines(context)).toEqual([line(added)]);
        expect(count(session.journal, 'annonce_rechargement')).toBe(0);
        expect(count(session.journal, 'ecart_sans_rechargement')).toBe(0);
        expect(count(session.journal, 'document_echoue')).toBe(0);
        report(session);
      });

      test(`[${name}] A2 ajout puis lien « Voir mon panier »`, async ({ context, page, baseURL }) => {
        await page.setViewportSize(size);
        const session = await openSession(context, page, baseURL, { stale: 'jamais' });
        const added = await addPiece(page);
        await openCartByLink(page, 'ouvert-par-ajout');
        await expectCartPage(page);
        expect(await cartLines(context)).toEqual([line(added)]);
        expect(count(session.journal, 'annonce_rechargement')).toBe(0);
        expect(count(session.journal, 'decouverte_impossible')).toBe(0);
        report(session);
      });
    }
  });

  test.describe('B — page au manifeste périmé', () => {
    test('B1 course naturelle : ajout puis ouverture immédiate de /cart', async ({ context, page, baseURL }) => {
      const session = await openSession(context, page, baseURL, { stale: 'toujours' });
      const added = await addPiece(page);
      expect(await manifestVersion(page)).toBe(STALE_VERSION);
      const error = await page.goto('/cart').then(
        () => null,
        (e: Error) => e,
      );
      // Les deux issues sont admises ici : la course est mesurée, pas tranchée.
      if (error) {
        expect(error.message).toContain('net::ERR_ABORTED');
        await waitForReload(page, session.journal);
      } else {
        await expectCartPage(page);
      }
      expect(await cartLines(context)).toEqual([line(added)]);
      report(session, { issue: error ? 'ouverture_annulee' : 'panier_ouvert' });
    });

    test('B2 rechargement pendant l’ouverture de /cart : les cinq événements de l’incident', async ({
      context,
      page,
      baseURL,
    }) => {
      const session = await openSession(context, page, baseURL, { stale: 'toujours' });
      const added = await addPiece(page);
      // La réponse de /cart est retenue jusqu'à l'annonce : l'ordre de la course est imposé, pas attendu.
      await page.route('**/cart', async (route) => {
        await waitFor(session.journal, 'annonce_rechargement').catch(() => undefined);
        await route.fallback().catch(() => undefined);
      });
      const error = await page.goto('/cart').then(
        () => null,
        (e: Error) => e,
      );
      expect(error?.message, 'ouverture de /cart').toContain('net::ERR_ABORTED');
      const { announced, reasked, shown } = await waitForReload(page, session.journal);

      const asked = first(session.journal, 'document_demande', 0, '/cart')!;
      const aborted = first(session.journal, 'document_echoue', asked.t, '/cart');
      expect(aborted?.error, 'annulation de /cart').toContain('net::ERR_ABORTED');
      expect(announced.t).toBeGreaterThanOrEqual(asked.t);
      expect(reasked.t).toBeGreaterThanOrEqual(asked.t);
      expect(shown.t).toBeGreaterThanOrEqual(Math.max(aborted!.t, announced.t, reasked.t));
      expect(await storedVersion(page)).toBe(STALE_VERSION);

      // Une seule réouverture, sans nouvel ajout : le panier tient la pièce, une fois.
      await page.unroute('**/cart');
      const retry = await page.goto('/cart');
      expect(retry?.status(), 'GET /cart (réouverture)').toBe(200);
      await expectCartPage(page);
      expect(await cartLines(context)).toEqual([line(added)]);
      expect(count(session.journal, 'ajout_entetes')).toBe(1);
      expect(count(session.journal, 'annonce_rechargement')).toBe(1);
      report(session, {
        ms_depuis_demande_cart: {
          annulation: aborted!.t - asked.t,
          annonce: announced.t - asked.t,
          page_redemandee: reasked.t - asked.t,
          page_revenue: shown.t - asked.t,
        },
      });
    });

    test('B3 rechargement avant l’ouverture de /cart', async ({ context, page, baseURL }) => {
      const session = await openSession(context, page, baseURL, { stale: 'toujours' });
      const added = await addPiece(page);
      await waitForReload(page, session.journal);
      // Effet visible : la fiche de la pièce, ouverte au moment de l'ajout, est refermée.
      await expect(page.getByRole('dialog').filter({ visible: true })).toHaveCount(0);
      const response = await page.goto('/cart');
      expect(response?.status(), 'GET /cart').toBe(200);
      await expectCartPage(page);
      expect(await cartLines(context)).toEqual([line(added)]);
      expect(count(session.journal, 'annonce_rechargement')).toBe(1);
      report(session);
    });

    test('B4 /cart affiché avant la fin de la découverte : pas de rechargement', async ({ context, page, baseURL }) => {
      const session = await openSession(context, page, baseURL, { stale: 'toujours' });
      let release = () => {};
      const cartShown = new Promise<void>((resolve) => (release = resolve));
      let afterAdd = false;
      page.on('response', (r) => {
        if (isCartAdd(r.request().method(), new URL(r.url()))) afterAdd = true;
      });
      // La découverte qui suit l'ajout est retenue jusqu'à l'affichage de /cart.
      await page.route('**/__manifest*', async (route) => {
        if (afterAdd) await cartShown;
        await route.fallback().catch(() => undefined);
      });
      const added = await addPiece(page);
      const response = await page.goto('/cart');
      release();
      expect(response?.status(), 'GET /cart').toBe(200);
      await expectCartPage(page);
      expect(await cartLines(context)).toEqual([line(added)]);
      expect(count(session.journal, 'annonce_rechargement')).toBe(0);
      expect(count(session.journal, 'document_echoue')).toBe(0);
      report(session);
    });

    for (const [name, size] of Object.entries(viewports)) {
      test(`[${name}] B5 cache chaud : après le rechargement, le lien « Voir mon panier »`, async ({
        context,
        page,
        baseURL,
      }) => {
        await page.setViewportSize(size);
        const session = await openSession(context, page, baseURL, { stale: 'toujours' });
        const added = await addPiece(page);
        const { shown } = await waitForReload(page, session.journal);
        expect(await manifestVersion(page)).toBe(STALE_VERSION);
        expect(await storedVersion(page)).toBe(STALE_VERSION);
        expect(await cartLines(context)).toEqual([line(added)]);
        await openCartByLink(page, 'bouton-en-tete');
        // Défaut du 13 déc. 2026 (mandat JB) : sur cette page, la découverte de /cart est
        // impossible. Le lien doit donc demander le document /cart au serveur (lot B, JB-2).
        const asked = await waitFor(session.journal, 'document_demande', shown.t, '/cart');
        const received = await waitFor(session.journal, 'document_recu', asked.t, '/cart');
        expect(received.status, 'GET /cart').toBe(200);
        await expectCartPage(page);
        expect(await cartLines(context)).toEqual([line(added)]);
        expect(count(session.journal, 'annonce_rechargement'), 'un seul rechargement').toBe(1);
        expect(count(session.journal, 'document_echoue')).toBe(0);
        report(session);
      });
    }

    test('B6 cache froid : document à jour au rechargement, puis lien « Voir mon panier »', async ({
      context,
      page,
      baseURL,
    }) => {
      const session = await openSession(context, page, baseURL, { stale: 'une-fois' });
      const added = await addPiece(page);
      await waitForReload(page, session.journal);
      expect(await manifestVersion(page)).not.toBe(STALE_VERSION);
      // La première découverte réussie efface la marque de rechargement.
      await expect.poll(() => storedVersion(page)).toBeNull();
      await openCartByLink(page, 'bouton-en-tete');
      await expectCartPage(page);
      expect(await cartLines(context)).toEqual([line(added)]);
      expect(count(session.journal, 'annonce_rechargement')).toBe(1);
      expect(count(session.journal, 'decouverte_impossible')).toBe(0);
      expect(session.staleDocuments()).toBe(1);
      report(session);
    });

    test('B7 second ajout sur la page restée périmée : pas de second rechargement', async ({ context, page, baseURL }) => {
      const session = await openSession(context, page, baseURL, { stale: 'toujours' });
      const added = await addPiece(page);
      const { shown } = await waitForReload(page, session.journal);
      await addPiece(page);
      await waitFor(session.journal, 'decouverte_impossible', shown.t);
      await waitFor(session.journal, 'donnees_recues', shown.t);
      expect(count(session.journal, 'annonce_rechargement'), 'un seul rechargement').toBe(1);
      expect(session.journal.filter((e) => e.kind === 'document_demande' && e.t > shown.t)).toEqual([]);
      // Deux ajouts voulus de la même pièce : une ligne, quantité deux.
      expect(await cartLines(context)).toEqual([line(added, 2)]);
      report(session);
    });

    test('B8 clic sur « Voir mon panier » pendant le rechargement : course résiduelle caractérisée', async ({
      context,
      page,
      baseURL,
    }) => {
      const session = await openSession(context, page, baseURL, { stale: 'toujours' });
      // Ordre imposé, pas attendu : la découverte de routes ne répond qu'après le clic, et le
      // document /cart qu'après l'annonce du rechargement (la fenêtre réelle dure 300 ms + un aller-retour).
      let release!: () => void;
      const clicked = new Promise<void>((done) => {
        release = done;
      });
      await page.route('**/__manifest*', async (route) => {
        await clicked;
        await route.fallback().catch(() => undefined);
      });
      await page.route('**/cart', async (route) => {
        await waitFor(session.journal, 'annonce_rechargement').catch(() => undefined);
        await route.fallback().catch(() => undefined);
      });
      const added = await addPiece(page);
      const link = page.getByRole('link', { name: /Voir mon panier/ });
      await expect(link).toBeVisible();
      const clickAt = Date.now();
      await link.click({ noWaitAfter: true });
      release();

      // Premier document affiché après le clic : le panier, ou la page produit rechargée.
      const landing = () =>
        session.journal.find((e) => e.kind === 'document_affiche' && e.t >= clickAt && e.path !== undefined);
      await expect.poll(() => landing() !== undefined, { message: 'document affiché après le clic' }).toBe(true);
      await page.waitForLoadState('load');
      // Lot B (JB-2) : le clic demande le document /cart, puis le rechargement de React Router le
      // remplace par la page produit. Si cette fenêtre est fermée un jour, l'attendu devient '/cart'.
      expect(landing()!.path, 'premier clic, pendant la fenêtre').toBe(PRODUCT_PATH);
      const aborted = first(session.journal, 'document_echoue', clickAt, '/cart');
      expect(aborted?.error, 'document /cart remplacé').toContain('net::ERR_ABORTED');
      expect(count(session.journal, 'annonce_rechargement')).toBe(1);
      expect(await cartLines(context)).toEqual([line(added)]);

      // Le geste suivant du client aboutit : tiroir rouvert, lien, panier affiché avec sa ligne.
      await page.unroute('**/__manifest*');
      await page.unroute('**/cart');
      await openCartByLink(page, 'bouton-en-tete');
      await expectCartPage(page);
      expect(await cartLines(context)).toEqual([line(added)]);
      expect(count(session.journal, 'ajout_entetes'), 'un seul ajout').toBe(1);
      expect(count(session.journal, 'annonce_rechargement'), 'un seul rechargement').toBe(1);
      report(session, { premier_clic: landing()!.path === PRODUCT_PATH ? 'page produit rechargée' : landing()!.path });
    });
  });

  test.describe('C — diagnostic causal', () => {
    test('C1 application saine : de la réponse du POST à la fin de la revalidation', async ({ context, page, baseURL }) => {
      const session = await openSession(context, page, baseURL, { stale: 'jamais' });
      const added = await addPiece(page);
      // Lu dès les en-têtes : la persistance serveur précède la réponse.
      expect(await cartLines(context)).toEqual([line(added)]);
      const headers = await waitFor(session.journal, 'ajout_entetes');
      const body = await waitFor(session.journal, 'ajout_corps_lu');
      const discovery = await waitFor(session.journal, 'manifeste_navigation', headers.t, PRODUCT_PATH);
      const asked = await waitFor(session.journal, 'donnees_demandees', discovery.t);
      const received = await waitFor(session.journal, 'donnees_recues', asked.t);
      const emitted = await cartUpdatedTimes(page);
      expect(emitted, 'un seul cart:updated').toHaveLength(1);
      // 5 ms de marge : horloges de la page et du test lues à la milliseconde.
      expect(discovery.t - emitted[0]).toBeGreaterThanOrEqual(REVALIDATE_DEBOUNCE_MS - 5);
      expect(received.status).toBe(200);
      expect(count(session.journal, 'annonce_rechargement')).toBe(0);
      report(session, {
        ms_depuis_entetes: {
          corps_lu: body.t - headers.t,
          cart_updated: emitted[0] - headers.t,
          debut_revalidation: discovery.t - headers.t,
          donnees_demandees: asked.t - headers.t,
          fin_revalidation: received.t - headers.t,
        },
      });
    });

    test('C2 témoin : page périmée, revalidation active → rechargement annoncé', async ({ context, page, baseURL }) => {
      const session = await openSession(context, page, baseURL, { stale: 'toujours' });
      const added = await addPiece(page);
      const headers = await waitFor(session.journal, 'ajout_entetes');
      const { announced, shown } = await waitForReload(page, session.journal);
      expect(announced.t - headers.t).toBeLessThan(QUIET_WINDOW_MS);
      expect(first(session.journal, 'manifeste_navigation', headers.t, PRODUCT_PATH)).toBeDefined();
      expect(await cartLines(context)).toEqual([line(added)]);
      report(session, {
        ms_depuis_entetes: { annonce: announced.t - headers.t, page_revenue: shown.t - headers.t },
      });
    });

    test('C3 page périmée, cart:updated arrêté dans la fixture → aucun rechargement', async ({ context, page, baseURL }) => {
      // Neutralisation propre à cette fixture, pour attribuer la cause : ce n'est pas un correctif.
      const session = await openSession(context, page, baseURL, { stale: 'toujours', withoutRevalidation: true });
      const added = await addPiece(page);
      const headers = await waitFor(session.journal, 'ajout_entetes');
      await expect(
        page.waitForEvent('console', {
          predicate: (message) => message.text().includes(RELOAD_TEXT),
          timeout: QUIET_WINDOW_MS,
        }),
        'aucune annonce de rechargement pendant la fenêtre d’observation',
      ).rejects.toThrow();
      expect(await cartUpdatedTimes(page), 'cart:updated émis une fois, puis arrêté').toHaveLength(1);
      expect(first(session.journal, 'manifeste_navigation', headers.t)).toBeUndefined();
      expect(first(session.journal, 'donnees_demandees', headers.t)).toBeUndefined();
      const response = await page.goto('/cart');
      expect(response?.status(), 'GET /cart').toBe(200);
      await expectCartPage(page);
      expect(await cartLines(context)).toEqual([line(added)]);
      expect(count(session.journal, 'document_echoue')).toBe(0);
      report(session);
    });
  });
});
