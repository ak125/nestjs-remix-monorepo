#!/usr/bin/env node
// Montée de la copie du WIKI servie par le site (mandat KS).
//
// Le pin du sous-module backend/content/automecanik-wiki est la seule autorité de la version
// du WIKI que le site lit. Dependabot (.github/dependabot.yml, gitsubmodule) reste le premier
// porteur de la montée ; ce script est son filet et son complément :
//   1. il écrit dans le corps de la PR de montée la liste des fiches et des exports changés ;
//   2. il ouvre lui-même la PR quand aucune PR Dependabot ne porte la montée ;
//   3. il signale une copie en retard de plus de 7 jours (issue unique, tenue à jour).
// Il ne fusionne rien et ne change aucun circuit de fusion (scripts/ci/merge-circuit.mjs).
//
// Usage :
//   node scripts/ci/wiki-pin-bump.mjs                           essai à blanc, lecture seule
//   node scripts/ci/wiki-pin-bump.mjs --appliquer annotations   corps de la PR Dependabot, issue d'alerte
//   node scripts/ci/wiki-pin-bump.mjs --appliquer filet [--brouillon]   PR du filet
// Sortie : 0 = état lu ; 1 = lecture impossible ou pin qui reculerait ; 2 = usage.
// Une API indisponible fait échouer le script : elle n'est jamais rendue comme « à jour ».
import { execFileSync } from "node:child_process";
import { appendFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

export const PIN_PATH = "backend/content/automecanik-wiki";
export const WIKI_REPO = "ak125/automecanik-wiki";
export const FILET_BRANCH = "chore/wiki-pin-bump";
export const DEPENDABOT = "dependabot[bot]";
export const DEPENDABOT_PREFIX = "dependabot/submodules/backend/content/automecanik-wiki-";
// Délai laissé à Dependabot avant que le filet ouvre la PR : un passage de jour ouvré, plus les
// 3 jours pendant lesquels Dependabot écarte par défaut une version neuve (« cooldown »).
export const FILET_DELAY_DAYS = 3;
export const ALERT_DAYS = 7;
export const ALERT_TITLE = "Copie du WIKI en retard de plus de 7 jours";
// L'API de comparaison ne rend la liste des fichiers que sur la première page, 300 au plus.
const FILES_CAP = 300;
const DAY_MS = 86_400_000;
const MARK_START = "<!-- wiki-pin-bump:debut";
const MARK_END = "<!-- wiki-pin-bump:fin -->";
const STATUS_FR = { added: "ajouté", modified: "modifié", removed: "supprimé", renamed: "renommé" };
const code = (s) => "\x60" + s + "\x60";

export const targetMark = (sha) => MARK_START + " cible=" + sha + " -->";

/** Retard = âge du plus ancien commit du WIKI que le pin ne reprend pas. */
export function lag(oldestIso, now) {
  const t = Date.parse(oldestIso);
  if (Number.isNaN(t)) throw new Error("date de commit illisible : " + oldestIso);
  const ms = Math.max(0, now - t);
  return { days: Math.floor(ms / DAY_MS), due: ms >= FILET_DELAY_DAYS * DAY_MS, late: ms > ALERT_DAYS * DAY_MS };
}

/** Range les fichiers d'une comparaison : fiches (wiki/), exports (exports/), reste compté par dossier. */
export function classifyFiles(files) {
  const fiches = [];
  const exported = [];
  const other = new Map();
  for (const f of files) {
    const paths = [f.filename, f.previous_filename].filter(Boolean);
    const entry = { status: f.status, path: f.filename, previous: f.previous_filename ?? null };
    if (paths.some((p) => p.startsWith("wiki/"))) fiches.push(entry);
    else if (paths.some((p) => p.startsWith("exports/"))) exported.push(entry);
    else {
      const top = f.filename.includes("/") ? f.filename.split("/")[0] : "(racine)";
      other.set(top, (other.get(top) ?? 0) + 1);
    }
  }
  // Ordre des points de code : le même sur toute machine, quelle que soit sa locale.
  const order = (a, b) => (a < b ? -1 : a > b ? 1 : 0);
  const byPath = (a, b) => order(a.path, b.path);
  return { fiches: fiches.sort(byPath), exports: exported.sort(byPath), other: [...other].sort((a, b) => order(a[0], b[0])) };
}

const line = (e) =>
  "- " + (STATUS_FR[e.status] ?? e.status) + " : " + code(e.path) + (e.previous && e.previous !== e.path ? " (avant : " + code(e.previous) + ")" : "");

/** Bloc de corps, identique pour un même couple (pin, cible) : aucune date d'exécution dedans. */
export function renderBlock(range) {
  const { fiches, exports: exported, other } = range.files;
  const out = [
    targetMark(range.head),
    "## Écart entre la copie et le WIKI",
    "",
    "Copie du WIKI (" + code(PIN_PATH) + ") : " + code(range.base.slice(0, 12)) + " → " + code(range.head.slice(0, 12)) + ", " + range.commits +
      " commit(s) ([comparaison](https://github.com/" + WIKI_REPO + "/compare/" + range.base + "..." + range.head + ")). Plus ancien commit non repris : " +
      (range.oldest ? range.oldest.slice(0, 10) : "inconnu") + ".",
    "",
    "### Fiches changées (" + code("wiki/**") + ") : " + fiches.length,
    ...(fiches.length ? fiches.map(line) : ["Aucune."]),
    "",
    "### Exports changés (" + code("exports/**") + ") : " + exported.length,
    ...(exported.length ? exported.map(line) : ["Aucun."]),
    "",
    "### Hors fiches et exports",
    other.length ? other.map(([dir, n]) => code(dir) + " : " + n).join(" · ") : "Aucun fichier.",
  ];
  if (range.truncated) out.push("", "Liste tronquée : l'API de comparaison ne rend que " + FILES_CAP + " fichiers. La comparaison complète est au lien ci-dessus.");
  out.push("", "Relevé de " + code("scripts/ci/wiki-pin-bump.mjs") + ". La PR de montée ne doit changer que le pin du sous-module.", MARK_END);
  return out.join("\n");
}

/** Pose le bloc dans un corps de PR : remplace le bloc existant, sinon l'ajoute à la fin. */
export function upsertBlock(body, block) {
  const text = body ?? "";
  const start = text.indexOf(MARK_START);
  const end = text.indexOf(MARK_END);
  if (start !== -1 && end > start) return text.slice(0, start) + block + text.slice(end + MARK_END.length);
  return (text.trim() ? text.replace(/\s+$/, "") + "\n\n" : "") + block + "\n";
}

/** Décision, sans effet : quoi faire de la PR du filet, et faut-il alerter. */
export function plan(s) {
  const p = { action: "none", closeFilet: false, alert: false, reason: "" };
  if (s.pin === s.head) return { ...p, closeFilet: s.filetOpen, reason: "le pin est à la tête du WIKI" };
  if (s.compareStatus !== "ahead")
    return { ...p, action: "refuse", reason: "la tête du WIKI ne descend pas du pin (comparaison : " + s.compareStatus + ") : le pin ne recule jamais" };
  p.alert = s.lag.late;
  if (s.dependabotCarrying) return { ...p, closeFilet: s.filetOpen, reason: "une PR Dependabot ouverte porte la montée" };
  if (s.filetOpen)
    return s.filetPin === s.head
      ? { ...p, reason: "la PR du filet vise déjà la tête du WIKI" }
      : { ...p, action: "update", reason: "le WIKI a avancé depuis l'ouverture de la PR du filet" };
  if (s.refused) return { ...p, reason: "une PR du filet vers cette tête a été fermée sans fusion : pas de nouvelle PR avant que le WIKI avance" };
  if (!s.lag.due) return { ...p, reason: "retard de " + s.lag.days + " j, sous le délai de " + FILET_DELAY_DAYS + " j laissé à Dependabot" };
  return { ...p, action: "open", reason: "aucune PR ne porte la montée et le retard atteint " + s.lag.days + " j" };
}

export function createGh(exec = execFileSync) {
  return (path, { method = "GET", body } = {}) => {
    const args = ["api", "-X", method, path];
    const opts = { encoding: "utf8", maxBuffer: 64 * 1024 * 1024, stdio: ["pipe", "pipe", "pipe"] };
    if (body !== undefined) {
      args.push("--input", "-");
      opts.input = JSON.stringify(body);
    }
    const out = exec("gh", args, opts);
    return out.trim() ? JSON.parse(out) : null;
  };
}

function optional(gh, path) {
  try {
    return gh(path);
  } catch (e) {
    if (/HTTP 404/.test(String(e.stderr ?? "") + String(e.message ?? ""))) return null;
    throw e;
  }
}

function paged(gh, path) {
  const all = [];
  for (let page = 1; page <= 20; page++) {
    const rows = gh(path + (path.includes("?") ? "&" : "?") + "per_page=100&page=" + page);
    all.push(...rows);
    if (rows.length < 100) return all;
  }
  throw new Error("pagination interrompue à 2000 lignes : " + path);
}

function pinAt(gh, repo, ref) {
  const entry = gh("repos/" + repo + "/contents/" + PIN_PATH + "?ref=" + encodeURIComponent(ref));
  if (entry?.type !== "submodule" || !/^[0-9a-f]{40}$/.test(entry.sha ?? "")) throw new Error(PIN_PATH + " n'est pas un sous-module sur " + ref);
  return entry.sha;
}

/** Compare deux commits du WIKI. Avec pagination, l'API rend les commits du plus ancien au plus récent. */
export function describeRange(gh, base, head, now) {
  const c = gh("repos/" + WIKI_REPO + "/compare/" + base + "..." + head + "?per_page=100&page=1");
  const oldest = c.commits?.[0]?.commit?.committer?.date ?? null;
  const files = c.files ?? [];
  return {
    base, head, status: c.status, commits: c.total_commits ?? 0, oldest,
    lag: oldest ? lag(oldest, now) : { days: 0, due: false, late: false },
    files: classifyFiles(files), truncated: files.length >= FILES_CAP,
  };
}

function filetBody(block, dependabot) {
  const stale = dependabot
    ? "\n\nLa PR Dependabot #" + dependabot.number + " vise " + code(dependabot.target.slice(0, 12)) + ", en retard de plus de " + ALERT_DAYS + " jours sur la tête du WIKI."
    : "";
  return (
    "Montée de la copie du WIKI servie par le site, ouverte par " + code("scripts/ci/wiki-pin-bump.mjs") + " parce qu'aucune PR Dependabot ne porte cette montée." + stale +
    "\n\nSeul le pin du sous-module change. Le contenu est celui de " + code("main") + " du dépôt WIKI, où une promotion suit le principe P10. La fusion suit le circuit que calcule " + code("scripts/ci/merge-circuit.mjs") + ".\n\n" + block + "\n"
  );
}

/** Branche du filet = tête de main + un commit qui ne change que le pin (entrée de mode 160000). */
function pushFilet(gh, repo, head, message) {
  const main = gh("repos/" + repo + "/git/ref/heads/main").object.sha;
  const baseTree = gh("repos/" + repo + "/git/commits/" + main).tree.sha;
  const tree = gh("repos/" + repo + "/git/trees", { method: "POST", body: { base_tree: baseTree, tree: [{ path: PIN_PATH, mode: "160000", type: "commit", sha: head }] } }).sha;
  const commit = gh("repos/" + repo + "/git/commits", { method: "POST", body: { message, tree, parents: [main] } }).sha;
  if (optional(gh, "repos/" + repo + "/git/ref/heads/" + FILET_BRANCH))
    gh("repos/" + repo + "/git/refs/heads/" + FILET_BRANCH, { method: "PATCH", body: { sha: commit, force: true } });
  else gh("repos/" + repo + "/git/refs", { method: "POST", body: { ref: "refs/heads/" + FILET_BRANCH, sha: commit } });
  return commit;
}

function syncAlert(gh, repo, alert, range) {
  const issue = paged(gh, "repos/" + repo + "/issues?state=open").find((i) => !i.pull_request && i.title === ALERT_TITLE);
  if (!alert) {
    if (!issue) return [];
    gh("repos/" + repo + "/issues/" + issue.number, { method: "PATCH", body: { state: "closed", state_reason: "completed" } });
    return ["issue d'alerte #" + issue.number + " fermée"];
  }
  const body =
    "La copie du WIKI servie par le site a plus de " + ALERT_DAYS + " jours de retard sur le dépôt WIKI : une fiche promue n'atteint pas les pages.\n\n" +
    renderBlock(range) +
    "\n\nIssue tenue par le workflow " + code("wiki-pin-bump.yml") + " : elle se ferme seule quand le retard repasse sous le seuil.\n";
  if (!issue) {
    const created = gh("repos/" + repo + "/issues", { method: "POST", body: { title: ALERT_TITLE, body, assignees: [repo.split("/")[0]] } });
    return ["issue d'alerte #" + created.number + " ouverte"];
  }
  if (issue.body === body) return [];
  gh("repos/" + repo + "/issues/" + issue.number, { method: "PATCH", body: { body } });
  return ["issue d'alerte #" + issue.number + " mise à jour"];
}

export function run(gh, { repo, now, apply = new Set(), draft = false }) {
  const pin = pinAt(gh, repo, "main");
  const head = gh("repos/" + WIKI_REPO + "/commits/main").sha;
  const open = paged(gh, "repos/" + repo + "/pulls?state=open");
  const filetPr = open.find((p) => p.head.ref === FILET_BRANCH && p.head.repo?.full_name === repo) ?? null;
  const depPr = open.find((p) => p.user?.login === DEPENDABOT && p.head.ref.startsWith(DEPENDABOT_PREFIX)) ?? null;
  const range = pin === head ? null : describeRange(gh, pin, head, now);

  let dependabot = null;
  if (range && depPr) {
    const target = pinAt(gh, repo, depPr.head.ref);
    const brings = target === head ? range : target === pin ? null : describeRange(gh, pin, target, now);
    const missing = target === head ? null : describeRange(gh, target, head, now);
    // Dependabot « porte » la montée tant que sa PR ne laisse pas de côté un commit de plus de 7 jours.
    dependabot = { number: depPr.number, body: depPr.body ?? "", target, brings, carrying: target === head || (missing.status === "ahead" && !missing.lag.late) };
  }
  const filetPin = range && filetPr ? pinAt(gh, repo, FILET_BRANCH) : null;
  const refused =
    Boolean(range) && !filetPr &&
    gh("repos/" + repo + "/pulls?state=closed&head=" + repo.split("/")[0] + ":" + FILET_BRANCH + "&sort=updated&direction=desc&per_page=30")
      .some((p) => !p.merged_at && (p.body ?? "").includes(targetMark(head)));
  const p = plan({ pin, head, compareStatus: range?.status, lag: range?.lag, dependabotCarrying: Boolean(dependabot?.carrying), filetOpen: Boolean(filetPr), filetPin, refused });

  const done = [];
  if (p.action !== "refuse" && apply.has("annotations")) {
    if (dependabot?.brings?.status === "ahead") {
      const body = upsertBlock(dependabot.body, renderBlock(dependabot.brings));
      if (body !== dependabot.body) {
        gh("repos/" + repo + "/pulls/" + dependabot.number, { method: "PATCH", body: { body } });
        done.push("corps de la PR Dependabot #" + dependabot.number + " mis à jour");
      }
    }
    done.push(...syncAlert(gh, repo, p.alert, range));
  }
  if (apply.has("filet")) {
    if (p.closeFilet) {
      gh("repos/" + repo + "/issues/" + filetPr.number + "/comments", { method: "POST", body: { body: "Fermée par " + code("scripts/ci/wiki-pin-bump.mjs") + " : " + p.reason + "." } });
      gh("repos/" + repo + "/pulls/" + filetPr.number, { method: "PATCH", body: { state: "closed" } });
      gh("repos/" + repo + "/git/refs/heads/" + FILET_BRANCH, { method: "DELETE" });
      done.push("PR du filet #" + filetPr.number + " fermée");
    }
    if (p.action === "open" || p.action === "update") {
      const title = "chore(deps): monter " + PIN_PATH + " de " + pin.slice(0, 7) + " à " + head.slice(0, 7);
      const block = renderBlock(range);
      pushFilet(gh, repo, head, title + "\n\nSeul le pin du sous-module change (" + range.commits + " commit(s) du WIKI).");
      if (p.action === "open") {
        const created = gh("repos/" + repo + "/pulls", { method: "POST", body: { title, head: FILET_BRANCH, base: "main", body: filetBody(block, dependabot), draft } });
        done.push("PR du filet #" + created.number + " ouverte");
      } else {
        gh("repos/" + repo + "/pulls/" + filetPr.number, { method: "PATCH", body: { title, body: upsertBlock(filetPr.body, block) } });
        done.push("PR du filet #" + filetPr.number + " mise à jour");
      }
    }
  }
  return {
    pin, head, commits: range?.commits ?? 0, oldest: range?.oldest ?? null, lagDays: range?.lag.days ?? 0,
    action: p.action, closeFilet: p.closeFilet, alert: p.alert, reason: p.reason,
    dependabot: dependabot && { number: dependabot.number, target: dependabot.target, carrying: dependabot.carrying },
    filet: filetPr?.number ?? null, done, block: range ? renderBlock(range) : null,
  };
}

function main(argv) {
  const apply = new Set();
  let draft = false;
  for (let i = 0; i < argv.length; i++) {
    if (argv[i] === "--appliquer" && ["annotations", "filet"].includes(argv[i + 1])) apply.add(argv[++i]);
    else if (argv[i] === "--brouillon") draft = true;
    else {
      console.error("usage : wiki-pin-bump.mjs [--appliquer annotations|filet]... [--brouillon]");
      process.exit(2);
    }
  }
  let r;
  try {
    r = run(createGh(), { repo: process.env.GITHUB_REPOSITORY || "ak125/nestjs-remix-monorepo", now: Date.now(), apply, draft });
  } catch (e) {
    console.error("::error::wiki-pin-bump : lecture ou écriture impossible : " + String(e.stderr || e.message).trim());
    process.exit(1);
  }
  const { block, ...summary } = r;
  console.log(JSON.stringify(summary, null, 2));
  if (block && !apply.size) console.log("\n" + block);
  if (process.env.GITHUB_OUTPUT)
    appendFileSync(process.env.GITHUB_OUTPUT, "action=" + r.action + "\nclose_filet=" + r.closeFilet + "\nalerte=" + r.alert + "\nretard=" + r.lagDays + "\n");
  if (r.action === "refuse") {
    console.error("::error::wiki-pin-bump : " + r.reason);
    process.exit(1);
  }
}

if (process.argv[1] === fileURLToPath(import.meta.url)) main(process.argv.slice(2));
