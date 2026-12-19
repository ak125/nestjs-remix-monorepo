#!/usr/bin/env node
// Classe une PR dans l'un des trois circuits de fusion (décision 72 de l'owner).
//
//   faible : fusion automatique, CI verte ;
//   moyen  : CI verte et verdict GO de la revue Claude (décision 91), puis fusion automatique ;
//   eleve  : approbation de l'owner (CODEOWNERS).
//
// Fusion autonome (décision 332, principe P20) : variable du dépôt AUTONOMOUS_MERGE_ENABLED,
// lue dans l'environnement. À « true », le circuit faible exige lui aussi la revue IA (workflow)
// et les PR Dependabot sont classées ici. Toute autre valeur : classement par chemin seul.
//
//   node scripts/ci/merge-circuit.mjs --files <chemin>...   classe des chemins (arbre courant)
//   node scripts/ci/merge-circuit.mjs --pr <n>              classe une PR (gh, lecture seule)
//
// Sources réutilisées, sans copie : le risque par chemin vient de
// `.spec/00-canon/repository-registry/ownership.yaml` (résolution par `findOwnershipMatch`
// de `scripts/registry/check-new-files.js`), les zones réservées viennent de `.github/CODEOWNERS`.
// Tout doute vaut le circuit élevé : chemin non classé, domaine inconnu, risque illisible.
// Ce script ne fusionne rien et n'arme aucune fusion : il imprime un verdict JSON.
// Le workflow qui le lit est préparé à part et appliqué par l'owner.
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const require = createRequire(import.meta.url);
const micromatch = require("micromatch");
const yaml = require("js-yaml");
const { findOwnershipMatch } = require("../registry/check-new-files.js");

const REPO_ROOT = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const OWNERSHIP_PATH = ".spec/00-canon/repository-registry/ownership.yaml";
const CODEOWNERS_PATH = ".github/CODEOWNERS";

export const CIRCUITS = ["faible", "moyen", "eleve"];
const AUTONOMY_FLAG = "AUTONOMOUS_MERGE_ENABLED";
const DEPENDABOT = "dependabot[bot]";
const TRAIN_APP = "automecanik-actions[bot]";
const NPM_MANIFEST = /^(?:package-lock\.json|(?:backend\/|frontend\/|packages\/[^/]+\/)?package\.json)$/;
const WIKI_PIN = "backend/content/automecanik-wiki";
const MINOR_OR_PATCH = ["version-update:semver-patch", "version-update:semver-minor"];
const RISK_TO_CIRCUIT = { low: "faible", medium: "moyen", high: "eleve", critical: "eleve" };

/**
 * Motifs CODEOWNERS → globs micromatch. Couvre les formes du fichier du dépôt :
 * `/chemin/` (dossier ancré), `/fichier` (fichier ancré), `/dossier/prefixe-*`.
 * Un motif sans `/` initial s'applique à tout niveau (`**\/motif`).
 */
export function parseCodeowners(text) {
  const globs = [];
  for (const raw of text.split("\n")) {
    const line = raw.replace(/#.*$/, "").trim();
    if (!line) continue;
    const [pattern, ...owners] = line.split(/\s+/);
    if (owners.length === 0) continue;
    let glob = pattern.startsWith("/") ? pattern.slice(1) : `**/${pattern}`;
    if (glob.endsWith("/")) glob += "**";
    globs.push({ pattern, glob });
  }
  return globs;
}

/**
 * Verdict pur : { circuit, reasons[] }. Le circuit est le plus élevé des chemins.
 * `paths` inclut l'ancien nom d'un fichier renommé.
 */
export function classifyCircuit(paths, ownershipEntries, codeownerGlobs) {
  const reasons = [];
  let level = 0;
  const raise = (circuit, reason) => {
    level = Math.max(level, CIRCUITS.indexOf(circuit));
    reasons.push({ circuit, ...reason });
  };
  if (paths.length === 0) raise("eleve", { code: "NO_FILES", path: null });
  for (const path of paths) {
    const zone = codeownerGlobs.find((c) => micromatch.isMatch(path, c.glob, { dot: true }));
    if (zone) {
      raise("eleve", { code: "CODEOWNERS_ZONE", path, detail: zone.pattern });
      continue;
    }
    const entry = findOwnershipMatch(path, ownershipEntries);
    if (!entry || entry.owner === "__unassigned__" || entry.domain === "UNKNOWN") {
      raise("eleve", { code: "UNCLASSIFIED", path });
      continue;
    }
    const circuit = RISK_TO_CIRCUIT[entry.risk];
    if (!circuit) {
      raise("eleve", { code: "RISK_UNREADABLE", path, detail: String(entry.risk) });
      continue;
    }
    raise(circuit, { code: `RISK_${entry.risk.toUpperCase()}`, path, detail: entry.glob });
  }
  return { circuit: CIRCUITS[level], reasons };
}

/** Types de montée déclarés par Dependabot dans son commit ; null si le bloc est absent ou illisible. */
export function bumpUpdateTypes(message) {
  const block = /^---\n(updated-dependencies:\n[\s\S]*?)^\.\.\.$/m.exec(message);
  if (!block) return null;
  try {
    const deps = yaml.load(block[1])["updated-dependencies"];
    return Array.isArray(deps) && deps.length > 0 ? deps.map((d) => d?.["update-type"] ?? null) : null;
  } catch {
    return null;
  }
}

/**
 * Classement d'une PR Dependabot. Seul le motif « chemin non classé » peut être ramené au circuit
 * moyen, et seulement pour les manifestes npm (montée mineure ou corrective) et le pin du WIKI.
 * Une zone CODEOWNERS, un risque high ou critical, une montée majeure restent au circuit élevé.
 * La PR doit venir de Dependabot de bout en bout : auteur, branche du dépôt, commits signés par
 * GitHub. Une mise à jour avec main par l'App du train est admise ; tout autre commit ne l'est pas.
 * L'auteur d'un commit ne suffit pas : fusionner une PR Dependabot par squash dans une autre branche
 * donne un commit signé à son nom, au message libre. Chaque poussée depuis la création de la branche
 * doit donc venir de Dependabot ou de l'App du train, et la dernière être la tête de la PR.
 * `pr` : { login, headRepo, baseRepo, headSha } ; `commits` : [{ login, committer, verified, parents,
 * message }] ; `pushes` : [{ type, actor, after }], de la plus récente à la plus ancienne.
 */
export function classifyDependabot(verdict, pr, commits, pushes) {
  if (pr.login !== DEPENDABOT || !pr.headRepo || pr.headRepo !== pr.baseRepo) return verdict;
  const birth = pushes.findIndex((p) => p.type === "branch_creation");
  if (birth === -1 || !pr.headSha || pushes[0].after !== pr.headSha) return verdict;
  if (!pushes.slice(0, birth + 1).every((p) => p.actor === DEPENDABOT || p.actor === TRAIN_APP)) return verdict;
  const own = commits.filter((c) => c.login === DEPENDABOT && c.committer === "web-flow" && c.verified === true && c.parents === 1);
  const train = commits.filter((c) => c.login === TRAIN_APP && c.committer === "web-flow" && c.verified === true && c.parents === 2);
  if (own.length === 0 || own.length + train.length !== commits.length) return verdict;

  const types = own.map((c) => bumpUpdateTypes(c.message));
  const npmOk = types.every((t) => t !== null && t.every((u) => MINOR_OR_PATCH.includes(u)));
  const wikiOnly = verdict.reasons.length === 1;
  const reasons = verdict.reasons.map((r) => {
    if (r.code !== "UNCLASSIFIED") return r;
    if (NPM_MANIFEST.test(r.path)) {
      return npmOk
        ? { circuit: "moyen", code: "DEPENDABOT_NPM", path: r.path }
        : { ...r, detail: "montée Dependabot majeure ou de type illisible" };
    }
    if (r.path === WIKI_PIN && wikiOnly) return { circuit: "moyen", code: "DEPENDABOT_WIKI", path: r.path };
    return r;
  });
  return { circuit: CIRCUITS[Math.max(...reasons.map((r) => CIRCUITS.indexOf(r.circuit)))], reasons };
}

function readLocal(rel) {
  return readFileSync(join(REPO_ROOT, rel), "utf8");
}

function prFiles(number) {
  const out = execFileSync(
    "gh",
    ["api", "--paginate", `repos/{owner}/{repo}/pulls/${number}/files`, "--jq", ".[] | [.filename, (.previous_filename // \"\")] | @tsv"],
    { encoding: "utf8" },
  );
  return out
    .split("\n")
    .filter(Boolean)
    .flatMap((line) => line.split("\t"))
    .filter(Boolean);
}

function ghLines(path, jq, ...flags) {
  const out = execFileSync("gh", ["api", ...flags, path, "--jq", jq], { encoding: "utf8" });
  return out.split("\n").filter(Boolean).map((line) => JSON.parse(line));
}

function prOrigin(number) {
  const root = `repos/{owner}/{repo}/pulls/${number}`;
  const [pr] = ghLines(root, "{login: .user.login, headRepo: .head.repo.full_name, baseRepo: .base.repo.full_name, headSha: .head.sha, headRef: .head.ref} | @json");
  if (pr.login !== DEPENDABOT) return { pr, commits: [], pushes: [] };
  const commits = ghLines(
    `${root}/commits`,
    ".[] | {login: .author.login, committer: .committer.login, verified: .commit.verification.verified, parents: (.parents | length), message: .commit.message} | @json",
    "--paginate",
  );
  const pushes = ghLines(
    `repos/{owner}/{repo}/activity?ref=${encodeURIComponent(`refs/heads/${pr.headRef}`)}&per_page=100`,
    ".[] | {type: .activity_type, actor: .actor.login, after: .after} | @json",
    "--paginate",
  );
  return { pr, commits, pushes };
}

function main(argv) {
  const pr = argv.indexOf("--pr");
  const files = argv.indexOf("--files");
  let paths;
  if (pr !== -1 && argv[pr + 1]) paths = prFiles(argv[pr + 1]);
  else if (files !== -1) paths = argv.slice(files + 1);
  else {
    console.error("usage: merge-circuit.mjs --pr <n> | --files <chemin>...");
    process.exit(2);
  }
  const ownership = yaml.load(readLocal(OWNERSHIP_PATH));
  if (!Array.isArray(ownership?.entries)) {
    console.error(`classification illisible : ${OWNERSHIP_PATH}`);
    process.exit(2);
  }
  let verdict = classifyCircuit([...new Set(paths)], ownership.entries, parseCodeowners(readLocal(CODEOWNERS_PATH)));
  if (pr !== -1 && process.env[AUTONOMY_FLAG] === "true" && verdict.circuit === "eleve") {
    const origin = prOrigin(argv[pr + 1]);
    verdict = classifyDependabot(verdict, origin.pr, origin.commits, origin.pushes);
  }
  console.log(JSON.stringify(verdict, null, 2));
}

if (process.argv[1] === fileURLToPath(import.meta.url)) main(process.argv.slice(2));
