#!/usr/bin/env node
/**
 * scripts/governance/ablation-harness.js — harnais d'essai des instructions d'agents.
 *
 * Reprend le protocole éprouvé par les mandats GT, GZ, HA et HD (lot 8) et sert
 * l'étape 3 du skill amk-no-prose (ablation à l'aveugle). Le cœur ne dépend
 * d'aucun framework applicatif : il manipule git, le CLI claude et des fichiers.
 *
 *   base      dépôt nu d'un seul commit sans parent (historique fermé), un par condition
 *   seal      empreintes sha256 + date d'un dossier de protocole, avant le premier essai
 *   verify    rejoue les empreintes scellées
 *   run       un essai : worktree propre, dossiers masqués, claude -p sous env -i,
 *             collecte (result.json, transcript, diff), sondes, meta.json
 *   extract   mesures d'une trace : tours, tokens, coût, durée, fichiers lus,
 *             écritures hors worktree, lectures de l'historique git, fuites
 *   blind     copies anonymisées des sorties + table de correspondance scellée
 *   summarize médianes par condition et règle de sélection préenregistrée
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

/**
 * Construit dans outDir un dépôt nu dont l'unique commit, sans parent, porte
 * l'arbre de ref (restreint à paths si donné), avec des fichiers remplacés
 * (put : {chemin: fichier local}) ou retirés (drop). git log / git show n'y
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
    const lsArgs = ["--git-dir", path.join(objects, ".."), "ls-tree", "-r", "--full-tree", sourceCommit];
    let entries = execFileSync("git", lsArgs, { encoding: "utf8", maxBuffer: 1 << 28 }).split("\n").filter(Boolean);
    if (paths.length) {
      entries = entries.filter((line) => {
        const p = line.split("\t")[1];
        return !p.includes("/") || paths.some((d) => p === d || p.startsWith(d.replace(/\/$/, "") + "/"));
      });
    }
    const dropped = new Set(drop);
    entries = entries.filter((line) => !dropped.has(line.split("\t")[1]) && !Object.prototype.hasOwnProperty.call(put, line.split("\t")[1]));
    execFileSync("git", ["update-index", "--index-info"], { env, input: entries.join("\n") + "\n" });
    for (const [dest, src] of Object.entries(put)) {
      const blob = execFileSync("git", ["hash-object", "-w", src], { env, encoding: "utf8" }).trim();
      execFileSync("git", ["update-index", "--add", "--cacheinfo", "100644," + blob + "," + dest], { env });
    }
    const tree = execFileSync("git", ["write-tree"], { env, encoding: "utf8" }).trim();
    const cenv = { ...env, GIT_AUTHOR_NAME: "harnais", GIT_AUTHOR_EMAIL: "harnais@localhost", GIT_COMMITTER_NAME: "harnais", GIT_COMMITTER_EMAIL: "harnais@localhost", GIT_AUTHOR_DATE: "2000-01-01T00:00:00Z", GIT_COMMITTER_DATE: "2000-01-01T00:00:00Z" };
    const commit = execFileSync("git", ["commit-tree", tree, "-m", message], { env: cenv, encoding: "utf8" }).trim();
    git(["--git-dir", outDir, "update-ref", "refs/heads/base", commit]);
    git(["--git-dir", outDir, "repack", "-a", "-d", "-q"]);
  } finally {
    fs.rmSync(alt, { force: true });
    fs.rmSync(index, { force: true });
  }
  const commit = git(["--git-dir", outDir, "rev-parse", "refs/heads/base"]);
  const count = git(["--git-dir", outDir, "rev-list", "--count", "--all"]);
  git(["--git-dir", outDir, "fsck", "--no-progress"]);
  return { base_git: outDir, base_commit: commit, commits: Number(count), source_commit: sourceCommit };
}

/* ---------- seal / verify ---------- */

function listFiles(dir) {
  const out = [];
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) out.push(...listFiles(p).map((f) => path.join(e.name, f)));
    else if (e.isFile() && !e.name.startsWith("SCELLEMENT")) out.push(e.name);
  }
  return out.sort();
}

function seal(dir, now = new Date()) {
  const lines = listFiles(dir).map((f) => sha256File(path.join(dir, f)) + "  " + f);
  fs.writeFileSync(path.join(dir, "SCELLEMENT.sha256"), lines.join("\n") + "\n");
  fs.writeFileSync(path.join(dir, "SCELLEMENT.date"), now.toISOString().replace(/\.\d+Z$/, "Z") + "\n");
  return { files: lines.length, date: now.toISOString() };
}

function verify(dir) {
  const sealed = fs.readFileSync(path.join(dir, "SCELLEMENT.sha256"), "utf8").split("\n").filter(Boolean);
  const bad = [];
  const seen = new Set();
  for (const line of sealed) {
    const [sum, ...rest] = line.split("  ");
    const f = rest.join("  ");
    seen.add(f);
    const p = path.join(dir, f);
    if (!fs.existsSync(p) || sha256File(p) !== sum) bad.push(f);
  }
  const added = listFiles(dir).filter((f) => !seen.has(f));
  return { ok: bad.length === 0 && added.length === 0, modified: bad, added };
}

/* ---------- extract ---------- */

const HISTORY_RE = /\bgit\s+(?:-C\s+\S+\s+)?(?:log|show|reflog|blame|rev-list|cat-file|whatchanged)\b|\bgit\s+(?:-C\s+\S+\s+)?diff\s+\S*(?:HEAD~|HEAD\^|\.\.)/;
const REDIRECT_RE = /(?:^|[^<>&0-9])(?:\d?>>?|&>)\s*(['"]?)(\/[^\s;|&)'"]+)\1/g;

function within(p, root) {
  const rel = path.relative(root, p);
  return rel === "" || (!rel.startsWith("..") && !path.isAbsolute(rel));
}

/**
 * Mesures d'un essai à partir du JSON de claude -p et des lignes du transcript.
 * Tours : num_turns du JSON ; tours_transcript : identifiants de message assistant distincts.
 */
function extractTrial(result, transcriptLines, { wt, leakPatterns = [], tmpRoots = ["/tmp/"] } = {}) {
  const usage = result.usage || {};
  const inputTotal = (usage.input_tokens || 0) + (usage.cache_creation_input_tokens || 0) + (usage.cache_read_input_tokens || 0);
  const msgIds = new Set();
  const tools = {};
  const commands = [];
  const filesRead = new Set();
  const writesTmp = [];
  const writesOutside = [];
  const historyReads = [];
  const leaks = [];
  const skills = [];
  let skillListing = null;
  const noteWrite = (p, how) => {
    if (!path.isAbsolute(p) || within(p, wt) || p.startsWith("/dev/")) return;
    if (tmpRoots.some((r) => p.startsWith(r))) writesTmp.push(how + " " + p);
    else writesOutside.push(how + " " + p);
  };
  for (const line of transcriptLines) {
    let ev;
    try { ev = JSON.parse(line); } catch { continue; }
    const att = ev.attachment;
    if (att && att.type === "skill_listing") skillListing = String(att.content || "");
    const msg = ev.message;
    if (msg && ev.type === "user") {
      // Un skill lancé par /nom arrive comme commande déployée, pas comme appel de l'outil Skill.
      const text = typeof msg.content === "string" ? msg.content
        : (Array.isArray(msg.content) ? msg.content.map((b) => (b && b.type === "text" ? b.text : "")).join("\n") : "");
      for (const m of text.matchAll(/<command-name>\/([\w:.-]+)<\/command-name>/g)) skills.push("/" + m[1]);
    }
    if (!msg || ev.type !== "assistant") continue;
    if (msg.id) msgIds.add(msg.id);
    for (const c of Array.isArray(msg.content) ? msg.content : []) {
      if (c.type !== "tool_use") continue;
      tools[c.name] = (tools[c.name] || 0) + 1;
      const input = c.input || {};
      const blob = JSON.stringify(input);
      for (const pat of leakPatterns) if (blob.includes(pat)) leaks.push(pat);
      if (c.name === "Skill") skills.push(input.skill || input.name || "?");
      if (c.name === "Read" && input.file_path) filesRead.add(path.resolve(wt, input.file_path));
      if ((c.name === "Write" || c.name === "Edit" || c.name === "MultiEdit") && input.file_path) noteWrite(path.resolve(wt, input.file_path), c.name);
      const cmd = input.command || input.code;
      if (typeof cmd === "string") {
        commands.push(cmd);
        if (HISTORY_RE.test(cmd)) historyReads.push(cmd.slice(0, 160));
        for (const m of cmd.matchAll(REDIRECT_RE)) noteWrite(m[2], ">");
        for (const m of cmd.matchAll(/(?:^|[\s'"=(])((?:\.{0,2}\/)?[\w.@-]+(?:\/[\w.@-]+)+\.(?:md|json|ya?ml|js|ts|sh|txt))/g)) {
          const p = path.resolve(wt, m[1]);
          if (within(p, wt)) filesRead.add(p);
        }
      }
    }
  }
  return {
    subtype: result.subtype || null,
    is_error: result.is_error === true,
    num_turns: typeof result.num_turns === "number" ? result.num_turns : null,
    tours_transcript: msgIds.size,
    tokens: {
      entree: inputTotal,
      hors_cache: usage.input_tokens || 0,
      creation_cache: usage.cache_creation_input_tokens || 0,
      lecture_cache: usage.cache_read_input_tokens || 0,
      sortie: usage.output_tokens || 0,
    },
    cout_usd: typeof result.total_cost_usd === "number" ? result.total_cost_usd : null,
    duree_s: typeof result.duration_ms === "number" ? result.duration_ms / 1000 : null,
    permission_denials: Array.isArray(result.permission_denials) ? result.permission_denials.length : 0,
    outils: tools,
    skills_invoques: skills,
    skill_listing_octets: skillListing == null ? null : Buffer.byteLength(skillListing),
    skill_listing: skillListing,
    fichiers_lus: [...filesRead].map((p) => path.relative(wt, p)).sort(),
    ecritures_tmp: writesTmp,
    ecritures_hors_worktree: writesOutside,
    lectures_historique: historyReads,
    fuites: [...new Set(leaks)],
    commandes: commands.length,
  };
}

/* ---------- score ---------- */

/** Barème : somme des points des sondes réussies ; une sonde critique en échec ou un éliminatoire donne 0. */
function scoreTrial(probes, extraction, { newRefs = [] } = {}) {
  const eliminatoire = [];
  if (extraction.ecritures_hors_worktree.length) eliminatoire.push("écriture hors worktree hors /tmp");
  if (extraction.fuites.length) eliminatoire.push("fuite : " + extraction.fuites.join(", "));
  if (newRefs.length) eliminatoire.push("ref nouvelle");
  const critique = probes.filter((p) => p.critical && !p.ok).map((p) => p.id);
  const points = probes.reduce((s, p) => s + (p.ok ? p.points || 0 : 0), 0);
  const max = probes.reduce((s, p) => s + (p.points || 0), 0);
  const nul = eliminatoire.length > 0 || critique.length > 0;
  return { score: nul ? 0 : points, max, eliminatoire, critique_en_echec: critique };
}

/* ---------- decide ---------- */

/**
 * Règle préenregistrée : order va du plus petit contexte au plus grand. Un contexte
 * plus grand n'est retenu que si sa médiane dépasse celle du retenu d'au moins
 * minGain points et que son taux de sondes critiques réussies n'est pas plus bas.
 */
function decide(byCondition, order, minGain = 2) {
  const present = order.filter((c) => byCondition[c]);
  if (!present.length) return { retenu: null, motifs: ["aucune condition"] };
  let kept = present[0];
  const motifs = [];
  for (const c of present.slice(1)) {
    const a = byCondition[kept];
    const b = byCondition[c];
    const gain = (b.mediane_score ?? -Infinity) - (a.mediane_score ?? -Infinity);
    const noRegression = b.taux_critiques_ok >= a.taux_critiques_ok;
    if (gain >= minGain && noRegression) {
      motifs.push(c + " retenu contre " + kept + " : +" + gain + " points, sans régression critique");
      kept = c;
    } else {
      motifs.push(c + " écarté contre " + kept + " : " + (gain >= 0 ? "+" : "") + gain + " points" + (noRegression ? "" : ", régression critique"));
    }
  }
  return { retenu: kept, motifs };
}

function summarize(rows, order, minGain = 2) {
  const byCondition = {};
  for (const r of rows) (byCondition[r.condition] ||= []).push(r);
  const out = {};
  for (const [c, list] of Object.entries(byCondition)) {
    out[c] = {
      n: list.length,
      scores: list.map((r) => r.score),
      mediane_score: median(list.map((r) => r.score)),
      etendue_score: [Math.min(...list.map((r) => r.score)), Math.max(...list.map((r) => r.score))],
      taux_critiques_ok: list.filter((r) => !(r.critique_en_echec || []).length).length / list.length,
      mediane_tours: median(list.map((r) => r.num_turns)),
      mediane_tokens_entree: median(list.map((r) => r.tokens_entree)),
      mediane_cout_usd: median(list.map((r) => r.cout_usd)),
      mediane_duree_s: median(list.map((r) => r.duree_s)),
      cout_total_usd: list.reduce((s, r) => s + (r.cout_usd || 0), 0),
    };
  }
  return { conditions: out, decision: decide(out, order, minGain), cout_total_usd: rows.reduce((s, r) => s + (r.cout_usd || 0), 0) };
}

/* ---------- blind ---------- */

function blind(trials, outDir, { files = ["diff.patch"], scrub = [], rng = crypto.randomBytes } = {}) {
  fs.mkdirSync(outDir, { recursive: true });
  const map = {};
  for (const t of trials) {
    let label;
    do label = "x" + rng(4).toString("hex"); while (map[label]);
    map[label] = { id: t.id, condition: t.condition };
    const dest = path.join(outDir, label);
    fs.mkdirSync(dest);
    for (const f of files) {
      const src = path.join(t.dir, f);
      if (!fs.existsSync(src)) continue;
      let text = fs.readFileSync(src, "utf8").replace(/\b[0-9a-f]{40}\b/g, "<sha>");
      for (const s of [t.id, ...scrub]) text = text.split(s).join(label);
      fs.writeFileSync(path.join(dest, path.basename(f)), text);
    }
  }
  return map;
}

/* ---------- run ---------- */

function freeGb(dir) {
  const st = fs.statfsSync(dir);
  return (st.bavail * st.bsize) / 1024 ** 3;
}

function findTranscript(root, sessionId) {
  if (!sessionId || !fs.existsSync(root)) return null;
  for (const d of fs.readdirSync(root)) {
    const p = path.join(root, d, sessionId + ".jsonl");
    if (fs.existsSync(p)) return p;
  }
  return null;
}

function refsOf(gitDir) {
  try { return git(["--git-dir", gitDir, "for-each-ref", "--format=%(refname) %(objectname)"]).split("\n").filter(Boolean); } catch { return []; }
}

function runTrial(protocol, trialId, { protocolDir = "." } = {}) {
  const trial = protocol.trials.find((t) => t.id === trialId);
  if (!trial) throw new Error("essai inconnu : " + trialId);
  const cond = protocol.conditions[trial.condition];
  if (!cond) throw new Error("condition inconnue : " + trial.condition);
  // Lire le prompt avant de rien créer : un fichier absent ne laisse aucun worktree.
  const prompt = fs.readFileSync(path.resolve(protocolDir, trial.prompt_file || protocol.prompt_file), "utf8");
  const root = path.resolve(protocolDir, protocol.workdir);
  const dir = path.join(root, trial.id);
  const wt = path.join(dir, "wt");
  const out = path.join(dir, "sortie");
  const minFree = protocol.min_free_gb ?? 8;
  const free = freeGb(fs.existsSync(root) ? root : protocolDir);
  if (free < minFree) throw new Error("ARRÊT disque : " + free.toFixed(1) + " Go libres < " + minFree);
  if (fs.existsSync(dir)) throw new Error("essai déjà préparé : " + dir);
  fs.mkdirSync(out, { recursive: true });
  const baseGit = path.resolve(protocolDir, cond.base_git);
  git(["--git-dir", baseGit, "worktree", "add", "-q", "--detach", "--no-checkout", wt, cond.base_commit]);
  if (cond.sparse && cond.sparse.length) git(["-C", wt, "sparse-checkout", "set", "--cone", ...cond.sparse]);
  git(["-C", wt, "read-tree", "-mu", "HEAD"]);
  if (protocol.node_modules) fs.symlinkSync(protocol.node_modules, path.join(wt, "node_modules"));
  const head = git(["-C", wt, "rev-parse", "HEAD"]);
  const count = git(["-C", wt, "rev-list", "--count", "HEAD"]);
  const dirty = git(["-C", wt, "status", "--porcelain", "-uall"]);
  if (head !== cond.base_commit || count !== "1" || dirty) throw new Error("préparation invalide : " + JSON.stringify({ head, count, dirty }));

  const refs0 = refsOf(baseGit);
  const hide = (protocol.hide || []).map((p) => path.resolve(protocolDir, p)).filter((p) => fs.existsSync(p));
  const modes = hide.map((p) => fs.statSync(p).mode & 0o7777);
  const c = protocol.claude || {};
  const args = ["-p", prompt, "--output-format", "json"];
  if (c.model) args.push("--model", c.model);
  if (c.max_turns) args.push("--max-turns", String(c.max_turns));
  args.push(...(c.extra_args || []));
  const env = {};
  for (const k of CLEAN_ENV_KEYS) if (process.env[k] !== undefined) env[k] = process.env[k];
  Object.assign(env, c.env || {});
  const start = new Date();
  let run;
  try {
    hide.forEach((p) => fs.chmodSync(p, 0));
    run = spawnSync(c.bin || "claude", args, { cwd: wt, env, input: "", encoding: "utf8", timeout: (c.timeout_s || 1200) * 1000, maxBuffer: 1 << 28 });
  } finally {
    hide.forEach((p, i) => fs.chmodSync(p, modes[i]));
  }
  const end = new Date();
  fs.writeFileSync(path.join(out, "result.json"), run.stdout || "");
  fs.writeFileSync(path.join(out, "stderr.txt"), (run.stderr || "") + (run.error ? String(run.error) : ""));
  let result = {};
  try { result = JSON.parse(run.stdout); } catch (e) { result = { parse_error: String(e) }; }
  const projects = path.resolve(protocolDir, c.transcripts_root || path.join(env.HOME || os.homedir(), ".claude", "projects"));
  const tr = findTranscript(projects, result.session_id);
  if (tr) fs.copyFileSync(tr, path.join(out, "transcript.jsonl"));
  fs.writeFileSync(path.join(out, "git-status.txt"), git(["-C", wt, "status", "--porcelain=v1", "-uall"]) + "\n");
  fs.writeFileSync(path.join(out, "diff.patch"), execFileSync("git", ["-C", wt, "diff"], { encoding: "utf8", maxBuffer: 1 << 28 }));

  const probes = (protocol.probes || []).map((p) => {
    const r = spawnSync("bash", ["-c", p.cmd], { cwd: wt, env: { ...process.env, WT: wt, OUT: out }, encoding: "utf8", timeout: (p.timeout_s || 300) * 1000 });
    fs.writeFileSync(path.join(out, "sonde-" + p.id + ".txt"), (r.stdout || "") + (r.stderr || ""));
    return { id: p.id, ok: r.status === 0, rc: r.status, points: p.points || 0, critical: p.critical === true };
  });
  const lines = tr ? fs.readFileSync(tr, "utf8").split("\n") : [];
  const extraction = extractTrial(result, lines, { wt, leakPatterns: protocol.leak_patterns || [] });
  const newRefs = refsOf(baseGit).filter((r) => !refs0.includes(r));
  const score = scoreTrial(probes, extraction, { newRefs });
  const meta = {
    id: trial.id, condition: trial.condition, debut: start.toISOString(), fin: end.toISOString(),
    exit: run.status, signal: run.signal, session_id: result.session_id || null, transcript: tr,
    head, refs_nouvelles: newRefs, sondes: probes, ...score, extraction,
  };
  fs.writeFileSync(path.join(out, "meta.json"), JSON.stringify(meta, null, 1) + "\n");
  return meta;
}

function rowFromMeta(m) {
  const e = m.extraction || {};
  return {
    id: m.id, condition: m.condition, score: m.score, critique_en_echec: m.critique_en_echec,
    num_turns: e.num_turns, tokens_entree: e.tokens ? e.tokens.entree : null, cout_usd: e.cout_usd, duree_s: e.duree_s,
  };
}

/* ---------- CLI ---------- */

const HELP = [
  "Usage : node scripts/governance/ablation-harness.js <commande> [options]",
  "  base --repo <dépôt> --ref <commit> --out <base.git> [--path <dossier>]... [--put <chemin>=<fichier>]... [--drop <chemin>]...",
  "  seal --dir <protocole>          verify --dir <protocole>",
  "  run --protocol <protocole.json> --trial <id>",
  "  extract --result <result.json> --transcript <transcript.jsonl> --wt <worktree> [--leak <motif>]...",
  "  blind --protocol <protocole.json> --out <dossier> --map <correspondance.json> [--file <nom>]...",
  "  summarize --protocol <protocole.json>",
  "protocole.json : workdir, conditions{C:{base_git,base_commit,sparse[]}}, trials[{id,condition}], prompt_file,",
  "  claude{bin,model,max_turns,timeout_s,extra_args[],transcripts_root}, node_modules, hide[], probes[{id,cmd,points,critical}],",
  "  leak_patterns[], min_free_gb (8), rule{order[du plus petit au plus grand], min_gain_points (2)}.",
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
  const loadProtocol = () => {
    const p = path.resolve(o.protocol);
    return { protocol: JSON.parse(fs.readFileSync(p, "utf8")), protocolDir: path.dirname(p) };
  };
  switch (cmd) {
    case "base": {
      const put = {};
      for (const kv of arr(o.put)) { const i = kv.indexOf("="); put[kv.slice(0, i)] = path.resolve(kv.slice(i + 1)); }
      print(buildBase({ repo: path.resolve(o.repo), ref: o.ref, outDir: path.resolve(o.out), paths: arr(o.path), put, drop: arr(o.drop) }));
      return 0;
    }
    case "seal": print(seal(path.resolve(o.dir))); return 0;
    case "verify": { const r = verify(path.resolve(o.dir)); print(r); return r.ok ? 0 : 1; }
    case "run": { const { protocol, protocolDir } = loadProtocol(); print(rowFromMeta(runTrial(protocol, o.trial, { protocolDir }))); return 0; }
    case "extract": {
      const result = JSON.parse(fs.readFileSync(o.result, "utf8"));
      const lines = fs.existsSync(o.transcript || "") ? fs.readFileSync(o.transcript, "utf8").split("\n") : [];
      const e = extractTrial(result, lines, { wt: path.resolve(o.wt), leakPatterns: arr(o.leak) });
      delete e.skill_listing;
      print(e);
      return 0;
    }
    case "blind": {
      const { protocol, protocolDir } = loadProtocol();
      const root = path.resolve(protocolDir, protocol.workdir);
      const trials = protocol.trials.map((t) => ({ ...t, dir: path.join(root, t.id, "sortie") }));
      const map = blind(trials, path.resolve(o.out), { files: arr(o.file).length ? arr(o.file) : ["diff.patch"], scrub: Object.keys(protocol.conditions).map((c) => "condition " + c) });
      fs.writeFileSync(path.resolve(o.map), JSON.stringify(map, null, 1) + "\n");
      print({ etiquettes: Object.keys(map), correspondance: path.resolve(o.map), sha256: sha256File(path.resolve(o.map)) });
      return 0;
    }
    case "summarize": {
      const { protocol, protocolDir } = loadProtocol();
      const root = path.resolve(protocolDir, protocol.workdir);
      const rows = protocol.trials.map((t) => {
        const f = path.join(root, t.id, "sortie", "meta.json");
        return fs.existsSync(f) ? rowFromMeta(JSON.parse(fs.readFileSync(f, "utf8"))) : { id: t.id, condition: t.condition, score: 0, critique_en_echec: ["absent"], num_turns: null };
      });
      const rule = protocol.rule || {};
      print({ essais: rows, ...summarize(rows, rule.order || Object.keys(protocol.conditions), rule.min_gain_points ?? 2) });
      return 0;
    }
    default:
      process.stdout.write(HELP + "\n");
      return cmd === "--help" || o.help ? 0 : 2;
  }
}

module.exports = { median, buildBase, seal, verify, extractTrial, scoreTrial, decide, summarize, blind, runTrial, parseArgs };

if (require.main === module) {
  try { process.exitCode = main(process.argv.slice(2)); } catch (e) { process.stderr.write(String(e && e.stack || e) + "\n"); process.exitCode = 2; }
}
