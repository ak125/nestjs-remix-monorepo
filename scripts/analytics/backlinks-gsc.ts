/**
 * backlinks-gsc.ts — lecture des exports gratuits du rapport « Liens » de la Search Console,
 * HORS LIGNE. Reconnaît le type de fichier, garde un historique par date, n'écrit dans aucune base.
 * Mode d'emploi et limites : backlinks-gsc.md.
 *
 *   npx tsx scripts/analytics/backlinks-gsc.ts --export <liens.csv> --date AAAA-MM-JJ
 *     --propriete <domaine> --historique <historique.json> [--domaine-propre <domaine>]
 *     [--page-cible <url>]
 *
 * Codes : 0 instantané ajouté ou déjà présent · 2 appel refusé, historique intact.
 */
import { createHash } from 'node:crypto';
import * as fs from 'node:fs';
import * as path from 'node:path';

import type { LinkEvidence } from './opportunity-lens.logic';
import {
  REPO,
  Refusal,
  decodeText,
  localPath,
  parseArgs,
  parseCsv,
  runCli,
} from './local-files';

export type ReportType =
  | 'domaines'
  | 'pages_cibles'
  | 'ancres'
  | 'exemples'
  | 'exemples_avec_cible';

type Field =
  | 'site'
  | 'page_source'
  | 'page_cible'
  | 'cible_differente'
  | 'texte'
  | 'liens'
  | 'pages_source'
  | 'pages_cible'
  | 'sites'
  | 'vu_le';

/** En-têtes admis, sans accents ni casse. Un en-tête inconnu fait refuser le fichier. */
const HEADERS: Record<string, Field> = {
  site: 'site',
  domain: 'site',
  domaine: 'site',
  'linking site': 'site',
  'linking page': 'page_source',
  'linking pages': 'pages_source',
  "page d'origine": 'page_source',
  "pages d'origine": 'pages_source',
  'page de renvoi': 'page_source',
  'pages de renvoi': 'pages_source',
  'target page': 'page_cible',
  'target pages': 'pages_cible',
  'page cible': 'page_cible',
  'pages cibles': 'pages_cible',
  'target url (if different)': 'cible_differente',
  'url cible (si differente)': 'cible_differente',
  'link text': 'texte',
  'texte du lien': 'texte',
  'incoming links': 'liens',
  'liens entrants': 'liens',
  'linking sites': 'sites',
  "sites d'origine": 'sites',
  'sites de renvoi': 'sites',
  'last crawled': 'vu_le',
  'derniere exploration': 'vu_le',
};
/** Colonnes admises mais sans mesure utile. */
const IGNORED = new Set(['rank', 'rang', 'classement']);

const fold = (s: string): string =>
  s
    .normalize('NFD')
    .replace(/\p{Mn}/gu, '')
    .replace(/[’]/g, "'")
    .replace(/\s+/g, ' ')
    .trim()
    .toLowerCase();

export interface LinkRow {
  /** Domaine, page source, page cible ou texte, selon le type de rapport. */
  cle: string;
  source_url?: string;
  source_domaine?: string;
  cible_url?: string | null;
  vu_le?: string | null;
  /** null = absent, ou zéro que l'export ne distingue pas d'une valeur indisponible. */
  liens?: number | null;
  pages_source?: number | null;
  pages_cible?: number | null;
  sites?: number | null;
  domaine_propre?: boolean;
}
export interface Snapshot {
  type: ReportType;
  propriete: string;
  date: string;
  page_cible: string | null;
  empreinte: string;
  lignes_lues: number;
  doublons: number;
  zeros_ambigus: number;
  rejets: { ligne: number; motif: string }[];
  lignes: LinkRow[];
}
export interface History {
  version: 1;
  instantanes: Snapshot[];
}

const DAY = /^(\d{4})-(\d{2})-(\d{2})$/;
function isDay(value: string): boolean {
  const t = Date.parse(value + 'T00:00:00Z');
  return (
    DAY.test(value) &&
    !Number.isNaN(t) &&
    new Date(t).toISOString().slice(0, 10) === value
  );
}

function webUrl(raw: string): URL | null {
  try {
    const url = new URL(raw);
    return /^https?:$/.test(url.protocol) && url.hostname.includes('.')
      ? url
      : null;
  } catch {
    return null;
  }
}
const domainOf = (value: string): string | null => {
  const url = webUrl(/^https?:\/\//i.test(value) ? value : 'https://' + value);
  return url ? url.hostname.toLowerCase().replace(/^www\./, '') : null;
};
const belongsTo = (host: string, domain: string): boolean =>
  host === domain || host.endsWith('.' + domain);

function detect(fields: Set<Field>): ReportType {
  if (fields.has('page_source'))
    return fields.has('cible_differente') || fields.has('page_cible')
      ? 'exemples_avec_cible'
      : 'exemples';
  if (fields.has('site')) return 'domaines';
  if (fields.has('page_cible')) return 'pages_cibles';
  if (fields.has('texte')) return 'ancres';
  throw new Refusal(
    'type d’export non reconnu : aucune colonne ne nomme un site, une page ou un texte de lien',
  );
}

export interface ReadOptions {
  propriete: string;
  date: string;
  domainesPropres?: string[];
  /** Page consultée dans l'interface au moment de l'export ; jamais déduite. */
  pageCible?: string | null;
}

export function readLinksExport(bytes: Buffer, options: ReadOptions): Snapshot {
  if (!isDay(options.date))
    throw new Refusal('--date attend un jour réel, AAAA-MM-JJ');
  const property = domainOf(options.propriete);
  if (!property) throw new Refusal('--propriete attend un domaine');
  const own = [
    property,
    ...(options.domainesPropres ?? []).map((d) => {
      const host = domainOf(d);
      if (!host) throw new Refusal('--domaine-propre invalide : ' + d);
      return host;
    }),
  ];
  const target = options.pageCible ?? null;
  if (target && !webUrl(target))
    throw new Refusal('--page-cible attend une adresse complète');

  const rows = parseCsv(decodeText(bytes));
  if (!rows.length)
    throw new Refusal(
      'export sans ligne : rien à conclure, ni zéro lien ni perte',
    );
  const columns = new Map<string, Field>();
  for (const header of Object.keys(rows[0])) {
    const known = HEADERS[fold(header)];
    if (known) columns.set(header, known);
    else if (!IGNORED.has(fold(header)))
      throw new Refusal(
        'colonne inconnue : « ' +
          header +
          ' » ; ajouter l’en-tête après vérification',
      );
  }
  const type = detect(new Set(columns.values()));

  const rejets: Snapshot['rejets'] = [];
  const kept = new Map<string, LinkRow>();
  let doublons = 0;
  let zeros = 0;
  rows.forEach((raw, index) => {
    const cell = (field: Field): string => {
      for (const [header, name] of columns)
        if (name === field) return raw[header] ?? '';
      return '';
    };
    const reject = (motif: string) => {
      rejets.push({ ligne: index + 2, motif });
    };
    const counts: Partial<
      Record<'liens' | 'pages_source' | 'pages_cible' | 'sites', number | null>
    > = {};
    for (const field of [
      'liens',
      'pages_source',
      'pages_cible',
      'sites',
    ] as const) {
      if (![...columns.values()].includes(field)) continue;
      // Séparateurs de milliers : espaces, virgule ou point suivis de trois chiffres.
      const text = cell(field)
        .replace(/\s/g, '')
        .replace(/[.,](?=\d{3}(\D|$))/g, '');
      if (text && !/^\d+$/.test(text))
        return reject('nombre illisible : ' + cell(field));
      if (text === '0') zeros += 1;
      counts[field] = text && text !== '0' ? Number(text) : null;
    }

    let row: LinkRow;
    if (type === 'exemples' || type === 'exemples_avec_cible') {
      const source = webUrl(cell('page_source'));
      if (!source) return reject('page source sans adresse web complète');
      const named = cell('page_cible') || cell('cible_differente');
      if (named && !webUrl(named))
        return reject('page cible sans adresse web complète');
      if (named && !belongsTo(domainOf(named) as string, property))
        return reject('page cible hors de la propriété');
      const cible = named || target;
      const seen = cell('vu_le').slice(0, 10);
      if (seen && !isDay(seen))
        return reject('date d’exploration illisible : ' + cell('vu_le'));
      const host = domainOf(source.href) as string;
      row = {
        cle: source.href + (cible ? ' → ' + cible : ''),
        source_url: source.href,
        source_domaine: host,
        cible_url: cible,
        vu_le: seen || null,
        domaine_propre: own.some((d) => belongsTo(host, d)),
      };
    } else if (type === 'domaines') {
      const host = domainOf(cell('site'));
      if (!host) return reject('domaine illisible');
      row = {
        cle: host,
        ...counts,
        domaine_propre: own.some((d) => belongsTo(host, d)),
      };
    } else if (type === 'pages_cibles') {
      const url = webUrl(cell('page_cible'));
      if (!url) return reject('page cible sans adresse web complète');
      if (!belongsTo(domainOf(url.href) as string, property))
        return reject('page cible hors de la propriété');
      row = { cle: url.href, ...counts };
    } else {
      // Google exporte un lien sans texte (image) comme une ligne vide.
      row = { cle: cell('texte') || '(sans texte)', ...counts };
    }
    const known = kept.get(row.cle);
    if (!known) kept.set(row.cle, row);
    else if (JSON.stringify(known) === JSON.stringify(row)) doublons += 1;
    else reject('même ligne, valeurs différentes : ' + row.cle);
    return undefined;
  });
  return {
    type,
    propriete: property,
    date: options.date,
    page_cible: target,
    empreinte: createHash('sha256').update(bytes).digest('hex'),
    lignes_lues: rows.length,
    doublons,
    zeros_ambigus: zeros,
    rejets,
    lignes: [...kept.values()].sort((a, b) =>
      a.cle < b.cle ? -1 : a.cle > b.cle ? 1 : 0,
    ),
  };
}

const slot = (s: Snapshot): string =>
  JSON.stringify([s.propriete, s.type, s.page_cible, s.date]);

/** Même fichier et même date : rien ne change. Même date, autre contenu : refus, rien n'est écrasé. */
export function addSnapshot(
  history: History,
  next: Snapshot,
): { history: History; ajoute: boolean } {
  const same = history.instantanes.find((s) => slot(s) === slot(next));
  if (same) {
    if (same.empreinte === next.empreinte) return { history, ajoute: false };
    throw new Refusal(
      'un autre fichier existe déjà pour ce rapport à cette date ; l’historique n’est pas remplacé',
    );
  }
  return {
    history: {
      version: 1,
      instantanes: [...history.instantanes, next].sort((a, b) =>
        slot(a) < slot(b) ? -1 : 1,
      ),
    },
    ajoute: true,
  };
}

/** Résumé d'un rapport : dernier relevé et, s'il existe, relevé précédent. */
export function summarize(history: History) {
  const groups = new Map<string, Snapshot[]>();
  for (const s of history.instantanes) {
    const key = JSON.stringify([s.propriete, s.type, s.page_cible]);
    groups.set(key, [...(groups.get(key) ?? []), s]);
  }
  return [...groups.values()].map((list) => {
    const ordered = [...list].sort((a, b) => (a.date < b.date ? -1 : 1));
    const last = ordered[ordered.length - 1];
    const before = ordered[ordered.length - 2];
    const keys = new Set(last.lignes.map((l) => l.cle));
    const earlier = new Set(
      ordered.slice(0, -1).flatMap((s) => s.lignes.map((l) => l.cle)),
    );
    const third = last.lignes.filter((l) => l.domaine_propre === false);
    return {
      rapport: last.type,
      propriete: last.propriete,
      page_cible: last.page_cible,
      releves: ordered.map((s) => s.date),
      dernier: {
        date: last.date,
        lignes: last.lignes.length,
        rejets: last.rejets.length,
        zeros_ambigus: last.zeros_ambigus,
        ...(last.lignes.some((l) => l.domaine_propre !== undefined)
          ? {
              tiers: third.length,
              domaines_propres: last.lignes.length - third.length,
              domaines_tiers_distincts: new Set(
                third.map((l) => l.source_domaine ?? l.cle),
              ).size,
            }
          : {}),
      },
      jamais_vus_avant: before
        ? [...keys].filter((k) => !earlier.has(k)).length
        : null,
      absents_du_dernier_releve: before
        ? before.lignes.filter((l) => !keys.has(l.cle)).length
        : null,
      lecture:
        'Échantillon de Google, pas un inventaire. Une ligne absente du dernier relevé n’est pas un lien perdu.',
    };
  });
}

/**
 * Lignes acceptées par l'import existant (POST /api/admin/marketing/backlinks/import) : seulement
 * un lien d'un site tiers dont la page source ET la page cible sont connues. Le rapport ne dit
 * ni nofollow ni si le lien existe encore : ces champs restent vides ou « pending ».
 */
export function toMarketingImport(history: History) {
  const links = new Map<string, Record<string, unknown>>();
  for (const s of [...history.instantanes].sort((a, b) =>
    a.date < b.date ? -1 : 1,
  )) {
    for (const l of s.lignes) {
      if (!l.source_url || !l.cible_url || l.domaine_propre) continue;
      const known = links.get(l.cle);
      links.set(l.cle, {
        source_url: l.source_url,
        source_domain: l.source_domaine,
        target_url: l.cible_url,
        anchor_text: null,
        link_type: null,
        status: 'pending',
        first_seen: known ? known.first_seen : s.date,
        notes: 'Search Console, rapport Liens, relevé du ' + s.date,
      });
    }
  }
  return [...links.values()];
}

/** Observations dont la page cible est connue, pour opportunity-lens.ts --liens. */
export function linkEvidence(history: History): LinkEvidence[] {
  if (history?.version !== 1 || !Array.isArray(history.instantanes))
    throw new Refusal('historique de liens illisible');
  return history.instantanes.flatMap((s) =>
    s.lignes.flatMap((l) => {
      const target = s.type === 'pages_cibles' ? l.cle : l.cible_url;
      if (!target || l.domaine_propre) return [];
      return [
        {
          id: JSON.stringify([s.type, s.date, l.cle]),
          kind: s.type,
          target,
          date: s.date,
          reference: s.empreinte,
        },
      ];
    }),
  );
}

export function main(argv: string[]): string {
  const args = parseArgs(argv, [
    'export',
    'date',
    'propriete',
    'historique',
    'domaine-propre',
    'page-cible',
  ]);
  const one = (name: string): string => {
    const values = args.get(name) ?? [];
    if (values.length !== 1)
      throw new Refusal('--' + name + ' est requis, une seule fois');
    return values[0];
  };
  const source = localPath(one('export'));
  const file = localPath(one('historique'), false);
  if (!path.relative(REPO, file).startsWith('..')) {
    throw new Refusal(
      'l’historique des liens reste hors du dépôt, qui est public',
    );
  }
  if (file === source)
    throw new Refusal('l’historique ne peut pas remplacer l’export brut');
  const before: History = fs.existsSync(file)
    ? (JSON.parse(fs.readFileSync(file, 'utf8')) as History)
    : { version: 1, instantanes: [] };
  if (before.version !== 1 || !Array.isArray(before.instantanes))
    throw new Refusal('historique illisible : rien n’est écrit');
  const snapshot = readLinksExport(fs.readFileSync(source), {
    propriete: one('propriete'),
    date: one('date'),
    domainesPropres: args.get('domaine-propre'),
    pageCible: args.get('page-cible')?.[0],
  });
  const { history, ajoute } = addSnapshot(before, snapshot);
  if (ajoute) {
    const draft = file + '.' + process.pid + '.tmp';
    fs.writeFileSync(draft, JSON.stringify(history, null, 2) + '\n');
    fs.renameSync(draft, file);
  }
  return JSON.stringify(
    {
      resultat: ajoute ? 'instantané ajouté' : 'déjà présent, aucun changement',
      empreinte: snapshot.empreinte,
      doublons: snapshot.doublons,
      rejets: snapshot.rejets,
      rapports: summarize(history),
      import_marketing: toMarketingImport(history).length,
      collecte_automatique:
        'non implémentée : l’API Search Console n’expose pas les liens entrants',
    },
    null,
    2,
  );
}

if (require.main === module) runCli(main);
