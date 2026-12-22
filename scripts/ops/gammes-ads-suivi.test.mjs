// Tests de scripts/ops/gammes-ads-suivi.mjs (mandat KS). Aucun appel réseau : gh est remplacé
// par un faux qui sert un état figé et note chaque écriture.
import assert from "node:assert/strict";
import { test } from "node:test";

import {
  BRANCH, Blocked, RAW_DIR, RAW_REPO, SUIVI_PATH, applyRows, mark, parseManifest, parseSuivi, proposeRow, run, summary,
} from "./gammes-ads-suivi.mjs";

const REPO = "o/r";
const b64 = (s) => Buffer.from(s, "utf8").toString("base64");
const HEADER = "| gamme | pg_id | mots-clés (Ads, suggestions, V-Level) | questions | preuves RAW | fiche WIKI promue | maquette R3 validée | R3 servie en DEV | maquette R1 validée | R1 servie en DEV | vidéo | réseaux | mesure Google | statut |";
const SEP = "|---|---|---|---|---|---|---|---|---|---|---|---|---|---|";
const row = (gamme, pgId) => "| " + [gamme, pgId, "Ads : 1 CSV", "inconnu", "inconnu", "non", "non", "non", "non", "non", "non", "non", "non", "en attente"].join(" | ") + " |";
const suivi = (rows, counter = rows.length) =>
  ["# Suivi", "", "## Gammes de la boucle", "", counter + " gammes : celles qui ont au moins un CSV Ads de gamme dans RAW (décision 46).", "", HEADER, SEP, ...rows, "", "Notes :", "", "- une note", ""].join("\n");
const manifest = (pgId, libelle) =>
  ["manifest_id: seo-kw-g" + pgId, "periode:", '  debut: "2025-11-01"', "  libelle: 1 novembre 2025 - 31 octobre 2026", "cible:", "  type: gamme", "  pg_id: " + pgId, "  libelle: " + libelle, 'depose_le_utc: "2026-12-12T07:06:22Z"', ""].join("\n");

const notFound = () => Object.assign(new Error("gh: Not Found (HTTP 404)"), { stderr: "gh: Not Found (HTTP 404)" });

/** Faux gh. state.raw : { "<pg_id>": { libelle, manifestPgId, csv: [{name, sha, date}], noManifest } }. */
function fakeGh(state) {
  const writes = [];
  const raw = "repos/" + RAW_REPO;
  const base = "repos/" + REPO;
  const gh = (path, { method = "GET", body } = {}) => {
    if (state.down && path.startsWith(state.down)) throw Object.assign(new Error("HTTP 503"), { stderr: "gh: No server is currently available (HTTP 503)" });
    if (method !== "GET") {
      writes.push({ method, path, body });
      if (path === base + "/git/blobs") return { sha: "blob1" };
      if (path === base + "/git/trees") return { sha: "tree1" };
      if (path === base + "/git/commits") return { sha: "commit1" };
      if (path === base + "/pulls") return { number: 900 };
      return {};
    }
    if (path === raw + "/commits/main") return { sha: "b792e22aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" };
    if (path === raw + "/contents/" + RAW_DIR + "?ref=main") {
      return [...Object.keys(state.raw).map((name) => ({ name, type: "dir" })), ...(state.extra ?? [])];
    }
    const dir = new RegExp("^" + raw + "/contents/" + RAW_DIR + "/([^/?]+)\\?ref=main$").exec(path);
    if (dir) {
      const g = state.raw[dir[1]];
      const files = g.csv.map((c) => ({ name: c.name, type: "file" }));
      if (!g.noManifest) for (const c of g.csv.length ? g.csv : [{ name: "x.csv" }]) files.push({ name: c.name + ".manifest.yaml", type: "file" });
      return files;
    }
    const file = new RegExp("^" + raw + "/contents/" + RAW_DIR + "/([^/?]+)/[^?]+\\.manifest\\.yaml\\?ref=main$").exec(path);
    if (file) {
      const g = state.raw[file[1]];
      return { content: b64(manifest(g.manifestPgId ?? file[1], g.libelle)) };
    }
    const commits = new RegExp("^" + raw + "/commits\\?path=([^&]+)&per_page=100$").exec(path);
    if (commits) {
      const [, , , id, name] = decodeURIComponent(commits[1]).split("/");
      const c = state.raw[id].csv.find((x) => x.name === name);
      return [{ sha: "ffffffffffffffffffffffffffffffffffffffff", commit: { committer: { date: "2026-12-20T00:00:00Z" } } }, { sha: c.sha, commit: { committer: { date: c.date } } }];
    }
    if (path === base + "/contents/" + SUIVI_PATH + "?ref=main" || path === base + "/contents/" + SUIVI_PATH + "?ref=autre") {
      if (state.suivi === null) throw notFound();
      return { content: b64(state.suivi) };
    }
    if (path === base + "/contents/" + SUIVI_PATH + "?ref=" + encodeURIComponent(BRANCH)) {
      if (state.onBranch === undefined) throw notFound();
      return { content: b64(state.onBranch) };
    }
    if (path.startsWith(base + "/pulls?state=open")) return state.open ?? [];
    if (path.startsWith(base + "/pulls?state=closed")) return state.closed ?? [];
    if (path === base + "/git/ref/heads/main") return { object: { sha: "main1" } };
    if (path === base + "/git/commits/main1") return { tree: { sha: "treeMain" } };
    if (path === base + "/git/ref/heads/" + BRANCH) {
      if (!state.branch) throw notFound();
      return { object: { sha: "old" } };
    }
    throw new Error("route non prévue : " + path);
  };
  return { gh, writes };
}

const CSV = { name: "20261205T214258Z-google-ads-keyword-planner.csv", sha: "9b7e6bc1111111111111111111111111111111111", date: "2026-12-12T19:59:57Z" };
const known = () => ({ 243: { libelle: "Bougie de préchauffage", csv: [CSV] }, 402: { libelle: "Plaquette de frein", csv: [CSV] } });
const TABLE = [row("[bougie](x.md)", "243"), row("plaquette-de-frein", "402")];

test("manifeste : le libellé lu est celui de la cible, pas celui de la période", () => {
  assert.deepEqual(parseManifest(manifest("243", "Bougie de préchauffage")), { type: "gamme", pgId: "243", libelle: "Bougie de préchauffage" });
  assert.deepEqual(parseManifest('cible:\n  pg_id: "7"\n  libelle: "Filtre à huile"\n'), { type: null, pgId: "7", libelle: "Filtre à huile" });
  assert.deepEqual(parseManifest("periode:\n  libelle: novembre\n"), { type: null, pgId: null, libelle: null });
});

test("tableau : colonnes, lignes, pg_id et compteur", () => {
  const t = parseSuivi(suivi(TABLE));
  assert.equal(t.columns.length, 14);
  assert.equal(t.rows, 2);
  assert.deepEqual([...t.pgIds], ["243", "402"]);
  assert.deepEqual(t.col, { gamme: 0, pgId: 1, kw: 2, statut: 13 });
  assert.equal(t.counter.n, 2);
});

test("tableau : une forme inattendue arrête le script, rien n'est deviné", () => {
  assert.throws(() => parseSuivi("# Suivi\n\n| nom | id |\n|---|---|\n| a | 1 |\n"), /tableau des gammes introuvable/);
  assert.throws(() => parseSuivi(suivi(TABLE).replace(" | statut |", " | état |")), /colonne « statut » absente/);
  assert.throws(() => parseSuivi(suivi([...TABLE, "| trop-court | 9 | x |"])), /3 colonnes, 14 attendues/);
  assert.throws(() => parseSuivi(suivi(TABLE).replace(SEP + "\n", "")), /ligne de séparation attendue/);
});

test("ligne proposée : autant de colonnes que l'en-tête, « inconnu » hors de ce que RAW prouve", () => {
  const t = parseSuivi(suivi(TABLE));
  const line = proposeRow(t, { pgId: "9999", libelle: "Kit a|b", csv: [CSV, { ...CSV, sha: "2a18bf3000", date: "2026-11-23T10:00:00Z" }] });
  const again = parseSuivi(suivi([...TABLE, line], 3));
  assert.equal(again.rows, 3);
  assert.ok(again.pgIds.has("9999"));
  const cells = line.slice(2, -2).split(/(?<!\\) \| /);
  assert.equal(cells.length, 14);
  assert.equal(cells[0], "« Kit a\\|b » (slug à relever)");
  assert.equal(cells[1], "9999");
  assert.equal(cells[2], "Ads : 2 CSV (\x609b7e6bc\x60, 2026-12-12 ; \x602a18bf3\x60, 2026-11-23) · suggestions : inconnu · V-Level : inconnu");
  assert.deepEqual(cells.slice(3, 13), Array(10).fill("inconnu"));
  assert.equal(cells[13], "en attente");
  assert.match(proposeRow(t, { pgId: "5", libelle: null, csv: [CSV] }), /^\| inconnu \(slug à relever\) \| 5 \|/);
});

test("ajout : en fin de tableau ; le compteur n'est corrigé que s'il était juste", () => {
  const ok = applyRows(parseSuivi(suivi(TABLE)), ["| n | 9 |"]);
  const lines = ok.md.split("\n");
  assert.equal(lines[lines.indexOf(TABLE[1]) + 1], "| n | 9 |");
  assert.ok(ok.md.includes("\n3 gammes : celles qui ont"));
  assert.ok(ok.md.endsWith("- une note\n"));
  const off = applyRows(parseSuivi(suivi(TABLE, 31)), ["| n | 9 |"]);
  assert.ok(off.md.includes("\n31 gammes : "));
  assert.match(off.counter, /laissé tel quel, à corriger à la main \(il annonce 31, le tableau avait 2 lignes avant l'ajout\)/);
  const prose = suivi(TABLE).replace("2 gammes : celles", "2 gammes. 1 a un CSV ; celles");
  const kept = applyRows(parseSuivi(prose), ["| n | 9 |"]);
  assert.ok(kept.md.includes("\n2 gammes. 1 a un CSV"));
  assert.match(kept.counter, /laissé tel quel/);
});

test("tableau rangé par famille : les colonnes sont lues par leur nom, pas par leur rang", () => {
  const md = suivi(TABLE.map((l) => "| Freinage " + l)).replace(HEADER, "| famille " + HEADER).replace(SEP, "|---" + SEP);
  const t = parseSuivi(md);
  assert.deepEqual(t.col, { gamme: 1, pgId: 2, kw: 3, statut: 14 });
  assert.deepEqual([...t.pgIds], ["243", "402"]);
  const cells = proposeRow(t, { pgId: "3859", libelle: "Kit de freins arrière", csv: [CSV] }).slice(2, -2).split(" | ");
  assert.equal(cells.length, 15);
  assert.deepEqual(cells.slice(0, 3), ["inconnu", "« Kit de freins arrière » (slug à relever)", "3859"]);
  assert.equal(cells[14], "en attente");
});

test("toutes les gammes de RAW ont leur ligne : rien à proposer, rien d'écrit", () => {
  const { gh, writes } = fakeGh({ raw: known(), suivi: suivi(TABLE) });
  const r = run(gh, { repo: REPO, apply: true });
  assert.equal(r.action, "none");
  assert.equal(r.dossiers, 2);
  assert.deepEqual(r.manquantes, []);
  assert.equal(writes.length, 0);
  assert.match(summary(r), /^2 dossier\(s\) de gamme dans RAW, 2 ligne\(s\) au tableau \(main\), 0 gamme\(s\) manquante\(s\) ; aucune gamme manquante$/);
});

test("essai à blanc : la gamme manquante est annoncée, rien n'est écrit", () => {
  const { gh, writes } = fakeGh({ raw: { ...known(), 3859: { libelle: "Kit de freins arrière", csv: [CSV] } }, suivi: suivi(TABLE) });
  const r = run(gh, { repo: REPO });
  assert.equal(r.action, "open");
  assert.deepEqual(r.manquantes, ["3859"]);
  assert.match(r.rows[0], /^\| « Kit de freins arrière » \(slug à relever\) \| 3859 \| Ads : 1 CSV \(\x609b7e6bc\x60, 2026-12-12\)/);
  assert.equal(writes.length, 0);
});

test("--appliquer : une PR brouillon qui ne change que le tableau, sur la tête de main", () => {
  const { gh, writes } = fakeGh({ raw: { ...known(), 3859: { libelle: "Kit de freins arrière", csv: [CSV] } }, suivi: suivi(TABLE) });
  const r = run(gh, { repo: REPO, apply: true });
  assert.equal(r.pr, 900);
  assert.deepEqual(r.done, ["PR brouillon #900 ouverte"]);
  const by = (suffix) => writes.find((w) => w.path.endsWith(suffix));
  assert.deepEqual(by("/git/trees").body, { base_tree: "treeMain", tree: [{ path: SUIVI_PATH, mode: "100644", type: "blob", sha: "blob1" }] });
  assert.deepEqual(by("/git/commits").body.parents, ["main1"]);
  assert.deepEqual(by("/git/refs").body, { ref: "refs/heads/" + BRANCH, sha: "commit1" });
  const pr = by("/pulls").body;
  assert.equal(pr.draft, true);
  assert.equal(pr.base, "main");
  assert.equal(pr.head, BRANCH);
  assert.ok(pr.body.includes(mark(["3859"])));
  assert.ok(pr.body.includes("| 3859 | Kit de freins arrière | 1 |"));
  const md = by("/git/blobs").body.content;
  assert.equal(parseSuivi(md).rows, 3);
  assert.ok(md.includes("\n3 gammes : "));
  assert.equal(writes.length, 5);
});

test("une PR ouverte qui propose déjà ces lignes n'est pas réécrite", () => {
  const state = { raw: { ...known(), 3859: { libelle: "Kit de freins arrière", csv: [CSV] } }, suivi: suivi(TABLE) };
  const first = fakeGh(state);
  run(first.gh, { repo: REPO, apply: true });
  const md = first.writes.find((w) => w.path.endsWith("/git/blobs")).body.content;
  const { gh, writes } = fakeGh({ ...state, open: [{ number: 900 }], branch: true, onBranch: md });
  const r = run(gh, { repo: REPO, apply: true });
  assert.equal(r.action, "none");
  assert.equal(r.pr, 900);
  assert.equal(writes.length, 0);
});

test("une PR ouverte en retard d'une gamme est mise à jour, pas doublée", () => {
  const raw = { ...known(), 3859: { libelle: "Kit de freins arrière", csv: [CSV] }, 73: { libelle: "Répartiteur de frein", csv: [CSV] } };
  const { gh, writes } = fakeGh({ raw, suivi: suivi(TABLE), open: [{ number: 900 }], branch: true, onBranch: "ancien" });
  const r = run(gh, { repo: REPO, apply: true });
  assert.equal(r.action, "update");
  assert.deepEqual(r.manquantes, ["73", "3859"]);
  assert.ok(!writes.some((w) => w.method === "POST" && w.path.endsWith("/pulls")));
  assert.deepEqual(writes.find((w) => w.path.endsWith("/git/refs/heads/" + BRANCH)).body, { sha: "commit1", force: true });
  assert.ok(writes.find((w) => w.path.endsWith("/pulls/900")).body.body.includes(mark(["73", "3859"])));
});

test("proposition fermée sans fusion : elle n'est pas rouverte pour les mêmes gammes", () => {
  const raw = { ...known(), 3859: { libelle: "Kit de freins arrière", csv: [CSV] } };
  const closed = [{ number: 880, merged_at: null, body: "x\n" + mark(["3859"]) }];
  const a = fakeGh({ raw, suivi: suivi(TABLE), closed });
  const r = run(a.gh, { repo: REPO, apply: true });
  assert.equal(r.action, "none");
  assert.match(r.reason, /PR #880 fermée sans fusion/);
  assert.equal(a.writes.length, 0);
  const b = fakeGh({ raw: { ...raw, 73: { libelle: "Répartiteur de frein", csv: [CSV] } }, suivi: suivi(TABLE), closed });
  assert.equal(run(b.gh, { repo: REPO, apply: true }).pr, 900);
});

test("tableau absent de la ref lue : BLOQUÉ nommé, rien d'écrit", () => {
  const { gh, writes } = fakeGh({ raw: known(), suivi: null });
  assert.throws(() => run(gh, { repo: REPO, apply: true }), (e) => e instanceof Blocked && /docs\/gammes\/SUIVI\.md est absent de o\/r \(main\)/.test(e.message));
  assert.equal(writes.length, 0);
});

test("API indisponible : une erreur, jamais « rien à proposer »", () => {
  for (const down of ["repos/" + RAW_REPO + "/contents", "repos/" + REPO + "/contents", "repos/" + RAW_REPO + "/commits?path"]) {
    const { gh, writes } = fakeGh({ raw: { ...known(), 3859: { libelle: "Kit", csv: [CSV] } }, suivi: suivi(TABLE), down });
    assert.throws(() => run(gh, { repo: REPO, apply: true }), (e) => !(e instanceof Blocked) && /503/.test(e.message));
    assert.equal(writes.length, 0);
  }
});

test("manifeste d'une autre gamme dans le dossier : erreur, aucune ligne proposée", () => {
  const { gh, writes } = fakeGh({ raw: { ...known(), 3859: { libelle: "Kit", manifestPgId: "402", csv: [CSV] } }, suivi: suivi(TABLE) });
  assert.throws(() => run(gh, { repo: REPO, apply: true }), /gammes\/3859 : le manifeste .* déclare pg_id 402/);
  assert.equal(writes.length, 0);
});

test("dossier sans manifeste : libellé « inconnu » ; dossier sans CSV ou au nom non numérique : écarté et dit", () => {
  const raw = { ...known(), 3859: { libelle: "x", noManifest: true, csv: [CSV] }, 5000: { libelle: "Vide", csv: [] } };
  const { gh } = fakeGh({ raw, suivi: suivi(TABLE), extra: [{ name: "brouillon", type: "dir" }, { name: "LISEZMOI.md", type: "file" }] });
  const r = run(gh, { repo: REPO });
  assert.deepEqual(r.manquantes, ["3859"]);
  assert.match(r.rows[0], /^\| inconnu \(slug à relever\) \| 3859 \|/);
  assert.deepEqual(r.ecartes, ["\x60brouillon\x60 (nom non numérique)", "\x605000\x60 (aucun CSV)"]);
  assert.equal(r.dossiers, 4);
});

test("corps de PR : un nom de dossier libre de RAW (dépôt privé) n'est jamais publié", () => {
  const raw = { ...known(), 3859: { libelle: "Kit", csv: [CSV] }, 5000: { libelle: "Vide", csv: [] } };
  const { gh, writes } = fakeGh({ raw, suivi: suivi(TABLE), extra: [{ name: "client-confidentiel", type: "dir" }] });
  const r = run(gh, { repo: REPO, apply: true });
  const sent = JSON.stringify(writes);
  assert.ok(!sent.includes("client-confidentiel"));
  assert.ok(r.ecartes.some((e) => e.includes("client-confidentiel")));
  const body = writes.find((w) => w.path.endsWith("/pulls")).body.body;
  assert.ok(body.includes("Dossiers sans CSV, écartés : pg_id 5000."));
  assert.ok(body.includes("1 dossier(s) au nom non numérique, écarté(s)"));
});

test("libellé du manifeste : barre verticale et barre oblique inversée échappées, au tableau comme au corps de PR", () => {
  const libelle = "Kit " + String.fromCharCode(92) + " frein | arrière";
  const attendu = "Kit " + String.fromCharCode(92, 92) + " frein " + String.fromCharCode(92) + "| arrière";
  const { gh, writes } = fakeGh({ raw: { ...known(), 3859: { libelle, csv: [CSV] } }, suivi: suivi(TABLE) });
  run(gh, { repo: REPO, apply: true });
  const md = writes.find((w) => w.path.endsWith("/git/blobs")).body.content;
  assert.ok(md.includes("| « " + attendu + " » (slug à relever) | 3859 |"));
  assert.equal(parseSuivi(md).rows, 3);
  assert.ok(writes.find((w) => w.path.endsWith("/pulls")).body.body.includes("| 3859 | " + attendu + " | 1 |"));
});

test("--suivi-ref sert à lire, jamais à proposer", () => {
  const { gh, writes } = fakeGh({ raw: { ...known(), 3859: { libelle: "Kit", csv: [CSV] } }, suivi: suivi(TABLE) });
  assert.equal(run(gh, { repo: REPO, suiviRef: "autre" }).action, "open");
  assert.throws(() => run(gh, { repo: REPO, suiviRef: "autre", apply: true }), /--appliquer ne propose que sur main/);
  assert.equal(writes.length, 0);
});
