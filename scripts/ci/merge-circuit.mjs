#!/usr/bin/env node
// Classe une PR dans l'un des trois circuits de fusion (décision 72 de l'owner).
//
//   faible : fusion automatique, CI verte ;
//   moyen  : CI verte et verdict GO de la revue Claude (décision 91), puis fusion automatique ;
//   eleve  : CI verte, deux revues techniques automatiques distinctes entre elles et de l'auteur
//            effectif, contrôles propres au risque (décision du 7 décembre 2026) ; les contextes
//            STOP et mécanisme restent réservés à l'owner.
//
//   node scripts/ci/merge-circuit.mjs --files <chemin>...   classe des chemins (arbre courant)
//   node scripts/ci/merge-circuit.mjs --pr <n>              classe une PR (gh, lecture seule)
//   node scripts/ci/merge-circuit.mjs --collect --repo <o/r> --pr <n> --head <sha40>
//                                                           preuves d'admission (gh api, GET seuls)
//   node scripts/ci/merge-circuit.mjs --admit <preuves.json>  décision GO/HOLD (calcul pur)
//
// Sources réutilisées, sans copie : le risque par chemin vient de
// `.spec/00-canon/repository-registry/ownership.yaml` (résolution par `findOwnershipMatch`
// de `scripts/registry/check-new-files.js`), les zones réservées viennent de `.github/CODEOWNERS`.
// Tout doute vaut le circuit élevé : chemin non classé, domaine inconnu, risque illisible.
// Ce script ne fusionne rien et n'arme aucune fusion : il imprime un verdict JSON.
// Le workflow qui le lit est préparé à part et appliqué par l'owner.
import { execFileSync } from "node:child_process";
import { createHash } from "node:crypto";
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

// ─── Admission (mandat merge-governance 2026-12-07, décision de l'owner du 7 décembre) ──────────
// La décision de fusion automatique est un calcul pur sur des preuves relues par l'API, en lecture
// seule, avec le code et la politique de la base protégée. Toute preuve absente, périmée, invalide
// ou contradictoire vaut HOLD.
//   faible : CI déterministe complète (les 15 contextes requis, porte du circuit comprise) ;
//   moyen  : idem + une revue technique automatique qualifiée ;
//   élevé  : idem + DEUX revues techniques automatiques qualifiées, de fournisseurs distincts entre
//            eux (identifiant, principal d'exécution, famille) et distincts de l'auteur effectif,
//            + contrôles propres au risque. Aucune approbation humaine systématique : la revue de
//            l'owner n'est jamais comptée comme revue automatique.
// Une revue est qualifiée seulement si son fournisseur est déclaré par la politique de la base et
// que sa preuve est un contrôle produit par ce fournisseur (App, chemin du workflow, événement),
// lié à cette PR et à cette tête, conclu « success ». L'auteur effectif n'est jamais le compte qui
// ouvre la PR (un compte App n'est pas une provenance) ni une mention du commit : il faut une
// attestation d'un producteur déclaré par la base ; sans elle, moyen et élevé restent HOLD.
// Une PR qui touche le mécanisme ou une zone STOP n'est jamais admise ici : ces contextes restent
// réservés à l'owner. Ce code ne fusionne, n'arme et ne désarme rien ; dans le candidat
// « simulation seule », aucun workflow ne consomme sa décision pour agir (rapport du mandat).
const CI_WORKFLOW = ".github/workflows/ci.yml";
const CIRCUIT_WORKFLOW = ".github/workflows/merge-circuits.yml";
const RELAY_WORKFLOW = ".github/workflows/merge-circuits-relais.yml";

export const ADMISSION_POLICY = {
  version: "2026-12-07.3",
  owner: "ak125",
  baseRef: "main",
  maxFiles: 3000, // au-delà, l'API des fichiers d'une PR est tronquée
  trustedApp: "github-actions",
  // Exécutions non exigées : terminées et sans échec (un job filtré par chemin est sauté).
  otherOkConclusions: ["success", "neutral", "skipped"],
  // Les 15 contextes requis de la protection de `main` (docs/audit/mandat-ar-20261116/releve-ci.md
  // §5, plus la porte du circuit) : nom exact, produits par leur workflow sur ces événements. Seul
  // « success » vaut réussite ; absent, sauté, neutre, en cours ou en échec = HOLD. Aucun autre job
  // ne remplace un nom attendu (pas de substitut de matrice). La porte « 🚦 Circuit de fusion » est
  // exigée comme les autres, sans circularité : son job n'appelle jamais l'admission ; seul le
  // relais, qui part quand ce run est terminé, l'appelle, et ses propres contrôles ne sont pas requis.
  requiredChecks: [
    { name: "🔒 DEV Safety (Blocking)", path: ".github/workflows/validator-dev-safety-observe.yml", events: ["pull_request"] },
    { name: "🔬 CodeQL Scan (javascript-typescript)", path: ".github/workflows/codeql.yml", events: ["pull_request"] },
    ...["⬣ ESLint", "ʦ TypeScript", "🧪 Backend Tests", "🧪 Frontend Tests", "🔒 Security Audit",
      "🔒 Core Build Only", "🛡️ Import Firewall", "🛡️ RPC Safety Gate", "🛡️ ADR-010 Governance",
      "🔐 Secrets Detection", "🗄️ Migration Safety"].map((name) => ({ name, path: CI_WORKFLOW, events: ["pull_request"] })),
    { name: "🧾 DoD self-evaluation present", path: ".github/workflows/pr-dod-gate.yml", events: ["pull_request", "pull_request_review"] },
    { name: "🚦 Circuit de fusion", path: CIRCUIT_WORKFLOW, events: ["pull_request_target", "pull_request_review"] },
  ],
  // Fournisseurs de revue technique automatique. `principal` = identité d'exécution ; `family` =
  // famille de modèle. Seul pull_request_target exécute le workflow de la base.
  reviewProviders: [
    { id: "claude-review", family: "anthropic-claude", principal: "github-actions:merge-circuits.yml#claude-review",
      check: { name: "🤖 Revue Claude (circuits moyen et élevé)", path: CIRCUIT_WORKFLOW, events: ["pull_request_target"] } },
    { id: "codex-controleur", family: "openai-codex", principal: "codex-controleur@machine-dev", available: false,
      reason: "lecture seule, revue post-fusion depuis un clone du DEV : aucun transport authentifié vers Actions ni attestation vérifiable (scripts/ops/codex-controleur/README.md)" },
  ],
  reviewsRequired: { faible: 0, moyen: 1, eleve: 2 },
  // Producteur de l'attestation de développement (principal et famille de l'auteur effectif) :
  // aucun n'existe ; null ⇒ HOLD AUTHOR_PROVENANCE_UNATTESTED pour moyen et élevé.
  developmentAttestation: null,
  // Étiquettes qui lèvent une garde de la CI (échappatoire humaine) : jamais d'admission automatique.
  overrideLabels: ["r-seo-09-override", "dependabot-hold"],
  // Contrôles du mécanisme lui-même : hors de la règle « toute autre exécution ».
  // Candidat « simulation seule » : aucun job d'App, d'armement ni de désarmement n'existe.
  selfChecks: {
    [CIRCUIT_WORKFLOW]: ["Calcul du circuit"],
    [RELAY_WORKFLOW]: ["Décision du relais (code de main)"],
  },
  // Une PR ne change ni sa propre admission ni les producteurs de ses preuves.
  mechanismGlobs: [
    ".github/**", "scripts/ci/**", "scripts/registry/check-new-files.js",
    ".spec/00-canon/repository-registry/ownership.yaml", ".claude/governance/**",
    ".claude/settings.json", "workspaces/*/.claude/settings.json", "scripts/claude-hooks/**", ".husky/**",
    // Définition des contrôles requis hors code produit : scripts et configurations qu'ils
    // exécutent, manifestes dont `npm run lint|typecheck|test|build` lit les commandes.
    "scripts/lint/**", "scripts/audit/**", "scripts/governance/**", ".gitleaks.toml", ".gitleaksignore",
    ".ast-grep/**", "sgconfig.yml", "turbo.json", ".npmrc", "package.json", "**/package.json",
    "**/eslint.config.*", "**/.eslintrc*", "**/jest.config.*", "**/vitest.config.*", "**/tsconfig*.json",
  ],
  // Zones STOP de CLAUDE.md (invariant 9) : accord nominatif, donc jamais d'admission automatique.
  // Les migrations y sont toutes : RLS et irréversibilité ne se lisent pas au chemin.
  stopGlobs: [
    "backend/src/modules/payments/**", "**/*paybox*", "**/*systempay*", "**/*cyberplus*",
    "backend/src/modules/pricing/**", "backend/src/modules/products/services/pricing.service.ts",
    "backend/src/modules/products/services/stock.service.ts", "backend/src/modules/admin/services/working-stock.service.ts",
    "backend/src/database/services/piece-price-data.service.ts",
    "backend/src/modules/cart/**", "backend/src/modules/orders/**", "backend/src/database/services/cart-data.service.ts",
    "backend/supabase/migrations/**", "docker-compose.prod.yml", "docker-compose.caddy.yml", "config/caddy/**", "Dockerfile",
  ],
  // Contrôles propres au risque, en plus des 15 (CodeQL et Security Audit y sont déjà) : présents
  // même s'ils sont filtrés par chemins, produits par leur workflow, conclus « success ».
  riskControls: [
    { globs: ["frontend/app/routes/**", "backend/src/modules/seo/**"],
      checks: [{ name: "url-immutability", path: ".github/workflows/seo-url-immutability.yml", events: ["pull_request"] }] },
  ],
};

function deepFreeze(o) {
  for (const v of Object.values(o)) if (v && typeof v === "object" && !Object.isFrozen(v)) deepFreeze(v);
  return Object.freeze(o);
}
deepFreeze(ADMISSION_POLICY);

export function policyDigest(policy = ADMISSION_POLICY) {
  return createHash("sha256").update(JSON.stringify(policy)).digest("hex");
}

const SHA40 = /^[0-9a-f]{40}$/;
const isObj = (v) => v !== null && typeof v === "object" && !Array.isArray(v);

/** Forme minimale des preuves ; toute violation = HOLD INVALID_EVIDENCE, sans autre calcul. */
function evidenceProblems(e) {
  const p = [];
  if (!isObj(e)) return ["preuves absentes"];
  for (const k of ["repo", "expected_head_sha", "base_head_sha", "policy_version"]) if (typeof e[k] !== "string") p.push(k);
  if (!isObj(e.pr)) p.push("pr");
  else {
    for (const k of ["state", "base_ref", "base_repo", "base_sha", "head_sha", "head_repo", "author"]) if (typeof e.pr[k] !== "string") p.push(`pr.${k}`);
    if (!Number.isInteger(e.pr.number)) p.push("pr.number");
    if (typeof e.pr.draft !== "boolean") p.push("pr.draft");
    if (!Number.isInteger(e.pr.changed_files)) p.push("pr.changed_files");
    if (!Array.isArray(e.pr.labels)) p.push("pr.labels");
  }
  if (!Array.isArray(e.files) || !e.files.every((f) => isObj(f) && typeof f.filename === "string")) p.push("files");
  if (!Array.isArray(e.check_runs) || !e.check_runs.every((c) => isObj(c) && typeof c.name === "string" && Number.isInteger(c.id))) p.push("check_runs");
  if (!Array.isArray(e.reviews) || !e.reviews.every((r) => isObj(r) && typeof r.user === "string")) p.push("reviews");
  return p;
}

/**
 * Décision pure : { decision: "GO" | "HOLD", circuit, holds[], ignored[], reviewers[], author_provenance,
 * opened_by, simulated, policy_version, policy_sha256 }.
 * `ctx` = { ownershipEntries, codeownerGlobs, policy? }, lus sur la base protégée par l'appelant.
 * `ctx.policy` n'existe que pour le banc de test (`simulated: true`) : la ligne de commande ne
 * l'expose pas, une PR ne peut donc pas déclarer ses propres fournisseurs ni ses propres preuves.
 */
export function evaluateAdmission(evidence, ctx) {
  const policy = ctx.policy ?? ADMISSION_POLICY;
  const holds = [];
  const ignored = [];
  const hold = (code, detail = null) => holds.push({ code, detail });
  let reviewers = [];
  let author = null;
  const out = (circuit) => ({
    decision: holds.length === 0 ? "GO" : "HOLD", circuit, head_sha: evidence?.expected_head_sha ?? null,
    pr: evidence?.pr?.number ?? null, holds, ignored,
    reviewers: reviewers.map(({ id, family, principal }) => ({ id, family, principal })),
    author_provenance: author ?? "non attestée",
    opened_by: evidence?.pr?.author ?? null, // compte d'ouverture : jamais une preuve de provenance
    simulated: policy !== ADMISSION_POLICY, policy_version: policy.version, policy_sha256: policyDigest(policy),
  });

  const bad = evidenceProblems(evidence);
  if (bad.length) {
    hold("INVALID_EVIDENCE", bad.join(", "));
    return out(null);
  }
  const { pr } = evidence;
  const head = evidence.expected_head_sha;
  if (evidence.policy_version !== policy.version) hold("POLICY_MISMATCH", `${evidence.policy_version} ≠ ${policy.version}`);
  if (pr.base_repo !== evidence.repo) hold("REPO_MISMATCH", pr.base_repo);
  if (pr.head_repo !== evidence.repo) hold("FORK", pr.head_repo);
  if (!SHA40.test(head) || pr.head_sha !== head) hold("STALE_HEAD", `attendu ${head}, PR ${pr.head_sha}`);
  if (pr.state !== "open") hold("NOT_OPEN", pr.state);
  if (pr.draft) hold("DRAFT");
  if (pr.base_ref !== policy.baseRef) hold("BASE_NOT_MAIN", pr.base_ref);
  // Nouvelle base : la PR doit être construite sur la tête actuelle de la base.
  if (!SHA40.test(pr.base_sha) || pr.base_sha !== evidence.base_head_sha) hold("STALE_BASE", `PR sur ${pr.base_sha}, base en ${evidence.base_head_sha}`);

  // Énumération complète des chemins, anciens noms compris.
  if (pr.changed_files >= policy.maxFiles || evidence.files.length !== pr.changed_files) {
    hold("INCOMPLETE_FILES", `${evidence.files.length} listés / ${pr.changed_files} annoncés`);
  }
  const paths = [...new Set(evidence.files.flatMap((f) => [f.filename, f.previous_filename].filter(Boolean)))];
  const { circuit } = classifyCircuit(paths, ctx.ownershipEntries, ctx.codeownerGlobs);
  // Le circuit est recalculé ici, sans étiquette (aucun workflow n'en pose plus) ; une étiquette
  // `circuit:*` présente qui contredit ce calcul, ou plusieurs, est une donnée falsifiée : HOLD.
  const labels = pr.labels.filter((l) => typeof l === "string" && l.startsWith("circuit:")).map((l) => l.slice(8));
  if (labels.length > 1 || (labels.length === 1 && labels[0] !== circuit)) hold("CLASSIFICATION_MISMATCH", `étiquette ${labels.join(",")}, calcul ${circuit}`);
  const match = (globs) => paths.filter((p) => micromatch.isMatch(p, globs, { dot: true }));
  for (const p of match(policy.mechanismGlobs)) hold("MECHANISM_CHANGE", p);
  for (const p of match(policy.stopGlobs)) hold("STOP_ZONE", p);
  for (const l of pr.labels.filter((x) => policy.overrideLabels.includes(x))) hold("OVERRIDE_LABEL", l);

  if (pr.mergeable === false || pr.mergeable_state === "dirty") hold("CONFLICT");
  else if (pr.mergeable !== true) hold("MERGEABILITY_UNKNOWN", String(pr.mergeable_state ?? pr.mergeable));
  else if (pr.mergeable_state === "behind") hold("BEHIND_BASE");

  // ─── Contrôles. Producteur = App + chemin du workflow + événement + tête du run ; liaison = le
  // run porte cette PR. `run.pull_requests[]` reflète l'état COURANT de la PR (observation réelle du
  // 2026-12-07, run 47211778532) : la tête de l'événement est `run.head_sha`, jamais celle de la liste.
  const runs = evidence.check_runs;
  for (const c of runs) if (c.head_sha !== head) hold("CHECK_HEAD_MISMATCH", `${c.name} sur ${c.head_sha}`);
  const producer = (c) => `${c.app}|${c.run?.path ?? ""}|${c.run?.event ?? ""}`;
  const fromProducer = (c, chk) =>
    c.name === chk.name && c.app === policy.trustedApp && c.head_sha === head && isObj(c.run)
    && c.run.head_sha === head && c.run.path === chk.path && chk.events.includes(c.run.event);
  const bound = (c) => Array.isArray(c.run.pull_requests) && c.run.pull_requests.some((p) => isObj(p) && p.number === pr.number);
  const latest = (list) => list.reduce((a, c) => (a === null || c.id > a.id ? c : a), null);

  /**
   * Un contrôle attendu : la dernière exécution du bon producteur, liée à la PR, est « success ».
   * Un homonyme d'un autre producteur qui conclut autrement (hors « skipped ») la contredit.
   * Renvoie { last, problems[], contradictions[] } ; l'appelant décide de ce qui devient HOLD.
   */
  const assess = (chk, codes) => {
    const problems = [];
    const contradictions = [];
    const own = runs.filter((c) => fromProducer(c, chk));
    for (const c of own.filter((x) => !bound(x))) problems.push({ code: "RUN_NOT_BOUND", detail: `${chk.name} : run ${c.run.id ?? "?"} sans PR #${pr.number}` });
    const last = latest(own.filter(bound));
    if (!last) problems.push({ code: codes.missing, detail: chk.name });
    else if (last.status !== "completed") problems.push({ code: codes.pending, detail: chk.name });
    else if (last.conclusion !== "success") problems.push({ code: codes.failed, detail: `${chk.name} = ${last.conclusion}` });
    for (const c of runs.filter((x) => x.name === chk.name && !fromProducer(x, chk))) {
      if (c.status === "completed" && c.conclusion !== "skipped" && c.conclusion !== last?.conclusion) {
        contradictions.push({ code: "CONTRADICTORY_EVIDENCE", detail: `${c.name} : ${producer(c)} = ${c.conclusion}` });
      } else ignored.push({ code: "UNTRUSTED_PRODUCER", detail: `${c.name} : ${producer(c)}` });
    }
    return { last: problems.length ? null : last, problems, contradictions };
  };
  const demand = (chk, codes) => {
    const r = assess(chk, codes);
    for (const h of [...r.problems, ...r.contradictions]) hold(h.code, h.detail);
    return r.last;
  };

  const CI = { missing: "CI_MISSING", pending: "CI_INCOMPLETE", failed: "CI_NOT_SUCCESS" };
  const GATE = { missing: "GATE_MISSING", pending: "GATE_PENDING", failed: "GATE_NOT_SUCCESS" };
  for (const chk of policy.requiredChecks) demand(chk, chk.path === CIRCUIT_WORKFLOW ? GATE : CI);

  // Contrôles propres au risque.
  const riskChecks = policy.riskControls.filter((rc) => match(rc.globs).length > 0).flatMap((rc) => rc.checks);
  for (const chk of riskChecks) demand(chk, { missing: "RISK_CHECK_MISSING", pending: "RISK_CHECK_PENDING", failed: "RISK_CHECK_NOT_SUCCESS" });

  // Toute autre exécution sur la tête : terminée et sans échec (CI déterministe complète).
  const expected = new Set([...policy.requiredChecks, ...riskChecks, ...policy.reviewProviders.filter((p) => p.check).map((p) => p.check),
    ...(policy.developmentAttestation ? [policy.developmentAttestation.check] : [])].map((c) => c.name));
  const self = (c) => c.app === policy.trustedApp && (policy.selfChecks[c.run?.path] ?? []).includes(c.name);
  const groups = new Map();
  for (const c of runs.filter((x) => x.head_sha === head && !self(x) && !expected.has(x.name))) {
    const k = `${c.name}|${producer(c)}`;
    groups.set(k, latest([groups.get(k) ?? null, c].filter(Boolean)));
  }
  for (const [k, c] of groups) {
    if (c.status !== "completed") hold("CI_INCOMPLETE", k);
    else if (!policy.otherOkConclusions.includes(c.conclusion)) hold("CHECK_FAILED", `${k} = ${c.conclusion}`);
  }

  // ─── Revues humaines : jamais comptées comme revue automatique. La dernière revue décisive de
  // l'owner, quel que soit son commit, reste un refus si elle demande des changements : un push
  // ne lève pas le veto, seule une approbation ou un rejet de cette revue le lève.
  for (const r of evidence.reviews) ignored.push({ code: "HUMAN_REVIEW_NOT_COUNTED", detail: `${r.user} (${r.state})` });
  const ownerLast = evidence.reviews.filter((r) => r.user === policy.owner
    && ["APPROVED", "CHANGES_REQUESTED", "DISMISSED"].includes(r.state)).at(-1);
  if (ownerLast?.state === "CHANGES_REQUESTED") hold("OWNER_CHANGES_REQUESTED", ownerLast.commit_id ?? head);
  // Toute attestation portée par un contrôle qui n'est pas le producteur déclaré est ignorée.
  const da = policy.developmentAttestation;
  for (const c of runs.filter((x) => x.attestation !== undefined && !(da && fromProducer(x, da.check)))) {
    ignored.push({ code: "UNTRUSTED_ATTESTATION", detail: `${c.name} : ${producer(c)}` });
  }

  // ─── Revues techniques automatiques et provenance du développement.
  const need = policy.reviewsRequired[circuit] ?? Number.POSITIVE_INFINITY;
  if (need > 0) {
    if (!da) hold("AUTHOR_PROVENANCE_UNATTESTED", "aucun producteur d'attestation de développement dans la politique de la base");
    else {
      const last = demand(da.check, { missing: "AUTHOR_PROVENANCE_MISSING", pending: "AUTHOR_PROVENANCE_PENDING", failed: "AUTHOR_PROVENANCE_NOT_SUCCESS" });
      const a = last?.attestation;
      if (last && isObj(a) && typeof a.principal === "string" && a.principal && typeof a.family === "string" && a.family) {
        author = { principal: a.principal, family: a.family };
      } else if (last) hold("AUTHOR_PROVENANCE_INVALID", da.check.name);
    }
    const chosen = [];
    const notQualified = [];
    for (const p of policy.reviewProviders) {
      if (p.available === false || !p.check) {
        notQualified.push({ code: "PROVIDER_UNAVAILABLE", detail: `${p.id} : ${p.reason ?? "indisponible"}` });
        continue;
      }
      const r = assess(p.check, { missing: "REVIEW_MISSING", pending: "REVIEW_PENDING", failed: "REVIEW_NOT_GO" });
      for (const h of r.contradictions) hold(h.code, h.detail);
      if (!r.last) { notQualified.push(...r.problems); continue; }
      if (author && (p.principal === author.principal || p.family === author.family)) {
        notQualified.push({ code: "SELF_REVIEW_EXCLUDED", detail: `${p.id} : ${p.principal} / ${p.family} = auteur` });
        continue;
      }
      if (chosen.some((q) => q.id === p.id || q.principal === p.principal || q.family === p.family)) {
        notQualified.push({ code: "REVIEWER_NOT_DISTINCT", detail: `${p.id} : même identifiant, principal ou famille qu'un fournisseur retenu` });
        continue;
      }
      chosen.push(p);
    }
    reviewers = chosen.slice(0, need);
    if (chosen.length < need) {
      hold("REVIEWS_INSUFFICIENT", `${chosen.length}/${need} revue(s) automatique(s) qualifiée(s) pour le circuit ${circuit}`);
      for (const h of notQualified) hold(h.code, h.detail);
    } else ignored.push(...notQualified);
  }
  return out(circuit);
}


function readLocal(rel) {
  return readFileSync(join(REPO_ROOT, rel), "utf8");
}

/** Lecture seule : toute requête passe par `gh api` en GET (aucune option -X, -f, -F, --input). */
function ghJsonLines(path, jq) {
  const out = execFileSync("gh", ["api", "--paginate", path, "--jq", jq], { encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
  return out.split("\n").filter(Boolean).map((l) => JSON.parse(l));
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

/** Collecte des preuves d'admission, en lecture seule. Une panne d'API remonte (statut 2 : HOLD). */
export function collectEvidence(repo, number, head) {
  if (!SHA40.test(head)) throw new Error(`SHA de tête invalide : ${head}`);
  const [p] = ghJsonLines(`repos/${repo}/pulls/${number}`, "{number, state, draft, base_ref: .base.ref, base_repo: .base.repo.full_name, base_sha: .base.sha, head_sha: .head.sha, head_repo: (.head.repo.full_name // \"\"), author: .user.login, changed_files, mergeable, mergeable_state, labels: [.labels[].name]}");
  const [base] = ghJsonLines(`repos/${repo}/git/ref/heads/${ADMISSION_POLICY.baseRef}`, "{sha: .object.sha}");
  const files = ghJsonLines(`repos/${repo}/pulls/${number}/files?per_page=100`, ".[] | {filename, previous_filename}");
  const checks = ghJsonLines(`repos/${repo}/commits/${head}/check-runs?per_page=100&filter=all`, ".check_runs[] | {id, name, status, conclusion, head_sha, app: .app.slug, details_url}");
  const runIds = [...new Set(checks.map((c) => /\/actions\/runs\/(\d+)\//.exec(c.details_url ?? "")?.[1]).filter(Boolean))];
  // Liaison : seul le numéro de PR est repris de `pull_requests[]` (état courant de la PR) ; la tête
  // de l'événement est `head_sha` du run. Aucune attestation n'est lue : aucun producteur n'existe.
  // `details_url` ne fait que désigner un run candidat : le contrôle n'y est rattaché que si son
  // identifiant est celui d'un job de ce run (un job Actions et son contrôle partagent l'identifiant).
  const runs = new Map(runIds.map((id) => [id, {
    run: ghJsonLines(`repos/${repo}/actions/runs/${id}`, "{id, path, event, head_sha, pull_requests: [.pull_requests[] | {number}]}")[0],
    jobs: new Set(ghJsonLines(`repos/${repo}/actions/runs/${id}/jobs?per_page=100&filter=all`, ".jobs[] | {id}").map((j) => j.id)),
  }]));
  const check_runs = checks.map(({ details_url, ...c }) => {
    const id = /\/actions\/runs\/(\d+)\//.exec(details_url ?? "")?.[1];
    const r = c.app === "github-actions" && id ? runs.get(id) : undefined;
    return { ...c, run: r?.run && r.jobs.has(c.id) ? r.run : null };
  });
  const reviews = ghJsonLines(`repos/${repo}/pulls/${number}/reviews?per_page=100`, ".[] | {user: (.user.login // \"\"), state, commit_id}");
  return { repo, expected_head_sha: head, base_head_sha: base?.sha ?? null, policy_version: ADMISSION_POLICY.version, pr: p, files, check_runs, reviews };
}

function loadBase() {
  const ownership = yaml.load(readLocal(OWNERSHIP_PATH));
  if (!Array.isArray(ownership?.entries)) {
    console.error(`classification illisible : ${OWNERSHIP_PATH}`);
    process.exit(2);
  }
  return { ownershipEntries: ownership.entries, codeownerGlobs: parseCodeowners(readLocal(CODEOWNERS_PATH)) };
}

function main(argv) {
  const arg = (name) => (argv.indexOf(name) === -1 ? undefined : argv[argv.indexOf(name) + 1]);
  if (argv.includes("--collect")) {
    // --collect --repo o/r --pr <n> --head <sha40> : preuves JSON sur la sortie standard.
    const [repo, pr, head] = [arg("--repo"), Number(arg("--pr")), arg("--head") ?? ""];
    if (!repo || !Number.isInteger(pr)) {
      console.error("usage: merge-circuit.mjs --collect --repo <o/r> --pr <n> --head <sha40>");
      process.exit(2);
    }
    console.log(JSON.stringify(collectEvidence(repo, pr, head), null, 2));
    return;
  }
  if (argv.includes("--admit")) {
    // --admit <preuves.json> : décision JSON ; le statut est 0 que la décision soit GO ou HOLD.
    const file = arg("--admit");
    let evidence = null;
    try { evidence = JSON.parse(readFileSync(file, "utf8")); } catch { /* preuves illisibles : HOLD */ }
    console.log(JSON.stringify(evaluateAdmission(evidence, loadBase()), null, 2));
    return;
  }
  const pr = argv.indexOf("--pr");
  const files = argv.indexOf("--files");
  let paths;
  if (pr !== -1 && argv[pr + 1]) paths = prFiles(argv[pr + 1]);
  else if (files !== -1) paths = argv.slice(files + 1);
  else {
    console.error("usage: merge-circuit.mjs --pr <n> | --files <chemin>... | --collect … | --admit <preuves.json>");
    process.exit(2);
  }
  const base = loadBase();
  const verdict = classifyCircuit([...new Set(paths)], base.ownershipEntries, base.codeownerGlobs);
  console.log(JSON.stringify(verdict, null, 2));
}

if (process.argv[1] === fileURLToPath(import.meta.url)) main(process.argv.slice(2));
