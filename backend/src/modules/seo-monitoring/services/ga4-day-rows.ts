/**
 * Lignes GA4 d'un jour — normalisation des dimensions absentes, puis
 * résolution des collisions sur la clé stockée `(date, page, channel)`.
 *
 * GA4 remplace `(not set)` par une chaîne vide début 2027 (annonce Google du
 * 11 déc. 2026). Les deux formes se stockent sous la même valeur
 * (`GA4_DIMENSION_ABSENT`, règle du contrat `@repo/seo-types`), donc deux
 * cellules distinctes de la réponse peuvent viser la même clé. Sans
 * résolution, l'upsert du lot échouerait (Postgres 21000 : une même ligne
 * ne peut pas être touchée deux fois par `ON CONFLICT DO UPDATE`).
 *
 * Trois cas, du plus sûr au moins sûr :
 *  1. même cellule lue deux fois (segments qui se recoupent, page de
 *     résultats relue) : une seule est gardée, la dernière reçue ;
 *  2. même page, canal absent sous ses deux formes : le canal est une
 *     dimension de session, une session n'a qu'une valeur de canal, les deux
 *     cellules comptent donc des sessions disjointes. Sessions et événements
 *     clés s'additionnent ; taux de rebond et durée moyenne sont pondérés par
 *     les sessions (jamais additionnés ni moyennés à parts égales) ;
 *  3. page absente sous ses deux formes : `pagePath` est une dimension
 *     d'événement, une même session peut figurer dans les deux cellules.
 *     Leur indépendance n'est pas prouvée : la clé n'est pas écrite, un
 *     avertissement est émis, la ligne déjà en base reste intacte.
 */
import { normalizeGa4Channel, normalizeGa4PagePath } from '@repo/seo-types';

/** Cellule brute d'une réponse `runReport` (pagePath × canal). */
export type Ga4ReportCell = {
  rawPage: string | null | undefined;
  rawChannel: string | null | undefined;
  sessions: number;
  /** Nombre d'événements clés GA4 (colonne `conversions`). */
  conversions: number;
  bounceRate: number | null;
  avgSessionDuration: number | null;
};

/** Ligne écrite dans `__seo_ga4_daily` (hors `fetched_at`). */
export type Ga4DailyRowWrite = {
  date: string;
  page: string;
  channel: string;
  sessions: number;
  conversions: number;
  bounce_rate: number | null;
  avg_session_duration: number | null;
};

export type Ga4DayRows = { rows: Ga4DailyRowWrite[]; warnings: string[] };

/**
 * Moyenne pondérée par les sessions. `null` si une cellule porteuse de
 * sessions n'a pas la métrique : le taux d'ensemble est alors indéterminé.
 */
function sessionWeighted(
  cells: Ga4ReportCell[],
  pick: (c: Ga4ReportCell) => number | null,
): number | null {
  let weight = 0;
  let acc = 0;
  for (const c of cells) {
    if (!(c.sessions > 0)) continue;
    const v = pick(c);
    if (v == null) return null;
    weight += c.sessions;
    acc += v * c.sessions;
  }
  return weight > 0 ? acc / weight : null;
}

export function reconcileGa4DayRows(
  date: string,
  cells: Ga4ReportCell[],
): Ga4DayRows {
  // 1. Même cellule brute lue plusieurs fois → la dernière reçue.
  const byRaw = new Map<string, Ga4ReportCell>();
  let duplicates = 0;
  for (const c of cells) {
    const rawKey = JSON.stringify([c.rawPage ?? '', c.rawChannel ?? '']);
    if (byRaw.has(rawKey)) duplicates += 1;
    byRaw.set(rawKey, c);
  }

  // 2. Regroupement sur la clé stockée, dans l'ordre de première apparition.
  const byKey = new Map<string, Ga4ReportCell[]>();
  for (const c of byRaw.values()) {
    const key = JSON.stringify([
      normalizeGa4PagePath(c.rawPage),
      normalizeGa4Channel(c.rawChannel),
    ]);
    const group = byKey.get(key);
    if (group) group.push(c);
    else byKey.set(key, [c]);
  }

  const rows: Ga4DailyRowWrite[] = [];
  let merged = 0;
  let pageCollisions = 0;
  for (const group of byKey.values()) {
    const first = group[0];
    const page = normalizeGa4PagePath(first.rawPage);
    const channel = normalizeGa4Channel(first.rawChannel);
    if (group.length === 1) {
      rows.push({
        date,
        page,
        channel,
        sessions: first.sessions,
        conversions: first.conversions,
        bounce_rate: first.bounceRate,
        avg_session_duration: first.avgSessionDuration,
      });
      continue;
    }
    const samePage = group.every(
      (c) => (c.rawPage ?? '') === (first.rawPage ?? ''),
    );
    if (!samePage) {
      // Indépendance non prouvée : rien n'est écrit pour cette clé.
      pageCollisions += 1;
      continue;
    }
    merged += 1;
    const bounce = sessionWeighted(group, (c) => c.bounceRate);
    rows.push({
      date,
      page,
      channel,
      sessions: group.reduce((s, c) => s + c.sessions, 0),
      conversions: group.reduce((s, c) => s + c.conversions, 0),
      bounce_rate: bounce == null ? null : Math.min(1, Math.max(0, bounce)),
      avg_session_duration: sessionWeighted(group, (c) => c.avgSessionDuration),
    });
  }

  const warnings: string[] = [];
  if (duplicates > 0)
    warnings.push(`ga4_duplicate_cells:${date}:${duplicates}`);
  if (merged > 0) warnings.push(`ga4_absent_channel_merged:${date}:${merged}`);
  if (pageCollisions > 0) {
    warnings.push(`ga4_absent_page_collision:${date}:${pageCollisions}`);
  }
  return { rows, warnings };
}
