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
 * Règle : rien n'est additionné, aucune cellule ne l'emporte sur une autre.
 * Quand plusieurs cellules visent la même clé :
 *  - mesures toutes identiques → une seule ligne gardée, et la date est
 *    partielle : `ga4_duplicate_cells` (même page, même canal, à la lettre :
 *    segments qui se recoupent, page de résultats relue) ou
 *    `ga4_channel_variant_duplicates` (canal sous deux formes, absence ou
 *    casse). Rien ne prouve que les cellules sont la même : deux cellules
 *    distinctes (canal sous deux formes, ligne `(other)` de deux rapports
 *    segmentés) peuvent porter par hasard les mêmes mesures, la ligne gardée
 *    sous-compte alors la clé ;
 *  - même page et mesures différentes → collision, clé non écrite :
 *    `ga4_duplicate_cell_collision` (même cellule relue) ou
 *    `ga4_channel_variant_collision` (canal sous deux formes) ;
 *  - page absente sous plusieurs formes → collision, clé non écrite même à
 *    mesures égales : `ga4_absent_page_collision`. `pagePath` est une
 *    dimension d'événement, une session peut figurer dans les deux cellules.
 *
 * Page atypique : une page qui n'est ni un chemin `/…` ni un marqueur
 * (`isGa4StoredPage`, règle de `GA4DailyRowSchema`) n'est pas écrite :
 * `ga4_atypical_page`. Elle n'est pas rangée en « absente » : GA4 a envoyé
 * une valeur, et ses mesures entreraient en collision avec la vraie ligne
 * absente. La valeur reçue n'est pas recopiée au journal, seul le nombre de
 * clés l'est. Tant que GA4 renvoie cette valeur, la date reste partielle.
 *
 * Une clé non écrite laisse intacte la ligne déjà en base. Clés non écrites
 * et clés gardées une fois pour plusieurs cellules rendent la date partielle
 * (`partialKeys` > 0, avertissement `ga4_partial`).
 */
import {
  isGa4StoredPage,
  normalizeGa4Channel,
  normalizeGa4PagePath,
} from '@repo/seo-types';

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
type Ga4DailyRowWrite = {
  date: string;
  page: string;
  channel: string;
  sessions: number;
  conversions: number;
  bounce_rate: number | null;
  avg_session_duration: number | null;
};

type Ga4DayRows = {
  rows: Ga4DailyRowWrite[];
  warnings: string[];
  /**
   * Clés non écrites (collision, page atypique) ou gardées une fois pour
   * plusieurs cellules (sous-comptage possible) ; > 0 : la date est partielle.
   */
  partialKeys: number;
};

function sameMeasures(a: Ga4ReportCell, b: Ga4ReportCell): boolean {
  return (
    Object.is(a.sessions, b.sessions) &&
    Object.is(a.conversions, b.conversions) &&
    Object.is(a.bounceRate, b.bounceRate) &&
    Object.is(a.avgSessionDuration, b.avgSessionDuration)
  );
}

export function reconcileGa4DayRows(
  date: string,
  cells: Ga4ReportCell[],
): Ga4DayRows {
  // Regroupement sur la clé stockée, dans l'ordre de première apparition.
  const byKey = new Map<string, Ga4ReportCell[]>();
  for (const c of cells) {
    const key = JSON.stringify([
      normalizeGa4PagePath(c.rawPage),
      normalizeGa4Channel(c.rawChannel),
    ]);
    const group = byKey.get(key);
    if (group) group.push(c);
    else byKey.set(key, [c]);
  }

  const rows: Ga4DailyRowWrite[] = [];
  let duplicates = 0;
  let variantDuplicates = 0;
  let keptOnce = 0;
  let duplicateCollisions = 0;
  let variantCollisions = 0;
  let pageCollisions = 0;
  let atypicalPages = 0;
  for (const group of byKey.values()) {
    const first = group[0];
    if (!isGa4StoredPage(normalizeGa4PagePath(first.rawPage))) {
      atypicalPages += 1;
      continue;
    }
    const pageForms = new Set(group.map((c) => c.rawPage ?? '')).size;
    const channelForms = new Set(group.map((c) => c.rawChannel ?? '')).size;
    if (pageForms > 1) {
      pageCollisions += 1;
      continue;
    }
    if (!group.every((c) => sameMeasures(c, first))) {
      if (channelForms > 1) variantCollisions += 1;
      else duplicateCollisions += 1;
      continue;
    }
    variantDuplicates += channelForms - 1;
    if (group.length > 1) keptOnce += 1;
    duplicates += group.length - channelForms;
    rows.push({
      date,
      page: normalizeGa4PagePath(first.rawPage),
      channel: normalizeGa4Channel(first.rawChannel),
      sessions: first.sessions,
      conversions: first.conversions,
      bounce_rate: first.bounceRate,
      avg_session_duration: first.avgSessionDuration,
    });
  }

  const partialKeys =
    duplicateCollisions +
    variantCollisions +
    pageCollisions +
    atypicalPages +
    keptOnce;
  const counts: Array<[name: string, count: number]> = [
    ['ga4_duplicate_cells', duplicates],
    ['ga4_channel_variant_duplicates', variantDuplicates],
    ['ga4_duplicate_cell_collision', duplicateCollisions],
    ['ga4_channel_variant_collision', variantCollisions],
    ['ga4_absent_page_collision', pageCollisions],
    ['ga4_atypical_page', atypicalPages],
    ['ga4_partial', partialKeys],
  ];
  const warnings = counts
    .filter(([, count]) => count > 0)
    .map(([name, count]) => `${name}:${date}:${count}`);
  return { rows, warnings, partialKeys };
}
