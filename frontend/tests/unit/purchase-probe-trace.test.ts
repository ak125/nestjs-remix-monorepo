// @vitest-environment node
/**
 * Trace de navigation de la sonde du parcours d'achat (mandat HL). Aucun réseau,
 * aucun navigateur : fonctions pures, écouteurs branchés sur une page factice
 * et lecture du code de la sonde.
 */
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { runInNewContext } from 'node:vm';
import { describe, expect, it } from 'vitest';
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
} from '../purchase-probe/probe-trace';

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
    expect(probe).toMatch(/run\('panier', async \(\) => \{\s*const response = await page\.goto\('\/cart'\);/);
    expect(probe).toMatch(/if \(failedStep\) return;\s*trace\.enterStep\(step\);\s*const t0 = Date\.now\(\);/);
    expect(probe).not.toMatch(/await trace\./);
  });

  it('écrit la trace dans le résultat, sous la rédaction du jeton', () => {
    expect(probe).toContain('navigation_trace: trace.snapshot(),');
    expect(probe).toMatch(/writeFileSync\(RESULT_PATH, `\$\{redact\(JSON\.stringify\(result, null, 2\), BYPASS_TOKEN\)\}/);
    // Observation arrêtée avant la fermeture du contexte (qui annule ses requêtes).
    expect(probe).toMatch(/trace\.stop\(\);\s*await context\.close\(\);/);
  });

  it("garde le schéma v1 lu par scripts/ops/purchase-path-probe.sh (champ ajouté, rien de retiré)", () => {
    expect(probe).toContain("schema: 'purchase-path-probe/v1'");
    for (const field of ['ok:', 'failed_step:', 'failed_label:', 'failure,', 'steps,', 'total_ms:', 'blocked_writes:', 'bypass_header_leaks:']) {
      expect(probe).toContain(field);
    }
  });
});
