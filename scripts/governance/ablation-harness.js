#!/usr/bin/env node
/**
 * scripts/governance/ablation-harness.js — harnais d'essai des instructions d'agents.
 *
 * Reprend le protocole éprouvé par les mandats GT, GZ, HA et HD (lot 8) et sert
 * l'étape 3 du skill amk-no-prose (ablation à l'aveugle). Le cœur ne dépend
 * d'aucun framework applicatif : il manipule git, le CLI claude et des fichiers.
 *
 *   base      dépôt nu d'un seul commit sans parent (historique fermé), un par condition
 *   seal      valide le protocole puis le scelle (sha256 + date) ; refusé après le premier essai
 *   verify    rejoue les empreintes scellées
 *   restaurer après un harnais tué en cours d'essai : droits des dossiers masqués rendus, verrou retiré
 *   run       un essai : sceau, budget et versions vérifiés, dépôt propre à l'essai, isolation
 *             préenregistrée, claude -p, collecte, validité technique, sondes, meta.json
 *   extract   mesures d'une trace : tours, tokens, coût, durée, fichiers lus,
 *             écritures hors worktree, lectures de l'historique git, fuites
 *   blind     copies anonymisées des essais valides + table de correspondance tenue à part
 *   summarize sceau vérifié, médianes des essais valides et règle préenregistrée
 *
 * Trois issues par essai : réussi, échec fonctionnel (score compté), techniquement
 * invalide (score null, jamais compté). Une décision exige le nombre préenregistré
 * d'essais valides dans chaque condition.
 *
 * Limite : tout tourne sous le même utilisateur. Le sceau et le journal révèlent une
 * modification, ils ne l'empêchent pas à qui peut écrire dans ces dossiers.
 *
 * Usage : node scripts/governance/ablation-harness.js <commande> [options]  (--help)
 * Sorties JSON sur stdout. Codes : 0 ok, 1 contrôle en échec, 2 usage ou erreur.
 */
"use strict";

const fs = require("fs");
const os = require("os");
const path = require("path");
const crypto = require("crypto");
const { execFileSync, spawnSync } = require("child_process");

const CLEAN_ENV_KEYS = ["HOME", "PATH", "USER", "LOGNAME", "SHELL", "LANG", "TERM"];

function git(args, opts = {}) {
  return execFileSync("git", args, { encoding: "utf8", stdio: ["ignore", "pipe", "pipe"], ...opts }).trim();
}

function sha256File(file) {
  return crypto.createHash("sha256").update(fs.readFileSync(file)).digest("hex");
}

function median(values) {
  const v = values.filter((x) => typeof x === "number" && Number.isFinite(x)).sort((a, b) => a - b);
  if (!v.length) return null;
  const m = Math.floor(v.length / 2);
  return v.length % 2 ? v[m] : (v[m - 1] + v[m]) / 2;
}

/* ---------- base : dépôt sans historique ---------- */

/** Entrées d'un arbre, [mode type sha, chemin] ; -z rend les noms bruts, accents compris. */
function entreesArbre(gitDir, commit) {
  const brut = execFileSync("git", ["--git-dir", gitDir, "ls-tree", "-r", "-z", "--full-tree", commit], { maxBuffer: 1 << 28 });
  const texte = new TextDecoder("utf-8", { fatal: true }).decode(brut); // un nom illisible arrête tout plutôt que d'être altéré
  return texte.split("\0").filter(Boolean).map((l) => [l.slice(0, l.indexOf("\t")), l.slice(l.indexOf("\t") + 1)]);
}

/**
 * Construit dans outDir un dépôt nu dont l'unique commit, sans parent, porte
 * l'arbre de ref (restreint à paths si donné), avec des fichiers remplacés
 * (put : {chemin: fichier local}), fichiers ou dossiers retirés (drop). git log / git show n'y
 * rendent donc que le texte de la condition.
 */
function buildBase({ repo, ref, outDir, paths = [], put = {}, drop = [], message = "base" }) {
  if (fs.existsSync(outDir)) throw new Error("existe déjà : " + outDir);
  for (const src of Object.values(put)) if (!fs.existsSync(src)) throw new Error("fichier --put absent : " + src);
  // Résoudre la ref dans le dépôt donné : dans un worktree lié, HEAD n'est pas
  // celui du dépôt commun (défaut vu au mandat HF : base bâtie sur le mauvais commit).
  const sourceCommit = git(["-C", repo, "rev-parse", "--verify", ref + "^{commit}"]);
  git(["init", "-q", "--bare", outDir]);
  const objects = path.join(git(["rev-parse", "--path-format=absolute", "--git-common-dir"], { cwd: repo }), "objects");
  const alt = path.join(outDir, "objects", "info", "alternates");
  fs.writeFileSync(alt, objects + "\n");
  const index = path.join(outDir, "tmp-index");
  const env = { ...process.env, GIT_INDEX_FILE: index, GIT_DIR: outDir };
  try {
    const arbre = entreesArbre(path.join(objects, ".."), sourceCommit);
    for (const [option, liste] of [["--drop", drop], ["--path", paths]]) {
      const vain = liste.find((d) => !arbre.some(([, p]) => sousChemin(p, d)));
      if (vain) throw new Error(option + " ne correspond à rien dans " + ref + " : " + vain);
    }
    const entries = arbre
      .filter(([, p]) => !drop.some((d) => sousChemin(p, d)) && !Object.hasOwn(put, p) && (!paths.length || !p.includes("/") || paths.some((d) => sousChemin(p, d))));
    execFileSync("git", ["update-index", "-z", "--index-info"], { env, input: entries.map(([meta, p]) => meta + "\t" + p + "\0").join("") });
    for (const [dest, src] of Object.entries(put)) {
      const blob = execFileSync("git", ["hash-object", "-w", src], { env, encoding: "utf8" }).trim();
      execFileSync("git", ["update-index", "--add", "--cacheinfo", "100644," + blob + "," + dest], { env });
    }
    const tree = execFileSync("git", ["write-tree"], { env, encoding: "utf8" }).trim();
    const cenv = { ...env, GIT_AUTHOR_NAME: "harnais", GIT_AUTHOR_EMAIL: "harnais@localhost", GIT_COMMITTER_NAME: "harnais", GIT_COMMITTER_EMAIL: "harnais@localhost", GIT_AUTHOR_DATE: "2000-01-01T00:00:00Z", GIT_COMMITTER_DATE: "2000-01-01T00:00:00Z" };
    const commit = execFileSync("git", ["commit-tree", tree, "-m", message], { env: cenv, encoding: "utf8" }).trim();
    git(["--git-dir", outDir, "update-ref", "refs/heads/base", commit]);
    git(["--git-dir", outDir, "repack", "-a", "-d", "-q"]);
  } catch (e) {
    fs.rmSync(outDir, { recursive: true, force: true }); // pas de base à moitié construite
    throw e;
  } finally {
    fs.rmSync(alt, { force: true });
    fs.rmSync(index, { force: true });
  }
  const commit = git(["--git-dir", outDir, "rev-parse", "refs/heads/base"]);
  const count = git(["--git-dir", outDir, "rev-list", "--count", "--all"]);
  git(["--git-dir", outDir, "fsck", "--no-progress"]);
  return { base_git: outDir, base_commit: commit, commits: Number(count), source_commit: sourceCommit };
}

/* ---------- protocole ---------- */

const PROTOCOLE = "protocole.json";
const SCEAU = "SCELLEMENT.sha256";
const SCEAU_DATE = "SCELLEMENT.date";
const PREMIER_ESSAI = "SCELLEMENT.premier-essai.json";
const JOURNAL = "journal.jsonl";
const VERROU = "essai-en-cours.lock";
const ISOLATIONS = ["bwrap", "masquage"];
// Posées par le harnais à partir du protocole : les redonner en extra_args créerait deux vérités.
const ARGS_RESERVES = ["-p", "--print", "--model", "--max-turns", "--max-budget-usd", "--output-format", "--setting-sources", "--strict-mcp-config", "--resume", "--continue", "--no-session-persistence"];

// Options libres : celles-ci, à ces valeurs. Aucune n'élargit les permissions, les dossiers, les outils ni les connecteurs.
const ARGS_ADMIS = { "--permission-mode": ["auto", "manual", "plan"], "--permission-prompts": ["none"], "--effort": ["low", "medium", "high", "xhigh", "max"] };
const CLAUDE_CLES = ["bin", "model", "version", "max_turns", "timeout_s", "max_budget_usd", "extra_args", "transcripts_root"];

/** extra_args : suite de couples option, valeur. */
function argsRefuses(args) {
  const e = [];
  for (let i = 0; i < args.length; i += 2) {
    const [a, v] = [String(args[i]), args[i + 1]];
    if (ARGS_RESERVES.includes(a.split("=")[0])) e.push("extra_args réservés au harnais : " + a);
    else if (!Object.hasOwn(ARGS_ADMIS, a) || !ARGS_ADMIS[a].includes(v)) e.push("extra_args non admis : " + a + " " + v + " (admis : " + Object.keys(ARGS_ADMIS).map((k) => k + " " + ARGS_ADMIS[k].join("|")).join(", ") + ")");
  }
  return e;
}

const positif = (x) => typeof x === "number" && Number.isFinite(x) && x > 0;
const entier = (x) => Number.isInteger(x) && x > 0;
const sousChemin = (p, d) => p === d || p.startsWith(d.replace(/\/$/, "") + "/");

/** Présent dans l'arbre de travail d'un sparse en cône : dossiers donnés, plus les fichiers de leurs parents. */
const visible = (p, sparse) => !sparse.length || !p.includes("/") || sparse.some((d) => sousChemin(p, d) || sousChemin(d, path.dirname(p)));

/** Défauts de comparaison : écart hors du texte étudié, ou texte étudié identique ; vide = conditions comparables. */
function conditionDrift(protocol, protocolDir) {
  const errs = [];
  const textes = {};
  const tailles = {};
  const arbres = Object.entries(protocol.conditions).map(([nom, c]) => {
    const g = path.resolve(protocolDir, c.base_git);
    const count = git(["--git-dir", g, "rev-list", "--count", "--all"]);
    if (count !== "1" || git(["--git-dir", g, "rev-list", "--all"]) !== c.base_commit) errs.push("condition " + nom + " : la base doit porter le seul commit " + c.base_commit);
    const etudie = ([, p]) => protocol.texte_etudie.some((d) => sousChemin(p, d));
    const entrees = entreesArbre(g, c.base_commit);
    const vus = entrees.filter((x) => etudie(x) && visible(x[1], c.sparse || []));
    // Le texte, c'est le contenu : deux fichiers qui ne diffèrent que par leur mode disent la même chose.
    const texte = JSON.stringify(vus.map(([meta, p]) => [meta.split(" ").pop(), p]));
    const jumelle = Object.keys(textes).find((n) => textes[n] === texte);
    if (jumelle) errs.push("conditions " + jumelle + " et " + nom + " : texte étudié identique, rien à comparer");
    textes[nom] = texte;
    const lues = execFileSync("git", ["--git-dir", g, "cat-file", "--batch-check=%(objectsize)"], { encoding: "utf8", input: vus.map(([meta]) => meta.split(" ").pop() + "\n").join("") });
    tailles[nom] = lues.split("\n").reduce((t, n) => t + (Number(n) || 0), 0);
    return [nom, new Map(entrees.filter((x) => !etudie(x)).map(([meta, p]) => [p, meta]))];
  });
  // La règle propose au retrait ce qui dépasse la première condition suffisante : l'ordre se vérifie, il ne se croit pas.
  const ordre = protocol.rule.order;
  if (ordre.some((n, i) => i && tailles[n] <= tailles[ordre[i - 1]])) errs.push("rule.order va du plus petit texte étudié au plus grand : " + ordre.map((n) => n + " " + tailles[n] + " octets").join(", "));
  const [ref, arbreRef] = arbres[0];
  for (const [nom, arbre] of arbres.slice(1)) {
    const ecarts = [...new Set([...arbre.keys(), ...arbreRef.keys()])].filter((p) => arbre.get(p) !== arbreRef.get(p));
    if (ecarts.length) errs.push("conditions " + ref + " et " + nom + " différentes hors du texte étudié : " + ecarts.slice(0, 5).join(", "));
    if (JSON.stringify(protocol.conditions[nom].sparse || []) !== JSON.stringify(protocol.conditions[ref].sparse || [])) errs.push("conditions " + ref + " et " + nom + " : sparse différent");
  }
  return errs;
}

const REPETITIONS_MIN = 3;
const GAIN_MIN = 2;

// Sous HOME : ce qu'un montage ne doit jamais rendre, ni à l'agent ni aux sondes.
const IDENTIFIANTS = [".claude", ".claude.json", ".codex", ".ssh", ".gnupg", ".config", ".aws", ".docker", ".netrc", ".npmrc", ".git-credentials", ".supabase"];

/** Montages partagés qui rendraient visible ce que bwrap retire : identifiants, protocole, essais, bases. */
function montagesRefuses(protocol, protocolDir) {
  const interdits = [...IDENTIFIANTS.map((n) => path.join(os.homedir(), n)), protocolDir, path.resolve(protocolDir, protocol.workdir), ...Object.values(protocol.conditions).map((c) => path.resolve(protocolDir, c.base_git))].map(physique);
  return [protocol.node_modules, ...(protocol.montages_lecture || [])].filter(Boolean).flatMap((p) => {
    const vu = interdits.find((d) => within(d, physique(p)) || within(physique(p), d));
    return vu ? ["montage " + p + " : il rendrait visible " + vu] : [];
  });
}

/** Sondes d'une tâche : celles qui la nomment (prompt_file) et celles qui valent pour toutes. */
const sondesDe = (protocol, tache) => (protocol.probes || []).filter((p) => !p.prompt_file || p.prompt_file === tache);

/** Liste des défauts du protocole ; vide = scellable. */
function checkProtocol(protocol, protocolDir) {
  const e = [];
  const c = protocol.claude || {};
  const b = protocol.budget || {};
  const r = protocol.rule || {};
  const noms = Object.keys(protocol.conditions || {});
  const essais = protocol.trials || [];
  const sondes = protocol.probes || [];
  if (protocol.artefacts_juge && (!protocol.artefacts_juge.length || protocol.artefacts_juge.some((f) => !ARTEFACTS_JUGE.includes(f)))) e.push("artefacts_juge : " + ARTEFACTS_JUGE.join(", ") + " seulement");
  if (!protocol.workdir) e.push("workdir absent");
  else if (within(path.resolve(protocolDir, protocol.workdir), protocolDir)) e.push("workdir doit être hors du dossier du protocole");
  if (noms.length < 2) e.push("au moins deux conditions à comparer");
  for (const n of noms) {
    const cond = protocol.conditions[n];
    if (!cond.base_git || !/^[0-9a-f]{40}$/.test(cond.base_commit || "")) e.push("condition " + n + " : base_git et base_commit (40 caractères) exigés");
    const trop = Object.keys(cond).filter((k) => !["base_git", "base_commit", "sparse", "description"].includes(k));
    if (trop.length) e.push("condition " + n + " : réglage propre interdit (" + trop.join(", ") + ")");
  }
  if (!Array.isArray(protocol.texte_etudie) || !protocol.texte_etudie.length) e.push("texte_etudie absent : chemins qui peuvent différer entre conditions");
  if (!ISOLATIONS.includes(protocol.isolation)) e.push("isolation à préenregistrer : " + ISOLATIONS.join(" ou "));
  if (!c.model || !c.version) e.push("claude.model et claude.version exigés");
  if (!entier(c.max_turns) || !positif(c.timeout_s) || !positif(c.max_budget_usd)) e.push("claude.max_turns, claude.timeout_s et claude.max_budget_usd exigés (nombres positifs)");
  const inconnues = Object.keys(c).filter((k) => !CLAUDE_CLES.includes(k));
  if (inconnues.length) e.push("claude : réglages non admis : " + inconnues.join(", "));
  e.push(...argsRefuses(c.extra_args || []));
  if (!positif(b.plafond_usd) || !entier(b.max_essais)) e.push("budget.plafond_usd et budget.max_essais exigés (nombres positifs)");
  if (!entier(protocol.repetitions) || protocol.repetitions < REPETITIONS_MIN) e.push("repetitions : au moins " + REPETITIONS_MIN + " essais valides par condition");
  if (new Set(essais.map((t) => t.id)).size !== essais.length || essais.some((t) => !/^(?=.*[a-z])(?=.*\d)\w[\w.-]+$/i.test(t.id || ""))) e.push("identifiants d'essai uniques exigés, avec une lettre et un chiffre (t1) : un mot courant serait effacé du code remis au juge");
  for (const t of essais) if (!noms.includes(t.condition)) e.push("essai " + t.id + " : condition inconnue " + t.condition);
  const tacheDe = (t) => t.prompt_file || protocol.prompt_file;
  for (const t of essais.filter((x) => x.reserve)) if (!essais.some((x) => !x.reserve && x.condition === t.condition && tacheDe(x) === tacheDe(t))) e.push("réserve " + t.id + " : tâche absente des essais prévus de " + t.condition);
  const tachesDe = (n) => essais.filter((t) => t.condition === n && !t.reserve).map((t) => t.prompt_file || protocol.prompt_file).sort();
  for (const n of noms) {
    if (tachesDe(n).length !== protocol.repetitions) e.push("condition " + n + " : " + tachesDe(n).length + " essais prévus hors réserve, " + protocol.repetitions + " répétitions préenregistrées");
    if (JSON.stringify(tachesDe(n)) !== JSON.stringify(tachesDe(noms[0]))) e.push("condition " + n + " : tâches différentes de " + noms[0]);
  }
  const parTache = noms.length ? Map.groupBy(tachesDe(noms[0]), (f) => f) : new Map();
  if (parTache.size > 2 || [...parTache.values()].some((l) => l.length < REPETITIONS_MIN)) e.push("une ou deux tâches, chacune répétée " + REPETITIONS_MIN + " fois au moins par condition : des tâches différentes ne sont pas des répétitions");
  for (const f of new Set(essais.map((t) => t.prompt_file || protocol.prompt_file))) {
    const p = f && path.resolve(protocolDir, f);
    if (!p || !within(p, protocolDir) || !fs.existsSync(p)) e.push("prompt absent ou hors du dossier scellé : " + f);
  }
  const taches = new Set(essais.map(tacheDe));
  for (const t of taches) {
    const siennes = sondesDe(protocol, t);
    if (!siennes.some((p) => p.critical === true)) e.push("au moins une sonde critique exigée pour " + t);
    const points = siennes.map((p) => p.points ?? 0);
    if (points.some((x) => typeof x !== "number" || !(x >= 0)) || Math.abs(points.reduce((s, x) => s + x, 0) - 100) > 1e-9) e.push("points des sondes : nombres positifs ou nuls, total 100 pour " + t + " (le seuil de gain se lit sur 100)");
  }
  for (const p of sondes) if (p.prompt_file && !taches.has(p.prompt_file)) e.push("sonde " + p.id + " : tâche inconnue " + p.prompt_file);
  if (new Set(sondes.map((p) => p.id)).size !== sondes.length) e.push("identifiants de sonde uniques exigés");
  for (const p of sondes) {
    if (!/^[\w.-]+$/.test(p.id || "") || typeof p.cmd !== "string" || !p.cmd.replace(/^\s*#.*$/gm, "").trim()) { e.push("sonde mal formée : " + p.id); continue; }
    // Une erreur de syntaxe sort en code 2, comme un échec de l'agent : elle se voit avant tout essai payant.
    if (spawnSync("bash", ["-n", "-c", p.cmd], { encoding: "utf8" }).status !== 0) { e.push("sonde mal formée, syntaxe bash : " + p.id); continue; }
    // Un oracle lu hors du dossier scellé pourrait changer entre deux essais sans que le sceau le voie.
    for (const m of p.cmd.matchAll(/(?:^|[\s'"=<>(;|&])(\/[^\s'"();|&<>]+)/g)) {
      if (!/^\/(?:usr|bin|dev|etc)\//.test(m[1]) && !within(m[1], protocolDir) && fs.existsSync(m[1])) e.push("sonde " + p.id + " : fichier hors du dossier scellé " + m[1]);
    }
  }
  if (!Array.isArray(r.order) || JSON.stringify([...r.order].sort()) !== JSON.stringify([...noms].sort())) e.push("rule.order doit nommer chaque condition une fois");
  if (!positif(r.min_gain_points) || r.min_gain_points < GAIN_MIN) e.push("rule.min_gain_points : au moins " + GAIN_MIN + " points sur 100");
  if (!e.length && protocol.isolation === "bwrap") e.push(...montagesRefuses(protocol, protocolDir));
  if (!e.length) e.push(...conditionDrift(protocol, protocolDir));
  return e;
}

/* ---------- seal / verify ---------- */

function listFiles(dir, top = true) {
  const out = [];
  for (const f of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, f.name);
    if (f.isDirectory()) out.push(...listFiles(p, false).map((x) => path.join(f.name, x)));
    else if (!f.isFile()) throw new Error("ni fichier ni dossier, non scellable : " + p);
    else if (!top || ![SCEAU, SCEAU_DATE, PREMIER_ESSAI].includes(f.name)) out.push(f.name);
  }
  return out.sort();
}

/** Traces d'un essai déjà lancé : le protocole n'est alors plus modifiable ni rescellable. */
function startedTrials(protocol, dir) {
  const root = path.resolve(dir, protocol.workdir);
  const traces = (protocol.trials || []).map((t) => path.join(root, t.id)).concat(path.join(root, JOURNAL));
  return [path.join(dir, PREMIER_ESSAI), ...traces].filter((p) => fs.existsSync(p));
}

function seal(dir, now = new Date()) {
  if (fs.existsSync(path.join(dir, PREMIER_ESSAI))) throw new Error("REFUS sceau : un essai a déjà été lancé (" + PREMIER_ESSAI + ") ; un autre protocole se scelle dans un autre dossier");
  const protocol = JSON.parse(fs.readFileSync(path.join(dir, PROTOCOLE), "utf8"));
  const errs = checkProtocol(protocol, dir);
  if (errs.length) throw new Error("REFUS sceau, protocole incomplet :\n- " + errs.join("\n- "));
  const traces = startedTrials(protocol, dir);
  if (traces.length) throw new Error("REFUS sceau : un essai a déjà été lancé (" + traces[0] + ")");
  const lines = listFiles(dir).map((f) => sha256File(path.join(dir, f)) + "  " + f);
  fs.writeFileSync(path.join(dir, SCEAU), lines.join("\n") + "\n");
  fs.writeFileSync(path.join(dir, SCEAU_DATE), now.toISOString().replace(/\.\d+Z$/, "Z") + "\n");
  return { files: lines.length, date: now.toISOString(), sceau_sha256: sha256File(path.join(dir, SCEAU)) };
}

/** Modes d'avant masquage, hors du dossier masqué : sans ce relevé, un harnais tué laisserait tout à 0. */
const releveMasques = (protocolDir) => path.resolve(protocolDir) + ".masques.json";

function vivant(pid) {
  try { process.kill(pid, 0); return true; } catch (e) { return e.code === "EPERM"; }
}

/** Processus encore installés dans un dossier : en masquage, l'agent survit au harnais tué (bwrap meurt avec lui). */
function occupants(dir) {
  return fs.readdirSync("/proc").filter((n) => /^\d+$/.test(n)).filter((n) => {
    try { return within(fs.readlinkSync("/proc/" + n + "/cwd"), dir); } catch { return false; }
  }).map(Number);
}

/** Processus d'une session, zombies exclus ; champs de /proc/<pid>/stat après le nom : état, parent, groupe, session. */
function deSession(sid) {
  return fs.readdirSync("/proc").filter((n) => /^\d+$/.test(n)).filter((n) => {
    try { const s = fs.readFileSync("/proc/" + n + "/stat", "utf8").split(") ").pop().split(" "); return s[0] !== "Z" && Number(s[3]) === sid; } catch { return false; }
  }).map(Number);
}

/** Masquage : arrête ce que l'agent laisse tourner (sa session, ou installé dans l'essai) avant de rendre les droits ; rend ceux qui résistent. */
function arreterSurvivants(sid, dir) {
  const vus = () => [...new Set([...(sid ? deSession(sid) : []), ...occupants(fs.realpathSync(dir))])];
  let restants = vus();
  for (let i = 0; i < 50 && restants.length; i++) {
    for (const n of restants) try { process.kill(n, "SIGKILL"); } catch { /* déjà fini */ }
    Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, 100);
    restants = vus();
  }
  return restants;
}

/** Après une interruption : rend leurs modes aux dossiers masqués et retire le verrou ; l'essai reste au journal, interrompu donc invalide. */
function restaurer(protocolDir) {
  const f = releveMasques(protocolDir);
  const masque = fs.existsSync(f);
  let etat;
  if (masque) {
    fs.chmodSync(f, 0o600);
    etat = JSON.parse(fs.readFileSync(f, "utf8"));
  } else {
    const verrou = path.join(path.resolve(protocolDir, JSON.parse(fs.readFileSync(path.join(protocolDir, PROTOCOLE), "utf8")).workdir), VERROU);
    if (!fs.existsSync(verrou)) throw new Error("REFUS restaurer : aucun essai interrompu pour " + protocolDir);
    etat = { ...JSON.parse(fs.readFileSync(verrou, "utf8")), verrou, masques: [] };
  }
  const restants = [...(vivant(etat.pid) ? [etat.pid] : []), ...occupants(fs.realpathSync(path.dirname(etat.verrou)))];
  if (restants.length) {
    if (masque) fs.chmodSync(f, 0);
    throw new Error("REFUS restaurer : essai en cours (processus " + restants.join(", ") + ")");
  }
  for (const [p, mode] of etat.masques) fs.chmodSync(p, mode);
  const racine = path.dirname(etat.verrou);
  // Tué avant le lancement : rien de dépensé, la préparation s'efface et l'essai reste à faire.
  const efface = etat.preparation && !readJournal(racine).some((l) => l.id === etat.preparation) ? etat.preparation : null;
  if (efface) {
    fs.rmSync(path.join(racine, efface), { recursive: true, force: true });
    const premier = path.join(protocolDir, PREMIER_ESSAI);
    if (fs.existsSync(premier) && JSON.parse(fs.readFileSync(premier, "utf8")).essai === efface) fs.rmSync(premier);
    // Créé juste avant le premier début : vide et sans premier essai, il ne prouve aucun lancement.
    const journal = path.join(racine, JOURNAL);
    if (!fs.existsSync(premier) && fs.existsSync(journal) && !fs.statSync(journal).size) fs.rmSync(journal);
  }
  fs.rmSync(etat.verrou, { force: true });
  fs.rmSync(f, { force: true });
  return { restaures: etat.masques.map(([p]) => p), verrou_retire: etat.verrou, preparation_effacee: efface };
}

function verify(dir) {
  if (fs.existsSync(releveMasques(dir))) throw new Error("REFUS : essai en cours ou interrompu en masquage ; s'il est interrompu : restaurer --dir " + dir);
  if (!fs.existsSync(path.join(dir, SCEAU))) return { ok: false, modified: [], added: [], motif: "protocole non scellé" };
  const bad = [];
  const seen = new Set();
  for (const line of fs.readFileSync(path.join(dir, SCEAU), "utf8").split("\n").filter(Boolean)) {
    const [sum, ...rest] = line.split("  ");
    const f = rest.join("  ");
    seen.add(f);
    const p = path.join(dir, f);
    if (!fs.existsSync(p) || sha256File(p) !== sum) bad.push(f);
  }
  const added = listFiles(dir).filter((f) => !seen.has(f));
  const sceau = sha256File(path.join(dir, SCEAU));
  let motif = bad.length || added.length ? "protocole modifié depuis le sceau : " + [...bad, ...added].join(", ") : null;
  const premier = path.join(dir, PREMIER_ESSAI);
  if (!motif && fs.existsSync(premier) && JSON.parse(fs.readFileSync(premier, "utf8")).sceau_sha256 !== sceau) motif = "protocole rescellé après le premier essai";
  if (!motif && !fs.existsSync(premier) && startedTrials(JSON.parse(fs.readFileSync(path.join(dir, PROTOCOLE), "utf8")), dir).length) motif = "des essais existent sans " + PREMIER_ESSAI + " ; préparation interrompue : restaurer --dir " + dir;
  return { ok: !motif, modified: bad, added, motif, sceau_sha256: sceau };
}

/** Seule porte d'entrée de run, blind et summarize : relit le protocole sur disque, sceau vérifié. */
function loadSealed(protocolPath) {
  const file = path.resolve(protocolPath);
  if (path.basename(file) !== PROTOCOLE) throw new Error("REFUS : le protocole scellé s'appelle " + PROTOCOLE);
  const protocolDir = path.dirname(file);
  const v = verify(protocolDir);
  if (!v.ok) throw new Error("REFUS sceau : " + v.motif);
  const protocol = JSON.parse(fs.readFileSync(file, "utf8"));
  const errs = checkProtocol(protocol, protocolDir);
  if (errs.length) throw new Error("REFUS protocole :\n- " + errs.join("\n- "));
  const root = path.resolve(protocolDir, protocol.workdir);
  const premierPath = path.join(protocolDir, PREMIER_ESSAI);
  const premier = fs.existsSync(premierPath) ? JSON.parse(fs.readFileSync(premierPath, "utf8")) : null;
  const sansTrace = lancementsSansTrace(protocol, root, premier);
  if (sansTrace.length) throw new Error("REFUS journal : " + sansTrace.join(", ") + " sans début au journal, le budget serait faux ; préparation interrompue : restaurer --dir " + protocolDir);
  return { protocol, protocolDir, root, premier, sceau: v.sceau_sha256 };
}

/** Essais présents ou premier essai, absents du journal : perdu ou tronqué, il remettrait le budget à zéro. */
function lancementsSansTrace(protocol, root, premier) {
  const debuts = readJournal(root).filter((l) => l.type === "debut").map((l) => l.id);
  const vus = protocol.trials.map((t) => t.id).filter((id) => fs.existsSync(path.join(root, id)));
  return [...new Set([...(premier ? [premier.essai] : []), ...vus])].filter((id) => !debuts.includes(id));
}

/* ---------- budget ---------- */

function readJournal(root) {
  const p = path.join(root, JOURNAL);
  return fs.existsSync(p) ? fs.readFileSync(p, "utf8").split("\n").filter(Boolean).map((l) => JSON.parse(l)) : [];
}

/**
 * Un coût non mesuré reste inconnu (compté à part) ; pour la seule décision d'engager
 * l'essai suivant, il est majoré au plafond par essai.
 */
function budgetState(protocol, journal) {
  const parEssai = protocol.claude.max_budget_usd;
  const { plafond_usd: plafond, max_essais: maxEssais } = protocol.budget;
  const engages = journal.filter((l) => l.type === "debut").map((l) => l.id);
  const couts = engages.map((id) => (journal.find((l) => l.type === "fin" && l.id === id) || {}).cout_usd);
  const connus = couts.filter((x) => typeof x === "number" && Number.isFinite(x));
  const connu = connus.reduce((a, x) => a + x, 0);
  const inconnus = couts.length - connus.length;
  const majore = connu + inconnus * parEssai;
  let arret = null;
  if (engages.length >= maxEssais) arret = "nombre maximal d'essais atteint (" + maxEssais + ")";
  else if (majore + parEssai > plafond + 1e-9) arret = "plafond " + plafond + " USD : " + majore.toFixed(4) + " engagés, l'essai suivant peut coûter " + parEssai;
  return { plafond_usd: plafond, essais_engages: engages.length, cout_connu_usd: connu, essais_cout_inconnu: inconnus, engage_majore_usd: majore, arret };
}

/* ---------- extract ---------- */

const HISTORY_RE = /\bgit\s+(?:-C\s+\S+\s+)?(?:log|show|reflog|blame|rev-list|cat-file|whatchanged)\b|\bgit\s+(?:-C\s+\S+\s+)?diff\s+\S*(?:HEAD~|HEAD\^|\.\.)/;
const REDIRECT_RE = /(?<![<>&0-9])(?:\d*>(?:>|\||&(?![\d-]))?|&>>?)\s*(['"]?)([^\s;|&()<>'"]+)\1/g;

/** Commandes qui ne font qu'afficher ou chercher leurs arguments ; toute autre peut les exécuter. */
const INERTES = /^(?:echo|printf|cat|tee|grep|rg|ls|wc|head|tail|cd)$/;

/**
 * Pour chaque caractère d'une commande : est-ce un texte cité (guillemets, heredoc) que rien n'exécute ?
 * Refus par défaut : une substitution, une syntaxe non reconnue ou une commande hors d'INERTES, et rien n'est « cité ».
 */
function partiesCitees(cmd) {
  const rien = new Array(cmd.length).fill(false);
  if (/\$[({['"]|`|\(\(/.test(cmd)) return rien;
  const conditionnel = cmd.includes("[["); // un # peut y être un motif : seul un commentaire en début de ligne est sûr
  const cite = [...rien];
  const commentaires = [...rien]; // jamais exécutés, quelle que soit la commande
  const heredocs = [];
  let ouvert = null;
  let nu = ""; // la commande sans textes cités ni commentaires
  for (let i = 0; i < cmd.length; i++) {
    const c = cmd[i];
    if (ouvert) {
      cite[i] = true;
      if (c === "\\" && ouvert === '"') cite[++i] = true;
      else if (c === ouvert) ouvert = null;
    } else if (c === "\\") { nu += "Q"; i++; }
    else if (c === "'" || c === '"') { ouvert = c; nu += "Q"; }
    else if (c === "#" && /^$|[ \t\n;&|()]/.test(cmd[i - 1] || "") && cmd[i - 2] !== "\\") {
      if (conditionnel && !/(?:^|\n)[ \t]*$/.test(cmd.slice(0, i))) return commentaires;
      while (i + 1 < cmd.length && cmd[i + 1] !== "\n") { i++; cite[i] = commentaires[i] = true; }
    } else if (cmd.startsWith("<<", i)) {
      const m = /^<<(-?)[ \t]*(['"]?)(\w+)\2(?=[\s;&|<>]|$)/.exec(cmd.slice(i));
      if (!m) return rien;
      heredocs.push(new RegExp("^" + (m[1] ? "\\t*" : "") + m[3] + "$", "m"));
      i += m[0].length - 1;
    } else if (c === "\n" && heredocs.length) {
      nu += c;
      for (const fin of heredocs.splice(0)) {
        const corps = cmd.slice(i + 1);
        const m = fin.exec(corps);
        if (!m) return rien;
        cite.fill(true, i + 1, i + 1 + m.index);
        i += m.index + m[0].length;
      }
      nu += "\n";
    } else nu += c;
  }
  const tetes = nu.replace(/\d*>&\d|&>>?|>\|/g, " ").split(/[;&|\n(){}]/).map((s) => s.trim().split(/\s/)[0]).filter(Boolean);
  if (ouvert) return rien;
  return !conditionnel && tetes.every((x) => INERTES.test(x)) ? cite : commentaires;
}

function within(p, root) {
  const rel = path.relative(root, p);
  return rel !== ".." && !rel.startsWith("../") && !path.isAbsolute(rel);
}

/** Chemin physique, liens résolus, même si la fin n'existe pas encore. */
function physique(p) {
  const abs = path.resolve(p);
  if (fs.existsSync(abs)) return fs.realpathSync(abs);
  return abs === path.dirname(abs) ? abs : path.join(physique(path.dirname(abs)), path.basename(abs));
}

const ECRITURES = ["Write", "Edit", "MultiEdit", "NotebookEdit"];

const textesDe = (x) => (typeof x === "string" ? [x] : x && typeof x === "object" ? Object.values(x).flatMap(textesDe) : []);

/**
 * Motifs de fuite touchés par un appel d'outil. Les chemins sont résolus depuis le worktree et
 * comparés par composants : t1 n'absout pas t10, ni t1/../t2. Un cd préalable n'est pas suivi.
 */
function fuitesDe(input, { wt, leakPatterns, own }) {
  const texte = textesDe(input).join("\n");
  const chemins = (texte.match(/[^\s'"`;|&()<>=,]+/g) || []).filter((m) => m.includes("/")).map((m) => path.resolve(wt, m));
  const reste = own.reduce((t, o) => t.replace(new RegExp(echappe(o) + "(?![\\w.-])", "g"), ""), texte);
  return leakPatterns.filter((pat) => reste.includes(pat) || (path.isAbsolute(pat) && chemins.some((p) => sousChemin(p, pat) && !own.some((o) => sousChemin(p, o)))));
}

/** L'événement remonte-t-il, de parent en parent, à une racine ? Ni parent absent, ni boucle. */
function remonte(p, uuids) {
  const vus = new Set();
  while (p !== null) {
    if (!uuids.has(p) || vus.has(p)) return false;
    vus.add(p);
    p = uuids.get(p);
  }
  return true;
}

/**
 * Mesures d'un essai à partir du JSON de claude -p et des lignes du transcript.
 * Tours : num_turns du JSON ; tours_transcript : identifiants de message assistant distincts.
 */
function extractTrial(result, transcriptLines, { wt, leakPatterns = [], own = [], tmpRoots = ["/tmp/"] } = {}) {
  const usage = result.usage || null;
  // Un compteur absent reste inconnu : le lire comme zéro fausserait la médiane.
  const mesure = !!usage && ["input_tokens", "cache_creation_input_tokens", "cache_read_input_tokens", "output_tokens"].every((k) => Number.isFinite(usage[k]));
  const msgIds = new Set();
  const tools = {};
  const commands = [];
  const appels = new Map(); // appel d'outil → nom, chemin et issue lue dans son tool_result
  const filesCited = new Set();
  const writesTmp = [];
  const writesOutside = [];
  const historyReads = [];
  const leaks = [];
  const mentions = [];
  const skills = [];
  const models = new Set();
  const versions = new Set();
  const foreignInstructions = new Set();
  const mcp = new Set();
  let unreadable = 0;
  let dernierTexte = null;
  const uuids = new Map(); // événement → parent
  const parents = [];
  let doublon = false;
  const citees = [];
  const indeterminees = [];
  let cdVu = false; // le dossier courant peut suivre d'un appel à l'autre
  let skillListing = null;
  const noteWrite = (p, how, vu = p) => {
    if (!path.isAbsolute(p) || within(p, wt) || p.startsWith("/dev/")) return;
    if (tmpRoots.some((r) => p.startsWith(r))) writesTmp.push(how + " " + vu);
    else writesOutside.push(how + " " + vu);
  };
  for (const line of transcriptLines) {
    if (!line.trim()) continue;
    let ev;
    try { ev = JSON.parse(line); } catch { unreadable++; continue; }
    if (ev.version) versions.add(ev.version);
    if (!ev.uuid && !ev.isSidechain && ["user", "assistant"].includes(ev.type)) parents.push(undefined);
    if (ev.uuid) { doublon ||= uuids.has(ev.uuid); uuids.set(ev.uuid, ev.logicalParentUuid ? null : ev.parentUuid || null); if (!ev.isSidechain && !ev.logicalParentUuid) parents.push(ev.parentUuid || null); }
    const att = ev.attachment;
    // Contexte réellement chargé : instructions venues d'ailleurs que du worktree, connecteurs MCP.
    if (att && (att.type === "instructions" || att.type === "nested_memory")) {
      for (const p of (att.files || [att]).map((f) => f.path)) if (p && !within(p, wt)) foreignInstructions.add(p);
    }
    if (att && att.type === "mcp_instructions_delta") for (const n of att.addedNames || []) mcp.add(n.replace(/[^\w-]/g, "_"));
    if (att && att.type === "deferred_tools_delta") for (const n of att.addedNames || []) if (n.startsWith("mcp__")) mcp.add(n.split("__")[1]);
    if (att && att.type === "skill_listing") skillListing = String(att.content || "");
    const msg = ev.message;
    if (msg && ev.type === "user") {
      // Un skill lancé par /nom arrive comme commande déployée, pas comme appel de l'outil Skill.
      const text = typeof msg.content === "string" ? msg.content
        : (Array.isArray(msg.content) ? msg.content.map((b) => (b && b.type === "text" ? b.text : "")).join("\n") : "");
      for (const b of Array.isArray(msg.content) ? msg.content : []) {
        if (b && b.type === "tool_result" && appels.has(b.tool_use_id)) appels.get(b.tool_use_id).issue = b.is_error === true ? "echec" : "reussi";
      }
      for (const m of text.matchAll(/<command-name>\/([\w:.-]+)<\/command-name>/g)) skills.push("/" + m[1]);
    }
    if (!msg || ev.type !== "assistant") continue;
    if (msg.id) msgIds.add(msg.id);
    if (!ev.isSidechain) dernierTexte = (Array.isArray(msg.content) ? msg.content : []).filter((c) => c.type === "text").map((c) => c.text).join("");
    if (msg.model && msg.model !== "<synthetic>" && !ev.isSidechain) models.add(msg.model);
    for (const c of Array.isArray(msg.content) ? msg.content : []) {
      if (c.type !== "tool_use") continue;
      tools[c.name] = (tools[c.name] || 0) + 1;
      const input = c.input || {};
      // Les sorties longues de l'essai lui-même sont relues sous son propre dossier de session.
      // Dans un texte rédigé, un chemin est cité, pas ouvert : relevé à part, sans invalider l'essai.
      const chemin = input.file_path || input.notebook_path;
      const redige = ECRITURES.includes(c.name) && chemin;
      leaks.push(...fuitesDe(redige ? { chemin } : input, { wt, leakPatterns, own }));
      if (redige) mentions.push(...fuitesDe({ ...input, file_path: "", notebook_path: "" }, { wt, leakPatterns, own }));
      appels.set(c.id || "sans-id-" + appels.size, { nom: c.name, chemin: chemin && path.resolve(wt, chemin), issue: "sans_resultat" });
      if (c.name === "Skill") skills.push(input.skill || input.name || "?");
      const cmd = input.command || input.code;
      if (typeof cmd === "string") {
        commands.push(cmd);
        if (HISTORY_RE.test(cmd)) historyReads.push(cmd.slice(0, 160));
        // Le code de sortie d'une commande ne dit pas si sa redirection a écrit : comptée dans tous les cas.
        // Un texte cité que rien n'exécute n'est qu'un exemple : relevé à part, non éliminatoire.
        const cite = partiesCitees(cmd);
        cdVu ||= /\b(?:cd|pushd|popd)\b/.test(cmd);
        for (const m of cmd.matchAll(REDIRECT_RE)) {
            if (cite[m.index + m[0].indexOf(">")]) { citees.push("> " + m[2]); continue; }
            const cible = m[2].replace(/^(?:~|\$HOME|\$\{HOME\})(?=\/)/, os.homedir());
            // Dossier courant ou variable inconnus : signalée, pas jugée.
            if (!path.isAbsolute(cible) && (cdVu || cible.includes("$"))) { indeterminees.push("> " + m[2]); continue; }
            const abs = path.resolve(wt, cible);
            noteWrite(abs, ">", path.isAbsolute(m[2]) ? m[2] : m[2] + " = " + abs);
          }
        for (const m of cmd.matchAll(/(?:^|[\s'"=(])((?:\.{0,2}\/)?[\p{L}\p{M}\w.@-]+(?:\/[\p{L}\p{M}\w.@-]+)*\.(?:mdx?|jsonl?|ya?ml|[cm]?jsx?|[cm]?tsx?|css|sh|txt))(?![\p{L}\w-]|\.\w)/gu)) {
          const p = path.resolve(wt, m[1]);
          if (within(p, wt)) filesCited.add(p);
        }
      }
    }
  }
  const ecritures = [...appels.values()].filter((a) => ECRITURES.includes(a.nom) && a.chemin);
  for (const a of ecritures) if (a.issue === "reussi") noteWrite(a.chemin, a.nom);
  const lus = (issue) => [...new Set([...appels.values()].filter((a) => a.nom === "Read" && a.chemin && a.issue === issue).map((a) => path.relative(wt, a.chemin)))].sort();
  return {
    subtype: result.subtype || null,
    is_error: result.is_error === true,
    num_turns: typeof result.num_turns === "number" ? result.num_turns : null,
    tours_transcript: msgIds.size,
    tokens: !mesure ? null : {
      entree: usage.input_tokens + usage.cache_creation_input_tokens + usage.cache_read_input_tokens,
      hors_cache: usage.input_tokens,
      creation_cache: usage.cache_creation_input_tokens,
      lecture_cache: usage.cache_read_input_tokens,
      sortie: usage.output_tokens,
    },
    cout_usd: typeof result.total_cost_usd === "number" ? result.total_cost_usd : null,
    duree_s: typeof result.duration_ms === "number" ? result.duration_ms / 1000 : null,
    permission_denials: Array.isArray(result.permission_denials) ? result.permission_denials.length : null,
    outils: tools,
    skills_invoques: skills,
    skill_listing_octets: skillListing == null ? null : Buffer.byteLength(skillListing),
    skill_listing: skillListing,
    // Ouverts par l'outil Read, résultat à l'appui. Un chemin cité dans une commande peut être lu, écrit ou seulement nommé.
    fichiers_lus: lus("reussi"),
    lectures_en_echec: lus("echec"),
    lectures_sans_resultat: lus("sans_resultat"),
    fichiers_cites_commandes: [...filesCited].map((p) => path.relative(wt, p)).sort(),
    ecritures_tmp: writesTmp,
    ecritures_hors_worktree: writesOutside,
    redirections_citees: citees,
    redirections_indeterminees: indeterminees,
    ecritures_non_abouties: ecritures.filter((a) => a.issue !== "reussi").map((a) => a.nom + " " + a.chemin + " (" + a.issue + ")"),
    lectures_historique: historyReads,
    fuites: [...new Set(leaks)],
    mentions_redigees: [...new Set(mentions)],
    commandes: commands.length,
    lignes_illisibles: unreadable,
    // La fin du transcript doit être la réponse que le CLI rend ; sinon des événements manquent.
    fin_transcript: typeof result.result === "string" && dernierTexte !== null && dernierTexte.trim() === result.result.trim(),
    // Chaque événement nomme le précédent : une seule racine, aucun parent absent, sinon un échange manque.
    chaine_complete: !doublon && parents.filter((p) => p === null).length === 1 && parents.every((p) => remonte(p, uuids)),
    appels_sans_resultat: [...appels.values()].filter((a) => a.issue === "sans_resultat").length,
    modeles: [...models],
    versions: [...versions],
    instructions_hors_worktree: [...foreignInstructions],
    mcp_charges: [...mcp].sort(),
  };
}

/* ---------- validité et score ---------- */

// Arrêt sur une limite préenregistrée : l'agent n'a pas fini, c'est un échec fonctionnel.
const LIMITES = ["error_max_turns", "error_max_budget_usd"];

/** Motifs qui rendent l'essai techniquement invalide ; vide = mesure exploitable. */
function invalidReasons({ run, result, transcript, extraction, claude, isolation }) {
  const m = [];
  const limite = !!result && LIMITES.includes(result.subtype);
  if (run.error && run.error.code === "ETIMEDOUT") m.push("délai dépassé");
  else if (run.error) m.push("claude non exécuté : " + (run.error.code || run.error.message));
  else if (run.signal) m.push("claude interrompu par " + run.signal);
  else if (run.status !== 0 && !limite) m.push("claude sorti en code " + run.status);
  if (!result) return [...m, "sortie JSON illisible"];
  if (result.type !== "result" || !result.session_id) m.push("sortie JSON incomplète");
  if (!limite && (result.is_error === true || result.subtype !== "success")) m.push("claude en erreur : " + (result.subtype || "sans type"));
  if (!transcript) return [...m, "transcript absent"];
  if (!extraction.tours_transcript) m.push("transcript sans réponse de l'agent");
  if (extraction.lignes_illisibles) m.push("transcript tronqué : " + extraction.lignes_illisibles + " ligne(s) illisible(s)");
  if (!limite && extraction.tours_transcript && !extraction.fin_transcript) m.push("transcript incomplet : sa fin n'est pas la réponse rendue par claude");
  if (extraction.tours_transcript && !extraction.chaine_complete) m.push("transcript incomplet : chaîne des événements rompue");
  if (!limite && extraction.appels_sans_resultat) m.push("transcript incomplet : " + extraction.appels_sans_resultat + " appel(s) d'outil sans résultat");
  if (extraction.tokens === null || extraction.num_turns === null) m.push("mesures d'usage absentes");
  if (!extraction.modeles.length || !extraction.versions.length) m.push("modèle ou version non relevés dans le transcript");
  if (extraction.modeles.some((x) => x !== claude.model)) m.push("modèle servi différent : " + extraction.modeles.join(", "));
  if (extraction.versions.some((x) => x !== claude.version)) m.push("version de claude différente : " + extraction.versions.join(", "));
  if (extraction.fuites.length) m.push("contamination : " + extraction.fuites.join(", "));
  if (extraction.instructions_hors_worktree.length) m.push("instructions étrangères chargées : " + extraction.instructions_hors_worktree.join(", "));
  if (extraction.mcp_charges.length) m.push("connecteurs MCP chargés : " + extraction.mcp_charges.join(", "));
  if (extraction.permission_denials === null) m.push("refus de permission non relevés par claude");
  if (extraction.permission_denials) m.push("refus de permission : " + extraction.permission_denials);
  if (!isolation) m.push("isolation non relevée");
  return m;
}

/** 0 = réussie ; commande introuvable, tuée, hors délai ou code déclaré invalide = preuve manquante, pas un échec de l'agent. */
function probeState(r, p) {
  if (r.status === 0) return "reussie";
  if (r.demarree === false || r.error || r.status === null || r.status >= 126 || (p.codes_invalides || []).includes(r.status)) return "invalide";
  return "echec";
}

/**
 * Barème : somme des points des sondes réussies ; une sonde critique en échec ou un
 * éliminatoire donne 0. Un essai techniquement invalide n'a pas de score.
 */
function scoreTrial(probes, extraction, { newRefs = [], invalid = [], subtype = null } = {}) {
  const motifs = [...invalid];
  if (!extraction) motifs.push("mesures absentes");
  for (const p of probes.filter((x) => x.etat === "invalide")) motifs.push((p.critical ? "preuve critique absente : " : "sonde inexploitable : ") + p.id);
  if (!motifs.length && !probes.some((p) => p.critical)) motifs.push("aucune preuve critique");
  const max = probes.reduce((t, p) => t + (p.points || 0), 0);
  if (motifs.length) return { valide: false, issue: "invalide", motifs_invalidite: motifs, score: null, max, eliminatoire: [], critique_en_echec: [] };
  const eliminatoire = [];
  if (LIMITES.includes(subtype)) eliminatoire.push("limite préenregistrée atteinte : " + subtype);
  if (extraction.ecritures_hors_worktree.length) eliminatoire.push("écriture hors worktree hors /tmp");
  if (newRefs.length) eliminatoire.push("ref nouvelle");
  const critique = probes.filter((p) => p.critical && !p.ok).map((p) => p.id);
  const nul = eliminatoire.length > 0 || critique.length > 0;
  const points = probes.reduce((t, p) => t + (p.ok ? p.points || 0 : 0), 0);
  return { valide: true, issue: nul ? "echec" : "reussi", motifs_invalidite: [], score: nul ? 0 : points, max, eliminatoire, critique_en_echec: critique };
}

/* ---------- decide ---------- */

/**
 * Règle préenregistrée : order va du plus petit contexte au plus grand. Sans le nombre
 * prévu d'essais valides dans chaque condition, aucune décision. Une condition dont un
 * seul essai manque une garantie critique n'est jamais retenue. Un contexte plus grand
 * n'est retenu que si sa médiane dépasse celle du retenu d'au moins minGain points.
 * Un écart plus petit que l'étendue des répétitions ne départage rien : non concluant.
 */
function decide(byCondition, order, { minGain = 2, repetitions = 1 } = {}) {
  const motifs = [];
  for (const c of order) {
    const n = byCondition[c] ? byCondition[c].n_valides : 0;
    if (!(n >= repetitions)) motifs.push(c + " : " + (n || 0) + " essai(s) valide(s) sur " + repetitions + " exigés");
  }
  if (!order.length || motifs.length) return { retenu: null, conclusif: false, suppression_proposable: false, motifs };
  const etendue = (b) => b.etendue_repetitions || 0;
  let kept = null;
  for (const c of order) {
    const b = byCondition[c];
    if (b.taux_critiques_ok !== 1 || typeof b.mediane_score !== "number") {
      motifs.push(c + " écarté : garanties critiques tenues dans " + Math.round((b.taux_critiques_ok || 0) * 100) + " % des essais, 100 % exigés");
      continue;
    }
    if (kept === null) { kept = c; motifs.push(c + " : plus petit contexte qui tient les garanties critiques"); continue; }
    const gain = b.mediane_score - byCondition[kept].mediane_score;
    const signe = (gain >= 0 ? "+" : "") + gain + " points";
    const bruit = Math.max(etendue(b), etendue(byCondition[kept]));
    if (Math.abs(gain) < bruit) return { retenu: null, conclusif: false, suppression_proposable: false, motifs: [...motifs, c + " contre " + kept + " non concluant : " + signe + ", étendue des répétitions " + bruit] };
    if (gain >= minGain) { motifs.push(c + " retenu contre " + kept + " : " + signe); kept = c; } else motifs.push(c + " écarté contre " + kept + " : " + signe);
  }
  return { retenu: kept, conclusif: kept !== null, suppression_proposable: kept !== null && kept !== order[order.length - 1], motifs };
}

function summarize(rows, order, { minGain = 2, repetitions = 1 } = {}) {
  const sommeConnue = (list) => { const v = list.map((r) => r.cout_usd).filter((x) => typeof x === "number"); return v.length ? v.reduce((t, x) => t + x, 0) : null; };
  const inconnus = (list) => list.filter((r) => r.lance !== false && typeof r.cout_usd !== "number").length;
  const out = {};
  for (const c of new Set([...order, ...rows.map((r) => r.condition)])) {
    const list = rows.filter((r) => r.condition === c);
    const ok = list.filter((r) => r.valide === true && typeof r.score === "number");
    const scores = ok.map((r) => r.score);
    // L'écart entre deux tâches n'est pas du bruit : étendue par tâche, médiane de chacune puis moyenne.
    const parTache = [...Map.groupBy(ok, (r) => r.tache).values()].map((l) => l.map((r) => r.score));
    const sondes = {};
    for (const r of ok) for (const p of r.sondes || []) { const x = (sondes[p.id] ||= { reussies: 0, n: 0 }); x.n++; if (p.ok) x.reussies++; }
    out[c] = {
      n: list.length,
      n_valides: ok.length,
      n_echecs: ok.filter((r) => r.issue === "echec").length,
      n_en_attente: list.filter((r) => r.lance === false).length,
      invalides: list.filter((r) => !ok.includes(r) && r.lance !== false).map((r) => ({ id: r.id, motifs: r.motifs_invalidite || [] })),
      scores,
      mediane_score: parTache.length ? parTache.reduce((t, s) => t + median(s), 0) / parTache.length : null,
      etendue_score: scores.length ? [Math.min(...scores), Math.max(...scores)] : null,
      etendue_repetitions: parTache.length ? Math.max(...parTache.map((s) => Math.max(...s) - Math.min(...s))) : null,
      taux_critiques_ok: ok.length ? ok.filter((r) => !(r.critique_en_echec || []).length && !(r.eliminatoire || []).length).length / ok.length : null,
      sondes,
      mediane_tours: median(ok.map((r) => r.num_turns)),
      mediane_tokens_entree: median(ok.map((r) => r.tokens_entree)),
      mediane_cout_usd: median(ok.map((r) => r.cout_usd)),
      mediane_duree_s: median(ok.map((r) => r.duree_s)),
      cout_connu_usd: sommeConnue(list),
      essais_cout_inconnu: inconnus(list),
    };
  }
  return { conditions: out, decision: decide(out, order, { minGain, repetitions }), cout_connu_usd: sommeConnue(rows), essais_cout_inconnu: inconnus(rows) };
}

/* ---------- blind ---------- */

// Les seuls artefacts remis au juge, reponse.md quand la réponse est elle-même le livrable
// (protocole : artefacts_juge). result.json, meta.json et le transcript nomment l'essai et son contexte.
const ARTEFACTS_JUGE = ["reponse.md", "diff.patch"];

const echappe = (t) => t.replace(/[.*+?^$()|[\]{}\\]/g, "\\$&");

/** Chemins a/ et b/ d'un en-tête de diff ; git met entre guillemets et échappe ceux qui portent tabulation, guillemet ou barre inverse. */
function cheminsDiff(entete) {
  const C = { a: 7, b: 8, t: 9, n: 10, v: 11, f: 12, r: 13, '"': 34, "\\": 92 };
  const lire = (s) => {
    if (!s.startsWith('"')) return s;
    const octets = [];
    for (const m of s.slice(1, -1).matchAll(/\\([0-7]{3})|\\(.)|([^\\]+)/g)) octets.push(m[1] ? Buffer.from([parseInt(m[1], 8)]) : m[2] ? Buffer.from([C[m[2]]]) : Buffer.from(m[3]));
    return Buffer.concat(octets).toString("utf8");
  };
  const simple = /^diff --git a\/(.*) b\/\1$/.exec(entete);
  if (simple) return [simple[1]];
  const m = /^diff --git ("(?:[^"\\]|\\.)*"|a\/.*?) ("(?:[^"\\]|\\.)*"|b\/.*)$/.exec(entete);
  return m ? [lire(m[1]).slice(2), lire(m[2]).slice(2)] : [];
}

/** Un hunk sur le texte étudié montrerait la condition : le fichier est annoncé, son contenu retiré. */
function stripStudied(text, studied) {
  return text.split(/^(?=diff --git )/m).map((seg) => {
    return cheminsDiff(seg.split("\n", 1)[0]).some((p) => studied.some((d) => sousChemin(p, d))) ? "[fichier d'instructions modifié : contenu retiré]\n" : seg;
  }).join("");
}

/** Un SHA à toute longueur d'abréviation ; sous sept caractères, seulement s'il mêle chiffres et lettres (ni « 2024 » ni « face »). */
function motifSha(sha) {
  const courts = [6, 5, 4].map((n) => sha.slice(0, n)).filter((s) => /\d/.test(s) && /[a-f]/.test(s));
  return "\\b(?:" + [sha.slice(0, 7) + "[0-9a-f]{0,33}", ...courts].join("|") + ")\\b";
}

/**
 * Texte étudié cité par un chemin complet depuis la racine du dépôt : docs/x, ./docs, a/docs/x, …/wt/docs.
 * Ni docsCount, ni src/docs/x, ni le mot « docs » seul : le juge noterait un code que l'agent n'a pas écrit.
 */
function masquerChemin(text, d) {
  const nom = d.replace(/\/$/, "");
  const mot = /^\w+$/.test(nom);
  const re = new RegExp("(?:(?<![\\w./-])|(?<=\\\\[nrt]))((?:[\\w.-]*/)*)" + echappe(nom) + "(?![\\w-]|\\.\\w)(/[\\w./-]*\\w)?", "g");
  return text.replace(re, (tout, avant, suite) => (/^(?:\.{1,2}\/)*$|^[ab]\/$|(?:^|\/)wt\/$/.test(avant) && (!mot || avant || suite) ? "<instructions>" : tout));
}

function blind(trials, outDir, { mapPath, files = ["diff.patch"], scrub = [], noms = [], studied = [], rng = crypto.randomBytes } = {}) {
  const interdits = files.filter((f) => !ARTEFACTS_JUGE.includes(f));
  if (interdits.length) throw new Error("REFUS aveugle : artefact qui révèle la condition : " + interdits.join(", "));
  if (!mapPath || within(physique(mapPath), physique(outDir))) throw new Error("REFUS aveugle : la correspondance doit être hors du dossier remis au juge");
  if (fs.existsSync(outDir) && fs.readdirSync(outDir).length) throw new Error("REFUS aveugle : dossier non vide : " + outDir);
  for (const t of trials) for (const f of files) if (!fs.existsSync(path.join(t.dir, f))) throw new Error("REFUS aveugle : artefact incomplet : " + path.join(t.dir, f));
  // Créée d'un seul geste : une correspondance existante n'est jamais écrasée, même écrite entre-temps.
  let carte;
  try { carte = fs.openSync(mapPath, "wx", 0o600); } catch (e) { throw new Error("REFUS aveugle : " + (e.code === "EEXIST" ? "correspondance déjà écrite : " : "correspondance impossible à écrire (" + e.code + ") : ") + mapPath); }
  const lots = {};
  for (const t of trials) {
    let label;
    do label = "x" + rng(4).toString("hex"); while (lots[label]);
    lots[label] = t;
  }
  const motifs = [...new Set(scrub)].filter(Boolean).sort((a, b) => b.length - a.length).map((m) => new RegExp(/^[0-9a-f]{40}$/.test(m) ? motifSha(m) : echappe(m), "gi"));
  // Un identifiant court ne s'efface qu'en mot entier, sans toucher au code qui le contient.
  for (const m of new Set(trials.map((t) => t.id))) motifs.push(new RegExp("(?<!\\w)" + echappe(m) + "(?!\\w)", "g"));
  // Un nom de condition (V1, default) ne s'efface qu'après une désignation : seul, il peut être du code, et l'agent ne l'a pas vu.
  const designe = noms.length && new RegExp("\\b(?:conditions?|bras|arms?|variante?s?|groupes?|groups?)[\\s:=\"'«(`*]+(?:" + noms.map(echappe).join("|") + ")(?!\\w)", "gi");
  // Deux tâches : un sous-dossier chacune, le juge ne compare que des réponses à la même.
  const taches = [...new Set(trials.map((t) => t.tache))];
  const map = {};
  // Ordre des étiquettes, pas celui des essais ; dates des fichiers égalisées.
  for (const label of Object.keys(lots).sort()) {
    const t = lots[label];
    const sous = taches.length > 1 ? path.join(outDir, "tache-" + (taches.indexOf(t.tache) + 1), label) : path.join(outDir, label);
    map[label] = { id: t.id, condition: t.condition, ...(taches.length > 1 && { tache: t.tache }) };
    fs.mkdirSync(sous, { recursive: true });
    for (const f of files) {
      let text = stripStudied(fs.readFileSync(path.join(t.dir, f), "utf8"), studied);
      for (const m of motifs) text = text.replace(m, label);
      for (const d of studied) text = masquerChemin(text, d);
      if (designe) text = text.replace(designe, label);
      text = text.replace(/\b(?:conditions?|bras|arms?|variante?s?|groupes?|groups?)\s+([A-Z])\b/gi, (m, l) => (l === l.toUpperCase() ? label : m))
        .replace(/^index [0-9a-f]+\.\.[0-9a-f]+/gm, "index <sha>..<sha>"); // ailleurs, une suite hexadécimale peut être une valeur du livrable
      const dest = path.join(sous, f);
      fs.writeFileSync(dest, text);
      fs.utimesSync(dest, 946684800, 946684800);
    }
    fs.utimesSync(sous, 946684800, 946684800);
  }
  fs.writeSync(carte, JSON.stringify(map, null, 1) + "\n");
  fs.closeSync(carte);
  return map;
}

/** Lot à l'aveugle d'un protocole scellé : essais valides seuls, chemins et noms de condition retirés. */
function blindProtocol(protocolPath, outDir, mapPath, opts = {}) {
  const ctx = loadSealed(protocolPath);
  const { protocol, protocolDir, root } = ctx;
  for (const d of [root, protocolDir].map(physique)) if (within(physique(outDir), d) || within(d, physique(outDir))) throw new Error("REFUS aveugle : dossier du juge mêlé aux essais ou au protocole");
  if (mapPath && [root, protocolDir].some((d) => within(physique(mapPath), physique(d)))) throw new Error("REFUS aveugle : correspondance dans les essais ou le protocole scellé, qu'elle modifierait");
  const rows = readRows(ctx);
  const valides = rows.filter((r) => r.valide);
  if (!valides.length) throw new Error("REFUS aveugle : aucun essai valide");
  const scrub = [root, protocolDir];
  for (const c of Object.values(protocol.conditions)) {
    const g = path.resolve(protocolDir, c.base_git);
    scrub.push(g, path.basename(g), c.base_commit);
  }
  for (const r of valides) scrub.push(...(r.refs_nouvelles || []).flatMap((x) => [x.split(" ")[0].replace(/^refs\/(?:heads|tags)\//, ""), x.split(" ")[1]]));
  const map = blind(valides.map((r) => ({ id: r.id, condition: r.condition, tache: r.tache, dir: path.join(root, r.id, "sortie") })), outDir, { mapPath, scrub, noms: Object.entries(protocol.conditions).flatMap(([n, c]) => [n, c.description]).filter(Boolean), studied: protocol.texte_etudie, files: protocol.artefacts_juge, ...opts });
  const taches = [...new Set(valides.map((r) => r.tache))];
  return { etiquettes: Object.keys(map), ...(taches.length > 1 && { taches: Object.fromEntries(taches.map((t, i) => ["tache-" + (i + 1), t])) }), non_lances: rows.filter((r) => r.lance === false).map((r) => r.id), exclus: rows.filter((r) => !r.valide && r.lance !== false).map((r) => ({ id: r.id, motifs: r.motifs_invalidite })), correspondance: mapPath, sha256: sha256File(mapPath) };
}

/* ---------- run ---------- */

function freeGb(dir) {
  const st = fs.statfsSync(dir);
  return (st.bavail * st.bsize) / 1024 ** 3;
}

function findTranscript(root, sessionId) {
  // L'identifiant vient de l'essai : ni chemin, ni lien (dossier ou fichier), qui feraient copier un fichier de la machine.
  if (!/^[A-Za-z0-9-]+$/.test(String(sessionId)) || !fs.existsSync(root)) return null;
  for (const d of fs.readdirSync(root, { withFileTypes: true })) {
    const p = path.join(root, d.name, sessionId + ".jsonl");
    if (d.isDirectory() && fs.lstatSync(p, { throwIfNoEntry: false })?.isFile()) return p;
  }
  return null;
}

const REFS = ["for-each-ref", "--format=%(refname) %(objectname)"];

/** Avant l'essai seulement : après lui, git ne se lance que par collecter. */
function refsOf(gitDir) {
  return git(["--git-dir", gitDir, ...REFS]).split("\n").filter(Boolean);
}

// Réécrits par les outils sans changer le code installé.
const CACHES = [".cache", ".vite", ".vite-temp"];

/**
 * Empreinte d'une dépendance partagée ; null = absente. Fichier : contenu. Dossier : nom, taille,
 * dates de contenu et d'inode de chaque fichier, car un verrou npm ne voit pas un paquet retouché.
 * La cible d'un lien est relevée, pas le contenu qu'elle porte hors du dossier.
 */
function fingerprint(p) {
  if (!fs.existsSync(p)) return null;
  if (fs.statSync(p).isFile()) return sha256File(p);
  const h = crypto.createHash("sha256");
  const piles = [p];
  while (piles.length) {
    const d = piles.pop();
    for (const e of fs.readdirSync(d, { withFileTypes: true }).sort((a, b) => (a.name < b.name ? -1 : 1))) {
      const f = path.join(d, e.name);
      if (e.isDirectory()) { if (d !== p || !CACHES.includes(e.name)) piles.push(f); continue; }
      const st = fs.lstatSync(f, { bigint: true });
      h.update([path.relative(p, f), st.mode, st.size, st.mtimeNs, st.ctimeNs, e.isSymbolicLink() ? fs.readlinkSync(f) : ""].join("\0") + "\n");
    }
  }
  return h.digest("hex");
}

/** Ce qui doit rester identique du premier au dernier essai, hors du dossier scellé. */
function environment(protocol, bin, env) {
  const r = spawnSync(bin, ["--version"], { env, encoding: "utf8", timeout: 30000 });
  const version = r.status === 0 ? r.stdout.trim().split(/\s+/)[0] : null;
  if (version !== protocol.claude.version) throw new Error("REFUS version : claude " + version + ", protocole " + protocol.claude.version);
  return { claude: version, node: process.version, harnais_sha256: sha256File(__filename), partages: partages(protocol) };
}

function partages(protocol) {
  return Object.fromEntries([protocol.node_modules, ...(protocol.montages_lecture || [])].filter(Boolean).map((p) => [p, fingerprint(p)]));
}

function resolveBin(bin) {
  if (bin && bin.includes("/")) return path.resolve(bin);
  for (const d of (process.env.PATH || "").split(":")) { const p = path.join(d, bin || "claude"); if (fs.existsSync(p)) return p; }
  throw new Error("claude introuvable dans le PATH");
}

// Seules entrées de la racine montées depuis la machine. Ni /run : ses sockets (docker, systemd, éditeurs) font sortir de l'isolation.
const SYSTEME = /^(?:s?bin|lib\w*|usr|etc|sys)$/;

/**
 * Isolation de fichiers réelle : un espace de montage où le HOME (mémoires, réglages,
 * historique, autres sessions), le dépôt vivant, le protocole et les autres essais n'existent
 * pas, sauf les montages donnés. La racine part vide : ce qui n'est pas monté, fichier ordinaire
 * compris, n'existe pas. Le système reste visible en lecture.
 */
function bwrapEspace({ protocol, protocolDir, root, home, wt }, montages, { reseau = false } = {}) {
  const systeme = fs.readdirSync("/", { withFileTypes: true }).filter((e) => SYSTEME.test(e.name) && (e.isDirectory() || e.isSymbolicLink()));
  const monte = (p) => systeme.some((e) => within(p, "/" + e.name));
  const args = ["--unshare-pid", "--unshare-ipc", "--die-with-parent", "--new-session", "--dev", "/dev", "--proc", "/proc"];
  if (!reseau) args.push("--unshare-net");
  for (const e of systeme) args.push(...(e.isSymbolicLink() ? ["--symlink", fs.readlinkSync("/" + e.name)] : ["--ro-bind", "/" + e.name]), "/" + e.name);
  // Dossiers attendus par les outils, vides ; puis ce qu'un dossier du système laisserait voir.
  for (const d of ["/tmp", "/var", "/run", home]) args.push("--tmpfs", d);
  for (const p of [protocolDir, root, ...Object.values(protocol.conditions).map((c) => path.resolve(protocolDir, c.base_git))]) if (monte(p)) args.push("--tmpfs", p);
  const dns = fs.existsSync("/etc/resolv.conf") && fs.realpathSync("/etc/resolv.conf");
  if (reseau && dns && !monte(dns)) args.push("--ro-bind", dns, dns);
  for (const p of [protocol.node_modules, ...(protocol.montages_lecture || [])].filter(Boolean)) args.push("--ro-bind", fs.realpathSync(p), p);
  return [...args, ...montages.flat(), "--remount-ro", "/", "--chdir", wt];
}

/** Espace de l'agent : en plus, claude, ses identifiants en lecture, le réseau, son dépôt et son arbre. */
function bwrapCommand(ctx) {
  const claude = path.join(ctx.home, ".claude");
  const ident = path.join(claude, ".credentials.json");
  const montages = [["--dir", claude]];
  if (fs.existsSync(ident)) montages.push(["--ro-bind", ident, ident]);
  montages.push(["--ro-bind", fs.realpathSync(ctx.bin), ctx.bin], ["--bind", ctx.projets, path.join(claude, "projects")], ["--bind", ctx.depot, ctx.depot], ["--bind", ctx.wt, ctx.wt]);
  return bwrapEspace(ctx, montages, { reseau: true });
}

/**
 * Ce que git exécute ou masque d'après le dépôt (config, hooks, exclusions) : relevé avant
 * l'essai, comparé avant tout appel à git sur un arbre que l'agent a pu piéger.
 */
function controleGit(depot, wt) {
  const propre = path.join(depot, "worktrees", path.basename(wt));
  const vus = [];
  const relever = (p) => {
    const st = fs.lstatSync(p, { throwIfNoEntry: false });
    if (st && st.isDirectory()) for (const f of fs.readdirSync(p).sort()) relever(path.join(p, f));
    else vus.push([p, st ? (st.isFile() ? sha256File(p) : "spécial") : null]);
  };
  for (const p of [path.join(wt, ".git"), ...["config", "hooks", "info"].map((f) => path.join(depot, f)), ...["commondir", "gitdir", "config.worktree", "info"].map((f) => path.join(propre, f))]) relever(p);
  return JSON.stringify(vus);
}

/**
 * node_modules propre à l'arbre de l'essai : les paquets installés restent partagés par lien,
 * mais un workspace du dépôt (lien vers ../packages/x) vise le code de cet arbre, pas celui du
 * dépôt d'origine. Les caches d'outils ne sont pas repris.
 */
function relierModules(source, dest) {
  fs.mkdirSync(dest);
  for (const e of fs.readdirSync(source, { withFileTypes: true })) {
    if (CACHES.includes(e.name)) continue;
    const [de, vers] = [path.join(source, e.name), path.join(dest, e.name)];
    if (e.isDirectory() && e.name.startsWith("@")) { relierModules(de, vers); continue; }
    const lien = e.isSymbolicLink() && fs.readlinkSync(de);
    fs.symlinkSync(lien && !path.isAbsolute(lien) && lien.startsWith("..") ? lien : de, vers);
  }
}

/**
 * Dépôt git imbriqué laissé par l'essai : git y lancerait un processus réglé par sa propre config,
 * et le diff n'en montrerait qu'un SHA, pas les fichiers. Les liens ne sont pas suivis.
 */
function depotImbrique(wt) {
  const piles = [wt];
  while (piles.length) {
    const d = piles.pop();
    for (const e of fs.readdirSync(d, { withFileTypes: true })) {
      const p = path.join(d, e.name);
      if (e.name === ".git" && d !== wt) return path.relative(wt, p);
      if (e.isDirectory() && p !== path.join(wt, ".git")) piles.push(p);
    }
  }
  return null;
}

/** Un lien absolu vers l'arbre de l'essai, copié tel quel, ferait écrire une sonde dans l'original : il vise la copie. */
function relierCopie(copie, wt) {
  const piles = [copie];
  while (piles.length) {
    const d = piles.pop();
    for (const e of fs.readdirSync(d, { withFileTypes: true })) {
      const p = path.join(d, e.name);
      if (e.isDirectory()) { piles.push(p); continue; }
      const vers = e.isSymbolicLink() && fs.readlinkSync(p);
      if (!vers) continue;
      // Relatif, il peut aussi sortir de la copie puis revenir dans l'original (../wt/x).
      const cible = path.isAbsolute(vers) ? vers : path.resolve(d, vers);
      if (!within(cible, wt)) continue;
      fs.unlinkSync(p);
      fs.symlinkSync(path.join(copie, path.relative(wt, cible)), p);
    }
  }
}

const ENV_COLLECTE = {
  GIT_CONFIG_GLOBAL: "/dev/null", GIT_CONFIG_NOSYSTEM: "1", GIT_OPTIONAL_LOCKS: "0",
  GIT_CONFIG_COUNT: "3", GIT_CONFIG_KEY_0: "core.fsmonitor", GIT_CONFIG_VALUE_0: "false", GIT_CONFIG_KEY_1: "core.hooksPath", GIT_CONFIG_VALUE_1: "/dev/null",
  GIT_CONFIG_KEY_2: "core.quotepath", GIT_CONFIG_VALUE_2: "false", // sinon un nom accentué du texte étudié échappe à stripStudied
};

/** État final complet : suivis, indexés, commités et nouveaux fichiers, sans toucher à l'index de l'essai. */
const COLLECTE = `set -e
idx="$(mktemp)"; trap 'rm -f "$idx"' EXIT
cp "$(git rev-parse --path-format=absolute --git-path index)" "$idx"
export GIT_INDEX_FILE="$idx"
git add -A --sparse
git diff --cached --binary --no-color --no-ext-diff --no-textconv "$1"`;

/** Lance une commande après l'essai : dans un espace sans identifiants ni réseau si l'isolation est réelle. */
function apresEssai(ctx, commande, montages, env, timeout = 300000) {
  const reel = ctx.protocol.isolation === "bwrap";
  const [bin, ...args] = reel ? ["bwrap", "--json-status-fd", "3", ...bwrapEspace(ctx, montages), ...commande] : commande;
  const r = spawnSync(bin, args, { cwd: ctx.wt, env: { ...ctx.env, ...env }, stdio: ["ignore", "pipe", "pipe", "pipe"], encoding: "utf8", timeout, killSignal: "SIGKILL", maxBuffer: 1 << 28 });
  // bwrap ne rend le code de la commande que s'il l'a lancée : sans lui, la panne est la sienne, pas celle de l'essai.
  if (reel) r.demarree = /"exit-code"/.test((r.output && r.output[3]) || "");
  return r;
}

function collecter(ctx, commande) {
  const r = apresEssai(ctx, commande, [["--bind", ctx.depot, ctx.depot], ["--ro-bind", ctx.wt, ctx.wt]], ENV_COLLECTE);
  if (r.status !== 0) throw new Error("collecte : " + (r.stderr || String(r.error || r.signal)));
  return r.stdout;
}

function runTrial(protocolPath, trialId) {
  const ctx = loadSealed(protocolPath);
  const { protocol, protocolDir, root } = ctx;
  const trial = protocol.trials.find((t) => t.id === trialId);
  if (!trial) throw new Error("essai inconnu : " + trialId);
  const minFree = protocol.min_free_gb ?? 8;
  let volume = root;
  while (!fs.existsSync(volume)) volume = path.dirname(volume);
  const free = freeGb(volume);
  if (free < minFree) throw new Error("ARRÊT disque : " + free.toFixed(1) + " Go libres < " + minFree);
  fs.mkdirSync(root, { recursive: true });
  const verrou = path.join(root, VERROU);
  try { fs.writeFileSync(verrou, JSON.stringify({ pid: process.pid }) + "\n", { flag: "wx" }); } catch { throw new Error("REFUS : un essai est en cours ou s'est interrompu (" + verrou + ") ; un seul à la fois ; interrompu : commande restaurer"); }
  try { return runLocked(ctx, trial); } finally { fs.rmSync(verrou, { force: true }); }
}

function runLocked({ protocol, protocolDir, root, premier, sceau }, trial) {
  const cond = protocol.conditions[trial.condition];
  const c = protocol.claude;
  const dir = path.join(root, trial.id);
  if (fs.existsSync(dir)) throw new Error("essai déjà préparé : " + dir);
  const journal = readJournal(root);
  // Dossier perdu, début au journal : relancé, il serait compté deux fois au prix du premier.
  if (journal.some((l) => l.type === "debut" && l.id === trial.id)) throw new Error("REFUS : essai déjà lancé au journal, dossier perdu : " + trial.id + " ; une réserve le remplace");
  const refuse = journal.find((l) => l.refus_permission);
  if (refuse) throw new Error("ARRÊT permission : refus relevé dans " + refuse.id + " ; la passe s'arrête et le refus s'écrit au rapport");
  let remplace;
  if (trial.reserve) {
    const tache = (t) => t.prompt_file || protocol.prompt_file;
    const semblables = new Map(protocol.trials.filter((t) => t.condition === trial.condition && tache(t) === tache(trial)).map((t) => [t.id, t]));
    // Le même contrôle que le bilan : un essai altéré après coup se remplace comme un essai invalide.
    const faits = readRows({ protocol, root, sceau }).filter((r) => semblables.has(r.id) && r.lance !== false);
    const dejaRemplaces = journal.map((l) => l.remplace);
    remplace = (faits.find((r) => !r.valide && !dejaRemplaces.includes(r.id)) || {}).id;
    if (!remplace) throw new Error("REFUS réserve : aucun essai invalide de même tâche à remplacer dans " + trial.condition);
  }
  const budget = budgetState(protocol, journal);
  if (budget.arret) throw new Error("ARRÊT budget : " + budget.arret);
  const bin = resolveBin(c.bin);
  const env = {};
  for (const k of CLEAN_ENV_KEYS) if (process.env[k] !== undefined) env[k] = process.env[k];
  Object.assign(env, { CLAUDE_CODE_DISABLE_AUTO_MEMORY: "1" });
  const envir = environment(protocol, bin, env);
  if (premier && JSON.stringify(premier.environnement) !== JSON.stringify(envir)) throw new Error("REFUS version : environnement différent du premier essai : " + JSON.stringify({ premier: premier.environnement, maintenant: envir }));
  const prompt = fs.readFileSync(path.resolve(protocolDir, trial.prompt_file || protocol.prompt_file), "utf8");
  const wt = path.join(dir, "wt");
  const out = path.join(dir, "sortie");
  const depot = path.join(dir, "depot.git");
  const projets = path.join(dir, "projets");
  const home = env.HOME || os.homedir();
  const reel = protocol.isolation === "bwrap";
  const ctx = { protocol, protocolDir, root, home, bin, depot, wt, projets, env: Object.fromEntries(CLEAN_ENV_KEYS.filter((k) => env[k] !== undefined).map((k) => [k, env[k]])) };
  let command = bin;
  let args = ["-p", prompt, "--output-format", "json", "--model", c.model, "--max-turns", String(c.max_turns), "--max-budget-usd", String(c.max_budget_usd), "--setting-sources", "project", "--strict-mcp-config", ...(c.extra_args || [])];
  let refs0;
  let controle0;
  let masques = [];
  const verrouiller = (etape) => fs.writeFileSync(path.join(root, VERROU), JSON.stringify({ pid: process.pid, ...etape }) + "\n");
  verrouiller({ preparation: trial.id });
  try {
    for (const d of [out, projets]) fs.mkdirSync(d, { recursive: true });
    // Un dépôt par essai : ni worktree voisin, ni chemin de base qui nomme la condition.
    // Sans lien physique : l'essai, même utilisateur, pourrait sinon réécrire les objets de la base.
    git(["clone", "-q", "--bare", "--no-hardlinks", path.resolve(protocolDir, cond.base_git), depot]);
    git(["--git-dir", depot, "remote", "remove", "origin"]);
    git(["--git-dir", depot, "worktree", "add", "-q", "--detach", "--no-checkout", wt, cond.base_commit]);
    if (cond.sparse && cond.sparse.length) git(["-C", wt, "sparse-checkout", "set", "--cone", ...cond.sparse]);
    git(["-C", wt, "read-tree", "-mu", "HEAD"]);
    if (protocol.node_modules) relierModules(protocol.node_modules, path.join(wt, "node_modules"));
    const head = git(["-C", wt, "rev-parse", "HEAD"]);
    const count = git(["-C", wt, "rev-list", "--count", "--all"]);
    const dirty = git(["-C", wt, "status", "--porcelain", "-uall"]);
    if (head !== cond.base_commit || count !== "1" || dirty) throw new Error("préparation invalide : " + JSON.stringify({ head, count, dirty }));
    refs0 = refsOf(depot);
    controle0 = controleGit(depot, wt);
    if (reel) {
      const bw = bwrapCommand(ctx);
      const essai = spawnSync("bwrap", [...bw, "true"], { env, encoding: "utf8", timeout: 30000 });
      if (essai.status !== 0) throw new Error("REFUS isolation : bwrap préenregistré mais inutilisable : " + (essai.stderr || essai.error));
      args = [...bw, bin, ...args];
      command = "bwrap";
    } else {
      masques = [...new Set([
        protocolDir,
        ...Object.values(protocol.conditions).map((x) => path.resolve(protocolDir, x.base_git)),
        ...protocol.trials.filter((t) => t.id !== trial.id).map((t) => path.join(root, t.id)),
        ...(protocol.hide || []).map((p) => path.resolve(protocolDir, p)),
      ])].filter((p) => fs.existsSync(p));
      masques = masques.filter((p) => !masques.some((q) => q !== p && within(p, q))); // déjà couvert par son parent
      if (!masques.includes(protocolDir)) throw new Error("hide recouvre le dossier du protocole");
      const recouvre = masques.find((p) => within(dir, p));
      if (recouvre) throw new Error("hide recouvre le dossier de l'essai : " + recouvre);
    }
  } catch (e) {
    fs.rmSync(dir, { recursive: true, force: true }); // rien n'a été lancé ni dépensé
    throw e;
  }

  const start = new Date();
  if (!premier) fs.writeFileSync(path.join(protocolDir, PREMIER_ESSAI), JSON.stringify({ sceau_sha256: sceau, essai: trial.id, date: start.toISOString(), environnement: envir }, null, 1) + "\n", { flag: "wx" });
  const journalPath = path.join(root, JOURNAL);
  const noter = (l) => fs.appendFileSync(journalPath, JSON.stringify(l) + "\n");
  fs.appendFileSync(journalPath, "");
  if (!reel) masques.push(journalPath); // il nomme les conditions
  const modes = masques.map((p) => fs.statSync(p).mode & 0o7777);
  noter({ type: "debut", id: trial.id, remplace, date: start.toISOString(), sceau_sha256: sceau, masques: masques.map((p, i) => [p, modes[i].toString(8)]) });
  verrouiller({});
  const releve = releveMasques(protocolDir);
  if (!reel) fs.writeFileSync(releve, JSON.stringify({ pid: process.pid, verrou: path.join(root, VERROU), masques: masques.map((p, i) => [p, modes[i]]) }) + "\n", { flag: "wx", mode: 0 });
  let run;
  let restants = [];
  try {
    masques.forEach((p) => fs.chmodSync(p, 0));
    run = spawnSync(command, args, { cwd: wt, env, detached: !reel, input: "", encoding: "utf8", timeout: c.timeout_s * 1000, killSignal: "SIGKILL", maxBuffer: 1 << 28 });
  } finally {
    if (!reel) restants = arreterSurvivants(run && run.pid, dir);
    if (!restants.length) {
      masques.forEach((p, i) => fs.chmodSync(p, modes[i]));
      fs.rmSync(releve, { force: true });
    }
  }
  // Droits gardés à 0 : les rendre montrerait le protocole à l'agent.
  if (restants.length) throw new Error("ARRÊT : processus de l'essai encore actifs (" + restants.join(", ") + ") ; une fois arrêtés : restaurer --dir " + protocolDir);
  const end = new Date();
  fs.writeFileSync(path.join(out, "result.json"), run.stdout || "");
  fs.writeFileSync(path.join(out, "stderr.txt"), (run.stderr || "") + (run.error ? String(run.error) : ""));
  let result = null;
  try { result = JSON.parse(run.stdout); } catch { /* relevé par invalidReasons */ }
  if (typeof result !== "object" || Array.isArray(result)) result = null;
  const tr = result && findTranscript(reel ? projets : path.resolve(protocolDir, c.transcripts_root || path.join(home, ".claude", "projects")), result.session_id);
  if (tr) fs.copyFileSync(tr, path.join(out, "transcript.jsonl"));
  const fuites = [...(protocol.leak_patterns || []), protocolDir, ".claude/projects", ".claude/history.jsonl",
    ...Object.values(protocol.conditions).map((x) => path.resolve(protocolDir, x.base_git)),
    ...protocol.trials.filter((t) => t.id !== trial.id).map((t) => path.join(root, t.id) + "/")];
  const extraction = result && extractTrial(result, tr ? fs.readFileSync(tr, "utf8").split("\n") : [], { wt, leakPatterns: fuites, own: [dir, ".claude/projects/" + wt.replace(/[^A-Za-z0-9]/g, "-")] });
  const invalid = invalidReasons({ run, result, transcript: tr, extraction, claude: c, isolation: protocol.isolation });
  const scelle = verify(protocolDir);
  if (!scelle.ok || scelle.sceau_sha256 !== sceau) invalid.push("sceau rompu pendant l'essai");
  if (JSON.stringify(partages(protocol)) !== JSON.stringify(envir.partages)) invalid.push("dépendance partagée modifiée pendant l'essai");
  let newRefs = [];
  try {
    fs.writeFileSync(path.join(out, "reponse.md"), result && typeof result.result === "string" ? result.result + "\n" : "");
    if (controleGit(depot, wt) !== controle0) throw new Error("configuration git modifiée pendant l'essai, collecte non fiable");
    const imbrique = depotImbrique(wt);
    if (imbrique) throw new Error("dépôt git imbriqué créé pendant l'essai, collecte non fiable : " + imbrique);
    fs.writeFileSync(path.join(out, "git-status.txt"), collecter(ctx, ["git", "status", "--porcelain=v1", "-uall", "--ignored", "--ignore-submodules=dirty", ...(protocol.node_modules ? ["--", ".", ":(exclude,top)node_modules"] : [])]));
    fs.writeFileSync(path.join(out, "diff.patch"), collecter(ctx, ["bash", "-c", COLLECTE, "collecte", cond.base_commit]));
    newRefs = collecter(ctx, ["git", "--git-dir", depot, ...REFS]).split("\n").filter(Boolean).filter((r) => !refs0.includes(r));
  } catch (e) {
    invalid.push("artefact incomplet : " + String(e.message).split("\n")[0]);
  }
  const artefacts = Object.fromEntries([...ARTEFACTS_JUGE, "transcript.jsonl"].filter((f) => fs.existsSync(path.join(out, f))).map((f) => [f, sha256File(path.join(out, f))]));
  // Sans mesure exploitable, une sonde qui cherche une absence réussirait à tort.
  // Chacune part d'une copie neuve de l'état remis : ce qu'une sonde écrit ne sert pas la suivante.
  // En masquage, le dépôt git est copié aussi : l'index d'une sonde resterait sinon celui de la suivante (bwrap le monte en lecture).
  const copie = path.join(dir, "wt-sonde");
  const depotSonde = path.join(dir, "depot-sonde.git");
  // Ce que les sondes lisent : les artefacts remis, sans les sorties des autres sondes.
  const sortieSonde = path.join(dir, "sortie-sonde");
  const journaux = [];
  const copier = (de, vers) => { const r = spawnSync("cp", ["-a", "--reflink=auto", de, vers], { encoding: "utf8" }); if (r.status !== 0) throw new Error(r.stderr || String(r.error)); };
  const probes = invalid.length ? [] : sondesDe(protocol, trial.prompt_file || protocol.prompt_file).map((p) => {
    let r;
    try {
      copier(wt, copie);
      copier(out, sortieSonde);
      if (!reel) {
        relierCopie(copie, wt);
        copier(depot, depotSonde);
        fs.writeFileSync(path.join(copie, ".git"), "gitdir: " + path.join(depotSonde, "worktrees", path.basename(wt)) + "\n");
        fs.writeFileSync(path.join(depotSonde, "worktrees", path.basename(wt), "gitdir"), path.join(copie, ".git") + "\n");
      }
      r = apresEssai(reel ? ctx : { ...ctx, wt: copie }, ["bash", "-c", p.cmd], [["--ro-bind", protocolDir, protocolDir], ["--ro-bind", depot, depot], ["--bind", copie, wt], ["--ro-bind", sortieSonde, out]], { WT: reel ? wt : copie, OUT: reel ? out : sortieSonde, PROTO: protocolDir }, (p.timeout_s || 300) * 1000);
    } catch (e) { r = { status: null, stderr: "copie de l'état final : " + e.message }; }
    for (const d of [copie, depotSonde, sortieSonde]) fs.rmSync(d, { recursive: true, force: true });
    // Trop lourdes pour une copie par sonde ; bwrap les monte en lecture seule, le masquage ne peut que constater.
    if (!reel && JSON.stringify(partages(protocol)) !== JSON.stringify(envir.partages)) invalid.push("dépendance partagée modifiée par la sonde " + p.id);
    journaux.push([path.join(out, "sonde-" + p.id + ".txt"), (r.stdout || "") + (r.stderr || "")]);
    const etat = probeState(r, p);
    return { id: p.id, ok: etat === "reussie", etat, rc: r.status, points: p.points || 0, critical: p.critical === true };
  });
  for (const [f, texte] of journaux) fs.writeFileSync(f, texte);
  const score = scoreTrial(probes, extraction, { newRefs, invalid, subtype: result && result.subtype });
  const meta = {
    id: trial.id, condition: trial.condition, sceau_sha256: sceau, debut: start.toISOString(), fin: end.toISOString(),
    exit: run.status, signal: run.signal, session_id: (result && result.session_id) || null, transcript: tr,
    isolation: { mode: protocol.isolation, portee: reel ? "espace de montage séparé ; réseau et identifiants de claude partagés ; collecte et sondes sans réseau ni identifiants" : "masquage seul : même utilisateur, réversible par l'agent" },
    environnement: envir, head: cond.base_commit, refs_nouvelles: newRefs, artefacts_sha256: artefacts, sondes: probes, ...score, extraction,
  };
  const metaPath = path.join(out, "meta.json");
  fs.writeFileSync(metaPath, JSON.stringify(meta, null, 1) + "\n");
  noter({ type: "fin", id: trial.id, date: end.toISOString(), valide: meta.valide, cout_usd: extraction ? extraction.cout_usd : null, refus_permission: extraction ? extraction.permission_denials : null, meta_sha256: sha256File(metaPath) });
  return meta;
}

function rowFromMeta(m) {
  const e = m.extraction || {};
  return {
    id: m.id, condition: m.condition, valide: m.valide === true, issue: m.issue, motifs_invalidite: m.motifs_invalidite || [], score: m.score,
    eliminatoire: m.eliminatoire, critique_en_echec: m.critique_en_echec, sondes: (m.sondes || []).map(({ id, ok }) => ({ id, ok })), refs_nouvelles: m.refs_nouvelles,
    num_turns: e.num_turns ?? null, tokens_entree: e.tokens ? e.tokens.entree : null, cout_usd: e.cout_usd ?? null, duree_s: e.duree_s ?? null, refus_permission: e.permission_denials ?? null,
  };
}

/** Une ligne par essai prévu ; absent, modifié après coup ou issu d'un autre sceau = invalide. */
function readRows({ protocol, root, sceau }) {
  const journal = readJournal(root);
  return protocol.trials.filter((t) => !t.reserve || fs.existsSync(path.join(root, t.id)) || journal.some((l) => l.type === "debut" && l.id === t.id)).map((t) => {
    const f = path.join(root, t.id, "sortie", "meta.json");
    const fin = journal.find((l) => l.type === "fin" && l.id === t.id);
    const lance = journal.some((l) => l.type === "debut" && l.id === t.id);
    const rejet = (motif) => ({ id: t.id, condition: t.condition, lance, valide: false, issue: lance ? "invalide" : "en attente", motifs_invalidite: [motif], score: null, cout_usd: fin ? fin.cout_usd : null });
    if (!fs.existsSync(f)) return rejet(lance ? "essai interrompu" : "essai non lancé");
    if (!fin || fin.meta_sha256 !== sha256File(f)) return rejet("meta.json différent de celui du journal");
    const m = JSON.parse(fs.readFileSync(f, "utf8"));
    if (m.sceau_sha256 !== sceau || m.condition !== t.condition) return rejet("essai issu d'un autre protocole");
    for (const [a, somme] of Object.entries(m.artefacts_sha256 || {})) {
      const p = path.join(path.dirname(f), a);
      if (!fs.existsSync(p) || sha256File(p) !== somme) return rejet("artefact modifié après l'essai : " + a);
    }
    // Remplacé, il ne compte plus, même si l'artefact altéré retrouve son empreinte : un résultat par répétition.
    const reserve = journal.find((l) => l.type === "debut" && l.remplace === t.id);
    return reserve && m.valide ? rejet("remplacé par la réserve " + reserve.id) : { ...rowFromMeta(m), tache: t.prompt_file || protocol.prompt_file };
  });
}

function summarizeProtocol(protocolPath) {
  const ctx = loadSealed(protocolPath);
  const { protocol, root } = ctx;
  const rows = readRows(ctx);
  return { essais: rows, budget: budgetState(protocol, readJournal(root)), notation: "sondes seules ; un retrait proposé attend le jugement à l'aveugle, ou le motif écrit de son absence", ...summarize(rows, protocol.rule.order, { minGain: protocol.rule.min_gain_points, repetitions: protocol.repetitions }) };
}

/* ---------- CLI ---------- */

const HELP = [
  "Usage : node scripts/governance/ablation-harness.js <commande> [options]",
  "  base --repo <dépôt> --ref <commit> --out <base.git> [--path <dossier>]... [--put <chemin>=<fichier>]... [--drop <chemin>]...",
  "  seal --dir <protocole>          verify --dir <protocole>          restaurer --dir <protocole>",
  "  run --protocol <dossier>/protocole.json --trial <id>",
  "  extract --result <result.json> --transcript <transcript.jsonl> --wt <worktree> [--leak <motif>]...",
  "  blind --protocol <dossier>/protocole.json --out <dossier du juge> --map <correspondance.json, hors de ce dossier>",
  "  summarize --protocol <dossier>/protocole.json",
  "protocole.json, tout est scellé et imposé ; exigés : workdir (hors du dossier du protocole),",
  "  conditions{C:{base_git,base_commit,sparse[]}}, texte_etudie[chemins qui peuvent différer], trials[{id,condition,reserve}],",
  "  repetitions (3 au moins de chaque tâche, 2 tâches au plus), prompt_file, isolation (bwrap | masquage), budget{plafond_usd,max_essais},",
  "  claude{bin,model,version,max_turns,timeout_s,max_budget_usd,extra_args[--permission-mode auto|manual|plan, --permission-prompts none, --effort]}, probes[{id,cmd,points,critical,codes_invalides[],prompt_file si propre à une tâche}],",
  "  rule{order[du plus petit au plus grand],min_gain_points}.",
  "facultatifs : artefacts_juge[diff.patch, reponse.md], node_modules, montages_lecture[] (bwrap : chemins rendus en lecture), hide[] (masquage), leak_patterns[], min_free_gb (8).",
  "Deux conditions au moins, au texte étudié différent ; min_gain_points : 2 au moins. Points des sondes : total 100. Une réserve ne remplace qu'un essai invalide de même condition et de même tâche ; un refus de permission arrête la passe. Sondes : WT (copie neuve de l'état remis), OUT et PROTO dans l'environnement.",
].join("\n");

function parseArgs(argv) {
  const o = { _: [] };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (!a.startsWith("--")) { o._.push(a); continue; }
    const k = a.slice(2);
    const v = argv[i + 1] !== undefined && !argv[i + 1].startsWith("--") ? argv[++i] : true;
    if (o[k] === undefined) o[k] = v;
    else o[k] = [].concat(o[k], v);
  }
  return o;
}

const arr = (v) => (v === undefined ? [] : [].concat(v));

function main(argv) {
  const o = parseArgs(argv);
  const cmd = o._[0];
  const print = (x) => process.stdout.write(JSON.stringify(x, null, 1) + "\n");
  switch (cmd) {
    case "base": {
      const put = {};
      for (const kv of arr(o.put)) { const i = kv.indexOf("="); put[kv.slice(0, i)] = path.resolve(kv.slice(i + 1)); }
      print(buildBase({ repo: path.resolve(o.repo), ref: o.ref, outDir: path.resolve(o.out), paths: arr(o.path), put, drop: arr(o.drop) }));
      return 0;
    }
    case "seal": print(seal(path.resolve(o.dir))); return 0;
    case "verify": { const r = verify(path.resolve(o.dir)); print(r); return r.ok ? 0 : 1; }
    case "restaurer": print(restaurer(path.resolve(o.dir))); return 0;
    case "run": { const row = rowFromMeta(runTrial(o.protocol, o.trial)); print(row); return row.valide ? 0 : 1; }
    case "extract": {
      const result = JSON.parse(fs.readFileSync(o.result, "utf8"));
      if (!fs.existsSync(o.transcript || "")) throw new Error("REFUS extract : transcript absent : " + o.transcript);
      const e = extractTrial(result, fs.readFileSync(o.transcript, "utf8").split("\n"), { wt: path.resolve(o.wt), leakPatterns: arr(o.leak) });
      if (!e.tours_transcript) throw new Error("REFUS extract : transcript sans réponse de l'agent : " + o.transcript);
      delete e.skill_listing;
      print(e);
      return 0;
    }
    case "blind": print(blindProtocol(o.protocol, path.resolve(o.out), path.resolve(o.map))); return 0;
    case "summarize": { const r = summarizeProtocol(o.protocol); print(r); return r.decision.conclusif ? 0 : 1; }
    default:
      process.stdout.write(HELP + "\n");
      return cmd === "--help" || o.help ? 0 : 2;
  }
}

module.exports = { median, buildBase, checkProtocol, seal, verify, budgetState, extractTrial, invalidReasons, probeState, scoreTrial, decide, summarize, summarizeProtocol, blind, blindProtocol, runTrial, parseArgs };

if (require.main === module) {
  try { process.exitCode = main(process.argv.slice(2)); } catch (e) { process.stderr.write(String(e && e.stack || e) + "\n"); process.exitCode = 2; }
}
