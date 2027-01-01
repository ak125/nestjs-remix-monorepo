/**
 * opportunity-lens.ts — lentille d'opportunités HORS LIGNE (« lampe torche » Search Console).
 *
 * Lit des exports déjà présents sur le disque, écrit decisions.json et decisions.md.
 * Aucune connexion : ni base, ni API, ni site. Mode d'emploi : opportunity-lens.md.
 *
 *   npx tsx scripts/analytics/opportunity-lens.ts --export <export.json> [--export …]
 *     [--contexte <contexte.json>] [--briefs <dossier>] [--gamme <slug>]
 *     [--verifier "<requête>"] --sortie <dossier>
 *   npx tsx scripts/analytics/opportunity-lens.ts --fenetres 2026-12-21,2026-12-20
 *
 * Codes : 0 rapport écrit · 2 appel refusé avant toute lecture ou écriture.
 */
import * as fs from 'node:fs';
import * as path from 'node:path';

import { type History, linkEvidence } from './backlinks-gsc';
import {
  readCsv,
  REPO,
  Refusal,
  localPath,
  parseArgs,
  runCli,
} from './local-files';
import {
  reprise10,
  type LensReport,
  type Fiche10,
  anchorWindows,
  buildReport,
  renderReport,
  type ExistingVideo,
  type LensContext,
  type LensExport,
} from './opportunity-lens.logic';

const DEFAULT_BRIEFS = path.join(
  REPO,
  'workspaces/marketing/fafa-media-factory/scripts',
);
const OPTIONS = [
  'export',
  'contexte',
  'briefs',
  'gamme',
  'verifier',
  'sortie',
  'fenetres',
  'liens',
  'reprise',
  'massdoc',
  'sans-liens',
  'temoins',
];

const readJson = <T>(file: string): T =>
  JSON.parse(fs.readFileSync(file, 'utf8')) as T;

function readBriefs(dir: string): ExistingVideo[] {
  return fs
    .readdirSync(dir, { recursive: true, encoding: 'utf8' })
    .filter((f) => path.basename(f) === 'brief.json')
    .sort()
    .map((f) => readJson<ExistingVideo>(path.join(dir, f)))
    .map(({ video_id, gamme, mode, status }) => ({
      video_id,
      gamme,
      mode,
      status,
    }));
}

const suite10 = ['reprise', 'massdoc', 'sans-liens', 'temoins', 'sortie'];
function complement10(args: Map<string, string[]>) {
  if (
    args.size !== suite10.length ||
    suite10.some((k) => args.get(k)?.length !== 1)
  )
    throw new Refusal(
      'Utiliser ensemble et seuls ' + suite10.map((k) => '--' + k).join(', '),
    );
  const [src, m, s, t, target] = suite10.map((k) =>
    localPath(args.get(k)![0], k !== 'sortie'),
  );
  const out = path.join(
    fs.realpathSync(path.dirname(target)),
    path.basename(target),
  );
  const rel = path.relative(REPO, out);
  if (
    !rel.startsWith('..' + path.sep) ||
    (fs.existsSync(out) &&
      (fs.lstatSync(out).isSymbolicLink() || !fs.statSync(out).isDirectory()))
  )
    throw new Refusal('Dossier de reprise privé hors dépôt obligatoire');
  const report = readJson<LensReport>(src);
  const changed = reprise10(report, readCsv(m), readCsv(s), readCsv(t));
  const cards = new Map<string, Fiche10>(
    report.decisions.map((d) => [d.id, d]),
  );
  const md = [
    '# Reprise du 10 par rang de catalogue',
    '',
    'Les numéros de besoin et de page partent de 1. Voir la fiche correspondante dans decisions.json.',
    'Une identité ou une liaison ne prouve ni une compatibilité pièce, ni une offre, ni une page servie.',
    'CHOIX_VEHICULE — demander le moteur, sa puissance et si besoin la date. Conserver le choix en R1 si elle existe.',
    'CONFIRMER_VARIANTE — comparer les variantes du modèle et vérifier la liaison avec la gamme.',
    'VERIFIER_ABSENCE_LIEN — contrôler la relation directe avant toute recommandation.',
    'VERIFIER_IDENTITE, CONTRADICTION, VERIFIER_CRITERES — maintenir la réserve et revoir avec le 10.',
  ];
  let total = 0;
  for (const g of report.dossiers) {
    let start = true;
    for (const id of g.cards) {
      const d = cards.get(id)!;
      if (!d.controle10) continue;
      if (start)
        md.push(
          '',
          '## ' +
            g.rank +
            ' · ' +
            g.slug +
            ' · pg_id ' +
            g.pg_id +
            ' · ' +
            g.ads.length +
            ' fichier(s) Ads',
        );
      start = false;
      total++;
      md.push('', '### ' + id + ' · ' + d.action.owner);
      for (const b of d.controle10.besoins) {
        md.push(
          '',
          'Besoin ' +
            (b.index + 1) +
            ' · ' +
            b.suite +
            (b.selecteur ? ' · sélecteur observé ' + b.selecteur : ''),
          '',
        );
        for (const p of b.observations) {
          const v = p.vehicle;
          md.push(
            '- Page ' +
              (p.page + 1) +
              ' · ' +
              p.id +
              ' · ' +
              (v
                ? [
                    v.marque,
                    v.modele,
                    v.moteur,
                    v.carburant || '?',
                    (v.ch || '?') + ' ch',
                    v.typesAffichables + ' types affichables',
                    v.liens,
                    v.libellesVusDansRequete.length
                      ? 'libellés à vérifier dans ce modèle ' +
                        v.libellesVusDansRequete.join(', ')
                      : '',
                    v.ecart ? 'écart sur les critères' : '',
                    v.generationEnConflit ? 'génération en conflit' : '',
                    v.modeleNomme ? '' : 'modèle à confirmer',
                  ]
                    .filter(Boolean)
                    .join(' · ')
                : p.error),
          );
        }
      }
    }
  }
  const files = [
    ['decisions.json', JSON.stringify(report, null, 2) + '\n'],
    ['decisions.md', md.join('\n') + '\n'],
  ];
  const present = fs.existsSync(out) ? fs.readdirSync(out) : [];
  if (present.length > 0) {
    if (
      present.length !== files.length ||
      files.some(([name, content]) => {
        const file = path.join(out, name);
        return (
          !present.includes(name) ||
          !fs.lstatSync(file).isFile() ||
          fs.readFileSync(file, 'utf8') !== content
        );
      })
    )
      throw new Refusal(
        'Sortie différente ou incomplète, la conserver et choisir un dossier vide',
      );
  } else {
    if (!fs.existsSync(out)) fs.mkdirSync(out, { mode: 0o700 });
    for (const [name, content] of files)
      fs.writeFileSync(path.join(out, name), content, {
        flag: 'wx',
        mode: 0o600,
      });
  }
  return JSON.stringify({
    total,
    modifiees: changed.length,
    ecritures: present.length ? 0 : files.length,
  });
}

export function main(argv: string[]): string {
  const args = parseArgs(argv, OPTIONS);
  if (suite10.slice(0, -1).some((k) => args.has(k))) return complement10(args);
  const windows = args.get('fenetres');
  if (windows)
    return JSON.stringify(anchorWindows(windows[0].split(',')), null, 2);

  const files = args.get('export') ?? [];
  const target = args.get('sortie')?.[0];
  if (!files.length || !target)
    throw new Refusal('--export et --sortie sont requis');
  const exports = files
    .map((f) => localPath(f))
    .map((f) => readJson<LensExport>(f));
  const out = localPath(target, false);
  const inside = !path.relative(REPO, out).startsWith('..');
  if (inside && exports.some((e) => e.source.kind !== 'synthetique')) {
    throw new Refusal(
      'mesures réelles : la sortie doit rester hors du dépôt, qui est public',
    );
  }
  const contextFile = args.get('contexte')?.[0];
  const context = contextFile
    ? readJson<LensContext>(localPath(contextFile))
    : {};
  const links = (args.get('liens') ?? []).flatMap((f) =>
    linkEvidence(readJson<History>(localPath(f))),
  );
  if (inside && links.length)
    throw new Refusal('Sortie Liens privée obligatoire');
  const report = buildReport(exports, {
    ...context,
    backlinks: [...(context.backlinks ?? []), ...links],
    gamme: args.get('gamme')?.[0] ?? context.gamme,
    verify: [...(context.verify ?? []), ...(args.get('verifier') ?? [])],
    videos:
      context.videos ??
      readBriefs(localPath(args.get('briefs')?.[0] ?? DEFAULT_BRIEFS)),
  });
  fs.mkdirSync(out, { recursive: true });
  fs.writeFileSync(
    path.join(out, 'decisions.json'),
    JSON.stringify(report, null, 2) + '\n',
  );
  fs.writeFileSync(path.join(out, 'decisions.md'), renderReport(report));
  return (
    report.decisions.length +
    ' décision(s), ' +
    report.duplicates +
    ' doublon(s) écarté(s), ' +
    report.refused.length +
    ' source(s) refusée(s) → ' +
    path.join(out, 'decisions.md')
  );
}

if (require.main === module) runCli(main);
