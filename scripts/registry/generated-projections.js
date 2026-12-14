#!/usr/bin/env node
/**
 * Projections générées du Repository Control Plane : liste unique et contrôles
 * (mandat DO, 2026-11-19).
 *
 * Ces fichiers sont régénérés sur `main` par le workflow de régénération
 * (`registry-deps-self-heal.yml`, branche `chore/registry-self-heal`), plus dans
 * chaque PR. Une PR ordinaire n'en modifie aucun : ses contrôles les recalculent
 * depuis son propre arbre (`npm run registry:regenerate`).
 *
 * Lecteurs de la liste : `.husky/pre-commit`, les workflows de contrôle, le
 * workflow de régénération et le patch de `resync-pr.sh`. Ajouter une projection
 * se fait ici seulement.
 *
 *   node scripts/registry/generated-projections.js list
 *   node scripts/registry/generated-projections.js check --scope pr     [--base <ref>] [--warn]
 *   node scripts/registry/generated-projections.js check --scope staged [--base <ref>] [--warn]
 *   node scripts/registry/generated-projections.js check --scope bot    [--base <ref>]
 *   node scripts/registry/generated-projections.js check --scope worktree
 *
 * Portées :
 *   pr       : un fichier généré touché par la branche (diff merge-base...HEAD) doit
 *              être identique à celui de la base. Une branche peut donc reprendre la
 *              version de main, jamais en diverger.
 *   staged   : même règle, appliquée à l'index (hook pre-commit).
 *   bot      : la branche ne réécrit que des projections existantes, ordinaires et sans changement de mode (PR de régénération).
 *   worktree : les modifications non commitées ne touchent QUE des fichiers générés
 *              (garde de portée du workflow de régénération, avant commit).
 *
 * Sorties : 0 = conforme ; 1 = écart (0 avec --warn pour pr et staged, écart imprimé en avertissement) ;
 * 2 = usage ou base illisible (jamais masqué par --warn).
 */
'use strict';

const { execFileSync } = require('node:child_process');

const GENERATED_PROJECTIONS = Object.freeze([
  // Inventaire profond (npm run audit:inventory)
  'audit/cycle-map.json',
  'audit/db-usage-map.json',
  'audit/dead-code-candidates.json',
  'audit/duplicate-map.json',
  'audit/dynamic-import-edges.json',
  'audit/module-boundaries.json',
  'audit/runtime-entrypoints.json',
  // Registry L1 + L3 + carte LLM (npm run registry)
  'audit/registry/files.json',
  'audit/registry/runtime.json',
  'audit/registry/deps.json',
  'audit/registry/db.json',
  'audit/registry/rpc.json',
  'audit/registry/canonical.json',
  '.claude/knowledge/REPO_MAP.md',
  // Inventaire de nettoyage PR-8 (npm run audit:cleanup-candidates)
  'audit/cleanup/pr-8-controlled-cleanup-candidates.json',
  'audit/cleanup/pr-8-deletion-proof.md',
  // Inventaire de modernisation, déjà régénéré sur main avant ce mandat
  'audit/dependencies/dependency-modernization-inventory.json',
]);

const GENERATED_SET = new Set(GENERATED_PROJECTIONS);

function isGenerated(path) {
  return GENERATED_SET.has(path);
}

/** Sépare des chemins en { generated, other } (ordre conservé, sans doublon). */
function partition(paths) {
  const generated = [];
  const other = [];
  for (const p of [...new Set(paths.filter(Boolean))]) {
    (isGenerated(p) ? generated : other).push(p);
  }
  return { generated, other };
}

/**
 * Verdict pur. `touched` = chemins touchés ; `sameAsBase(path)` dit si le contenu
 * de la branche (ou de l'index) est identique à celui de la base.
 */
function evaluate(scope, touched, sameAsBase = () => false) {
  const { generated, other } = partition(touched);
  if (scope === 'pr' || scope === 'staged') {
    const diverging = generated.filter((p) => !sameAsBase(p));
    return { ok: diverging.length === 0, offending: diverging, generated, other };
  }
  if (scope === 'bot' || scope === 'worktree') {
    return { ok: other.length === 0, offending: other, generated, other };
  }
  throw new Error(`portée inconnue : ${scope}`);
}

function git(args, opts = {}) {
  return execFileSync('git', args, { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'], ...opts });
}

function changed(...args) {
  return git(['diff', '--name-only', '-z', '--no-renames', ...args, '--']).split('\0').filter(Boolean);
}

// Les producteurs ne peuvent que réécrire des fichiers ordinaires déjà suivis.
// Les suppressions, ajouts, types, modes et conflits restent hors périmètre.
function producerChanges(args) {
  const records = git(['diff', '--raw', '--no-renames', '-z', ...args, '--']).split('\0');
  if (records.pop() !== '' || records.length % 2) throw new Error('diff Git incomplet');
  const invalid = [];
  for (let i = 0; i < records.length; i += 2) {
    if (!/^:100644 100644 [a-f0-9]+ [a-f0-9]+ M$/.test(records[i])) invalid.push(records[i + 1]);
  }
  return invalid;
}

function collect(scope, base) {
  if (scope === 'worktree') {
    const entries = git(['status', '--porcelain', '-z', '--untracked-files=all', '--no-renames']).split('\0');
    const touched = entries.filter(Boolean).map((e) => e.slice(3));
    const invalid = producerChanges(['HEAD']);
    for (const entry of entries.filter(Boolean)) {
      if (![' M', 'M '].includes(entry.slice(0, 2))) invalid.push(entry.slice(3));
    }
    return { touched, invalid };
  }
  const ref = git(['rev-parse', '--verify', '--end-of-options', base + '^{commit}']).trim();
  if (!/^[a-f0-9]{40,64}$/.test(ref)) throw new Error('base ambiguë');
  if (scope === 'bot') {
    const range = ref + '...HEAD';
    return { touched: changed(range), invalid: producerChanges([range]) };
  }
  // Git compare aussi le mode et le type. Une erreur Git ne signifie jamais « absent ».
  const staged = scope === 'staged';
  const touched = staged ? changed('--cached') : changed(ref + '...HEAD');
  const different = new Set(staged ? changed('--cached', ref) : changed(ref, 'HEAD'));
  return { touched, sameAsBase: (path) => !different.has(path) };
}

const MESSAGES = {
  pr: 'fichiers générés modifiés par la branche (différents de la base)',
  staged: "fichiers générés indexés, différents de la base",
  bot: 'chemins ou opérations hors périmètre dans la PR de régénération',
  worktree: 'chemins ou opérations hors périmètre pendant la régénération',
};

const REMEDY = {
  pr: 'Reprendre la version de la base : git checkout <base> -- <fichiers>. main les régénère après fusion.',
  staged: 'Retirer de l\'index ou reprendre la version de la base : git checkout <base> -- <fichiers>.',
  bot: 'Une PR de régénération ne porte que des projections générées.',
  worktree: 'La régénération ne doit écrire que des projections générées : arrêt, rien n\'est commité.',
};

function parseArgs(argv) {
  const args = { cmd: argv[0], scope: null, base: 'origin/main', warn: false };
  if (args.cmd === 'list' && argv.length === 1) return args;
  if (args.cmd !== 'check') throw new Error('commande attendue : list ou check');
  const seen = new Set();
  for (let i = 1; i < argv.length; i += 1) {
    const a = argv[i];
    if (seen.has(a)) throw new Error('option répétée : ' + a);
    seen.add(a);
    if (a === '--warn') args.warn = true;
    else if (a === '--scope' || a === '--base') {
      const value = argv[++i];
      if (!value || value.startsWith('-')) throw new Error('valeur manquante : ' + a);
      if (a === '--scope') args.scope = value;
      else args.base = value;
    } else throw new Error('argument inconnu : ' + a);
  }
  if (!Object.hasOwn(MESSAGES, args.scope)) throw new Error('portée inconnue');
  if (args.warn && !['pr', 'staged'].includes(args.scope)) throw new Error('avertissement interdit pour cette portée');
  if (args.scope === 'worktree' && seen.has('--base')) throw new Error('base sans effet pour worktree');
  if (args.base.includes('..') || /\s/.test(args.base)) throw new Error('référence Git invalide');
  return args;
}

function main(argv) {
  let args;
  try {
    args = parseArgs(argv);
  } catch (e) {
    console.error(e.message);
    return 2;
  }
  if (args.cmd === 'list') {
    process.stdout.write(`${GENERATED_PROJECTIONS.join('\n')}\n`);
    return 0;
  }
  if (args.cmd !== 'check' || !MESSAGES[args.scope]) {
    console.error('usage : generated-projections.js list | check --scope pr|staged|bot|worktree [--base <ref>] [--warn]');
    return 2;
  }
  let verdict;
  try {
    const { touched, sameAsBase, invalid = [] } = collect(args.scope, args.base);
    verdict = evaluate(args.scope, touched, sameAsBase);
    if (invalid.length) {
      verdict.ok = false;
      verdict.offending = [...new Set([...verdict.offending, ...invalid])];
    }
  } catch (e) {
    console.error(`[generated-projections] base « ${args.base} » illisible ou git en échec : ${e.message.split('\n')[0]}`);
    return 2;
  }
  if (verdict.ok) {
    console.log(`[generated-projections] ${args.scope} : conforme (${verdict.generated.length} généré(s), ${verdict.other.length} autre(s)).`);
    return 0;
  }
  const level = args.warn ? 'AVERTISSEMENT' : 'ERREUR';
  console.error(`[generated-projections] ${level} — ${MESSAGES[args.scope]} :`);
  for (const p of verdict.offending) console.error(`  - ${JSON.stringify(p)}`);
  console.error(`  ${REMEDY[args.scope]}`);
  return args.warn ? 0 : 1;
}

module.exports = { GENERATED_PROJECTIONS, isGenerated, partition, evaluate, parseArgs };

if (require.main === module) process.exit(main(process.argv.slice(2)));
