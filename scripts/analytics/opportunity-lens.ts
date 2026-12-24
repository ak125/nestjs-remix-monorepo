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

import {
  anchorWindows,
  buildReport,
  renderReport,
  type ExistingVideo,
  type LensContext,
  type LensExport,
} from './opportunity-lens.logic';

const REPO = path.resolve(__dirname, '..', '..');
const DEFAULT_BRIEFS = path.join(
  REPO,
  'workspaces/marketing/fafa-media-factory/scripts',
);
const OPTIONS = new Set([
  'export',
  'contexte',
  'briefs',
  'gamme',
  'verifier',
  'sortie',
  'fenetres',
]);

class Refusal extends Error {}

function parseArgs(argv: string[]): Map<string, string[]> {
  const out = new Map<string, string[]>();
  for (let i = 0; i < argv.length; i += 2) {
    const name = argv[i].replace(/^--/, '');
    const value = argv[i + 1];
    if (!argv[i].startsWith('--') || !OPTIONS.has(name)) {
      throw new Refusal(
        'option inconnue : ' +
          argv[i] +
          ' (aucune cible réseau ni base n’est acceptée)',
      );
    }
    if (!value || value.startsWith('--'))
      throw new Refusal('valeur manquante pour --' + name);
    out.set(name, [...(out.get(name) ?? []), value]);
  }
  return out;
}

/** Seul un chemin local existant est accepté : une URL, un hôte ou un DSN est refusé. */
function localPath(value: string, mustExist = true): string {
  if (
    /^[a-z][a-z0-9+.-]*:/i.test(value) ||
    value.startsWith('//') ||
    /\bhost=/i.test(value)
  ) {
    throw new Refusal(
      'cible réseau refusée : un chemin de fichier local est attendu',
    );
  }
  const resolved = path.resolve(value);
  if (mustExist && !fs.existsSync(resolved))
    throw new Refusal('fichier absent : ' + value);
  return resolved;
}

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

export function main(argv: string[]): string {
  const args = parseArgs(argv);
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
  const report = buildReport(exports, {
    ...context,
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

if (require.main === module) {
  try {
    console.log(main(process.argv.slice(2)));
  } catch (error) {
    if (!(error instanceof Refusal)) throw error;
    console.error('REFUS : ' + error.message);
    process.exitCode = 2;
  }
}
