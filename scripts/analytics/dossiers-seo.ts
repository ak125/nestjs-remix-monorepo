/**
 * dossiers-seo.ts — range les fiches d'Opportunity Lens dans les dossiers de gamme, HORS LIGNE.
 *
 * Ordre et identifiants : docs/gammes/SUIVI.md (ordre du catalogue), jamais le potentiel. Une seule
 * file de travail, hors du dépôt. Mode d'emploi : opportunity-lens.md, « File de travail ».
 *
 *   npx tsx scripts/analytics/dossiers-seo.ts --decisions <decisions.json> [--decisions …] --suivi <SUIVI.md>
 *     --file <file-seo.json>
 * Sans --suivi, l'ordre est celui du catalogue porté par le rapport.
 */
import { createHash } from 'node:crypto';
import * as fs from 'node:fs';
import * as path from 'node:path';

import { REPO, Refusal, localPath, parseArgs, runCli } from './local-files';
import type { Fiche10, LensReport } from './opportunity-lens.logic';

export interface GammeRow {
  famille: string;
  slug: string;
  pg_id: number;
  ads: 'versé' | 'reçu, non versé' | 'absent';
}
export interface Mesure {
  du: string | null;
  au: string | null;
  impressions: number | null;
  clics: number | null;
}
export interface Item {
  id: string;
  requetes: string[];
  page: string | null;
  signaux: string[];
  action: string;
  consigne: string;
  proprietaire: string;
  controle: string;
  concurrence: string;
  alertes: string[];
  /** Variante ou page non établie : seule cette attribution attend. */
  attribution_suspendue: string | null;
  /** Suites données par le 10 (opportunity-lens.ts --reprise), sinon null. */
  controle_10: string[] | null;
  /** Renvoi vers le relevé unique du 08, jamais un second brief. */
  video: string | null;
  mesure_initiale: Mesure;
  mesure_actuelle: Mesure;
  empreinte: string;
  /** Tenu par le département : « à traiter » au départ ; l'outil n'écrit que « à revoir ». */
  etat: string;
  etat_precedent?: string;
  /** Absente du dernier rapport : gardée, sans conclure à une correction. */
  sans_mesure_recente?: true;
}
export interface Dossier extends GammeRow {
  ordre: number;
  dossier: string;
  fiches: Item[];
  manque: string[];
}
export interface WorkFile {
  version: 1;
  dossiers: Dossier[];
  /** Sans ligne au suivi, identifiant contraire (à trancher par le 10) ou intention hors R1 à R3 (07). */
  hors_suivi: { id: string; gamme: string | null; motif: string }[];
  prochain: string | null;
}

/** Lit le tableau de SUIVI.md par le nom de ses colonnes, dans l'ordre des lignes. */
export function readSuivi(markdown: string): GammeRow[] {
  const out: GammeRow[] = [];
  let header: string[] | null = null;
  for (const line of markdown.split('\n')) {
    if (!line.startsWith('|')) {
      header = null;
      continue;
    }
    const cells = line
      .split('|')
      .slice(1, -1)
      .map((c) => c.trim());
    if (!header) {
      header = cells;
      continue;
    }
    if (cells.every((c) => /^:?-+:?$/.test(c))) continue;
    if (!['famille', 'gamme', 'pg_id'].every((c) => header?.includes(c)))
      continue;
    const at = (name: string) =>
      cells[(header as string[]).findIndex((h) => h.startsWith(name))] ?? '';
    const slug = at('gamme').match(/[a-z0-9]+(?:-[a-z0-9]+)*/)?.[0];
    const pgId = Number(at('pg_id'));
    if (!slug || !Number.isInteger(pgId) || pgId <= 0)
      throw new Refusal('ligne du suivi illisible : ' + line.slice(0, 80));
    const ads = at('mots-clés');
    out.push({
      famille: at('famille').split(':')[0].trim(),
      slug,
      pg_id: pgId,
      ads: /pas encore versé/.test(ads)
        ? 'reçu, non versé'
        : /Ads : [1-9]\d* CSV/.test(ads)
          ? 'versé'
          : 'absent',
    });
  }
  const ids = new Set(out.map((r) => r.pg_id));
  const slugs = new Set(out.map((r) => r.slug));
  if (!out.length || ids.size !== out.length || slugs.size !== out.length)
    throw new Refusal('suivi sans gamme, ou gamme écrite deux fois');
  return out;
}

/** Le catalogue porté par le rapport vaut suivi : même ordre, mêmes identifiants. */
export function catalogueRows(
  reports: Pick<LensReport, 'dossiers'>[],
): GammeRow[] {
  const lists = reports.map((r) =>
    (r.dossiers ?? []).map(
      (g): GammeRow => ({
        famille: g.family,
        slug: g.slug,
        pg_id: g.pg_id,
        ads: g.ads.length ? 'versé' : 'absent',
      }),
    ),
  );
  if (!lists[0]?.length)
    throw new Refusal(
      '--suivi est requis : le rapport ne porte aucun catalogue',
    );
  if (lists.some((l) => JSON.stringify(l) !== JSON.stringify(lists[0])))
    throw new Refusal('catalogue différent d’un rapport à l’autre');
  return lists[0];
}

const UNSURE = /à confirmer|variantes sœurs|à départager/;

function toItem(d: Fiche10, slug: string): Item {
  const measure = d.needs[0]?.measures[0];
  const mesure: Mesure = {
    du: measure?.from ?? null,
    au: measure?.to ?? null,
    impressions: d.page_totals.impressions,
    clics: d.page_totals.clicks,
  };
  const doubt = [d.destination.reason, ...d.alerts].filter((a) =>
    UNSURE.test(a),
  );
  const item = {
    id: d.id,
    requetes: d.queries,
    page: d.destination.path,
    signaux: d.signals,
    action: d.action.code,
    consigne: d.action.text,
    proprietaire: d.action.owner,
    controle: d.kpi,
    concurrence: d.serp,
    alertes: d.alerts,
    attribution_suspendue: doubt.join(' ; ') || null,
    controle_10: d.controle10
      ? [...new Set(d.controle10.besoins.map((b) => b.suite))].sort()
      : null,
    video: d.video.useful ? 'docs/gammes/' + slug + '/08-medias.md' : null,
  };
  return {
    ...item,
    mesure_initiale: mesure,
    mesure_actuelle: mesure,
    // Les chiffres d'une nouvelle fenêtre ne rouvrent pas la fiche ; une décision changée, si.
    empreinte: createHash('sha256')
      .update(
        JSON.stringify([
          item.page,
          item.signaux,
          item.action,
          item.proprietaire,
          item.attribution_suspendue,
          item.video,
          item.controle_10,
        ]),
      )
      .digest('hex')
      .slice(0, 16),
    etat: 'à traiter',
  };
}

function carry(next: Item, known?: Item): Item {
  if (!known) return next;
  const kept = { ...next, mesure_initiale: known.mesure_initiale };
  if (known.empreinte === next.empreinte) {
    return {
      ...kept,
      etat: known.etat,
      ...(known.etat_precedent ? { etat_precedent: known.etat_precedent } : {}),
    };
  }
  return known.etat === 'à traiter'
    ? kept
    : { ...kept, etat: 'à revoir', etat_precedent: known.etat };
}

const isOpen = (i: Item): boolean =>
  (i.etat === 'à traiter' || i.etat === 'à revoir') && !i.sans_mesure_recente;

export function buildFile(
  reports: Pick<LensReport, 'decisions' | 'queries' | 'omitted'>[],
  suivi: GammeRow[],
  previous?: WorkFile,
): WorkFile {
  const bySlug = new Map(suivi.map((r) => [r.slug, r]));
  const outside: WorkFile['hors_suivi'] = [];
  const attached = new Map<string, Fiche10[]>();
  const omitted = reports.reduce((n, r) => n + r.omitted, 0);
  if (omitted)
    throw new Refusal(
      omitted +
        ' fiche(s) non affichée(s) par la lentille : la lancer gamme par gamme (--gamme)',
    );
  const decisions = new Map<string, Fiche10>();
  for (const d of reports.flatMap((r) => r.decisions)) {
    const known = decisions.get(d.id);
    if (known && JSON.stringify(known) !== JSON.stringify(d))
      throw new Refusal('fiche ' + d.id + ' différente d’un rapport à l’autre');
    decisions.set(d.id, d);
  }
  // Une gamme que les rapports ne lisent pas garde ses fiches telles quelles.
  const read = new Set(reports.flatMap((r) => r.queries.map((q) => q.gamme)));
  for (const d of decisions.values()) {
    const row = d.gamme === null ? undefined : bySlug.get(d.gamme);
    if (!row) {
      outside.push({
        id: d.id,
        gamme: d.gamme,
        motif: 'gamme sans ligne au suivi',
      });
    } else if (d.pg_id !== null && d.pg_id !== row.pg_id) {
      outside.push({
        id: d.id,
        gamme: d.gamme,
        motif: 'pg_id observé ' + d.pg_id + ', suivi ' + row.pg_id,
      });
    } else if (!['R1', 'R2', 'R3'].includes(d.intent_role)) {
      // Comme les dossiers de la lentille : ni R7/R8 recopiée, ni ancien R4/R5/R6 rouvert.
      outside.push({
        id: d.id,
        gamme: d.gamme,
        motif: 'intention ' + d.intent_role + ', sans page de gamme propre',
      });
    } else attached.set(row.slug, [...(attached.get(row.slug) ?? []), d]);
  }
  const dossiers = suivi.map((row, index): Dossier => {
    const known = new Map(
      previous?.dossiers
        .find((d) => d.pg_id === row.pg_id)
        ?.fiches.map((i) => [i.id, i]),
    );
    const now = (attached.get(row.slug) ?? []).map((d) =>
      carry(toItem(d, row.slug), known.get(d.id)),
    );
    const ids = new Set(now.map((i) => i.id));
    const gone = [...known.values()]
      .filter((i) => !ids.has(i.id))
      .map((i) =>
        read.has(row.slug) ? { ...i, sans_mesure_recente: true as const } : i,
      );
    return {
      ordre: index + 1,
      ...row,
      dossier: 'docs/gammes/' + row.slug + '/',
      fiches: [...now, ...gone].sort((a, b) => (a.id < b.id ? -1 : 1)),
      manque: [
        ...(row.ads === 'versé' ? [] : ['fichier Ads ' + row.ads]),
        ...(now.length || (gone.length && !read.has(row.slug))
          ? []
          : [
              read.has(row.slug)
                ? 'mesurée, aucune fiche au dernier rapport'
                : 'aucune mesure Search Console lue',
            ]),
      ],
    };
  });
  // Une gamme sans Ads garde ses fiches mais n'arrête pas la file.
  const next = dossiers.find((d) => d.ads === 'versé' && d.fiches.some(isOpen));
  const item = next?.fiches.find(isOpen);
  return {
    version: 1,
    dossiers,
    hors_suivi: outside.sort((a, b) => (a.id < b.id ? -1 : 1)),
    prochain:
      next && item
        ? next.ordre +
          '. ' +
          next.slug +
          ' (' +
          next.pg_id +
          '), ' +
          item.id +
          ', département ' +
          item.proprietaire
        : null,
  };
}

export function main(argv: string[]): string {
  const args = parseArgs(argv, ['decisions', 'suivi', 'file']);
  const decisions = args.get('decisions') ?? [];
  const [suivi, file] = ['suivi', 'file'].map((n) => args.get(n)?.[0]);
  if (!decisions.length || !file)
    throw new Refusal('--decisions et --file sont requis');
  const target = localPath(file, false);
  if (!path.relative(REPO, target).startsWith('..'))
    throw new Refusal('la file de travail reste hors du dépôt, qui est public');
  const reports = decisions.map(
    (f) => JSON.parse(fs.readFileSync(localPath(f), 'utf8')) as LensReport,
  );
  if (
    reports.some(
      (r) => !Array.isArray(r.decisions) || !Array.isArray(r.queries),
    )
  )
    throw new Refusal('rapport d’Opportunity Lens attendu');
  const previous = fs.existsSync(target)
    ? (JSON.parse(fs.readFileSync(target, 'utf8')) as WorkFile)
    : undefined;
  if (previous && (previous.version !== 1 || !Array.isArray(previous.dossiers)))
    throw new Refusal('file de travail illisible : rien n’est écrit');
  const next = buildFile(
    reports,
    suivi
      ? readSuivi(fs.readFileSync(localPath(suivi), 'utf8'))
      : catalogueRows(reports),
    previous,
  );
  const text = JSON.stringify(next, null, 2) + '\n';
  const same =
    fs.existsSync(target) && fs.readFileSync(target, 'utf8') === text;
  if (!same) {
    const draft = target + '.' + process.pid + '.tmp';
    fs.writeFileSync(draft, text);
    fs.renameSync(draft, target);
  }
  const items = next.dossiers.flatMap((d) => d.fiches);
  return JSON.stringify(
    {
      resultat: same ? 'aucun changement' : 'file mise à jour',
      gammes_au_suivi: next.dossiers.length,
      gammes_avec_ads: next.dossiers.filter((d) => d.ads === 'versé').length,
      gammes_avec_fiche: next.dossiers.filter((d) =>
        d.fiches.some((i) => !i.sans_mesure_recente),
      ).length,
      fiches: items.length,
      a_revoir: items.filter((i) => i.etat === 'à revoir').length,
      hors_suivi: next.hors_suivi.length,
      prochain: next.prochain ?? 'aucune fiche ouverte',
    },
    null,
    2,
  );
}

if (require.main === module) runCli(main);
