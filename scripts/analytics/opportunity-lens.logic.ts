/**
 * opportunity-lens.logic.ts — calculs PURS de la lentille d'opportunités (« lampe torche »).
 *
 * Aucune entrée/sortie, aucun réseau, aucune horloge : mêmes entrées, même décision.
 * Le CLI hors ligne est opportunity-lens.ts ; l'export attendu est produit par
 * opportunity-lens-export.sql. Règles, seuils et limites : opportunity-lens.md.
 */
import { createHash } from 'node:crypto';

import { classifyKeywordToRole, modelMatchKey } from '@repo/seo-roles';

import { getPageRoleFromUrl } from '../../backend/src/modules/seo/types/page-role.types';
import {
  FUEL_IMPLYING_TYPE_TOKENS,
  isFuelImpliedByTypeName,
} from '../../packages/seo-types/src/vehicle-aware-label';

// ── Seuils : hypothèses de pilotage, comparées aux règles en vigueur ──────────
export const RANK_NEAR = [4, 15] as const;
export const RANK_FAR = [16, 30] as const;
/** Perte STRICTEMENT supérieure à 30 %. */
export const LOSS_PCT = 30;
/** Plancher repris de rpc_seo_low_ctr_v4 (p_min_impressions). */
export const MIN_IMPRESSIONS = 100;
/** Plancher repris d'experimentReport (marketing-measurement.ts). */
export const MIN_BASE_CLICKS = 30;
export const MAX_DECISIONS = 100;
export const MAX_EXPERIMENT_PAGES = 20;

// ── Entrées ───────────────────────────────────────────────────────────────────
export type WindowName = 'current' | 'previous' | 'long' | 'yoy';
export type Device = 'mobile' | 'desktop' | 'tablet';

export interface LensWindow {
  from: string;
  to: string;
  /** Jours réellement couverts ; null = couverture inconnue. */
  days_present: number | null;
}
interface Metrics {
  impressions: number | null;
  clicks: number | null;
  position: number | null;
}
export interface QueryRow extends Metrics {
  page: string;
  query: string;
  /** null = appareils non séparés dans l'export. */
  device: Device | null;
  window: WindowName;
}
export interface PageRow extends Metrics {
  page: string;
  window: WindowName;
}
export interface Ga4Row {
  page: string;
  window: WindowName;
  channel?: string | null;
  sessions: number | null;
  purchases: number | null;
}
export interface CtrPoint {
  rank: number;
  impressions: number;
  ctr: number;
}
export interface CtrCurve {
  id: string;
  /** Groupe comparable sur lequel la courbe a été ajustée. */
  scope: string;
  device: Device | null;
  points: CtrPoint[];
}
export interface Offer {
  gamme: string;
  type_id?: number | null;
  sellable: boolean | null;
  margin_known: boolean | null;
  fitment_proven: boolean | null;
  source: string;
}
export interface ExistingVideo {
  video_id: string;
  gamme: string;
  mode: string;
  status: string;
}
export interface LensExport {
  version: 1;
  source: {
    id: string;
    kind: 'reel' | 'synthetique';
    extracted_at: string;
    status?: 'ok' | 'refusee';
    reason?: string;
  };
  scope: {
    country: string | null;
    search_type: string | null;
    timezone: string | null;
  };
  windows: Partial<Record<WindowName, LensWindow>>;
  query_rows: QueryRow[];
  page_rows: PageRow[];
  ga4_rows?: Ga4Row[];
}
export interface LensContext {
  curves?: CtrCurve[];
  offers?: Offer[];
  videos?: ExistingVideo[];
  /** Analyses concurrentielles datées, par clé d'intention. */
  serp?: { query: string; date: string; reference: string }[];
  /** Requêtes à montrer même sans signal (cas de vérification). */
  verify?: string[];
  /** Limite les décisions à une gamme, sans masquer les recoupements entre gammes. */
  gamme?: string;
}

// ── Outils ────────────────────────────────────────────────────────────────────
const DAY = 86_400_000;
const ms = (d: string): number => {
  const t = Date.parse(d + 'T00:00:00Z');
  if (!/^\d{4}-\d{2}-\d{2}$/.test(d) || Number.isNaN(t)) {
    throw new Error('date invalide : ' + d);
  }
  return t;
};
const iso = (t: number): string => new Date(t).toISOString().slice(0, 10);
export const windowDays = (w: { from: string; to: string }): number =>
  (ms(w.to) - ms(w.from)) / DAY + 1;
const compare = <T extends string | number>(a: T, b: T): number =>
  a < b ? -1 : a > b ? 1 : 0;
const round = (n: number, d = 2): number => Number(n.toFixed(d));

/** Fenêtres ancrées sur la dernière journée complète COMMUNE aux sources. */
export function anchorWindows(
  lastCompleteDays: string[],
): Record<WindowName, { from: string; to: string }> {
  if (!lastCompleteDays.length)
    throw new Error('aucune journée complète fournie');
  const end = Math.min(...lastCompleteDays.map(ms));
  const span = (to: number, days: number) => ({
    from: iso(to - (days - 1) * DAY),
    to: iso(to),
  });
  return {
    current: span(end, 28),
    previous: span(end - 28 * DAY, 28),
    long: span(end, 90),
    // 364 jours : mêmes jours de semaine un an plus tôt.
    yoy: span(end - 364 * DAY, 28),
  };
}

export const pathOf = (page: string): string =>
  page.replace(/^https?:\/\/[^/]+/i, '').replace(/[?#].*$/, '') || '/';

const fold = (s: string): string =>
  s
    .toLowerCase()
    .normalize('NFD')
    .replace(/\p{Mn}/gu, '')
    .replace(/\b[dl][’']/g, ' ')
    .replace(/[’']/g, ' ');
const LINK_WORDS = new Set(
  'a au aux d de des du en et l la le les ma mon pour sur un une'.split(' '),
);
const DISPLACEMENT = /^\d+\.\d+$/;
/**
 * Mots utiles, dans l'ordre. « d » est gardé après une cylindrée (« 1.9 d », « 1.9d », « 320d ») ;
 * « a » et « d » le sont devant un nombre ou en fin de requête (« classe a 180 », « corsa d »).
 * Ailleurs ce sont des mots de liaison (« pièce d origine »).
 */
const tokens = (s: string): string[] =>
  fold(s)
    .replace(/(\d),(\d)/g, '$1.$2')
    .replace(/(\d\.\d+)(?=\p{L})/gu, '$1 ')
    .split(/[^\p{L}\p{N}.]+/u)
    .filter(Boolean)
    .filter(
      (t, i, all) =>
        !LINK_WORDS.has(t) ||
        (t === 'd' && DISPLACEMENT.test(all[i - 1] ?? '')) ||
        ((t === 'a' || t === 'd') &&
          i > 0 &&
          (all[i + 1] === undefined || /^\d/.test(all[i + 1]))),
    )
    .flatMap((t) => (/^\d{3}d$/.test(t) ? [t.slice(0, 3), 'd'] : [t]));

/** Même intention = mêmes mots, sans ordre, accents ni mots de liaison. Garde les mots du véhicule. */
export const intentKey = (query: string): string =>
  [...new Set(tokens(query))].sort().join(' ');

export interface PageEntity {
  path: string;
  role: string | null;
  gamme: string | null;
  pg_id: number | null;
  type_id: number | null;
  /** Mots du modèle (génération en chiffres arabes) et de la motorisation présents dans l'URL. */
  model: string[];
  engine: string[];
}
/** Rôle par getPageRoleFromUrl ; identifiants Massdoc lus dans l'URL, jamais devinés. */
export function pageEntity(page: string): PageEntity {
  const path = pathOf(page);
  const seg = path
    .replace(/\.html$/, '')
    .split('/')
    .filter(Boolean);
  const split = (s = ''): [string, number | null] => {
    const m = s.match(/^(.*)-(\d+)$/);
    return m ? [m[1], Number(m[2])] : [s, null];
  };
  const base: PageEntity = {
    path,
    // P55 : l'outil de diagnostic est une navigation, sans rôle SEO.
    role: /^\/diagnostic-auto(\/|$)/.test(path)
      ? null
      : getPageRoleFromUrl(path),
    gamme: null,
    pg_id: null,
    type_id: null,
    model: [],
    engine: [],
  };
  if (seg[0] === 'pieces' && seg[1]) {
    [base.gamme, base.pg_id] = split(seg[1]);
  } else if (seg[0] === 'blog-pieces-auto' && seg[1] === 'conseils' && seg[2]) {
    base.gamme = seg[2];
  }
  const vehicle = seg[0] === 'pieces' ? seg.slice(2) : seg.slice(1);
  if (
    (seg[0] === 'pieces' || seg[0] === 'constructeurs') &&
    vehicle.length === 3
  ) {
    base.model = modelMatchKey(split(vehicle[1])[0]).split(' ');
    const [engine, typeId] = split(vehicle[2]);
    base.engine = engine
      .replace(/(\d)-(\d)/g, '$1.$2')
      .split('-')
      .filter((t) => t === 'd' || !LINK_WORDS.has(t));
    base.type_id = typeId;
  }
  return base;
}

/** Somme des clics / somme des impressions ; position pondérée par les impressions. */
export function aggregate(rows: Metrics[]): Metrics & { ctr: number | null } {
  const sum = (k: 'impressions' | 'clicks') =>
    rows.length && rows.every((r) => r[k] !== null)
      ? rows.reduce((a, r) => a + (r[k] as number), 0)
      : null;
  const impressions = sum('impressions');
  const clicks = sum('clicks');
  const position =
    impressions && rows.every((r) => r.position !== null || r.impressions === 0)
      ? rows.reduce(
          (a, r) => a + (r.position ?? 0) * (r.impressions as number),
          0,
        ) / impressions
      : null;
  return {
    impressions,
    clicks,
    position: position === null ? null : round(position),
    ctr: impressions && clicks !== null ? clicks / impressions : null,
  };
}

/** Borne haute de Wilson à 95 %, comme experimentReport. */
export function wilsonUpper(k: number, n: number): number {
  const z = 1.96;
  const p = k / n;
  const half = z * Math.sqrt((p * (1 - p)) / n + (z * z) / (4 * n * n));
  return (p + (z * z) / (2 * n) + half) / (1 + (z * z) / n);
}

export interface Potential {
  clicks: number | null;
  reference: string | null;
  reason: string | null;
}
/** Potentiel indicatif = max(0, impressions × CTR de référence − clics), à position égale. */
export function potential(
  m: Metrics,
  device: Device | null,
  curves: CtrCurve[] = [],
): Potential & { deficit: boolean } {
  const none = (reason: string) => ({
    clicks: null,
    reference: null,
    reason,
    deficit: false,
  });
  if (m.impressions === null || m.clicks === null || m.position === null) {
    return none('mesure incomplète');
  }
  if (m.impressions < MIN_IMPRESSIONS) {
    return none(
      'échantillon insuffisant : moins de ' + MIN_IMPRESSIONS + ' impressions',
    );
  }
  const curve = curves.find((c) => c.device === device);
  const rank = Math.round(m.position);
  const point = curve?.points.find((p) => p.rank === rank);
  if (!curve || !point)
    return none('aucune courbe comparable à cette position');
  if (point.impressions < MIN_IMPRESSIONS)
    return none('point de courbe insuffisant');
  return {
    clicks: round(Math.max(0, m.impressions * point.ctr - m.clicks), 1),
    reference:
      curve.id +
      ' (' +
      curve.scope +
      '), rang ' +
      rank +
      ', CTR ' +
      round(point.ctr * 100, 3) +
      ' %',
    reason: null,
    deficit: wilsonUpper(m.clicks, m.impressions) < point.ctr,
  };
}

export interface Loss {
  status:
    | 'perte'
    | 'stable'
    | 'base_nulle'
    | 'periode_incomplete'
    | 'indisponible';
  change_pct: number | null;
  notes: string[];
}
/** Deux fenêtres complètes et de même longueur : seule base d'une perte ou d'une disparition. */
const comparable = (c?: LensWindow, p?: LensWindow): boolean =>
  !!c &&
  !!p &&
  [c, p].every((w) => w.days_present === windowDays(w)) &&
  windowDays(c) === windowDays(p);

export function clickLoss(
  current: { clicks: number | null; window?: LensWindow },
  previous: { clicks: number | null; window?: LensWindow },
): Loss {
  const out = (
    status: Loss['status'],
    change_pct: number | null,
    notes: string[] = [],
  ) => ({
    status,
    change_pct,
    notes,
  });
  const [c, p] = [current.window, previous.window];
  if (!c || !p || current.clicks === null || previous.clicks === null) {
    return out('indisponible', null);
  }
  if (!comparable(c, p)) {
    return out('periode_incomplete', null, [
      'fenêtres incomplètes ou de longueur différente',
    ]);
  }
  if (previous.clicks === 0) return out('base_nulle', null);
  const lost = previous.clicks - current.clicks;
  const notes: string[] = [];
  if (previous.clicks < MIN_BASE_CLICKS) {
    notes.push(
      'petite base : moins de ' + MIN_BASE_CLICKS + ' clics au départ',
    );
  }
  if (ms(c.from) - ms(p.to) !== DAY) {
    notes.push(
      'périodes non contiguës : la saisonnalité peut expliquer l’écart',
    );
  }
  return out(
    lost * 100 > LOSS_PCT * previous.clicks ? 'perte' : 'stable',
    round((-lost * 100) / previous.clicks, 1),
    notes,
  );
}

// ── Déduplication des exports ─────────────────────────────────────────────────
export interface Dataset {
  sources: { id: string; kind: string; extracted_at: string }[];
  scope: LensExport['scope'];
  windows: LensExport['windows'];
  queryRows: QueryRow[];
  pageRows: PageRow[];
  ga4Rows: Ga4Row[];
}
export interface Merged {
  datasets: Dataset[];
  refused: { id: string; reason: string }[];
  duplicates: number;
  conflicts: string[];
}
/** Fusionne les exports de mêmes fenêtres ; une même clé ne compte qu'une fois. */
export function mergeExports(sources: LensExport[]): Merged {
  const refused: Merged['refused'] = [];
  const conflicts: string[] = [];
  let duplicates = 0;
  const groups = new Map<string, LensExport[]>();
  for (const e of sources) {
    if (e.version !== 1) throw new Error('version d’export non reconnue');
    if (e.source.status === 'refusee') {
      refused.push({
        id: e.source.id,
        reason: e.source.reason ?? 'motif non fourni',
      });
      continue;
    }
    const names: WindowName[] = ['current', 'previous', 'long', 'yoy'];
    const key = JSON.stringify([
      names.map((n) => [e.windows[n]?.from, e.windows[n]?.to]),
      e.scope.country,
      e.scope.search_type,
    ]);
    groups.set(key, [...(groups.get(key) ?? []), e]);
  }
  // Ordre total, indépendant de l'ordre des --export : fin la plus récente, fenêtre la plus
  // courte, identifiant, puis marché et dates.
  const rank = ([key, list]: [string, LensExport[]]) => {
    const w = list[0].windows.current;
    return {
      end: w ? -ms(w.to) : Infinity,
      days: w ? windowDays(w) : Infinity,
      id: list
        .map((e) => e.source.id)
        .sort()
        .join(' + '),
      key,
    };
  };
  const sorted = [...groups].sort((x, y) => {
    const [a, b] = [rank(x), rank(y)];
    return (
      compare(a.end, b.end) ||
      compare(a.days, b.days) ||
      compare(a.id, b.id) ||
      compare(a.key, b.key)
    );
  });
  const datasets = sorted.map(([, list]) => {
    // À clé égale, l'extraction la plus récente gagne ; l'écart est signalé.
    const ordered = [...list].sort(
      (a, b) =>
        compare(b.source.extracted_at, a.source.extracted_at) ||
        compare(b.source.id, a.source.id) ||
        compare(JSON.stringify(b), JSON.stringify(a)),
    );
    const collect = <T extends object>(
      pick: (e: LensExport) => T[],
      keyOf: (r: T) => string,
    ) => {
      const seen = new Map<string, T>();
      for (const e of ordered) {
        for (const row of pick(e)) {
          const k = keyOf(row);
          const known = seen.get(k);
          if (!known) seen.set(k, row);
          else {
            duplicates += 1;
            const values = (r: T) =>
              JSON.stringify(
                Object.entries(r).sort(([a], [b]) => a.localeCompare(b)),
              );
            if (values(known) !== values(row)) conflicts.push(k);
          }
        }
      }
      return [...seen.entries()]
        .sort(([a], [b]) => (a < b ? -1 : 1))
        .map(([, r]) => r);
    };
    return {
      sources: ordered.map(({ source: { id, kind, extracted_at } }) => ({
        id,
        kind,
        extracted_at,
      })),
      scope: ordered[0].scope,
      windows: ordered[0].windows,
      queryRows: collect(
        (e) => e.query_rows,
        (r) => [r.window, pathOf(r.page), r.query, r.device].join('|'),
      ),
      pageRows: collect(
        (e) => e.page_rows,
        (r) => [r.window, pathOf(r.page)].join('|'),
      ),
      ga4Rows: collect(
        (e) => e.ga4_rows ?? [],
        (r) => [r.window, pathOf(r.page), channelOf(r.channel)].join('|'),
      ),
    };
  });
  return {
    datasets,
    refused: refused.sort(
      (a, b) => compare(a.id, b.id) || compare(a.reason, b.reason),
    ),
    duplicates,
    conflicts: [...new Set(conflicts)].sort(),
  };
}

/** Dimension absente, vide ou (not set) = inconnu, jamais « organic » (contrat de #2362). */
export const channelOf = (raw?: string | null): string => {
  const v = (raw ?? '').trim();
  return !v || /^\(not set\)$/i.test(v) ? 'inconnu' : v.toLowerCase();
};

// ── Destination ───────────────────────────────────────────────────────────────
export interface Destination {
  role: string | null;
  path: string | null;
  owner: string;
  reason: string;
  /** Ce que la requête et l'URL ne prouvent pas ensemble. */
  alerts: string[];
}

/** Mots explicites ; les sigles viennent de FUEL_IMPLYING_TYPE_TOKENS. « autre » n'est jamais contredit. */
const FUEL_WORDS = new Map(
  Object.entries({
    essence: 'Essence',
    diesel: 'Diesel',
    gasoil: 'Diesel',
    gazole: 'Diesel',
    gpl: 'autre',
    gnv: 'autre',
    e85: 'autre',
    ethanol: 'autre',
    hybride: 'autre',
    hybrid: 'autre',
    electrique: 'autre',
  }),
);
const fuelsOf = (words: string[]): Set<string> =>
  new Set([
    ...words.flatMap((w) => FUEL_WORDS.get(w) ?? []),
    ...['Diesel', 'Essence'].filter((f) =>
      isFuelImpliedByTypeName(words.join('-'), f),
    ),
  ]);
/** Sigles de carburant présents, « d » seul exclu. */
const fuelSigns = (words: string[]): string[] =>
  FUEL_IMPLYING_TYPE_TOKENS.map((t) => t.token.toLowerCase()).filter(
    (t) => t !== 'd' && ('-' + words.join('-') + '-').includes('-' + t + '-'),
  );

type Match = 'nommé' | 'à confirmer' | 'contredit';
function matchEngine(
  page: PageEntity,
  words: string[],
): { score: number; complete: boolean; fuel: Match } {
  // Le « d » d'une génération (« corsa d ») ne dit pas le carburant.
  const query = words.filter(
    (w, i) => w !== 'd' || /^\d/.test(words[i - 1] ?? ''),
  );
  const [asked, shown] = [fuelsOf(query), fuelsOf(page.engine)];
  const has = (w: string) =>
    query.includes(w) || (w === 'd' && asked.has('Diesel'));
  // Seuls essence et diesel se contredisent ; un autre carburant reste à vérifier.
  const [a, b] = [asked, shown].map((set) =>
    [...set].filter((f) => f !== 'autre'),
  );
  const opposed = a.length === 1 && b.length === 1 && a[0] !== b[0];
  return {
    score: page.engine.filter(has).length,
    complete:
      page.engine.every(has) &&
      fuelSigns(query).every((t) => fuelSigns(page.engine).includes(t)),
    fuel: opposed
      ? 'contredit'
      : [...asked].every((f) => shown.has(f))
        ? 'nommé'
        : 'à confirmer',
  };
}

/** Numéro de génération (I à X), lettre seule, ou code châssis (« w203 », « 8p », « 244 »). */
const NUMBER = /^([1-9]|10)$/;
const LETTER = /^[a-z]$/;
const CHASSIS = /^([a-z]{1,2}\d{1,3}|\d[a-z]|\d{3})$/;
/** Un nombre suivi de ces mots compte autre chose qu'une génération. */
const COUNTED = new Set(
  'portes places vitesses cylindres cv ch chevaux'.split(' '),
);
function matchGeneration(page: PageEntity, words: string[]): Match {
  const marks = page.model
    .slice(1)
    .filter((w) => NUMBER.test(w) || LETTER.test(w) || CHASSIS.test(w));
  const query = words.map((w) => (/^[ivx]+$/.test(w) ? modelMatchKey(w) : w));
  // Une génération suit le nom du modèle ; « 1 5 dci » est une cylindrée, « 5 portes » un compte.
  const after = query.filter((w, i) => {
    if (!page.model.includes(query[i - 1])) return false;
    if (LETTER.test(w)) return true;
    const [next = '', then = ''] = query.slice(i + 1);
    const displacement =
      /^\d$/.test(next) && !/^\d/.test(then) && !COUNTED.has(then);
    return NUMBER.test(w) && !COUNTED.has(next) && !displacement;
  });
  const codes = query.filter((w) => CHASSIS.test(w) && !FUEL_WORDS.has(w));
  const clash = (asked: string[], shown: string[], re: RegExp) => {
    const [a, b] = [asked, shown].map((l) => l.filter((w) => re.test(w)));
    return a.length > 0 && b.length > 0 && !a.some((w) => b.includes(w));
  };
  if (clash(after, marks, NUMBER) || clash(after, marks, LETTER))
    return 'contredit';
  const last = marks[marks.length - 1];
  if (last === undefined) return after.length ? 'à confirmer' : 'nommé';
  return after.includes(last) || codes.includes(last) ? 'nommé' : 'à confirmer';
}
const namedModel = (page: PageEntity, words: string[]): boolean =>
  page.model.some((w) => w.length > 1 && !NUMBER.test(w) && words.includes(w));

/**
 * Page responsable : intention (classifyKeywordToRole) puis entité observée. Une URL absente
 * des mesures n'est jamais écrite ; R4, R5 et R6 ne sont jamais des destinations.
 */
export function resolveDestination(
  query: string,
  pages: PageEntity[],
): Destination {
  const words = tokens(query);
  const intent = classifyKeywordToRole(query).role.split('_')[0];
  const byRole = (role: string) => pages.filter((p) => p.role === role);
  const dest = (
    role: string | null,
    path: string | null,
    owner: string,
    reason: string,
    alerts: string[] = [],
  ) => ({
    role,
    path,
    owner,
    reason,
    alerts,
  });
  const only = (role: string, owner: string, reason: string): Destination => {
    const paths = [...new Set(byRole(role).map((p) => p.path))];
    if (paths.length === 1) return dest(role, paths[0], owner, reason);
    return dest(
      role,
      null,
      owner,
      paths.length
        ? reason +
            ' ; ' +
            paths.length +
            ' pages ' +
            role +
            ' observées, à départager'
        : reason +
            ' ; aucune URL ' +
            role +
            ' observée, besoin consigné sans créer de page',
    );
  };
  if (intent === 'R5') {
    return dest(
      null,
      null,
      '20',
      'symptôme : outil de diagnostic, sans rôle SEO (P55)',
    );
  }
  if (intent === 'R3' || intent === 'R4') {
    return only('R3', '06', 'conseil ou définition : guide R3 de la gamme');
  }
  const vehiclePages = pages.filter((p) => p.type_id !== null);
  const matching = vehiclePages.filter((p) => namedModel(p, words));
  const isGamme = pages.some((p) => p.gamme !== null);
  if (matching.length) {
    const role = isGamme ? 'R2' : 'R8';
    const observed = matching
      .filter((p) => p.role === role)
      .map((page) => ({
        page,
        engine: matchEngine(page, words),
        generation: matchGeneration(page, words),
      }));
    const candidates = observed.filter(
      (c) => c.engine.fuel !== 'contredit' && c.generation !== 'contredit',
    );
    if (observed.length && !candidates.length) {
      const why = [
        observed.some((c) => c.generation === 'contredit') && 'génération',
        observed.some((c) => c.engine.fuel === 'contredit') && 'carburant',
      ].filter(Boolean);
      return dest(
        role,
        null,
        '10',
        'véhicule nommé, mais la requête contredit les pages observées (' +
          why.join(', ') +
          ')',
      );
    }
    const best = Math.max(0, ...candidates.map((c) => c.engine.score));
    const kept = [
      ...new Map(
        candidates
          .filter((c) => c.engine.score === best)
          .map((c) => [c.page.path, c]),
      ).values(),
    ];
    if (kept.length === 1) {
      const [{ page, engine, generation }] = kept;
      const reserves: [boolean, string][] = [
        [
          generation !== 'nommé',
          'génération à confirmer : l’URL dit « ' +
            page.path.split('/').slice(-2)[0].replace(/-\d+$/, '') +
            ' »',
        ],
        [
          engine.fuel !== 'nommé',
          'carburant non vérifié : l’URL ne le dit pas',
        ],
        [
          !engine.complete,
          'motorisation incomplète : variantes sœurs à vérifier par le 10',
        ],
      ];
      const alerts = reserves.filter(([on]) => on).map(([, text]) => text);
      return dest(
        role,
        page.path,
        '07',
        alerts.length
          ? 'véhicule nommé, ' + alerts.join(' ; ')
          : 'véhicule et motorisation nommés',
        alerts,
      );
    }
    return dest(
      role,
      null,
      '10',
      'véhicule nommé, ' +
        kept.length +
        ' variantes possibles : motorisation à départager',
    );
  }
  if (isGamme) {
    return only(
      'R1',
      '07',
      intent === 'R2'
        ? 'prix ou achat sans véhicule : le couple R2 n’est pas résolu, le choix se fait en R1'
        : 'gamme sans véhicule : choix en R1',
    );
  }
  if (byRole('R8').length) return only('R8', '07', 'véhicule');
  if (byRole('R7').length) return only('R7', '07', 'constructeur');
  return dest(null, null, '07', 'aucun rôle de destination établi');
}

// ── Plusieurs URL ─────────────────────────────────────────────────────────────
export interface MultiUrl {
  verdict: 'complementaire' | 'variantes_vehicule' | 'concurrence_probable';
  reason: string;
  alternation: 'observée' | 'non observée' | 'non mesurée';
}
export function diagnoseMultiUrl(
  pages: PageEntity[],
  dominant: { current: string; previous: string | null },
): MultiUrl | null {
  const unique = [...new Map(pages.map((p) => [p.path, p])).values()];
  if (unique.length < 2) return null;
  const alternation =
    dominant.previous === null
      ? 'non mesurée'
      : dominant.previous === dominant.current
        ? 'non observée'
        : 'observée';
  const same = unique.flatMap((a, i) =>
    unique
      .slice(i + 1)
      .filter((b) => a.role === b.role)
      .map((b) => [a, b] as const),
  );
  const rivals = same.filter(
    ([a, b]) =>
      a.type_id === null || b.type_id === null || a.type_id === b.type_id,
  );
  if (rivals.length) {
    return {
      verdict: 'concurrence_probable',
      reason:
        'même rôle et même entité : ' +
        rivals[0].map((p) => p.path).join(' et '),
      alternation,
    };
  }
  if (alternation === 'observée') {
    return {
      verdict: 'concurrence_probable',
      reason: 'la page dominante a changé d’une période à l’autre',
      alternation,
    };
  }
  return same.length
    ? {
        verdict: 'variantes_vehicule',
        reason: 'même rôle, véhicules distincts',
        alternation,
      }
    : { verdict: 'complementaire', reason: 'rôles distincts', alternation };
}

// ── Décisions ─────────────────────────────────────────────────────────────────
export type SignalCode =
  | 'RANG_4_15'
  | 'RANG_16_30'
  | 'CTR_FAIBLE'
  | 'PERTE_CLICS'
  | 'MULTI_URL'
  | 'OFFRE_INSUFFISANTE';
export interface Measure extends Metrics {
  source: string;
  from: string | null;
  to: string | null;
  page: string;
  device: Device | 'non séparés';
  ctr: number | null;
  potential: Potential;
}
/** Un besoin = les formulations de mêmes mots, jugées sur leurs propres mesures. */
export interface Need {
  intention: string;
  queries: string[];
  /** Mesures de chaque formulation, toutes pages et tous appareils, sur le jeu le plus récent où elle figure. */
  formulations: (Metrics & {
    query: string;
    source: string;
    from: string | null;
    to: string | null;
  })[];
  verification: boolean;
  reason: string;
  visible_page: string;
  pages: { path: string; role: string | null; impressions: number | null }[];
  measures: Measure[];
  history: Measure[];
  loss: Loss;
  signals: SignalCode[];
  multi_url: MultiUrl | null;
  potential: Potential;
  alerts: string[];
}
/** Une fiche par gamme, rôle d'intention et page responsable ; sans page établie, une par besoin. */
export interface Decision {
  id: string;
  intent_role: string;
  queries: string[];
  gamme: string | null;
  pg_id: number | null;
  type_id: number | null;
  verification: boolean;
  destination: Destination;
  needs: Need[];
  page_totals: {
    impressions: number | null;
    clicks: number | null;
    named_clicks_pct: number | null;
    named_impressions_pct: number | null;
    loss: Loss;
    /** Même fenêtre un an plus tôt : lecture de la saison, jamais un signal seul. */
    yoy: Loss;
    long: Metrics | null;
    ga4:
      | { channel: string; sessions: number | null; purchases: number | null }[]
      | string;
  };
  signals: SignalCode[];
  multi_url: MultiUrl | null;
  offer: {
    status: 'vendable' | 'non_vendable' | 'inconnue';
    source: string | null;
  };
  serp: string;
  potential: Potential;
  alerts: string[];
  action: { code: string; text: string; owner: string };
  geo: { useful: boolean; reason: string };
  video: { useful: boolean; reason: string; existing: string[] };
  kpi: string;
}
/** Présente dans la fenêtre précédente, absente de la courante : à vérifier, pas un zéro mesuré. */
export interface Disappearance {
  kind: 'requête' | 'page';
  query: string | null;
  gamme: string | null;
  page: string;
  previous_clicks: number;
  previous_impressions: number | null;
  from: string;
  to: string;
  source: string;
  check: string;
}
export interface LensReport {
  scope: LensExport['scope'];
  sources: Merged['datasets'][number]['sources'];
  refused: Merged['refused'];
  duplicates: number;
  conflicts: string[];
  decisions: Decision[];
  /** Fiches au-delà de MAX_DECISIONS, non affichées. */
  omitted: number;
  /** Faux quand aucun export ne porte deux fenêtres complètes : rien n'est alors conclu. */
  disappearances_checked: boolean;
  disappeared: Disappearance[];
  small_disappearances: number;
  verifications: { query: string; status: 'mesurée' | 'absente des mesures' }[];
  small_page_losses: number;
  experiment: { page: string; control: string | null }[];
  grid: {
    status: 'incomplet';
    reason: string;
    components: Record<string, string>;
  };
}

/** Même gamme, même modèle, même nom de motorisation, type_id différent. */
const sisters = (a: PageEntity, b: PageEntity): boolean =>
  a.type_id !== null &&
  b.type_id !== null &&
  a.type_id !== b.type_id &&
  a.path.replace(/-\d+\.html$/, '') === b.path.replace(/-\d+\.html$/, '');
const SIGNAL_ORDER: SignalCode[] = [
  'RANG_4_15',
  'RANG_16_30',
  'CTR_FAIBLE',
  'PERTE_CLICS',
  'MULTI_URL',
  'OFFRE_INSUFFISANTE',
];
const COMMERCIAL = new Set(['R1', 'R2', 'R6', 'R7', 'R8']);
const unique = <T>(list: T[]): T[] => [...new Set(list)];

/** Une recherche d'opérateur (site:, cache:) n'est pas une demande de client. */
const isOperator = (query: string): boolean =>
  /(^|\s)(site|inurl|cache):/i.test(query);
/** Une même demande vue sur plusieurs gammes se lit gamme par gamme. */
const byGamme = (rows: QueryRow[]): [string | null, QueryRow[]][] => {
  const gammes = unique(
    rows.map((r) => pageEntity(r.page).gamme).filter((g) => g !== null),
  );
  return gammes.length > 1
    ? gammes.map((g) => [g, rows.filter((r) => pageEntity(r.page).gamme === g)])
    : [[gammes[0] ?? null, rows]];
};

/** Un export qui donne le détail par appareil remplace la ligne « tous appareils ». */
const preferSplit = (rows: QueryRow[]): QueryRow[] => {
  const split = new Set(
    rows
      .filter((r) => r.device)
      .map((r) => r.window + pathOf(r.page) + '|' + r.query),
  );
  return rows.filter(
    (r) => r.device || !split.has(r.window + pathOf(r.page) + '|' + r.query),
  );
};

function measuresOf(
  set: Dataset,
  rows: QueryRow[],
  page: string,
  curves?: CtrCurve[],
): Measure[] {
  const devices = unique(rows.map((r) => r.device)).sort();
  return devices.map((device) => {
    const m = aggregate(rows.filter((r) => r.device === device));
    const { deficit: _deficit, ...p } = potential(m, device, curves);
    return {
      source: set.sources.map((s) => s.id).join(' + '),
      from: set.windows.current?.from ?? null,
      to: set.windows.current?.to ?? null,
      page,
      device: device ?? 'non séparés',
      ...m,
      ctr: m.ctr === null ? null : round(m.ctr, 5),
      potential: p,
    };
  });
}

function dominantPage(rows: QueryRow[]): string | null {
  const totals = new Map<string, number>();
  for (const r of rows) {
    totals.set(
      pathOf(r.page),
      (totals.get(pathOf(r.page)) ?? 0) + (r.impressions ?? 0),
    );
  }
  return (
    [...totals].sort((a, b) => b[1] - a[1] || (a[0] < b[0] ? -1 : 1))[0]?.[0] ??
    null
  );
}

function pageTotals(set: Dataset, path: string): Decision['page_totals'] {
  const row = (w: WindowName) =>
    set.pageRows.find((r) => r.window === w && pathOf(r.page) === path);
  const cur = row('current');
  const own = preferSplit(
    set.queryRows.filter(
      (r) => r.window === 'current' && pathOf(r.page) === path,
    ),
  );
  const namedTotals = aggregate(own);
  const share = (a: number | null, b: number | null | undefined) =>
    own.length && a !== null && b ? round((a * 100) / b, 1) : null;
  const ga4 = set.ga4Rows
    .filter((r) => r.window === 'current' && pathOf(r.page) === path)
    .map((r) => ({
      channel: channelOf(r.channel),
      sessions: r.sessions,
      purchases: r.purchases,
    }));
  return {
    impressions: cur?.impressions ?? null,
    clicks: cur?.clicks ?? null,
    named_clicks_pct: share(namedTotals.clicks, cur?.clicks),
    named_impressions_pct: share(namedTotals.impressions, cur?.impressions),
    loss: clickLoss(
      { clicks: cur?.clicks ?? null, window: set.windows.current },
      { clicks: row('previous')?.clicks ?? null, window: set.windows.previous },
    ),
    yoy: clickLoss(
      { clicks: cur?.clicks ?? null, window: set.windows.current },
      { clicks: row('yoy')?.clicks ?? null, window: set.windows.yoy },
    ),
    long: (({ impressions, clicks, position }) =>
      impressions === undefined ? null : { impressions, clicks, position })(
      row('long') ?? ({} as PageRow),
    ),
    ga4: ga4.length ? ga4 : 'indisponible',
  };
}

/** Requêtes et pages perdues entre deux fenêtres complètes, sans jamais écrire un zéro mesuré. */
function disappearances(
  datasets: Dataset[],
  only?: string,
): { list: Disappearance[]; small: number; checked: boolean } {
  const list: Disappearance[] = [];
  let small = 0;
  let checked = false;
  datasets.forEach((set, index) => {
    const { current, previous } = set.windows;
    if (!current || !previous || !comparable(current, previous)) return;
    checked = true;
    // Un jeu plus récent, qui commence après la fenêtre de départ, peut montrer un retour.
    const newer = datasets
      .slice(0, index)
      .filter((o) => o.windows.current && o.windows.current.from > previous.to);
    const add = (
      lost: Pick<Disappearance, 'kind' | 'query' | 'gamme' | 'page' | 'check'>,
      rows: Metrics[],
    ) => {
      const { clicks, impressions } = aggregate(rows);
      const same = (d: Disappearance) =>
        d.kind === lost.kind &&
        d.gamme === lost.gamme &&
        (lost.kind === 'page' ? d.page === lost.page : d.query === lost.query);
      if (list.some(same)) return;
      if (clicks === null || clicks < MIN_BASE_CLICKS) {
        small += 1;
        return;
      }
      list.push({
        ...lost,
        previous_clicks: clicks,
        previous_impressions: impressions,
        from: previous.from,
        to: previous.to,
        source: set.sources.map((s) => s.id).join(' + '),
      });
    };
    const seenOn = (o: Dataset, query: string, gamme: string | null) =>
      o.queryRows.some(
        (r) =>
          r.window === 'current' &&
          r.query === query &&
          (gamme === null || pageEntity(r.page).gamme === gamme),
      );

    const rows = preferSplit(set.queryRows).filter((r) => !isOperator(r.query));
    const byQuery = new Map<string, QueryRow[]>();
    for (const r of rows)
      byQuery.set(r.query, [...(byQuery.get(r.query) ?? []), r]);
    const measured = new Set(
      rows
        .filter((r) => r.window === 'current')
        .map((r) => intentKey(r.query) + '|' + pageEntity(r.page).gamme),
    );
    for (const [query, all] of byQuery) {
      for (const [gamme, own] of byGamme(all)) {
        const before = own.filter((r) => r.window === 'previous');
        const page = dominantPage(before);
        if (page === null || own.some((r) => r.window === 'current')) continue;
        if (only && gamme !== only) continue;
        if (newer.some((o) => seenOn(o, query, gamme))) continue;
        add(
          {
            kind: 'requête',
            query,
            gamme,
            page,
            check: measured.has(intentKey(query) + '|' + gamme)
              ? 'une autre formulation du même besoin reste mesurée'
              : 'relire la requête et sa page à la prochaine fenêtre',
          },
          before,
        );
      }
    }

    const visible = (o: Dataset) =>
      new Set(
        [...o.pageRows, ...o.queryRows]
          .filter((r) => r.window === 'current')
          .map((r) => pathOf(r.page)),
      );
    const still = new Set([set, ...newer].flatMap((o) => [...visible(o)]));
    for (const r of set.pageRows.filter((x) => x.window === 'previous')) {
      const { path, gamme } = pageEntity(r.page);
      if (still.has(path) || (only && gamme !== only)) continue;
      add(
        {
          kind: 'page',
          query: null,
          gamme,
          page: path,
          check: 'contrôler que la page répond et reste indexée',
        },
        [r],
      );
    }
  });
  list.sort(
    (a, b) =>
      b.previous_clicks - a.previous_clicks ||
      compare(a.kind, b.kind) ||
      compare(a.query ?? a.page, b.query ?? b.page) ||
      compare(a.gamme ?? '', b.gamme ?? ''),
  );
  return { list, small, checked };
}

function offerFor(
  ctx: LensContext,
  gamme: string | null,
  typeId: number | null,
) {
  const offers = (ctx.offers ?? []).filter((o) => o.gamme === gamme);
  return offers.find((o) => (o.type_id ?? null) === typeId) ?? null;
}

function chooseAction(d: Omit<Decision, 'action' | 'kpi'>): Decision['action'] {
  const act = (code: string, owner: string, text: string) => ({
    code,
    owner,
    text,
  });
  const has = (s: SignalCode) => d.signals.includes(s);
  if (!d.signals.length)
    return act(
      'AUCUNE',
      d.destination.owner,
      'Hors des seuils : ne rien changer, relire à la prochaine fenêtre.',
    );
  if (has('OFFRE_INSUFFISANTE')) {
    return act(
      'DIAGNOSTIC_CATALOGUE',
      '10',
      'Vérifier références, montage et disponibilité avant tout travail sur la page.',
    );
  }
  if (!d.destination.path) {
    return act(
      'DEPARTAGER_DESTINATION',
      d.destination.owner,
      'Établir la page responsable : ' + d.destination.reason + '.',
    );
  }
  if (d.multi_url?.verdict === 'concurrence_probable') {
    return act(
      'DEPARTAGER_PAGES',
      '07',
      'Comparer les rôles et le contenu des pages citées ; ni redirection ni suppression.',
    );
  }
  if (has('PERTE_CLICS')) {
    return act(
      'EXPLIQUER_PERTE',
      '07',
      'Séparer impressions, position et CTR, vérifier la saison et les jours manquants.',
    );
  }
  if (has('CTR_FAIBLE')) {
    return act(
      'EXAMINER_RESULTAT',
      '07',
      'Relever le résultat affiché, daté, et comparer sa promesse à l’intention.',
    );
  }
  if (has('RANG_4_15')) {
    return act(
      'CONTROLER_PAGE',
      d.destination.owner,
      'Contrôler la réponse et l’offre de la page responsable.',
    );
  }
  if (has('RANG_16_30')) {
    return act(
      'ETUDIER_CONCURRENCE',
      '07',
      'Relever la page de résultats avant de juger la concurrence.',
    );
  }
  return act(
    'SURVEILLER',
    '07',
    'Pages complémentaires ou variantes : surveiller sans changer de route.',
  );
}

const KPI: Record<string, string> = {
  AUCUNE: 'même mesure à la prochaine fenêtre complète',
  DIAGNOSTIC_CATALOGUE: 'nombre de références vendables et compatibles',
  DEPARTAGER_DESTINATION: 'page responsable établie, avec sa preuve',
  DEPARTAGER_PAGES:
    'part des impressions de la page responsable sur l’intention',
  EXPLIQUER_PERTE: 'clics de la page, à fenêtre et saison comparables',
  EXAMINER_RESULTAT: 'CTR à position et appareil égaux',
  CONTROLER_PAGE:
    'position et clics de la page, puis ajouts au panier de la page',
  ETUDIER_CONCURRENCE: 'analyse de la page de résultats datée',
  SURVEILLER: 'page dominante par période',
};

interface Draft {
  /** Rang du jeu de mesures : 0 = le plus récent. */
  rank: number;
  set: Dataset;
  role: string;
  gamme: string | null;
  typeId: number | null;
  destination: Destination;
  pgId: number | null | undefined;
  need: Need;
}
const byWeight = (a: Need, b: Need): number =>
  (b.potential.clicks ?? -1) - (a.potential.clicks ?? -1) ||
  (aggregate(b.measures).impressions ?? 0) -
    (aggregate(a.measures).impressions ?? 0);
const sumPotentials = (
  known: Potential[],
  reason: string,
  complete: boolean,
): Potential => ({
  clicks: known.length
    ? round(
        known.reduce((a, p) => a + (p.clicks as number), 0),
        1,
      )
    : null,
  reference: unique(known.map((p) => p.reference)).join(' ; ') || null,
  reason: complete && known.length ? null : reason,
});

export function buildReport(
  sources: LensExport[],
  ctx: LensContext = {},
): LensReport {
  const merged = mergeExports(sources);
  const verify = new Map((ctx.verify ?? []).map((q) => [intentKey(q), q]));
  const seen = new Set<string>();
  const drafts = new Map<string, Draft[]>();
  const reported = new Set<string>();

  // Une intention est jugée sur le jeu le plus récent où elle apparaît ; les autres = historique.
  const groups = new Map<
    string,
    { set: Dataset; rows: QueryRow[]; older: [Dataset, QueryRow[]][] }
  >();
  for (const set of merged.datasets) {
    const byIntent = new Map<string, QueryRow[]>();
    for (const r of preferSplit(set.queryRows)) {
      if (isOperator(r.query)) continue;
      const key = intentKey(r.query);
      if (key) byIntent.set(key, [...(byIntent.get(key) ?? []), r]);
    }
    for (const [key, rows] of byIntent) {
      for (const [gamme, own] of byGamme(rows)) {
        // Présente avant, absente maintenant : lue par disappearances().
        if (!own.some((r) => r.window === 'current')) continue;
        const id = key + '|' + (gamme ?? '');
        const known = groups.get(id);
        if (known) known.older.push([set, own]);
        else groups.set(id, { set, rows: own, older: [] });
      }
    }
  }
  const vehiclePages = unique(
    merged.datasets.flatMap((s) =>
      [...s.pageRows, ...s.queryRows].map((r) => pathOf(r.page)),
    ),
  )
    .map(pageEntity)
    .filter((p) => p.type_id !== null);
  const gammesOf = new Map<string, string[]>();
  for (const id of groups.keys()) {
    const [key, gamme] = id.split('|');
    gammesOf.set(key, [...(gammesOf.get(key) ?? []), gamme]);
  }

  for (const [id, { set, rows, older }] of groups) {
    const [key, gammeId] = id.split('|');
    const current = rows.filter((r) => r.window === 'current');
    const visible = dominantPage(current) as string;
    // Toutes les périodes lues : une variante vue ailleurs suffit à lever le doute.
    const pages = unique(
      [...current, ...older.flatMap(([, list]) => list)].map((r) =>
        pathOf(r.page),
      ),
    ).map(pageEntity);
    const queries = unique(current.map((r) => r.query)).sort();
    const destination = resolveDestination(queries[0], pages);
    const onVisible = current.filter((r) => pathOf(r.page) === visible);
    const measures = measuresOf(set, onVisible, visible, ctx.curves);
    const previousRows = rows.filter((r) => r.window === 'previous');
    const loss = clickLoss(
      { clicks: aggregate(current).clicks, window: set.windows.current },
      {
        clicks: previousRows.length ? aggregate(previousRows).clicks : null,
        window: set.windows.previous,
      },
    );
    const multi = diagnoseMultiUrl(pages, {
      current: visible,
      previous: dominantPage(previousRows),
    });
    const gamme = gammeId || null;
    const typeId = destination.path
      ? pageEntity(destination.path).type_id
      : null;
    const totals = pageTotals(set, destination.path ?? visible);

    // Signaux de la requête ; ceux de la page et de l'offre s'ajoutent sur la fiche.
    const signals: SignalCode[] = [];
    const intentRole = classifyKeywordToRole(queries[0]).role.split('_')[0];
    const inBand = ([low, high]: readonly [number, number], open = false) =>
      measures.some(
        (m) =>
          m.position !== null &&
          (open ? m.position > RANK_NEAR[1] : m.position >= low) &&
          m.position <= high,
      );
    if (COMMERCIAL.has(intentRole) && inBand(RANK_NEAR))
      signals.push('RANG_4_15');
    if (COMMERCIAL.has(intentRole) && inBand(RANK_FAR, true))
      signals.push('RANG_16_30');
    const devices = unique(onVisible.map((r) => r.device));
    if (
      devices.some(
        (dev) =>
          potential(
            aggregate(onVisible.filter((r) => r.device === dev)),
            dev,
            ctx.curves,
          ).deficit,
      )
    ) {
      signals.push('CTR_FAIBLE');
    }
    if (loss.status === 'perte') signals.push('PERTE_CLICS');
    if (multi) signals.push('MULTI_URL');

    const alerts: string[] = [];
    if (destination.path && destination.path !== visible) {
      alerts.push('la page visible n’est pas la page responsable');
    }
    alerts.push(...destination.alerts);
    if (measures.some((m) => (m.impressions ?? 0) < MIN_IMPRESSIONS)) {
      alerts.push('échantillon insuffisant sur au moins un appareil');
    }
    if (measures.some((m) => m.device === 'non séparés'))
      alerts.push('appareils non séparés');
    if (set.scope.country === null)
      alerts.push('pays non séparé dans l’export');
    const others = (gammesOf.get(key) ?? []).filter((g) => g !== gammeId);
    if (others.length)
      alerts.push('même intention visible aussi pour : ' + others.join(', '));
    alerts.push(...loss.notes);

    const known = measures.filter((m) => m.potential.clicks !== null);
    // Une formulation vue seulement sur un jeu plus ancien reste listée, avec sa fenêtre.
    const formulations = new Map<string, Need['formulations'][number]>();
    for (const [from, list] of [[set, current] as const, ...older]) {
      const lines = list.filter((r) => r.window === 'current');
      for (const query of unique(lines.map((r) => r.query))) {
        if (formulations.has(query)) continue;
        const { impressions, clicks, position } = aggregate(
          lines.filter((r) => r.query === query),
        );
        formulations.set(query, {
          query,
          source: from.sources.map((x) => x.id).join(' + '),
          from: from.windows.current?.from ?? null,
          to: from.windows.current?.to ?? null,
          impressions,
          clicks,
          position,
        });
      }
    }
    const need: Need = {
      intention: key,
      queries: [...formulations.keys()].sort(),
      formulations: [...formulations.values()].sort((a, b) =>
        compare(a.query, b.query),
      ),
      verification: verify.has(key),
      reason: destination.reason,
      visible_page: visible,
      pages: pages.map((p) => ({
        path: p.path,
        role: p.role,
        impressions: aggregate(current.filter((r) => pathOf(r.page) === p.path))
          .impressions,
      })),
      measures,
      history: older.flatMap(([s, list]) => {
        const cur = list.filter((r) => r.window === 'current');
        const page = dominantPage(cur) as string;
        return measuresOf(
          s,
          cur.filter((r) => pathOf(r.page) === page),
          page,
          ctx.curves,
        );
      }),
      loss,
      signals,
      multi_url: multi,
      potential: sumPotentials(
        known.map((m) => m.potential),
        known.length < measures.length && known.length
          ? 'un appareil au moins n’est pas chiffré'
          : (measures[0]?.potential.reason ?? 'non mesuré'),
        known.length === measures.length,
      ),
      alerts: unique(alerts),
    };
    if (verify.has(key)) seen.add(key);
    if (ctx.gamme && gamme !== ctx.gamme) continue;
    if (
      signals.length ||
      need.verification ||
      totals.loss.status === 'perte' ||
      offerFor(ctx, gamme, typeId)?.sellable === false
    ) {
      // Sans page établie, deux besoins différents gardent chacun leur fiche.
      const card = JSON.stringify([
        gamme,
        intentRole,
        destination.path,
        destination.path ? null : key,
      ]);
      const draft: Draft = {
        rank: merged.datasets.indexOf(set),
        set,
        role: intentRole,
        gamme,
        typeId,
        destination,
        pgId: pages.find((p) => p.gamme === gamme && p.pg_id !== null)?.pg_id,
        need,
      };
      drafts.set(card, [...(drafts.get(card) ?? []), draft]);
      reported.add(destination.path ?? visible);
      reported.add(visible);
    }
  }

  const decisions = [...drafts].map(([id, list]) => {
    // Le jeu le plus récent mène la fiche, puis le potentiel et les impressions.
    const ordered = [...list].sort(
      (a, b) =>
        a.rank - b.rank ||
        byWeight(a.need, b.need) ||
        compare(a.need.intention, b.need.intention),
    );
    const [lead] = ordered;
    const { set, role, gamme, typeId } = lead;
    const needs = ordered.map((d) => d.need);
    const path = lead.destination.path;
    const totals = pageTotals(set, path ?? lead.need.visible_page);
    const offer = offerFor(ctx, gamme, typeId);
    const found = new Set<SignalCode>(needs.flatMap((n) => n.signals));
    if (totals.loss.status === 'perte') found.add('PERTE_CLICS');
    if (offer?.sellable === false) found.add('OFFRE_INSUFFISANTE');

    const alerts = needs.flatMap((n) => n.alerts);
    if (!offer || offer.sellable === null)
      alerts.push('offre inconnue : aucune recommandation d’achat');
    if (!offer || offer.margin_known !== true) alerts.push('marge inconnue');
    if (typeId !== null && offer?.fitment_proven !== true)
      alerts.push('montage non prouvé');
    const siblings = vehiclePages.filter(
      (p) => path !== null && sisters(p, pageEntity(path)),
    );
    if (siblings.length) {
      alerts.push(
        'motorisation à confirmer, puissance en ch : même nom aussi pour type_id ' +
          siblings
            .map((p) => p.type_id)
            .sort((a, b) => (a as number) - (b as number))
            .join(', '),
      );
    }
    alerts.push(...totals.loss.notes);

    // Les potentiels de deux fenêtres ne s'additionnent pas : seule la plus récente compte.
    const recent = ordered.filter((d) => d.rank === lead.rank);
    const counted = recent
      .map((d) => d.need.potential)
      .filter((p) => p.clicks !== null);
    const elsewhere = ordered.filter(
      (d) => d.rank !== lead.rank && d.need.potential.clicks !== null,
    ).length;
    const reasons = unique(
      recent.map((d) => d.need.potential.reason).filter((r) => r !== null),
    );
    if (elsewhere) {
      reasons.push(
        elsewhere +
          ' besoin(s) chiffré(s) sur une autre fenêtre, non ajouté(s)',
      );
    }

    const video = (ctx.videos ?? [])
      .filter((v) => v.gamme === gamme)
      .map((v) => v.video_id + ' (' + v.mode + ', ' + v.status + ')');
    const asks = needs.some((n) =>
      /^(comment|quand|pourquoi|quel|quelle|quels|quelles|ou)\b/.test(
        fold(n.queries[0]),
      ),
    );
    const teaches = asks || role === 'R3' || role === 'R4' || role === 'R6';
    const analyses = needs.flatMap((n) => {
      const a = (ctx.serp ?? []).find(
        (x) => intentKey(x.query) === n.intention,
      );
      return a ? [a.reference + ', ' + a.date] : [];
    });
    const multi = needs.map((n) => n.multi_url).filter((m) => m !== null);
    const partial = {
      id: 'opp-' + createHash('sha256').update(id).digest('hex').slice(0, 12),
      intent_role: role,
      queries: needs.flatMap((n) => n.queries).sort(),
      gamme,
      pg_id: ordered.find((d) => d.pgId !== undefined)?.pgId ?? null,
      type_id: typeId,
      verification: needs.some((n) => n.verification),
      destination: {
        ...lead.destination,
        reason: unique(needs.map((n) => n.reason)).join(' / '),
        alerts: unique(ordered.flatMap((d) => d.destination.alerts)),
      },
      needs,
      page_totals: totals,
      signals: SIGNAL_ORDER.filter((x) => found.has(x)),
      multi_url:
        multi.find((m) => m.verdict === 'concurrence_probable') ??
        multi[0] ??
        null,
      offer: {
        status:
          offer?.sellable === true
            ? ('vendable' as const)
            : offer?.sellable === false
              ? ('non_vendable' as const)
              : ('inconnue' as const),
        source: offer?.source ?? null,
      },
      serp:
        unique(analyses).join(' ; ') ||
        'aucune analyse datée : concurrence non jugée',
      potential: sumPotentials(counted, reasons.join(' ; '), !reasons.length),
      alerts: unique(alerts),
      geo:
        role === 'R5'
          ? {
              useful: false,
              reason:
                'symptôme : outil de diagnostic, pas de réponse éditoriale',
            }
          : teaches
            ? {
                useful: true,
                reason:
                  'question d’explication ou de choix : réponse courte sourcée',
              }
            : {
                useful: false,
                reason:
                  'intention d’achat ou de navigation : la réponse utile est l’offre',
              },
      video: video.length
        ? {
            useful: teaches,
            reason:
              (teaches ? '' : 'aucun geste à montrer pour cette requête ; ') +
              'vidéo existante : la mettre à jour, ne pas en créer une autre',
            existing: video,
          }
        : {
            useful: teaches,
            reason: teaches
              ? 'geste ou choix à montrer, aucune vidéo de la gamme trouvée'
              : 'aucun geste à montrer',
            existing: [],
          },
    };
    const action = chooseAction(partial);
    return { ...partial, action, kpi: KPI[action.code] };
  });

  decisions.sort(
    (a, b) =>
      (b.potential.clicks ?? -1) - (a.potential.clicks ?? -1) ||
      byWeight(a.needs[0], b.needs[0]) ||
      compare(a.id, b.id),
  );
  const kept = decisions.filter((d, i) => i < MAX_DECISIONS || d.verification);

  // Pages en perte sans intention nommée : jamais attribuées à une requête.
  let small = 0;
  const lost: LensReport['experiment'] = [];
  for (const set of merged.datasets) {
    for (const r of set.pageRows.filter((x) => x.window === 'current')) {
      const path = pathOf(r.page);
      if (ctx.gamme && pageEntity(path).gamme !== ctx.gamme) continue;
      if (reported.has(path) || pageTotals(set, path).loss.status !== 'perte')
        continue;
      if (
        pageTotals(set, path).loss.notes.some((n) =>
          n.startsWith('petite base'),
        )
      )
        small += 1;
      else lost.push({ page: path, control: null });
    }
  }

  const candidates = unique([
    ...kept
      .filter((d) => d.signals.length && d.destination.path)
      .map((d) => d.destination.path as string),
    ...lost.map((l) => l.page),
  ]);
  const used = new Set<string>([...reported, ...lost.map((l) => l.page)]);
  const experiment = candidates.slice(0, MAX_EXPERIMENT_PAGES).map((page) => {
    const e = pageEntity(page);
    for (const set of merged.datasets) {
      const rows = set.pageRows.filter((r) => r.window === 'current');
      const base = rows.find((r) => pathOf(r.page) === page)?.impressions;
      if (base === undefined || base === null) continue;
      const twin = rows
        .filter((r) => {
          const o = pageEntity(r.page);
          return (
            !used.has(o.path) &&
            o.role === e.role &&
            o.gamme === e.gamme &&
            r.impressions !== null &&
            r.impressions >= base / 2 &&
            r.impressions <= base * 2
          );
        })
        .sort(
          (a, b) =>
            Math.abs((a.impressions as number) - base) -
              Math.abs((b.impressions as number) - base) ||
            (a.page < b.page ? -1 : 1),
        )[0];
      if (twin) {
        used.add(pathOf(twin.page));
        return { page, control: pathOf(twin.page) };
      }
    }
    return { page, control: null };
  });

  const lostRows = disappearances(merged.datasets, ctx.gamme);

  return {
    scope: merged.datasets[0]?.scope ?? {
      country: null,
      search_type: null,
      timezone: null,
    },
    sources: merged.datasets.flatMap((s) => s.sources),
    refused: merged.refused,
    duplicates: merged.duplicates,
    conflicts: merged.conflicts,
    decisions: kept,
    omitted: decisions.length - kept.length,
    disappearances_checked: lostRows.checked,
    disappeared: lostRows.list,
    small_disappearances: lostRows.small,
    verifications: [...verify].map(([k, query]) => ({
      query,
      status: seen.has(k)
        ? ('mesurée' as const)
        : ('absente des mesures' as const),
    })),
    small_page_losses: small,
    experiment,
    grid: {
      status: 'incomplet',
      reason:
        'aucun barème documenté et strategy.gamme-score (03) non opérationnel : pas de note, pas de renormalisation. L’ordre affiché suit le potentiel mesuré puis les impressions ; ce n’est pas un score.',
      components: {
        'intention (25)': 'lue par classifyKeywordToRole, barème absent',
        'potentiel de clics (20)':
          'chiffré seulement avec une courbe et un effectif défendables, barème absent',
        'vendabilité (20)': (ctx.offers ?? []).length
          ? 'fournie, barème absent'
          : 'indisponible',
        'marge (15)': (ctx.offers ?? []).some((o) => o.margin_known)
          ? 'fournie, barème absent'
          : 'indisponible',
        'faiblesse concurrentielle (10)': (ctx.serp ?? []).length
          ? 'analyse datée fournie, barème absent'
          : 'indisponible',
        'facilité (10)': 'aucune mesure existante',
      },
    },
  };
}

// ── Rendu ─────────────────────────────────────────────────────────────────────
const cell = (v: unknown): string =>
  v === null || v === undefined || v === ''
    ? 'indisponible'
    : String(v).replace(/\|/g, '\\|');
const pct = (v: number | null) =>
  v === null ? 'indisponible' : round(v * 100, 2) + ' %';
const volume = (
  m: { impressions: number | null; clicks: number | null } | null,
) =>
  !m || (m.impressions === null && m.clicks === null)
    ? 'indisponible'
    : cell(m.impressions) + ' impressions, ' + cell(m.clicks) + ' clics';
const lossText = (l: Loss) =>
  l.status.replace('_', ' ') +
  (l.change_pct === null ? '' : ' (' + l.change_pct + ' %)');

function renderNeed(n: Need): string[] {
  const line = (label: string, m: Measure) =>
    '| — ' +
    label +
    ' ' +
    m.device +
    ' | ' +
    m.from +
    ' au ' +
    m.to +
    ' : ' +
    cell(m.impressions) +
    ' impressions, ' +
    cell(m.clicks) +
    ' clics, CTR ' +
    pct(m.ctr) +
    ', position ' +
    cell(m.position) +
    ' — ' +
    cell(m.source) +
    ' |';
  return [
    '| **Requête** | ' +
      n.queries.map((q) => '« ' + cell(q) + ' »').join(' ; ') +
      (n.verification ? ' (cas de vérification)' : '') +
      ' |',
    '| — signaux | ' +
      (n.signals.join(', ') || 'aucun') +
      ' ; évolution : ' +
      lossText(n.loss) +
      (n.potential.clicks === null
        ? ''
        : ' ; potentiel ' + n.potential.clicks + ' clics') +
      ' |',
    '| — rattachement | ' + cell(n.reason) + ' |',
    ...(n.formulations.length > 1
      ? [
          '| — formulations | ' +
            n.formulations
              .map(
                (f) =>
                  '« ' +
                  cell(f.query) +
                  ' » : ' +
                  volume(f) +
                  ' du ' +
                  f.from +
                  ' au ' +
                  f.to,
              )
              .join(' ; ') +
            ' |',
        ]
      : []),
    ...n.measures.map((m) => line('mesure', m)),
    ...n.history.map((m) => line('historique', m)),
    '| — pages observées | ' +
      n.pages
        .map((p) => p.path + ' (' + (p.role ?? 'sans rôle') + ')')
        .join(' ; ') +
      ' |',
  ];
}

export function renderReport(r: LensReport): string {
  const out = [
    '# Opportunités Search Console',
    '',
    'Sources : ' +
      (r.sources
        .map(
          (s) => s.id + ' (' + s.kind + ', extrait le ' + s.extracted_at + ')',
        )
        .join(' ; ') || 'aucune'),
    'Marché : ' +
      cell(r.scope.country) +
      ' · recherche : ' +
      cell(r.scope.search_type) +
      ' · fuseau : ' +
      cell(r.scope.timezone),
    'Lignes en double écartées : ' +
      r.duplicates +
      ' · valeurs contradictoires : ' +
      r.conflicts.length,
    ...r.refused.map((x) => 'Source refusée : ' + x.id + ' — ' + x.reason),
    ...r.verifications.map(
      (v) => 'Cas de vérification « ' + v.query + ' » : ' + v.status,
    ),
    'Priorité : grille ' + r.grid.status + '. ' + r.grid.reason,
    'Aucun gain n’est acquis : un potentiel est un écart de clics, jamais une vente.',
    '',
  ];
  if (r.omitted)
    out.push('Fiches au-delà de ' + MAX_DECISIONS + ' : ' + r.omitted, '');
  for (const d of r.decisions) {
    out.push(
      '## ' +
        d.id +
        ' — ' +
        d.needs[0].queries[0] +
        (d.needs.length > 1
          ? ' et ' + (d.needs.length - 1) + ' autre(s)'
          : '') +
        (d.verification ? ' (cas de vérification)' : ''),
      '',
      '| Élément | Valeur |',
      '|---|---|',
      '| Rôle d’intention | ' + d.intent_role + ' |',
      '| Entité | gamme ' +
        cell(d.gamme) +
        ', pg_id ' +
        cell(d.pg_id) +
        ', type_id ' +
        cell(d.type_id) +
        ' |',
      ...d.needs.flatMap(renderNeed),
      '| Totaux de la page | ' +
        volume(d.page_totals) +
        ' ; évolution : ' +
        lossText(d.page_totals.loss) +
        ' ; part des requêtes nommées : ' +
        ([
          [d.page_totals.named_impressions_pct, ' % des impressions'],
          [d.page_totals.named_clicks_pct, ' % des clics'],
        ]
          .filter(([v]) => v !== null)
          .map((p) => p.join('') + ', le reste non attribué')
          .join(' ; ') || 'indisponible') +
        ' |',
      '| Un an plus tôt et 90 jours | ' +
        lossText(d.page_totals.yoy) +
        ' ; 90 jours : ' +
        volume(d.page_totals.long) +
        ' |',
      '| GA4 de la page | ' +
        (typeof d.page_totals.ga4 === 'string'
          ? d.page_totals.ga4
          : d.page_totals.ga4
              .map((g) => g.channel + ' : ' + cell(g.sessions) + ' sessions')
              .join(' ; ')) +
        ' |',
      '| Page responsable | ' +
        (d.destination.path ?? 'non établie') +
        ' (' +
        cell(d.destination.role) +
        ') — ' +
        cell(d.destination.reason) +
        ' |',
      '| Signaux | ' +
        (d.signals.join(', ') || 'aucun') +
        (d.multi_url
          ? ' ; ' +
            d.multi_url.verdict +
            ' : ' +
            d.multi_url.reason +
            ', alternance ' +
            d.multi_url.alternation
          : '') +
        ' |',
      '| Potentiel indicatif | ' +
        (d.potential.clicks === null
          ? 'non chiffré : ' + d.potential.reason
          : d.potential.clicks +
            ' clics sur la fenêtre — ' +
            d.potential.reference) +
        ' |',
      '| Offre | ' + d.offer.status + ' — ' + cell(d.offer.source) + ' |',
      '| Concurrence | ' + d.serp + ' |',
      '| Limites | ' + (d.alerts.join(' ; ') || 'aucune') + ' |',
      '| Action | ' + d.action.code + ' : ' + d.action.text + ' |',
      '| Réponse IA (GEO) | ' +
        (d.geo.useful ? 'utile' : 'sans intérêt') +
        ' — ' +
        d.geo.reason +
        ' |',
      '| Vidéo | ' +
        (d.video.useful ? 'utile' : 'sans intérêt') +
        ' — ' +
        d.video.reason +
        (d.video.existing.length ? ' : ' + d.video.existing.join(' ; ') : '') +
        ' |',
      '| Responsable et contrôle | département ' +
        d.action.owner +
        ' ; ' +
        d.kpi +
        ' |',
      '',
    );
  }
  out.push(
    '## Disparues des mesures',
    '',
    ...(r.disappearances_checked
      ? [
          'Présentes dans la fenêtre précédente, absentes de la courante, deux fenêtres complètes. À vérifier : Google masque les requêtes rares, une absence n’est pas un zéro mesuré. Les clics d’une page et de ses requêtes se recouvrent, ils ne s’additionnent pas.',
          '',
          ...r.disappeared.map(
            (x) =>
              '- ' +
              (x.kind === 'page'
                ? 'page ' + x.page
                : 'requête « ' + x.query + ' » (' + x.page + ')') +
              ' : ' +
              x.previous_clicks +
              ' clics du ' +
              x.from +
              ' au ' +
              x.to +
              ', aucune mesure ensuite — ' +
              x.check +
              ' ; source ' +
              x.source,
          ),
          'Sous ' +
            MIN_BASE_CLICKS +
            ' clics au départ, non détaillées : ' +
            r.small_disappearances,
        ]
      : ['Non évaluées : aucun export ne porte deux fenêtres complètes.']),
    '',
    'Pages en perte sur petite base, non détaillées : ' + r.small_page_losses,
    '',
    '## Pages candidates à une future expérimentation (aucune modification)',
    '',
    ...(r.experiment.length
      ? r.experiment.map(
          (e) =>
            '- ' +
            e.page +
            ' — témoin : ' +
            (e.control ?? 'aucun témoin comparable'),
        )
      : ['- aucune']),
    '',
  );
  return out.join('\n');
}
