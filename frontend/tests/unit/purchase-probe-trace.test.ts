// @vitest-environment node
/**
 * Trace de navigation de la sonde du parcours d'achat (mandat HL). Aucun réseau,
 * aucun navigateur : fonctions pures, écouteurs branchés sur une page factice
 * et lecture du code de la sonde.
 */
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { resolve } from 'node:path';
import { runInNewContext } from 'node:vm';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { REDACTED } from '../purchase-probe/probe-network';
import {
  NavigationTrace,
  PRELOAD_BINDING,
  TRACE_MAX_EVENTS,
  cleanText,
  installPreloadErrorProbe,
  preloadErrorInitScript,
  toPath,
  watchNavigation,
  type TraceEvent,
} from '../purchase-probe/probe-trace';
import {
  RELOAD_COMMIT_MS,
  RELOAD_NOTICE_MS,
  VERSION_RELOAD_TEXT,
  findVersionReload,
  runCartStep,
  type CartLine,
  type VersionReload,
} from '../purchase-probe/purchase-path.probe';

// La sonde lit son jeton au chargement et déclare son test Playwright : jeton factice,
// test.describe neutre, et un expect réduit aux trois contrôles de l'étape panier.
vi.hoisted(() => {
  process.env.PURCHASE_PROBE_BYPASS_TOKEN = 'factice-'.repeat(5);
});
vi.mock('@playwright/test', () => {
  const must = (ok: boolean, message: string) => {
    if (!ok) throw new Error(message);
  };
  return {
    test: { describe: () => undefined },
    expect: (actual: unknown, label = '') => ({
      toBe: (wanted: unknown) => must(actual === wanted, `${label} : ${String(actual)}`),
      toBeVisible: async () => must((actual as { visible: boolean }).visible, 'lien de livraison absent'),
      not: {
        toContainText: async (re: RegExp) => must(!re.test((actual as { text: string }).text), 'panier vide'),
      },
    }),
  };
});

const ORIGIN = 'https://www.automecanik.com';
// Valeur factice à faible entropie, construite à l'exécution (pas un secret).
const TOKEN = 'factice-'.repeat(5);
const PROBE_DIR = resolve(__dirname, '../purchase-probe');

/** Horloge pilotée par le test. */
function clock(start = 1_000) {
  let now = start;
  return { now: () => now, advance: (ms: number) => (now += ms) };
}

describe('toPath', () => {
  it.each([
    [`${ORIGIN}/cart`, '/cart'],
    [`${ORIGIN}/cart?session=abc&jeton=x#frag`, '/cart'],
    [`${ORIGIN}/pieces/plaquette-de-frein-402/x.html?_data=routes%2Fpieces`, '/pieces/plaquette-de-frein-402/x.html'],
    ['https://o0.ingest.sentry.io/api/1/envelope/?sentry_key=cle', 'https://o0.ingest.sentry.io/api/1/envelope/'],
    ['http://www.automecanik.com/cart', 'http://www.automecanik.com/cart'],
    ['data:image/png;base64,AAAA', 'data:'],
    ['about:blank', 'about:'],
    ['pas une url', '(url illisible)'],
  ])('%s → %s', (url, expected) => {
    expect(toPath(url, ORIGIN)).toBe(expected);
  });
});

describe('cleanText', () => {
  it('masque le jeton, retire les paramètres des URL, une ligne bornée', () => {
    const out = cleanText(
      `Échec ${TOKEN}\n  chargement https://www.automecanik.com/assets/a-1.js?v=2&k=${TOKEN} et wss://x.example/s#f`,
      TOKEN,
    );
    expect(out).not.toContain(TOKEN);
    expect(out).toContain(REDACTED);
    expect(out).toContain('https://www.automecanik.com/assets/a-1.js');
    expect(out).toContain('wss://x.example/s');
    expect(out).not.toMatch(/[?#]/);
    expect(out).not.toContain('\n');
  });

  it("retire entièrement une requête qui contient le jeton, texte suivant gardé", () => {
    expect(cleanText(`GET https://a.example/p?k=${TOKEN}&z=1 échoué`, TOKEN)).toBe('GET https://a.example/p échoué');
  });

  it('retire les codes couleur et tronque', () => {
    expect(cleanText('\x1b[31mrouge\x1b[0m', TOKEN)).toBe('rouge');
    expect(cleanText('x'.repeat(500), TOKEN)).toHaveLength(200);
  });
});

describe('NavigationTrace', () => {
  it("n'observe rien avant ajout_panier ni après panier réussi", () => {
    const c = clock();
    const trace = new NavigationTrace(ORIGIN, TOKEN, c.now);
    for (const step of ['accueil', 'vehicule', 'gamme', 'produit']) {
      trace.enterStep(step);
      trace.record({ kind: 'console', level: 'error', text: 'avant' });
    }
    expect(trace.snapshot()).toMatchObject({ recorded: false, events: [] });

    trace.enterStep('ajout_panier');
    c.advance(40);
    trace.record({ kind: 'navigation_request', frame: 'principal', method: 'GET', path: '/cart' });
    c.advance(10);
    trace.enterStep('panier');
    trace.enterStep('commande');
    trace.record({ kind: 'console', level: 'error', text: 'après' });
    trace.enterStep('nettoyage');
    trace.record({ kind: 'console', level: 'error', text: 'nettoyage' });

    const snap = trace.snapshot();
    expect(snap.recorded).toBe(true);
    expect(snap.steps).toEqual(['ajout_panier', 'panier']);
    expect(snap.events).toEqual([
      { t: 0, step: 'ajout_panier', kind: 'step_start' },
      { t: 40, step: 'ajout_panier', kind: 'navigation_request', frame: 'principal', method: 'GET', path: '/cart' },
      { t: 50, step: 'panier', kind: 'step_start' },
    ]);
  });

  it("prolonge l'observation pendant le nettoyage quand panier a échoué, jusqu'à stop()", () => {
    const c = clock();
    const trace = new NavigationTrace(ORIGIN, TOKEN, c.now);
    trace.enterStep('ajout_panier');
    c.advance(500);
    trace.enterStep('panier');
    c.advance(430);
    trace.enterStep('nettoyage');
    c.advance(20);
    trace.record({ kind: 'frame_navigated', frame: 'principal', path: '/pieces/x.html' });
    trace.stop();
    trace.record({ kind: 'request_failed', method: 'GET', path: '/x', error: 'net::ERR_ABORTED' });
    expect(trace.snapshot().events.map((e) => [e.t, e.step, e.kind])).toEqual([
      [0, 'ajout_panier', 'step_start'],
      [500, 'panier', 'step_start'],
      [930, 'nettoyage', 'step_start'],
      [950, 'nettoyage', 'frame_navigated'],
    ]);
  });

  it('borne le nombre d’événements et compte ceux qui sont écartés', () => {
    const trace = new NavigationTrace(ORIGIN, TOKEN, clock().now);
    trace.enterStep('ajout_panier');
    for (let i = 0; i < TRACE_MAX_EVENTS + 5; i++) trace.record({ kind: 'console', level: 'warning', text: 'x' });
    const snap = trace.snapshot();
    expect(snap.events).toHaveLength(TRACE_MAX_EVENTS);
    expect(snap.dropped_events).toBe(6);
  });

  it('compte vite:preloadError sur tout le passage, le note seulement dans la fenêtre', () => {
    const c = clock();
    const trace = new NavigationTrace(ORIGIN, TOKEN, c.now);
    trace.enterStep('gamme');
    trace.preloadError('avant la fenêtre');
    trace.enterStep('ajout_panier');
    trace.preloadError(`Failed to fetch dynamically imported module: ${ORIGIN}/assets/x.js?v=${TOKEN}`, c.now() + 7);
    const snap = trace.snapshot();
    expect(snap.vite_preload_errors_total).toBe(2);
    expect(snap.events[1]).toEqual({
      t: 7,
      step: 'ajout_panier',
      kind: 'vite_preload_error',
      text: `Failed to fetch dynamically imported module: ${ORIGIN}/assets/x.js`,
    });
  });
});

// ── Page factice : seules les méthodes que la trace a le droit d'appeler existent.
// Un appel à headers(), allHeaders(), postData(), cookies()… lèverait une erreur.
type Handler = (arg: unknown) => void;
function fakePage() {
  const handlers = new Map<string, Handler[]>();
  const mainFrame = { url: () => `${ORIGIN}/cart` };
  return {
    page: {
      mainFrame: () => mainFrame,
      on: (event: string, fn: Handler) => handlers.set(event, [...(handlers.get(event) ?? []), fn]),
    },
    mainFrame,
    subFrame: { url: () => 'https://challenges.cloudflare.com/cdn-cgi/challenge-platform/h/b?ray=1' },
    emit: (event: string, arg: unknown) => (handlers.get(event) ?? []).forEach((fn) => fn(arg)),
  };
}
function fakeRequest(o: {
  url: string;
  method?: string;
  nav?: boolean;
  frame?: unknown;
  from?: unknown;
  type?: string;
  error?: string;
}) {
  return {
    url: () => o.url,
    method: () => o.method ?? 'GET',
    isNavigationRequest: () => o.nav ?? false,
    redirectedFrom: () => o.from ?? null,
    frame: () => {
      if (o.frame === undefined) throw new Error('service worker');
      return o.frame;
    },
    resourceType: () => o.type ?? 'document',
    failure: () => (o.error ? { errorText: o.error } : null),
  };
}

describe('watchNavigation', () => {
  it("relève le scénario « navigation de la page qui annule le goto » sans en-tête ni paramètre", () => {
    const c = clock();
    const f = fakePage();
    const trace = new NavigationTrace(ORIGIN, TOKEN, c.now);
    watchNavigation(f.page as never, trace);

    // Hors fenêtre : ignoré.
    f.emit('console', { type: () => 'error', text: () => 'avant la fenêtre' });

    trace.enterStep('ajout_panier');
    c.advance(5);
    f.emit('requestfailed', fakeRequest({ url: `${ORIGIN}/api/seo/funnel/event`, method: 'POST', type: 'fetch', frame: f.mainFrame, error: 'net::ERR_BLOCKED_BY_CLIENT' }));
    c.advance(495);
    trace.enterStep('panier');
    const cart = fakeRequest({ url: `${ORIGIN}/cart`, nav: true, frame: f.mainFrame });
    f.emit('request', cart);
    c.advance(120);
    const reload = fakeRequest({ url: `${ORIGIN}/pieces/plaquette-de-frein-402/x.html?vehicule=1`, nav: true, frame: f.mainFrame });
    f.emit('request', reload);
    f.emit('console', { type: () => 'warning', text: () => `chunk https://www.automecanik.com/assets/r.js?t=${TOKEN}` });
    f.emit('console', { type: () => 'info', text: () => 'ignoré' });
    c.advance(300);
    f.emit('requestfailed', fakeRequest({ url: `${ORIGIN}/cart`, nav: true, frame: f.mainFrame, error: 'net::ERR_ABORTED' }));
    f.emit('response', { request: () => reload, status: () => 200, url: () => reload.url() });
    f.emit('framenavigated', f.mainFrame);
    f.emit('framenavigated', f.subFrame);
    // Redirection d'une navigation et réponse 3xx.
    const first = fakeRequest({ url: `${ORIGIN}/cart?x=1`, nav: true, frame: f.mainFrame });
    f.emit('response', { request: () => first, status: () => 302, url: () => first.url() });
    f.emit('request', fakeRequest({ url: 'https://tiers.example/login?next=/cart', nav: true, frame: f.mainFrame, from: first }));
    // Requête de service worker (frame() lève), téléchargement, exception.
    f.emit('request', fakeRequest({ url: `${ORIGIN}/sw-nav`, nav: true }));
    f.emit('download', { url: () => `${ORIGIN}/cart?dl=1` });
    f.emit('pageerror', new Error(`TypeError: reading 'links' ${TOKEN}`));

    const snap = trace.snapshot();
    const kinds = snap.events.map((e) => e.kind);
    expect(kinds).toEqual([
      'step_start',
      'request_failed',
      'step_start',
      'navigation_request',
      'navigation_request',
      'console',
      'request_failed',
      'navigation_response',
      'frame_navigated',
      'frame_navigated',
      'navigation_response',
      'redirect',
      'navigation_request',
      'navigation_request',
      'download',
      'page_error',
    ]);
    expect(snap.events[3]).toEqual({ t: 500, step: 'panier', kind: 'navigation_request', frame: 'principal', method: 'GET', path: '/cart' });
    expect(snap.events[4]).toMatchObject({ t: 620, kind: 'navigation_request', path: '/pieces/plaquette-de-frein-402/x.html' });
    expect(snap.events[6]).toEqual({
      t: 920,
      step: 'panier',
      kind: 'request_failed',
      method: 'GET',
      path: '/cart',
      resource_type: 'document',
      navigation: true,
      error: 'net::ERR_ABORTED',
    });
    expect(snap.events[9]).toMatchObject({ kind: 'frame_navigated', frame: 'secondaire', path: 'https://challenges.cloudflare.com/cdn-cgi/challenge-platform/h/b' });
    expect(snap.events[10]).toMatchObject({ kind: 'navigation_response', status: 302, path: '/cart' });
    expect(snap.events[11]).toMatchObject({ kind: 'redirect', from: '/cart', to: 'https://tiers.example/login', navigation: true });
    expect(snap.events[13]).toMatchObject({ kind: 'navigation_request', frame: 'aucun', path: '/sw-nav' });

    const json = JSON.stringify(snap);
    expect(json).not.toContain(TOKEN);
    expect(json).not.toMatch(/[?]|vehicule=|next=|dl=1|ray=1/);
    expect(json).not.toMatch(/cookie|set-cookie|x-automecanik-probe|authorization/i);
  });
});

describe('vite:preloadError', () => {
  it("installe la liaison puis l'écouteur, qui transmet l'heure de la page", async () => {
    const calls: string[] = [];
    let binding: ((source: unknown, ...args: unknown[]) => void) | null = null;
    let script = '';
    const context = {
      exposeBinding: async (name: string, fn: typeof binding) => {
        calls.push(`binding:${name}`);
        binding = fn;
      },
      addInitScript: async (s: { content: string }) => {
        calls.push('init');
        script = s.content;
      },
    };
    const c = clock();
    const trace = new NavigationTrace(ORIGIN, TOKEN, c.now);
    await installPreloadErrorProbe(context as never, trace);
    expect(calls).toEqual([`binding:${PRELOAD_BINDING}`, 'init']);
    expect(script).toBe(preloadErrorInitScript());

    trace.enterStep('ajout_panier');
    binding!({}, c.now() + 250, 'Failed to fetch dynamically imported module');
    expect(trace.snapshot().events[1]).toMatchObject({ t: 250, kind: 'vite_preload_error' });
  });

  it("l'écouteur injecté signale l'événement sans l'empêcher ni l'arrêter", () => {
    const listeners: Array<[string, (e: unknown) => void]> = [];
    const reports: unknown[][] = [];
    const sandbox: Record<string, unknown> = {
      addEventListener: (type: string, fn: (e: unknown) => void) => listeners.push([type, fn]),
      [PRELOAD_BINDING]: (...args: unknown[]) => reports.push(args),
    };
    runInNewContext(preloadErrorInitScript(), sandbox);
    expect(listeners.map(([type]) => type)).toEqual(['vite:preloadError']);

    let prevented = false;
    let stopped = false;
    const payload = runInNewContext("new Error('Unable to preload CSS for /assets/x.css')", sandbox);
    listeners[0][1]({
      payload,
      preventDefault: () => (prevented = true),
      stopPropagation: () => (stopped = true),
      stopImmediatePropagation: () => (stopped = true),
    });
    expect(prevented).toBe(false);
    expect(stopped).toBe(false);
    expect(reports).toHaveLength(1);
    expect(typeof reports[0][0]).toBe('number');
    expect(reports[0][1]).toBe('Unable to preload CSS for /assets/x.css');
  });

  it('ne casse rien si la liaison manque', () => {
    const listeners: Array<(e: unknown) => void> = [];
    runInNewContext(preloadErrorInitScript(), { addEventListener: (_: string, fn: (e: unknown) => void) => listeners.push(fn) });
    expect(() => listeners[0]({ payload: 'x' })).not.toThrow();
  });
});

// ── Étape panier (mandat IO, complété par le mandat JB). Séquence des runs 49061175922
// et 49070958181 : /cart demandé, coupé ; message de React Router ; page précédente
// redemandée, reçue (200), puis affichée.
describe('étape panier : reprise après un rechargement de version', () => {
  const ABORTED = `page.goto: net::ERR_ABORTED at ${ORIGIN}/cart\nCall log:\n  - navigating to "${ORIGIN}/cart"`;
  const PRODUCT = '/pieces/plaquette-de-frein-402/x/1-6-57414.html';
  const FULL_CART = { text: 'Votre panier : 1 article', visible: true };
  const EMPTY_CART = { text: 'Votre panier est vide', visible: false };
  const ADDED: CartLine = { productId: '70707', quantity: 1 };

  beforeEach(() => {
    vi.useFakeTimers();
  });
  afterEach(() => {
    vi.useRealTimers();
  });

  type Opening = {
    error?: string;
    status?: number;
    /** Événements reçus avant la demande de /cart. */
    before?: (trace: NavigationTrace) => void;
    during?: (trace: NavigationTrace) => void;
    /** Coupure absente de la trace (trace incomplète). */
    untraced?: boolean;
  };

  /** Joue runCartStep contre une suite d'ouvertures de /cart ; toute ouverture en trop échoue. */
  async function play(openings: Opening[], cart = FULL_CART, lines: CartLine[] = [ADDED]) {
    const trace = new NavigationTrace(ORIGIN, TOKEN);
    trace.enterStep('ajout_panier');
    trace.enterStep('panier');
    const reloads: VersionReload[] = [];
    const goto = vi.fn(async (_path: string) => {
      const opening = openings[goto.mock.calls.length - 1];
      if (!opening) throw new Error('ouverture en trop');
      opening.before?.(trace);
      trace.record({ kind: 'navigation_request', frame: 'principal', method: 'GET', path: '/cart' });
      if (opening.error?.includes('net::ERR_ABORTED') && !opening.untraced) cut(trace);
      opening.during?.(trace);
      if (opening.error) throw new Error(opening.error);
      return { status: () => opening.status ?? 200 };
    });
    const readCart = vi.fn(async () => lines);
    // Seules méthodes offertes à l'étape : ni clic ni écriture, l'ajout ne peut pas être rejoué.
    const page = { goto, url: () => `${ORIGIN}${PRODUCT}?vehicule=1`, locator: () => cart, getByRole: () => cart };
    const t0 = Date.now();
    let failure: string | null = null;
    const done = runCartStep(page as never, trace, (r) => reloads.push(r), ADDED, readCart).catch((e: Error) => {
      failure = e.message;
    });
    await vi.runAllTimersAsync();
    await done;
    return {
      failure: failure as string | null,
      opened: goto.mock.calls.map(([path]) => path),
      reloads,
      waited: Date.now() - t0,
      read: readCart.mock.calls.length,
    };
  }

  const cut = (trace: NavigationTrace) =>
    trace.record({ kind: 'request_failed', method: 'GET', path: '/cart', resource_type: 'document', navigation: true, error: 'net::ERR_ABORTED' });
  const announce = (trace: NavigationTrace, text = VERSION_RELOAD_TEXT) =>
    trace.record({ kind: 'console', level: 'warning', text });
  const ask = (trace: NavigationTrace, path = PRODUCT, frame = 'principal') =>
    trace.record({ kind: 'navigation_request', frame, method: 'GET', path });
  const receive = (trace: NavigationTrace, path = PRODUCT, frame = 'principal', status = 200) =>
    trace.record({ kind: 'navigation_response', frame, status, path });
  const show = (trace: NavigationTrace, path = PRODUCT, frame = 'principal') =>
    trace.record({ kind: 'frame_navigated', frame, path });
  /** Les événements arrivent après l'erreur du goto, comme dans les runs observés. */
  const versionReload = (trace: NavigationTrace) => {
    setTimeout(() => announce(trace), 1);
    setTimeout(() => ask(trace), 4);
    setTimeout(() => receive(trace), 30);
    setTimeout(() => show(trace), 62);
  };

  it('ouverture coupée par un rechargement de version : une reprise, notée, parcours poursuivi', async () => {
    const r = await play([{ error: ABORTED, during: versionReload }, {}]);
    expect(r.failure).toBeNull();
    expect(r.opened).toEqual(['/cart', '/cart']);
    expect(r.reloads).toEqual([{ step: 'panier', error: expect.stringContaining('net::ERR_ABORTED'), reloaded_path: PRODUCT }]);
    expect(r.waited).toBeLessThan(200);
    expect(r.read).toBe(1);
  });

  it('ouverture réussie du premier coup : aucune reprise, aucune lecture ajoutée', async () => {
    const r = await play([{}, {}]);
    expect(r).toMatchObject({ failure: null, opened: ['/cart'], reloads: [], waited: 0, read: 0 });
  });

  it('panier vide après la reprise : échec, rechargement noté quand même', async () => {
    const r = await play([{ error: ABORTED, during: versionReload }, {}], EMPTY_CART);
    expect(r.failure).toBe('panier vide');
    expect(r.opened).toHaveLength(2);
    expect(r.reloads).toHaveLength(1);
  });

  // Mandat JB : la reprise ne doit masquer ni un double ajout, ni une autre pièce, ni
  // un panier perdu (session) que la page afficherait encore.
  it.each<[string, CartLine[], string]>([
    ['quantité doublée', [{ productId: '70707', quantity: 2 }], '70707 x 2'],
    ['autre pièce', [{ productId: '999', quantity: 1 }], '999 x 1'],
    ['pièce ajoutée et une autre ligne', [ADDED, { productId: '999', quantity: 1 }], '70707 x 1, 999 x 1'],
    ['panier perdu côté serveur (session)', [], 'lignes du panier après la reprise'],
  ])('après la reprise, panier différent de l’ajout (%s) : échec, rechargement noté', async (_, lines, message) => {
    const r = await play([{ error: ABORTED, during: versionReload }, {}], FULL_CART, lines);
    expect(r.failure).toContain('lignes du panier après la reprise');
    expect(r.failure).toContain(message);
    expect(r.opened).toEqual(['/cart', '/cart']);
    expect(r.reloads).toHaveLength(1);
  });

  it.each<[string, Opening, string]>([
    ['nouvelle coupure', { error: ABORTED, during: versionReload }, 'net::ERR_ABORTED'],
    ['HTTP 500', { status: 500 }, 'GET /cart : 500'],
    ['HTTP 204 (coupure sans rechargement)', { error: ABORTED }, 'net::ERR_ABORTED'],
  ])('reprise en échec (%s) : échec, jamais de troisième ouverture', async (_, second, message) => {
    const r = await play([{ error: ABORTED, during: versionReload }, second, {}]);
    expect(r.failure).toContain(message);
    expect(r.opened).toHaveLength(2);
    expect(r.reloads).toHaveLength(1);
  });

  it.each<[string, Opening]>([
    ['net::ERR_CONNECTION_RESET', { error: `page.goto: net::ERR_CONNECTION_RESET at ${ORIGIN}/cart` }],
    ['délai dépassé', { error: 'page.goto: Timeout 20000ms exceeded.' }],
    ['HTTP 500', { status: 500 }],
    ['HTTP 503', { status: 503 }],
  ])('autre erreur (%s) : échec immédiat, même si la trace montre un rechargement', async (_, opening) => {
    const during = (trace: NavigationTrace) => {
      cut(trace);
      announce(trace);
      ask(trace);
      receive(trace);
      show(trace);
    };
    const r = await play([{ ...opening, during }, {}]);
    expect(r.failure).toContain(opening.error ?? `GET /cart : ${opening.status}`);
    expect(r.opened).toHaveLength(1);
    expect(r.reloads).toEqual([]);
    expect(r.waited).toBe(0);
  });

  it('panier vide dès la première ouverture : échec immédiat', async () => {
    const r = await play([{}, {}], EMPTY_CART);
    expect(r).toMatchObject({ failure: 'panier vide', opened: ['/cart'], reloads: [], waited: 0 });
  });

  const EAGER = 'Detected a manifest version mismatch during eager route discovery. The next navigation will reload.';
  const OTHER_ORIGIN = 'https://tiers.example/pieces/plaquette-de-frein-402/x/1-6-57414.html';
  /** Trace remplie pour que seul l'affichage de la page revenue soit écarté. */
  const fillButFive = (t: NavigationTrace) => {
    for (let i = 0; i < TRACE_MAX_EVENTS - 2 - 5; i++) t.record({ kind: 'console', level: 'warning', text: 'x' });
  };
  it.each<[string, Opening, number]>([
    ['rien dans la trace', {}, RELOAD_NOTICE_MS],
    ['HTTP 204 : coupure sans rechargement', { during: () => undefined }, RELOAD_NOTICE_MS],
    ['navigation sans message de version', { during: (t) => { ask(t); receive(t); show(t); } }, RELOAD_NOTICE_MS],
    ['autre message de React Router, sans rechargement', { during: (t) => { announce(t, EAGER); ask(t); receive(t); show(t); } }, RELOAD_NOTICE_MS],
    ['message sans page revenue', { during: (t) => { announce(t); ask(t); receive(t); } }, RELOAD_COMMIT_MS],
    ['message, puis seulement un cadre secondaire', { during: (t) => { announce(t); ask(t, PRODUCT, 'secondaire'); receive(t, PRODUCT, 'secondaire'); show(t, PRODUCT, 'secondaire'); } }, RELOAD_COMMIT_MS],
    ['message, puis changement d’adresse sans document demandé', { during: (t) => { announce(t); show(t); } }, RELOAD_COMMIT_MS],
    // Mandat JB : les cinq événements, dans l'ordre, sur la page d'où part l'ouverture.
    ['message ancien, reçu avant la demande de /cart', { before: (t) => announce(t), during: (t) => { ask(t); receive(t); show(t); } }, RELOAD_NOTICE_MS],
    ['message reçu après le retour de la page', { during: (t) => { ask(t); receive(t); show(t); announce(t); } }, RELOAD_COMMIT_MS],
    ['coupure absente de la trace', { untraced: true, during: (t) => { announce(t); ask(t); receive(t); show(t); } }, RELOAD_NOTICE_MS],
    ['autre page du site que celle d’où part l’ouverture', { during: (t) => { announce(t); ask(t, '/login'); receive(t, '/login'); show(t, '/login'); } }, RELOAD_COMMIT_MS],
    ['page d’une autre origine', { during: (t) => { announce(t); ask(t, OTHER_ORIGIN); receive(t, OTHER_ORIGIN); show(t, OTHER_ORIGIN); } }, RELOAD_COMMIT_MS],
    ['page revenue en erreur (HTTP 503)', { during: (t) => { announce(t); ask(t); receive(t, PRODUCT, 'principal', 503); show(t); } }, RELOAD_COMMIT_MS],
    ['page affichée sans réponse reçue', { during: (t) => { announce(t); ask(t); show(t); } }, RELOAD_COMMIT_MS],
    ['trace tronquée avant l’affichage de la page', { before: fillButFive, during: (t) => { announce(t); ask(t); receive(t); show(t); } }, RELOAD_COMMIT_MS],
  ])("ouverture coupée sans preuve de rechargement (%s) : l'erreur d'origine remonte", async (_, opening, wait) => {
    const r = await play([{ error: ABORTED, ...opening }, {}]);
    expect(r.failure).toBe(ABORTED);
    expect(r.opened).toHaveLength(1);
    expect(r.reloads).toEqual([]);
    expect(r.read).toBe(0);
    expect(r.waited).toBeGreaterThanOrEqual(wait);
    expect(r.waited).toBeLessThan(wait + 100);
  });

  // Lecture directe de la trace : temps relevés dans le run 49061175922 (ms).
  describe('findVersionReload : cinq événements liés dans le temps', () => {
    type Fields = Record<string, string | number | boolean>;
    const ev = (t: number, kind: TraceEvent['kind'], fields: Fields = {}, step = 'panier'): TraceEvent => ({ t, step, kind, ...fields });
    const opened = ev(494, 'navigation_request', { frame: 'principal', method: 'GET', path: '/cart' });
    const aborted = ev(916, 'request_failed', { method: 'GET', path: '/cart', resource_type: 'document', navigation: true, error: 'net::ERR_ABORTED' });
    const said = ev(918, 'console', { level: 'warning', text: VERSION_RELOAD_TEXT });
    const asked = ev(918, 'navigation_request', { frame: 'principal', method: 'GET', path: PRODUCT });
    const got = ev(946, 'navigation_response', { frame: 'principal', status: 200, path: PRODUCT });
    const back = ev(960, 'frame_navigated', { frame: 'principal', path: PRODUCT });
    const elsewhere = (e: TraceEvent, path: string): TraceEvent => ({ ...e, path });
    const inFrame = (e: TraceEvent): TraceEvent => ({ ...e, frame: 'secondaire' });

    it.each<[string, TraceEvent[]]>([
      ['ordre des runs observés', [opened, aborted, said, asked, got, back]],
      ['message reçu juste avant la coupure', [opened, said, aborted, asked, got, back]],
      ['page redemandée avant le message', [opened, aborted, asked, said, got, back]],
    ])('rechargement prouvé (%s)', (_, events) => {
      expect(findVersionReload(events, PRODUCT)).toEqual({ announced: true, reloadedPath: PRODUCT });
    });

    it.each<[string, TraceEvent[], boolean]>([
      ['aucune demande de /cart', [aborted, said, asked, got, back], false],
      ['/cart demandé par un cadre secondaire', [inFrame(opened), aborted, said, asked, got, back], false],
      ['/cart demandé hors de l’étape panier', [{ ...opened, step: 'ajout_panier' }, aborted, said, asked, got, back], false],
      ['coupure antérieure à la demande', [aborted, opened, said, asked, got, back], false],
      ['coupure d’une autre requête', [opened, elsewhere(aborted, '/api/cart'), said, asked, got, back], false],
      ['échec réseau autre qu’une coupure', [opened, { ...aborted, error: 'net::ERR_CONNECTION_RESET' }, said, asked, got, back], false],
      ['message antérieur à la demande', [said, opened, aborted, asked, got, back], false],
      ['message à plus de RELOAD_NOTICE_MS de la coupure', [opened, aborted, { ...said, t: aborted.t + RELOAD_NOTICE_MS + 1 }, asked, got, back], false],
      ['page redemandée avant la demande de /cart', [asked, opened, aborted, said, got, back], true],
      ['page affichée avant d’être reçue', [opened, aborted, said, asked, back, got], true],
      ['page affichée avant le message', [opened, aborted, asked, got, back, said], true],
      ['page affichée avant la coupure', [opened, said, asked, got, back, aborted], true],
      ['réponse en erreur (HTTP 500)', [opened, aborted, said, asked, { ...got, status: 500 }, back], true],
      ['autre page du site', [opened, aborted, said, elsewhere(asked, '/login'), elsewhere(got, '/login'), elsewhere(back, '/login')], true],
      ['autre origine', [opened, aborted, said, elsewhere(asked, OTHER_ORIGIN), elsewhere(got, OTHER_ORIGIN), elsewhere(back, OTHER_ORIGIN)], true],
      ['cadre secondaire', [opened, aborted, said, inFrame(asked), inFrame(got), inFrame(back)], true],
      ['trace tronquée : sans affichage', [opened, aborted, said, asked, got], true],
      ['trace tronquée : sans réponse', [opened, aborted, said, asked], true],
    ])('rechargement non prouvé (%s)', (_, events, announced) => {
      expect(findVersionReload(events, PRODUCT)).toEqual({ announced, reloadedPath: null });
    });

    it.each(['/cart', OTHER_ORIGIN, ''])('page de départ inexploitable (« %s ») : non prouvé', (previous) => {
      const events = [opened, aborted, said, elsewhere(asked, previous), elsewhere(got, previous), elsewhere(back, previous)];
      expect(findVersionReload(events, previous).reloadedPath).toBeNull();
    });
  });

  it('le message attendu est celui de la version de React Router installée', () => {
    const { dir } = createRequire(import.meta.url).resolve('react-router/package.json').match(/^(?<dir>.*)\/package\.json$/)!.groups!;
    const source = readFileSync(resolve(dir, 'dist/development/lib/dom/ssr/fog-of-war.js'), 'utf8');
    expect(source).toContain(VERSION_RELOAD_TEXT);
  });
});

describe('code de la sonde et de la trace', () => {
  const probe = readFileSync(resolve(PROBE_DIR, 'purchase-path.probe.ts'), 'utf8');
  const traceSource = readFileSync(resolve(PROBE_DIR, 'probe-trace.ts'), 'utf8');
  // Code seul : les commentaires décrivent ce que la trace ne fait pas.
  const traceCode = traceSource.replace(/\/\*[\s\S]*?\*\//g, '').replace(/^\s*\/\/.*$/gm, '');

  it("ne lit ni en-tête, ni cookie, ni corps, et n'écrit rien dans le journal", () => {
    expect(traceCode).not.toMatch(/\.(headers|allHeaders|headersArray|headerValue|cookies|postData\w*|postDataJSON|body|json|storageState)\(/);
    expect(traceCode).not.toMatch(/console\.|process\.stdout|process\.stderr/);
    expect(traceCode).not.toMatch(/preventDefault|stopPropagation|route\(|waitFor/);
  });

  it("lance le goto du panier sans attente ajoutée avant (elle masquerait le défaut)", () => {
    expect(probe).toMatch(/run\('panier', \(\) =>\s*runCartStep\(page, trace,/);
    // Seule ligne avant le goto : la page de départ, lue sans attente (page.url() est synchrone).
    expect(probe).toMatch(
      /\): Promise<void> \{\s*const previousPath = trace\.path\(page\.url\(\)\);\s*let response: Response \| null;\s*let reopened = false;\s*try \{\s*response = await page\.goto\('\/cart'\);/,
    );
    // La pièce ajoutée est lue dans la requête déjà partie, sans attente non plus.
    expect(probe).toMatch(/toBeLessThan\(300\);\s*added = postedLine\(response\.request\(\)\.postData\(\)\);\s*\}\);/);
    expect(probe).toMatch(/if \(failedStep\) return;\s*trace\.enterStep\(step\);\s*const t0 = Date\.now\(\);/);
    expect(probe).not.toMatch(/await trace\./);
  });

  it('écrit la trace dans le résultat, sous la rédaction du jeton', () => {
    expect(probe).toContain('navigation_trace: trace.snapshot(),');
    expect(probe).toMatch(/writeFileSync\(RESULT_PATH, `\$\{redact\(JSON\.stringify\(result, null, 2\), BYPASS_TOKEN\)\}/);
    // Observation arrêtée avant la fermeture du contexte (qui annule ses requêtes).
    expect(probe).toMatch(/trace\.stop\(\);\s*await context\.close\(\);/);
  });

  it("ne rejoue jamais l'ajout : aucune écriture ni clic dans l'étape panier", () => {
    const step = probe.slice(probe.indexOf('export async function runCartStep'), probe.indexOf('test.describe('));
    expect(step).toContain("page.goto('/cart')");
    expect(step.match(/page\.goto\(/g)).toHaveLength(2);
    expect(step).not.toMatch(/click\(|\.post\(|\.put\(|\.patch\(|\.delete\(|\.fill\(|\/api\/cart\/items/);
  });

  it('écrit version_reload dans le résultat (null sans rechargement)', () => {
    expect(probe).toContain('let versionReload: VersionReload | null = null;');
    expect(probe).toContain('version_reload: versionReload,');
  });

  it("garde le schéma v1 lu par scripts/ops/purchase-path-probe.sh (champ ajouté, rien de retiré)", () => {
    expect(probe).toContain("schema: 'purchase-path-probe/v1'");
    for (const field of ['ok:', 'failed_step:', 'failed_label:', 'failure,', 'steps,', 'total_ms:', 'blocked_writes:', 'bypass_header_leaks:']) {
      expect(probe).toContain(field);
    }
  });
});
