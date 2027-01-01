/**
 * Sonde du parcours d'achat (mandat AU, décision 52) — sans jamais payer.
 *
 * accueil → choix du véhicule → page gamme × véhicule → fiche produit →
 * ajout au panier → panier → commande → section paiement, puis la commande à la
 * largeur d'un téléphone par le bouton du bas (runPhoneCheckout), puis nettoyage.
 *
 * Lancement (config dédiée, hors de la suite tests/e2e) :
 *   PURCHASE_PROBE_BASE_URL=http://localhost:3000 PURCHASE_PROBE_BYPASS_TOKEN=<jeton> \
 *     npx playwright test -c frontend/tests/purchase-probe/playwright.config.ts
 *
 * Garanties, vérifiées à chaque passage :
 * - Le robot se déclare robot (décision 36) : agent utilisateur du navigateur
 *   sans tête (« HeadlessChrome », classé bot_other par @repo/cwv-taxonomy) suivi
 *   de « AutoMecanik-PurchaseProbe-bot/1.0 » (motif BOT_UA_PATTERN de root.tsx :
 *   GA4 n'est pas chargé).
 * - Aucune écriture hors liste blanche : toute requête de la page autre que
 *   GET/HEAD/OPTIONS est refusée, sauf l'ajout au panier (Redis) et la
 *   vérification d'e-mail invité (lecture seule). Le formulaire de commande
 *   (POST /checkout → createCheckoutOrder) ne peut donc pas partir, et le bouton
 *   « Payer » n'est jamais cliqué. Les balises de mesure (funnel
 *   /api/seo/funnel/event, RUM, Sentry) sont refusées et comptées.
 * - En-tête de passage Cloudflare (complément n° 2 du mandat EI) : X-AutoMecanik-Probe,
 *   valeur PURCHASE_PROBE_BYPASS_TOKEN, envoyé à la seule origine sondée, jamais
 *   écrit dans le résultat ni le journal (probe-network.ts). Sans la variable, la
 *   sonde ne part pas.
 * - Nettoyage en fin de passage, même après un échec : DELETE /api/cart (supprime
 *   la clé Redis du panier) puis POST /auth/logout (détruit la session).
 *
 * Résultat : un fichier JSON (PURCHASE_PROBE_RESULT) avec la durée et l'issue de
 * chaque étape. Il ne contient que des chemins publics, des durées et des
 * messages d'erreur tronqués ; aucune donnée client (le robot n'en voit aucune).
 * navigation_trace (mandat HL, probe-trace.ts) : navigations, requêtes échouées,
 * console et vite:preloadError autour des étapes ajout_panier et panier, en
 * chemins sans paramètres ; ni en-tête, ni cookie, ni corps.
 *
 * Rechargement de version (mandat IO, rapport IB § 3) : après une mise en
 * production, une page de l'ancienne version encore en cache se recharge et coupe
 * l'ouverture du panier. Dans ce seul cas, prouvé par la trace, /cart est rouvert
 * une fois et version_reload le note (null sinon). Voir runCartStep.
 * Mandat JB : la preuve exige les cinq événements liés (findVersionReload), et le
 * panier rouvert doit contenir la pièce ajoutée, une fois, et elle seule.
 */
import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname } from 'node:path';
import { test, expect, type BrowserContext, type Page, type Response } from '@playwright/test';
import { apiOptions, guardWrites, readBypassToken, redact, watchRedirectLeaks } from './probe-network';
import { NavigationTrace, installPreloadErrorProbe, watchNavigation, type TraceEvent } from './probe-trace';

export const PROBE_UA_TOKEN = 'AutoMecanik-PurchaseProbe-bot/1.0';

/** Étapes, dans l'ordre ; le nom court est celui de l'alerte et du rapport. */
const STEPS = {
  accueil: "Page d'accueil",
  vehicule: 'Choix du véhicule',
  gamme: 'Page gamme × véhicule',
  produit: 'Fiche produit',
  ajout_panier: 'Ajout au panier',
  panier: 'Page panier',
  commande: 'Page commande (livraison)',
  paiement: 'Section paiement (sans payer)',
  telephone: 'Commande sur téléphone (sans payer)',
  nettoyage: 'Nettoyage panier et session',
  fuite_jeton: "Jeton de passage hors de l'origine (redirection)",
} as const;
type StepId = keyof typeof STEPS;

/**
 * Véhicule et gamme du parcours : la référence « golden » de critical-path.spec.ts
 * (Chevrolet Cruze III 1.6, plaquettes de frein). Surchargeables sans toucher au code.
 * Format : marque_id:année:modele_id:type_id.
 */
const VEHICLE = (process.env.PURCHASE_PROBE_VEHICLE ?? '44:2012:44088:57414').split(':');
const GAMME_PREFIX = process.env.PURCHASE_PROBE_GAMME_PREFIX ?? '/pieces/plaquette-de-frein-402/';
const RESULT_PATH = process.env.PURCHASE_PROBE_RESULT ?? 'test-results/purchase-path-probe.json';

/** Jeton de l'en-tête de passage Cloudflare : absent ou mal formé, le chargement échoue ici. */
const BYPASS_TOKEN = readBypassToken();
const API = apiOptions(BYPASS_TOKEN);

const PIECE_CARD = /^Voir .+ —/;
const MAX_CARDS_TRIED = 5;

type StepResult = { step: StepId; label: string; ok: boolean; ms: number };

function shortError(error: unknown): string {
  // Jeton masqué d'abord : un journal d'appel Playwright liste les en-têtes envoyés.
  const raw = redact(error instanceof Error ? error.message : String(error), BYPASS_TOKEN);
  // Codes couleur du terminal retirés, première ligne utile, longueur bornée.
  // eslint-disable-next-line no-control-regex
  const line = raw.replace(/\u001b\[[0-9;]*m/g, '').split('\n').find((l) => l.trim()) ?? raw;
  return line.trim().slice(0, 300);
}

/**
 * Choisit une option d'un <select> du sélecteur, en rejouant avant l'hydratation.
 * Le focus d'abord, comme un client : la liste des marques n'est chargée qu'au
 * premier focus (VehicleSelector, onSelectorInteraction).
 */
async function pick(page: Page, label: string, value: string, next: string | null) {
  const select = page.getByRole('combobox', { name: label }).filter({ visible: true }).first();
  try {
    await expect(async () => {
      // blur puis focus : un focus reçu avant l'hydratation n'a rien déclenché, et
      // focus() sur l'élément déjà actif n'émet plus d'événement.
      await select.blur({ timeout: 2_000 });
      await select.focus({ timeout: 2_000 });
      await select.selectOption(value, { timeout: 3_000 });
      if (next) {
        await expect(page.getByRole('combobox', { name: next }).filter({ visible: true }).first()).toBeEnabled({
          timeout: 3_000,
        });
      }
    }).toPass({ timeout: 25_000 });
  } catch (error) {
    throw new Error(`« ${label} » = ${value} : ${shortError(error)}`);
  }
}

/**
 * Console de React Router quand il recharge la page pour passer à la version en
 * ligne (react-router, lib/dom/ssr/fog-of-war.js). L'autre message, « Detected a
 * manifest version mismatch during eager route discovery », n'annonce aucun
 * rechargement : il ne compte pas.
 */
export const VERSION_RELOAD_TEXT = 'Detected manifest version mismatch, reloading...';
/** Le message suit la coupure de 1 ms environ (run 48881909249) : attente courte. */
export const RELOAD_NOTICE_MS = 2_000;
/** Rechargement annoncé : délai laissé à la page pour revenir. */
export const RELOAD_COMMIT_MS = 10_000;

export type VersionReload = { step: StepId; error: string; reloaded_path: string };

/** Ligne de panier : identifiant de pièce du catalogue (public) et quantité. */
export type CartLine = { productId: string; quantity: number };

/** Ligne envoyée par l'ajout (corps du POST /api/cart/items) ; null si elle est illisible. */
export function postedLine(body: string | null): CartLine | null {
  try {
    const { product_id: id, quantity } = JSON.parse(body ?? '') as { product_id?: unknown; quantity?: unknown };
    const known = (typeof id === 'string' || typeof id === 'number') && String(id) !== '';
    return known && typeof quantity === 'number' ? { productId: String(id), quantity } : null;
  } catch {
    return null;
  }
}

/**
 * Lit un rechargement de version dans la trace. Cinq événements liés, dans l'ordre
 * de réception (runs 49061175922 et 49070958181) :
 * 1. /cart demandé dans le cadre principal pendant l'étape panier ;
 * 2. cette demande coupée (net::ERR_ABORTED) ;
 * 3. l'annonce de React Router, à moins de RELOAD_NOTICE_MS de la coupure ;
 * 4. la page d'où partait l'ouverture (previousPath) redemandée et reçue (200) ;
 * 5. cette page affichée dans le cadre principal, après la coupure et l'annonce.
 * Un message, une coupure ou une navigation antérieurs à la demande de /cart, une
 * autre page, une autre origine ou un cadre secondaire ne prouvent rien. announced
 * vaut pour 1 à 3 ; reloadedPath reste null tant que 4 et 5 manquent. L'étape des
 * événements 2 à 5 n'est pas lue : une trace d'avant le mandat IO les range déjà
 * dans le nettoyage.
 */
export function findVersionReload(
  events: readonly TraceEvent[],
  previousPath: string,
): { announced: boolean; reloadedPath: string | null } {
  const unproven = { announced: false, reloadedPath: null };
  if (!previousPath.startsWith('/') || previousPath === '/cart') return unproven;
  const mainFrame = (e: TraceEvent, kind: TraceEvent['kind'], path: string) =>
    e.kind === kind && e.frame === 'principal' && e.path === path;

  const opened = events.findIndex((e) => e.step === 'panier' && mainFrame(e, 'navigation_request', '/cart'));
  if (opened < 0) return unproven;
  const after = events.slice(opened + 1);
  const cut = after.findIndex(
    (e) => e.kind === 'request_failed' && e.navigation === true && e.path === '/cart' && String(e.error).includes('net::ERR_ABORTED'),
  );
  if (cut < 0) return unproven;
  const said = after.findIndex(
    (e) => e.kind === 'console' && String(e.text).includes(VERSION_RELOAD_TEXT) && Math.abs(e.t - after[cut].t) <= RELOAD_NOTICE_MS,
  );
  if (said < 0) return unproven;

  const asked = after.findIndex((e) => mainFrame(e, 'navigation_request', previousPath));
  const got = asked < 0 ? -1 : after.findIndex((e, i) => i > asked && mainFrame(e, 'navigation_response', previousPath) && e.status === 200);
  const back = got < 0 ? -1 : after.findIndex((e, i) => i > Math.max(got, cut, said) && mainFrame(e, 'frame_navigated', previousPath));
  return { announced: true, reloadedPath: back < 0 ? null : previousPath };
}

/** Chemin de la page rechargée, ou null si la trace ne prouve pas un rechargement de version. */
async function waitForVersionReload(trace: NavigationTrace, previousPath: string): Promise<string | null> {
  const t0 = Date.now();
  for (;;) {
    const { announced, reloadedPath } = findVersionReload(trace.snapshot().events, previousPath);
    if (reloadedPath !== null) return reloadedPath;
    if (Date.now() - t0 >= (announced ? RELOAD_COMMIT_MS : RELOAD_NOTICE_MS)) return null;
    await new Promise((resolve) => setTimeout(resolve, 50));
  }
}

/** Largeur d'un téléphone courant : la barre du bas n'existe que sous 768 px. */
export const PHONE_VIEWPORT = { width: 390, height: 844 };

/** Invité fictif : ces valeurs restent dans le navigateur (cf. guardWrites). */
async function fillGuestAddress(page: Page) {
  await page.locator('input[name="firstName"]').fill('Sonde');
  await page.locator('input[name="lastName"]').fill('Parcours');
  await page.locator('input[name="address"]').fill('1 rue de la Sonde');
  await page.locator('input[name="phone"]').fill('0600000000');
  await page.locator('input[name="zipCode"]').fill('75001');
  await page.locator('input[name="city"]').fill('Paris');
}

/** Seule action du bas que la sonde a le droit de toucher, au caractère près. */
export const PHONE_NEXT = 'Continuer la commande';

/**
 * Commande au format téléphone, avec le seul bouton du bas : e-mail → adresse →
 * paiement. Prouve le passage d'un écran à l'autre, rien de plus : ni les frais de
 * port, ni la possibilité de payer. Avant chaque appui, l'écran suivant doit être
 * masqué ; après, il doit être affiché. Toute autre action que PHONE_NEXT arrête
 * l'étape sans appui ; « Payer » n'est jamais touché.
 */
export async function runPhoneCheckout(page: Page) {
  await page.setViewportSize(PHONE_VIEWPORT);
  await page.goto('/checkout');
  const bar = page.getByRole('toolbar', { name: 'Actions' });
  const address = page.locator('input[name="firstName"]');
  const payment = page.getByRole('heading', { name: /^M[eé]thode de paiement$/ });
  const advance = async (from: string) => {
    const label = (await bar.getByRole('button').innerText()).trim();
    if (label !== PHONE_NEXT) throw new Error(`bouton du bas, ${from} : « ${label} », attendu « ${PHONE_NEXT} »`);
    await bar.getByRole('button', { name: PHONE_NEXT, exact: true }).click();
  };

  await page.getByLabel('Adresse email *').fill('sonde-parcours@example.invalid');
  await expect(address, "adresse masquée avant l'appui").toBeHidden();
  await expect(payment, "paiement masqué avant l'adresse").toBeHidden();
  await expect(bar.getByRole('button'), 'page prête').toBeEnabled();
  await advance('e-mail saisi');
  await expect(address, "adresse ouverte par l'appui").toBeVisible();

  await fillGuestAddress(page);
  await expect(payment, "paiement masqué avant l'appui").toBeHidden();
  await advance('adresse complète');
  await expect(payment, "paiement ouvert par l'appui").toBeVisible();
  await expect(page.locator('input[name="paymentMethod"]').first(), 'choix du paiement').toBeAttached();
  await expect(
    bar.getByRole('button', { name: /^Payer \d[\d\s]*,\d{2}\s€$/ }),
    'bouton « Payer » avec son montant',
  ).toBeVisible();
}

/**
 * Étape panier. Une seule reprise de l'ouverture, et seulement si elle a été coupée
 * (net::ERR_ABORTED) par un rechargement de version prouvé par la trace ; toute
 * autre erreur remonte telle quelle. L'ajout n'est jamais rejoué. Les contrôles du
 * panier sont les mêmes après une reprise : un panier vide reste un échec. Après
 * une reprise, le panier lu par l'API doit en plus tenir en une ligne, celle de
 * l'ajout (added) : ni double ajout, ni autre pièce, ni panier perdu avec la session.
 */
export async function runCartStep(
  page: Page,
  trace: NavigationTrace,
  onVersionReload: (reload: VersionReload) => void,
  added: CartLine | null,
  readCart: () => Promise<CartLine[]>,
): Promise<void> {
  const previousPath = trace.path(page.url());
  let response: Response | null;
  let reopened = false;
  try {
    response = await page.goto('/cart');
  } catch (error) {
    const message = shortError(error);
    const reloadedPath = message.includes('net::ERR_ABORTED') ? await waitForVersionReload(trace, previousPath) : null;
    if (reloadedPath === null) throw error;
    // Noté avant la reprise : le cas reste visible si elle échoue.
    onVersionReload({ step: 'panier', error: message, reloaded_path: reloadedPath });
    response = await page.goto('/cart');
    reopened = true;
  }
  expect(response?.status(), 'GET /cart').toBe(200);
  await expect(page.locator('main')).not.toContainText(/panier est vide/i);
  await expect(page.getByRole('link', { name: /Continuer vers la livraison/ })).toBeVisible();
  if (reopened) {
    const line = (l: CartLine | null) => (l ? `${l.productId} x ${l.quantity}` : 'ajout illisible');
    const seen = (await readCart()).map(line).join(', ') || 'aucune';
    expect(seen, `lignes du panier après la reprise : ${seen}, attendu ${line(added)}`).toBe(line(added));
  }
}

/** Lignes du panier de la session du navigateur, lues par l'API (lecture seule). */
async function readCartLines(context: BrowserContext): Promise<CartLine[]> {
  const cart = await context.request.get('/api/cart', API);
  expect(cart.status(), 'GET /api/cart').toBe(200);
  const { items = [] } = (await cart.json()) as { items?: { product_id?: unknown; quantity?: unknown }[] };
  return items.map((item) => ({ productId: String(item.product_id), quantity: Number(item.quantity) }));
}

test.describe("Sonde du parcours d'achat", () => {
  test('accueil → paiement, sans payer', async ({ browser, baseURL }) => {
    expect(baseURL, 'PURCHASE_PROBE_BASE_URL requis').toBeTruthy();
    const origin = new URL(baseURL!).origin;

    // Agent utilisateur explicite : navigateur sans tête déclaré, suivi du jeton
    // robot. Aucun héritage d'un profil d'appareil qui le maquillerait en Chrome.
    const userAgent =
      `Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) ` +
      `HeadlessChrome/${browser.version()} Safari/537.36 ${PROBE_UA_TOKEN}`;
    expect(userAgent, 'UA classé bot_other par @repo/cwv-taxonomy').toContain('HeadlessChrome');
    expect(userAgent, 'UA reconnu par BOT_UA_PATTERN (root.tsx)').toMatch(/bot/i);

    const context = await browser.newContext({
      baseURL,
      userAgent,
      locale: 'fr-FR',
      viewport: { width: 1440, height: 900 },
      extraHTTPHeaders: { 'Accept-Language': 'fr-FR,fr;q=0.9' },
    });
    const blocked = new Map<string, number>();
    const leaks = new Set<string>();
    await guardWrites(context, origin, BYPASS_TOKEN, blocked);
    watchRedirectLeaks(context, origin, leaks);
    // Trace passive des navigations autour du panier (mandat HL, probe-trace.ts) :
    // aucune attente, aucune action sur la page.
    const trace = new NavigationTrace(origin, BYPASS_TOKEN);
    await installPreloadErrorProbe(context, trace);
    const page = await context.newPage();
    watchNavigation(page, trace);

    const startedAt = new Date();
    const steps: StepResult[] = [];
    let failedStep: StepId | null = null;
    let failure: string | null = null;
    let versionReload: VersionReload | null = null;
    let added: CartLine | null = null;

    async function run(step: StepId, body: () => Promise<void>) {
      if (failedStep) return;
      trace.enterStep(step);
      const t0 = Date.now();
      try {
        await test.step(`${step} — ${STEPS[step]}`, body);
        steps.push({ step, label: STEPS[step], ok: true, ms: Date.now() - t0 });
      } catch (error) {
        steps.push({ step, label: STEPS[step], ok: false, ms: Date.now() - t0 });
        failedStep = step;
        failure = shortError(error);
      }
    }

    try {
      await run('accueil', async () => {
        const response = await page.goto('/');
        expect(response?.status(), 'GET /').toBe(200);
        await expect(page.getByRole('combobox', { name: 'Sélectionner la marque' }).filter({ visible: true })).toBeVisible();
      });

      await run('vehicule', async () => {
        const [brand, year, model, type] = VEHICLE;
        await pick(page, 'Sélectionner la marque', brand, "Sélectionner l'année");
        await pick(page, "Sélectionner l'année", year, 'Sélectionner le modèle');
        await pick(page, 'Sélectionner le modèle', model, 'Sélectionner la motorisation');
        await page
          .getByRole('combobox', { name: 'Sélectionner la motorisation' })
          .filter({ visible: true })
          .first()
          .selectOption(type);
        // La motorisation choisie, c'est le bouton qui ouvre la page du véhicule. Une version
        // déployée plus ancienne l'ouvre dès le choix : le clic échoue, l'essai suivant passe.
        const target = new RegExp(`^${origin}/constructeurs/[^/]+-${brand}/[^/]+-${model}/[^/]+-${type}\\.html$`);
        const submit = page.getByRole('button', { name: 'Rechercher des pièces' }).filter({ visible: true }).first();
        await expect(async () => {
          if (!target.test(page.url())) await submit.click({ timeout: 2_000 });
          await page.waitForURL(target, { timeout: 10_000 });
        }).toPass({ timeout: 25_000 });
        await expect(page.locator('h1')).toBeVisible();
      });

      await run('gamme', async () => {
        const link = page.locator(`a[href^="${GAMME_PREFIX}"]`).filter({ visible: true }).first();
        await expect(link, `lien vers ${GAMME_PREFIX}… sur la page véhicule`).toBeVisible();
        await link.click();
        await page.waitForURL((url) => url.pathname.startsWith(GAMME_PREFIX));
        await expect(page.getByRole('button', { name: PIECE_CARD }).filter({ visible: true }).first()).toBeVisible();
      });

      // Fiche produit : première pièce dont le bouton d'ajout est actif.
      const dialog = page.getByRole('dialog');
      const addButton = dialog.getByRole('button', { name: /Ajouter au panier|Panier/ }).filter({ visible: true }).first();
      await run('produit', async () => {
        const cards = page.getByRole('button', { name: PIECE_CARD }).filter({ visible: true });
        const count = Math.min(await cards.count(), MAX_CARDS_TRIED);
        for (let i = 0; i < count; i++) {
          await expect(async () => {
            if (!(await dialog.isVisible())) await cards.nth(i).click({ timeout: 2_000 });
            await expect(dialog).toBeVisible({ timeout: 2_000 });
          }).toPass({ timeout: 20_000 });
          if (await addButton.isEnabled({ timeout: 10_000 }).catch(() => false)) return;
          await page.keyboard.press('Escape');
          await expect(dialog).toBeHidden();
        }
        throw new Error(`aucune des ${count} premières pièces n'a de bouton « Ajouter au panier » actif`);
      });

      await run('ajout_panier', async () => {
        const [response] = await Promise.all([
          page.waitForResponse((r) => r.request().method() === 'POST' && new URL(r.url()).pathname === '/api/cart/items'),
          addButton.click(),
        ]);
        expect(response.status(), 'POST /api/cart/items').toBeLessThan(300);
        added = postedLine(response.request().postData());
      });

      const noteReload = (reload: VersionReload) => {
        versionReload = reload;
      };
      await run('panier', () => runCartStep(page, trace, noteReload, added, () => readCartLines(context)));

      await run('commande', async () => {
        await expect(async () => {
          await page.getByRole('link', { name: /Continuer vers la livraison/ }).click({ timeout: 2_000 });
          await page.waitForURL((url) => url.pathname === '/checkout', { timeout: 5_000 });
        }).toPass({ timeout: 25_000 });
        await expect(page.getByLabel('Adresse email *')).toBeVisible();
      });

      await run('paiement', async () => {
        // Invité fictif : ces valeurs restent dans le navigateur (aucun envoi de
        // formulaire possible, cf. guardWrites). Seule la vérification d'e-mail part.
        const email = page.getByLabel('Adresse email *');
        await expect(async () => {
          await email.fill('sonde-parcours@example.invalid');
          await page.getByRole('button', { name: 'Continuer', exact: true }).click({ timeout: 2_000 });
          await expect(page.locator('input[name="firstName"]')).toBeVisible({ timeout: 3_000 });
        }).toPass({ timeout: 25_000 });
        await fillGuestAddress(page);
        await page.getByRole('button', { name: /Continuer vers le paiement/ }).click();
        await expect(page.getByRole('heading', { name: /^M[eé]thode de paiement$/ })).toBeVisible();
        await expect(page.locator('input[type="radio"][name="paymentMethod"]').first()).toBeAttached();
        // Le bouton « Payer » est affiché ; il n'est jamais cliqué.
        await expect(page.getByRole('button', { name: /^Payer / })).toBeVisible();
      });

      await run('telephone', () => runPhoneCheckout(page));
    } finally {
      // Nettoyage, même après un échec : panier (Redis) puis session. Lancé à
      // chaque passage — une session est créée dès la première page servie.
      {
        const cleanupFailedBefore = failedStep;
        trace.enterStep('nettoyage');
        const t0 = Date.now();
        try {
          const cleared = await context.request.delete('/api/cart', API);
          expect(cleared.status(), 'DELETE /api/cart').toBeLessThan(300);
          const cart = await context.request.get('/api/cart', API);
          const items = ((await cart.json()) as { items?: unknown[] }).items ?? [];
          expect(items.length, 'panier vide après nettoyage').toBe(0);
          const logout = await context.request.post('/auth/logout', API);
          expect(logout.status(), 'POST /auth/logout').toBeLessThan(400);
          steps.push({ step: 'nettoyage', label: STEPS.nettoyage, ok: true, ms: Date.now() - t0 });
        } catch (error) {
          steps.push({ step: 'nettoyage', label: STEPS.nettoyage, ok: false, ms: Date.now() - t0 });
          if (!cleanupFailedBefore) {
            failedStep = 'nettoyage';
            failure = shortError(error);
          }
        }
      }
      trace.stop();
      await context.close();

      // Jeton parti vers une autre origine par une redirection : passage en échec,
      // le jeton est à renouveler (seules les origines sont écrites). Un échec
      // antérieur garde son étape ; la fuite passe en tête du message.
      if (leaks.size > 0) {
        const leak = `jeton parti par redirection vers ${[...leaks].join(', ')} : à renouveler`;
        failure = (failedStep ? `${leak} ; ${failure}` : leak).slice(0, 300);
        failedStep ??= 'fuite_jeton';
      }

      const result = {
        schema: 'purchase-path-probe/v1',
        started_at: startedAt.toISOString(),
        finished_at: new Date().toISOString(),
        origin,
        user_agent_token: PROBE_UA_TOKEN,
        ok: failedStep === null,
        failed_step: failedStep,
        failed_label: failedStep ? STEPS[failedStep as StepId] : null,
        failure,
        steps,
        total_ms: steps.reduce((sum, s) => sum + s.ms, 0),
        blocked_writes: [...blocked.entries()].map(([request, count]) => ({ request, count })),
        bypass_header_leaks: [...leaks],
        version_reload: versionReload,
        navigation_trace: trace.snapshot(),
      };
      mkdirSync(dirname(RESULT_PATH), { recursive: true });
      writeFileSync(RESULT_PATH, `${redact(JSON.stringify(result, null, 2), BYPASS_TOKEN)}\n`);
    }

    expect(failedStep, redact(`étape en échec : ${failedStep} — ${failure}`, BYPASS_TOKEN)).toBeNull();
  });
});
