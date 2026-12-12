/**
 * Trace de navigation de la sonde du parcours d'achat (mandat HL, suite du
 * mandat HI). Preuve avant correctif : depuis le tag du 10 déc. 2026, l'étape
 * « panier » échoue parfois sur « page.goto: net::ERR_ABORTED at …/cart », et
 * le résultat ne disait pas qui avait annulé la navigation.
 *
 * Entre le début de l'étape ajout_panier et la fin de l'étape panier (puis
 * pendant le nettoyage si l'une des deux a échoué), la sonde note, dans
 * l'ordre de réception et en millisecondes depuis le début d'ajout_panier :
 * - step_start : début d'une étape ;
 * - navigation_request : navigation demandée (cadre principal ou secondaire),
 *   y compris celle que la page lance elle-même (rechargement, redirection) ;
 * - navigation_response : code HTTP reçu pour une navigation ;
 * - redirect : redirection suivie (chemin de départ et d'arrivée) ;
 * - frame_navigated : navigation validée d'un cadre (document ou historique) ;
 * - request_failed : requête échouée et son code d'erreur réseau (net::…) ;
 * - console : message console de niveau error ou warning, tronqué ;
 * - page_error : exception non rattrapée de la page, tronquée ;
 * - download : réponse traitée en téléchargement (abandonne la navigation) ;
 * - vite_preload_error : événement vite:preloadError de la page (échec de
 *   chargement d'un module JS ; chunk-reload.client.ts recharge alors la page).
 *
 * Ce qui n'est jamais lu ni écrit : en-têtes, cookies, corps de requête ou de
 * réponse, paramètres de requête. Une URL est réduite à son chemin (origine
 * ajoutée hors de l'origine sondée) ; un texte de console passe par redact()
 * (jeton de passage), perd les paramètres de ses URL et est tronqué.
 *
 * Observation passive : aucune attente, aucune action sur la page, aucun
 * routage. Seuls ajouts dans la page : une liaison (exposeBinding) et un écouteur
 * de vite:preloadError qui ne fait que la signaler (ni preventDefault, ni arrêt
 * de la propagation), installés avant les scripts du site.
 *
 * Aucun import à l'exécution : le workflow copie les fichiers .ts de ce dossier
 * dans un répertoire où seul @playwright/test est installé.
 */
import {
  type BrowserContext,
  type ConsoleMessage,
  type Download,
  type Frame,
  type Page,
  type Request,
  type Response,
} from '@playwright/test';
import { redact } from './probe-network';

/** Étapes observées ; le nettoyage prolonge l'observation après un échec. */
export const TRACE_STEPS: readonly string[] = ['ajout_panier', 'panier'];
export const TRACE_TAIL_STEP = 'nettoyage';
export const TRACE_MAX_EVENTS = 200;
export const TRACE_TEXT_MAX = 200;
/** Nom de la liaison appelée par l'écouteur de vite:preloadError. */
export const PRELOAD_BINDING = '__automecanikProbePreloadError';

export type TraceKind =
  | 'step_start'
  | 'navigation_request'
  | 'navigation_response'
  | 'redirect'
  | 'frame_navigated'
  | 'request_failed'
  | 'console'
  | 'page_error'
  | 'download'
  | 'vite_preload_error';

type TraceValue = string | number | boolean | null;
export type TraceEvent = { t: number; step: string | null; kind: TraceKind; [field: string]: TraceValue };
export type TraceSnapshot = {
  steps: string[];
  recorded: boolean;
  events: TraceEvent[];
  dropped_events: number;
  vite_preload_errors_total: number;
};

/** Chemin d'une URL : sans requête ni fragment ; origine gardée hors de l'origine sondée. */
export function toPath(url: string, origin: string): string {
  let parsed: URL;
  try {
    parsed = new URL(url);
  } catch {
    return '(url illisible)';
  }
  if (parsed.protocol !== 'http:' && parsed.protocol !== 'https:') return parsed.protocol;
  return parsed.origin === origin ? parsed.pathname : `${parsed.origin}${parsed.pathname}`;
}

/** Texte de console ou d'erreur : jeton masqué, URL sans paramètres, une ligne, borné. */
export function cleanText(text: string, token: string, max: number = TRACE_TEXT_MAX): string {
  // Paramètres retirés avant le masquage : le texte de remplacement contient une espace,
  // qui couperait la suppression d'une requête où figurerait le jeton.
  const withoutQuery = text.replace(/\b((?:https?|wss?):\/\/[^\s?#"'<>]*)[?#][^\s"'<>]*/g, '$1');
  return (
    redact(withoutQuery, token)
      // eslint-disable-next-line no-control-regex
      .replace(/\x1b\[[0-9;]*m/g, '')
      .replace(/\s+/g, ' ')
      .trim()
      .slice(0, max)
  );
}

export class NavigationTrace {
  private readonly events: TraceEvent[] = [];
  private dropped = 0;
  private recording = false;
  private started = false;
  private t0 = 0;
  private step: string | null = null;
  private preloadErrors = 0;
  private readonly origin: string;
  private readonly token: string;
  private readonly now: () => number;

  constructor(origin: string, token: string, now: () => number = () => Date.now()) {
    this.origin = origin;
    this.token = token;
    this.now = now;
  }

  /** Appelé au début de chaque étape de la sonde (synchrone, sans attente). */
  enterStep(step: string): void {
    this.step = step;
    if (TRACE_STEPS.includes(step)) {
      if (!this.started) {
        this.started = true;
        this.t0 = this.now();
      }
      this.recording = true;
    } else if (step !== TRACE_TAIL_STEP) {
      this.recording = false;
    }
    this.record({ kind: 'step_start' });
  }

  /** Fin de l'observation (avant la fermeture du contexte, qui annule ses requêtes). */
  stop(): void {
    this.recording = false;
  }

  isRecording(): boolean {
    return this.recording;
  }

  record(event: { kind: TraceKind; [field: string]: TraceValue }, at: number = this.now()): void {
    if (!this.recording) return;
    if (this.events.length >= TRACE_MAX_EVENTS) {
      this.dropped += 1;
      return;
    }
    this.events.push({ t: Math.max(0, at - this.t0), step: this.step, ...event });
  }

  /** vite:preloadError : compté sur tout le passage, noté dans la fenêtre observée. */
  preloadError(message: string, at: number = this.now()): void {
    this.preloadErrors += 1;
    this.record({ kind: 'vite_preload_error', text: this.text(message) }, at);
  }

  path(url: string): string {
    return toPath(url, this.origin);
  }

  text(value: string): string {
    return cleanText(value, this.token);
  }

  snapshot(): TraceSnapshot {
    return {
      steps: [...TRACE_STEPS],
      recorded: this.started,
      events: this.events.map((e) => ({ ...e })),
      dropped_events: this.dropped,
      vite_preload_errors_total: this.preloadErrors,
    };
  }
}

/** Script injecté avant ceux du site : signale vite:preloadError, sans rien empêcher. */
export function preloadErrorInitScript(binding: string = PRELOAD_BINDING): string {
  const name = JSON.stringify(binding);
  return [
    '(() => {',
    "  addEventListener('vite:preloadError', (event) => {",
    '    try {',
    '      const payload = event && event.payload;',
    "      const message = payload instanceof Error ? payload.message : String(payload == null ? '' : payload);",
    `      const report = globalThis[${name}];`,
    "      if (typeof report === 'function') report(Date.now(), message.slice(0, 500));",
    '    } catch (_) {}',
    '  });',
    '})();',
  ].join('\n');
}

/** À appeler avant l'ouverture de la page. */
export async function installPreloadErrorProbe(context: BrowserContext, trace: NavigationTrace): Promise<void> {
  await context.exposeBinding(PRELOAD_BINDING, (_source, at: unknown, message: unknown) => {
    trace.preloadError(String(message ?? ''), typeof at === 'number' && Number.isFinite(at) ? at : undefined);
  });
  await context.addInitScript({ content: preloadErrorInitScript() });
}

function frameOf(request: Request): Frame | null {
  try {
    return request.frame();
  } catch {
    // Requête d'un service worker : pas de cadre.
    return null;
  }
}

/** Écouteurs passifs de la page ; chacun ne fait qu'ajouter un événement à la trace. */
export function watchNavigation(page: Page, trace: NavigationTrace): void {
  const frameKind = (frame: Frame | null): string =>
    frame === null ? 'aucun' : frame === page.mainFrame() ? 'principal' : 'secondaire';

  page.on('request', (request: Request) => {
    if (!trace.isRecording()) return;
    const from = request.redirectedFrom();
    if (from) {
      trace.record({
        kind: 'redirect',
        from: trace.path(from.url()),
        to: trace.path(request.url()),
        navigation: request.isNavigationRequest(),
      });
    }
    if (request.isNavigationRequest()) {
      trace.record({
        kind: 'navigation_request',
        frame: frameKind(frameOf(request)),
        method: request.method(),
        path: trace.path(request.url()),
      });
    }
  });

  page.on('response', (response: Response) => {
    if (!trace.isRecording()) return;
    const request = response.request();
    if (!request.isNavigationRequest()) return;
    trace.record({
      kind: 'navigation_response',
      frame: frameKind(frameOf(request)),
      status: response.status(),
      path: trace.path(response.url()),
    });
  });

  page.on('requestfailed', (request: Request) => {
    if (!trace.isRecording()) return;
    trace.record({
      kind: 'request_failed',
      method: request.method(),
      path: trace.path(request.url()),
      resource_type: request.resourceType(),
      navigation: request.isNavigationRequest(),
      error: trace.text(request.failure()?.errorText ?? 'inconnue'),
    });
  });

  page.on('framenavigated', (frame: Frame) => {
    trace.record({ kind: 'frame_navigated', frame: frameKind(frame), path: trace.path(frame.url()) });
  });

  page.on('console', (message: ConsoleMessage) => {
    const level = message.type();
    if (level !== 'error' && level !== 'warning') return;
    if (!trace.isRecording()) return;
    trace.record({ kind: 'console', level, text: trace.text(message.text()) });
  });

  page.on('pageerror', (error: Error) => {
    trace.record({ kind: 'page_error', text: trace.text(error.message) });
  });

  page.on('download', (download: Download) => {
    trace.record({ kind: 'download', path: trace.path(download.url()) });
  });
}
