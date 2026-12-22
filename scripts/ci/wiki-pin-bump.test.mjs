// Tests du filet de montée de la copie du WIKI (mandat KS). Aucun appel réseau : gh est simulé.
import assert from "node:assert/strict";
import { test } from "node:test";
import {
  ALERT_TITLE, DEPENDABOT, DEPENDABOT_PREFIX, FILET_BRANCH, PIN_PATH, WIKI_REPO,
  classifyFiles, lag, plan, renderBlock, run, targetMark, upsertBlock,
} from "./wiki-pin-bump.mjs";

const REPO = "ak125/nestjs-remix-monorepo";
const PIN = "8".repeat(40);
const HEAD = "7".repeat(40);
const MID = "6".repeat(40);
const MAIN = "a".repeat(40);
const NOW = Date.parse("2026-12-22T15:00:00Z");
const DAY = 86_400_000;
const iso = (ms) => new Date(ms).toISOString();

// Fichiers réellement changés entre le pin du 11 oct. 2026 et la tête du WIKI du 22 déc. 2026.
const FILES = [
  { status: "modified", filename: "exports/diagnostic/_index.json" },
  { status: "modified", filename: "exports/diagnostic/gamme/filtre-a-air.json" },
  { status: "added", filename: "exports/diagnostic/gamme/plaquette-de-frein.json" },
  { status: "added", filename: "exports/seo/gamme/plaquette-de-frein.json" },
  { status: "added", filename: "wiki/gamme/plaquette-de-frein.md" },
  { status: "modified", filename: "_scripts/build.py" },
  { status: "added", filename: "proposals/x.md" },
  { status: "modified", filename: "CLAUDE.md" },
];
const compare = (oldestMs, over = {}) => ({ status: "ahead", total_commits: 50, commits: [{ commit: { committer: { date: iso(oldestMs) } } }], files: FILES, ...over });
const pr = (number, login, ref, body = "") => ({ number, body, user: { login }, head: { ref, repo: { full_name: REPO } }, merged_at: null });

function fake(state) {
  const calls = [];
  const notFound = () => Object.assign(new Error("gh: Not Found (HTTP 404)"), { stderr: "gh: Not Found (HTTP 404)" });
  const gh = (path, { method = "GET", body } = {}) => {
    calls.push({ method, path, body });
    if (state.down) throw Object.assign(new Error("gh: HTTP 503"), { stderr: "HTTP 503: Service Unavailable" });
    if (method !== "GET") {
      if (path.endsWith("/git/trees")) return { sha: "newtree" };
      if (path.endsWith("/git/commits")) return { sha: "newcommit" };
      return { number: path.endsWith("/pulls") ? 900 : 901 };
    }
    const base = "repos/" + REPO;
    if (path.startsWith(base + "/contents/" + PIN_PATH + "?ref=")) {
      const sha = state.pins[decodeURIComponent(path.split("ref=")[1])];
      if (!sha) throw notFound();
      return { type: "submodule", sha };
    }
    if (path === "repos/" + WIKI_REPO + "/commits/main") return { sha: state.head ?? HEAD };
    if (path.startsWith(base + "/pulls?state=open")) return state.open ?? [];
    if (path.startsWith(base + "/pulls?state=closed")) return state.closed ?? [];
    if (path.startsWith(base + "/issues?state=open")) return state.issues ?? [];
    if (path.startsWith("repos/" + WIKI_REPO + "/compare/")) {
      const c = state.compare[path.split("/compare/")[1].split("?")[0]];
      if (!c) throw new Error("comparaison inattendue : " + path);
      return c;
    }
    if (path === base + "/git/ref/heads/main") return { object: { sha: MAIN } };
    if (path === base + "/git/commits/" + MAIN) return { tree: { sha: "basetree" } };
    if (path === base + "/git/ref/heads/" + FILET_BRANCH) {
      if (!state.branch) throw notFound();
      return { object: { sha: "old" } };
    }
    throw new Error("appel inattendu : " + path);
  };
  return { gh, writes: () => calls.filter((c) => c.method !== "GET") };
}
const late = () => ({ pins: { main: PIN }, compare: { [PIN + "..." + HEAD]: compare(NOW - 70 * DAY) } });
const both = new Set(["annotations", "filet"]);

test("retard : 7 jours pile n'alertent pas, au-delà oui ; le filet attend 3 jours", () => {
  assert.deepEqual(lag(iso(NOW - 7 * DAY), NOW), { days: 7, due: true, late: false });
  assert.equal(lag(iso(NOW - 7 * DAY - 1000), NOW).late, true);
  assert.equal(lag(iso(NOW - 3 * DAY + 1000), NOW).due, false);
  assert.equal(lag(iso(NOW - 3 * DAY), NOW).due, true);
  assert.equal(lag(iso(NOW + DAY), NOW).days, 0);
  assert.throws(() => lag("pas une date", NOW), /illisible/);
});

test("classement : fiches, exports, reste compté par dossier ; une fiche renommée hors de wiki/ reste une fiche", () => {
  const c = classifyFiles([...FILES, { status: "renamed", filename: "_archive/disque.md", previous_filename: "wiki/gamme/disque.md" }]);
  assert.deepEqual(c.fiches.map((f) => f.path), ["_archive/disque.md", "wiki/gamme/plaquette-de-frein.md"]);
  assert.equal(c.exports.length, 4);
  assert.deepEqual(c.other, [["(racine)", 1], ["_scripts", 1], ["proposals", 1]]);
});

test("bloc : liste les fiches et les exports, ne dépend pas de l'heure d'exécution, dit quand la liste est tronquée", () => {
  const range = { base: PIN, head: HEAD, commits: 50, oldest: "2026-10-12T19:28:58Z", files: classifyFiles(FILES), truncated: false };
  const block = renderBlock(range);
  assert.match(block, /Fiches changées \(.wiki\/\*\*.\) : 1\n- ajouté : .wiki\/gamme\/plaquette-de-frein\.md./);
  assert.match(block, /Exports changés \(.exports\/\*\*.\) : 4/);
  assert.match(block, /- modifié : .exports\/diagnostic\/gamme\/filtre-a-air\.json./);
  assert.match(block, /Plus ancien commit non repris : 2026-10-12\./);
  assert.ok(block.startsWith(targetMark(HEAD)));
  assert.equal(renderBlock({ ...range, lag: { days: 99 } }), block);
  assert.doesNotMatch(block, /tronquée/);
  assert.match(renderBlock({ ...range, truncated: true }), /Liste tronquée/);
  assert.match(renderBlock({ ...range, files: classifyFiles([]) }), /Aucune\.[\s\S]*Aucun\.[\s\S]*Aucun fichier\./);
});

test("corps : le bloc s'ajoute une fois, puis se remplace sans toucher au reste", () => {
  const a = renderBlock({ base: PIN, head: MID, commits: 1, oldest: null, files: classifyFiles([]), truncated: false });
  const b = renderBlock({ base: PIN, head: HEAD, commits: 2, oldest: null, files: classifyFiles(FILES), truncated: false });
  const first = upsertBlock("Texte de Dependabot.\n", a);
  assert.ok(first.startsWith("Texte de Dependabot.\n\n" + a));
  const second = upsertBlock(first + "\nSuite.\n", b);
  assert.ok(second.startsWith("Texte de Dependabot.\n\n" + b));
  assert.ok(second.endsWith("\nSuite.\n"));
  assert.ok(!second.includes(targetMark(MID)));
  assert.equal(upsertBlock(null, a), a + "\n");
});

test("plan : chaque situation a une seule issue", () => {
  const s = { pin: PIN, head: HEAD, compareStatus: "ahead", lag: { days: 5, due: true, late: false }, dependabotCarrying: false, filetOpen: false, filetPin: null, refused: false };
  assert.equal(plan(s).action, "open");
  assert.equal(plan({ ...s, lag: { days: 2, due: false, late: false } }).action, "none");
  assert.equal(plan({ ...s, refused: true }).action, "none");
  assert.deepEqual([plan({ ...s, dependabotCarrying: true, filetOpen: true }).action, plan({ ...s, dependabotCarrying: true, filetOpen: true }).closeFilet], ["none", true]);
  assert.equal(plan({ ...s, filetOpen: true, filetPin: HEAD }).action, "none");
  assert.equal(plan({ ...s, filetOpen: true, filetPin: MID }).action, "update");
  for (const status of ["behind", "diverged", "identical", undefined]) assert.equal(plan({ ...s, compareStatus: status }).action, "refuse");
  assert.deepEqual(plan({ ...s, head: PIN, filetOpen: true }), { action: "none", closeFilet: true, alert: false, reason: "le pin est à la tête du WIKI" });
  assert.equal(plan({ ...s, lag: { days: 8, due: true, late: true }, refused: true }).alert, true);
});

test("essai à blanc : lit l'état, annonce la PR à ouvrir et l'alerte, n'écrit rien", () => {
  const f = fake(late());
  const r = run(f.gh, { repo: REPO, now: NOW });
  assert.deepEqual([r.action, r.alert, r.lagDays, r.commits], ["open", true, 70, 50]);
  assert.match(r.block, /plaquette-de-frein/);
  assert.equal(f.writes().length, 0);
});

test("filet : la PR ne change que le pin (entrée 160000) et part de la tête de main", () => {
  const f = fake(late());
  const r = run(f.gh, { repo: REPO, now: NOW, apply: new Set(["filet"]), draft: true });
  const [tree, commit, ref, pull] = f.writes();
  assert.deepEqual(tree.body, { base_tree: "basetree", tree: [{ path: PIN_PATH, mode: "160000", type: "commit", sha: HEAD }] });
  assert.deepEqual(commit.body.parents, [MAIN]);
  assert.deepEqual([ref.method, ref.body], ["POST", { ref: "refs/heads/" + FILET_BRANCH, sha: "newcommit" }]);
  assert.deepEqual([pull.body.head, pull.body.base, pull.body.draft], [FILET_BRANCH, "main", true]);
  assert.match(pull.body.body, /wiki\/gamme\/plaquette-de-frein\.md/);
  assert.equal(f.writes().length, 4);
  assert.deepEqual(r.done, ["PR du filet #900 ouverte"]);
});

test("filet : une PR ouverte dont le WIKI a dépassé la cible est remise à la tête, son texte gardé", () => {
  const f = fake({ ...late(), pins: { main: PIN, [FILET_BRANCH]: MID }, branch: true, open: [pr(77, "automecanik-actions[bot]", FILET_BRANCH, "Intro.\n\n" + targetMark(MID) + "\nvieux\n<!-- wiki-pin-bump:fin -->\n\nPied.")] });
  const r = run(f.gh, { repo: REPO, now: NOW, apply: new Set(["filet"]) });
  const w = f.writes();
  assert.deepEqual([w[2].method, w[2].body], ["PATCH", { sha: "newcommit", force: true }]);
  assert.ok(w[3].path.endsWith("/pulls/77"));
  assert.match(w[3].body.body, /^Intro\.[\s\S]*plaquette-de-frein[\s\S]*Pied\.$/);
  assert.equal(r.action, "update");
});

test("Dependabot d'abord : sa PR à la tête du WIKI reçoit la liste, aucun doublon n'est ouvert", () => {
  const dep = DEPENDABOT_PREFIX + "7777777";
  const f = fake({ ...late(), pins: { main: PIN, [dep]: HEAD }, open: [pr(50, DEPENDABOT, dep, "Bumps the pin.")] });
  const r = run(f.gh, { repo: REPO, now: NOW, apply: both });
  const w = f.writes();
  assert.ok(w[0].path.endsWith("/pulls/50") && w[0].body.body.startsWith("Bumps the pin.\n\n" + targetMark(HEAD)));
  assert.ok(!w.some((c) => c.path.endsWith("/pulls") || c.path.includes("/git/")));
  assert.deepEqual([r.action, r.dependabot.carrying, r.alert], ["none", true, true]);
});

test("Dependabot à l'arrêt : sa PR laisse de côté un commit de plus de 7 jours, le filet ouvre la sienne et le dit", () => {
  const dep = DEPENDABOT_PREFIX + "6666666";
  const state = { ...late(), pins: { main: PIN, [dep]: MID }, open: [pr(50, DEPENDABOT, dep)] };
  state.compare[PIN + "..." + MID] = compare(NOW - 70 * DAY, { total_commits: 18 });
  state.compare[MID + "..." + HEAD] = compare(NOW - 30 * DAY, { total_commits: 32 });
  const f = fake(state);
  const r = run(f.gh, { repo: REPO, now: NOW, apply: new Set(["filet"]) });
  assert.deepEqual([r.action, r.dependabot.carrying], ["open", false]);
  assert.match(f.writes().at(-1).body.body, /La PR Dependabot #50 vise/);
  state.compare[MID + "..." + HEAD] = compare(NOW - 2 * DAY, { total_commits: 2 });
  assert.equal(run(fake(state).gh, { repo: REPO, now: NOW }).action, "none");
});

test("PR du filet fermée sans fusion : pas de nouvelle PR vers la même tête, l'alerte reste", () => {
  const closed = [pr(60, "automecanik-actions[bot]", FILET_BRANCH, targetMark(HEAD))];
  const f = fake({ ...late(), closed });
  const r = run(f.gh, { repo: REPO, now: NOW, apply: new Set(["filet"]) });
  assert.deepEqual([r.action, r.alert, f.writes().length], ["none", true, 0]);
  const other = fake({ ...late(), closed: [pr(60, "automecanik-actions[bot]", FILET_BRANCH, targetMark(MID))] });
  assert.equal(run(other.gh, { repo: REPO, now: NOW }).action, "open");
});

test("API indisponible : le script échoue, il ne rend jamais « à jour »", () => {
  assert.throws(() => run(fake({ ...late(), down: true }).gh, { repo: REPO, now: NOW }), /503/);
  assert.throws(() => run(fake({ pins: {}, compare: {} }).gh, { repo: REPO, now: NOW }), /404/);
});

test("alerte : une seule issue, ouverte au-delà de 7 jours, inchangée si rien ne bouge, fermée au retour à la normale", () => {
  const open = fake(late());
  assert.deepEqual(run(open.gh, { repo: REPO, now: NOW, apply: new Set(["annotations"]) }).done, ["issue d'alerte #901 ouverte"]);
  const created = open.writes()[0].body;
  assert.deepEqual([created.title, created.assignees], [ALERT_TITLE, ["ak125"]]);
  const same = fake({ ...late(), issues: [{ number: 5, title: ALERT_TITLE, body: created.body }, { number: 6, title: ALERT_TITLE, pull_request: {} }] });
  assert.equal(run(same.gh, { repo: REPO, now: NOW + DAY, apply: new Set(["annotations"]) }).done.length, 0);
  const fresh = fake({ pins: { main: PIN }, compare: { [PIN + "..." + HEAD]: compare(NOW - 2 * DAY) }, issues: [{ number: 5, title: ALERT_TITLE, body: "x" }] });
  assert.deepEqual(run(fresh.gh, { repo: REPO, now: NOW, apply: new Set(["annotations"]) }).done, ["issue d'alerte #5 fermée"]);
  const none = fake({ pins: { main: PIN }, compare: { [PIN + "..." + HEAD]: compare(NOW - 2 * DAY) } });
  assert.equal(run(none.gh, { repo: REPO, now: NOW, apply: new Set(["annotations"]) }).done.length, 0);
});

test("pin à jour : rien à ouvrir, la PR du filet restée ouverte est fermée et sa branche retirée", () => {
  const f = fake({ pins: { main: HEAD }, compare: {}, open: [pr(77, "automecanik-actions[bot]", FILET_BRANCH)], issues: [] });
  const r = run(f.gh, { repo: REPO, now: NOW, apply: both });
  assert.deepEqual([r.action, r.alert, r.closeFilet], ["none", false, true]);
  assert.deepEqual(f.writes().map((c) => c.method + " " + c.path.split(REPO)[1]), ["POST /issues/77/comments", "PATCH /pulls/77", "DELETE /git/refs/heads/" + FILET_BRANCH]);
});

test("le pin ne recule jamais : tête du WIKI non descendante du pin = refus, sans aucune écriture", () => {
  const f = fake({ pins: { main: PIN }, compare: { [PIN + "..." + HEAD]: compare(NOW - 70 * DAY, { status: "diverged" }) }, issues: [{ number: 5, title: ALERT_TITLE, body: "x" }] });
  const r = run(f.gh, { repo: REPO, now: NOW, apply: both });
  assert.deepEqual([r.action, f.writes().length], ["refuse", 0]);
});
