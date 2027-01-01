/**
 * serp-releve.ts — contrôle d'un relevé manuel de Google France, HORS LIGNE.
 *
 * Lit un CSV rempli à la main (serp-releve.md). N'interroge pas Google, n'ouvre aucun lien, ne
 * déduit aucun rang. Le JSON rendu se passe tel quel à opportunity-lens.ts --contexte.
 *
 *   npx tsx scripts/analytics/serp-releve.ts --releve <releve.csv> > contexte.json
 */
import { Refusal, parseArgs, readCsv, runCli } from './local-files';
import type { SearchObservation } from './opportunity-lens.logic';

const DEPTH = 10;
const OWN_HOST = /(^|\.)automecanik\.com$/i;
const BLOCKS = [
  'organique',
  'annonce',
  'video',
  'question',
  'associee',
  'ia',
] as const;
const COLUMNS = [
  'date',
  'requete',
  'marche',
  'pays_sortie',
  'appareil',
  'acces',
  'bloc',
  'rang',
  'url',
];
type Row = Record<string, string>;

export interface Serp {
  requete: string;
  date: string;
  marche: string;
  appareil: string;
  /** Vrai seulement si le pays de sortie a été vérifié (collecte.md). */
  qualifie_france: boolean;
  statut: 'complet' | 'partiel' | 'indisponible';
  lecture: string;
  resultats: {
    rang: number;
    url: string;
    domaine: string;
    type_page: string | null;
    intention: string | null;
    lacune: string | null;
  }[];
  rangs_non_vus: number[];
  position_site: number | null;
  site: string;
  autres_blocs: Record<string, number>;
  questions: string[];
  videos: string[];
  rejets: string[];
  doublons: number;
}

const isDay = (value: string): boolean => {
  const t = Date.parse(value + 'T00:00:00Z');
  return (
    /^\d{4}-\d{2}-\d{2}$/.test(value) &&
    !Number.isNaN(t) &&
    new Date(t).toISOString().slice(0, 10) === value
  );
};
const hostOf = (raw: string): string | null => {
  try {
    const url = new URL(raw);
    return /^https?:$/.test(url.protocol)
      ? url.hostname.replace(/^www\./, '')
      : null;
  } catch {
    return null;
  }
};

export function readSerp(rows: Row[]): Serp[] {
  const missing = COLUMNS.filter((c) => rows.length && !(c in rows[0]));
  if (!rows.length || missing.length)
    throw new Refusal(
      rows.length
        ? 'colonnes absentes du relevé : ' + missing.join(', ')
        : 'relevé vide : rien n’a été observé',
    );
  const groups = new Map<string, Row[]>();
  for (const r of rows) {
    if (!isDay(r.date) || !r.requete || !r.marche || !r.appareil)
      throw new Refusal(
        'chaque ligne porte une date AAAA-MM-JJ, une requête, un marché et un appareil',
      );
    const key = JSON.stringify([r.requete, r.marche, r.appareil, r.date]);
    groups.set(key, [...(groups.get(key) ?? []), r]);
  }
  return [...groups.entries()]
    .sort(([a], [b]) => (a < b ? -1 : 1))
    .map(([, list]) => readOne(list));
}

function readOne(list: Row[]): Serp {
  const [first] = list;
  const rejets: string[] = [];
  const blocks: Record<string, number> = {};
  const questions: string[] = [];
  const videos: string[] = [];
  const byRank = new Map<number, Row[]>();
  const blocked = list.filter((r) => r.acces !== 'oui');
  for (const r of list.filter((x) => x.acces === 'oui')) {
    if (!(BLOCKS as readonly string[]).includes(r.bloc)) {
      rejets.push('bloc inconnu : ' + (r.bloc || 'vide'));
      continue;
    }
    if (r.bloc !== 'organique') {
      blocks[r.bloc] = (blocks[r.bloc] ?? 0) + 1;
      if (r.bloc === 'question' && r.texte) questions.push(r.texte);
      if (r.bloc === 'video' && r.url) videos.push(r.url);
      continue;
    }
    const rank = /^\d+$/.test(r.rang) ? Number(r.rang) : 0;
    if (rank < 1 || rank > DEPTH || !hostOf(r.url)) {
      rejets.push('résultat sans rang 1 à 10 ou sans adresse : ' + r.url);
      continue;
    }
    byRank.set(rank, [...(byRank.get(rank) ?? []), r]);
  }
  let doublons = 0;
  const resultats: Serp['resultats'] = [];
  for (const [rang, same] of [...byRank].sort(([a], [b]) => a - b)) {
    if (new Set(same.map((r) => r.url)).size > 1) {
      rejets.push('rang ' + rang + ' : adresses contradictoires, exclu');
      continue;
    }
    doublons += same.length - 1;
    const [r] = same;
    resultats.push({
      rang,
      url: r.url,
      domaine: hostOf(r.url) as string,
      type_page: r.type_page || null,
      intention: r.intention || null,
      lacune: r.lacune || null,
    });
  }
  const seen = new Set(resultats.map((r) => r.rang));
  const unseen = Array.from({ length: DEPTH }, (_, i) => i + 1).filter(
    (n) => !seen.has(n),
  );
  const statut = !resultats.length
    ? 'indisponible'
    : unseen.length
      ? 'partiel'
      : 'complet';
  const own = resultats.find((r) => OWN_HOST.test(r.domaine));
  return {
    requete: first.requete,
    date: first.date,
    marche: first.marche,
    appareil: first.appareil,
    qualifie_france:
      first.marche === 'FR' && list.every((r) => r.pays_sortie === 'FR'),
    statut,
    lecture:
      statut === 'indisponible'
        ? 'indisponible' +
          (blocked.length
            ? ' : ' + (blocked[0].motif || 'motif non noté')
            : ' : aucun résultat organique relevé')
        : resultats.length +
          (resultats.length > 1 ? ' résultats observés' : ' résultat observé') +
          ' sur ' +
          DEPTH,
    resultats,
    rangs_non_vus: unseen,
    position_site: own?.rang ?? null,
    site: own
      ? 'vu au rang ' + own.rang
      : resultats.length
        ? 'non vu dans les ' +
          resultats.length +
          ' résultats relevés ; son rang reste inconnu'
        : 'inconnu',
    autres_blocs: blocks,
    questions: [...new Set(questions)],
    videos: [...new Set(videos)],
    rejets,
    doublons,
  };
}

const DEVICES: Record<string, SearchObservation['device']> = {
  mobile: 'mobile',
  ordinateur: 'desktop',
  desktop: 'desktop',
  tablette: 'tablet',
  tablet: 'tablet',
};

/** Pour la lentille : le relevé le plus récent par requête et appareil, jamais un relevé vide. */
export function serpContext(serps: Serp[]): SearchObservation[] {
  const latest = new Map<string, Serp>();
  for (const s of serps) {
    if (s.statut === 'indisponible') continue;
    const key = JSON.stringify([s.requete, s.appareil]);
    const known = latest.get(key);
    if (!known || known.date < s.date) latest.set(key, s);
  }
  return [...latest.values()].map((s) => ({
    query: s.requete,
    date: s.date,
    reference:
      'relevé Google ' +
      s.marche +
      (s.qualifie_france ? '' : ' (pays de sortie non vérifié)') +
      ', ' +
      s.appareil +
      ', ' +
      s.lecture,
    // Sans pays de sortie vérifié, le relevé ne vaut pas pour la France.
    ...(s.qualifie_france ? { market: 'FR' } : {}),
    device: DEVICES[s.appareil.toLowerCase()],
    results: s.resultats.map((r) => ({
      rank: r.rang,
      url: r.url,
      kind: 'organic' as const,
      pageType: r.type_page ?? '',
      intent: r.intention ?? '',
      ...(r.lacune ? { gap: r.lacune } : {}),
    })),
  }));
}

export function main(argv: string[]): string {
  const [file] = parseArgs(argv, ['releve']).get('releve') ?? [];
  if (!file) throw new Refusal('--releve est requis');
  const releves = readSerp(readCsv(file));
  return JSON.stringify({ serp: serpContext(releves), releves }, null, 2);
}

if (require.main === module) runCli(main);
