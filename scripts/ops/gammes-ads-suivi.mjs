#!/usr/bin/env node
// Détection d'une nouvelle gamme Ads (mandat KS, M2 bis).
//
// Chaque dossier sources/seo-keywords/gammes/<pg_id>/ de RAW porte les exports Google Ads d'une
// gamme. Ce script compare ces dossiers au tableau docs/gammes/SUIVI.md et propose, en PR
// brouillon, la ligne de chaque gamme absente du tableau.
// Il ne lit de RAW que des noms de fichiers, des manifestes et des dates de commit : aucun
// contenu de RAW n'entre dans le site (P10). La ligne proposée ne porte que ce que RAW prouve
// (pg_id, libellé du manifeste, nombre de CSV, commit et date de dépôt) ; tout le reste vaut
// « inconnu », au sens du tableau : non relevé. Le slug n'est jamais déduit du libellé.
//
// Usage :
//   node scripts/ops/gammes-ads-suivi.mjs                     essai à blanc, lecture seule
//   node scripts/ops/gammes-ads-suivi.mjs --suivi-ref <ref>   lire le tableau sur une autre ref (lecture seule)
//   node scripts/ops/gammes-ads-suivi.mjs --appliquer         ouvrir ou tenir la PR brouillon
// Sortie : 0 = comparaison faite ; 1 = lecture impossible ou source incohérente ; 2 = usage ;
//          3 = BLOQUÉ, le tableau est absent de la ref lue.
// Une API indisponible fait échouer le script : elle n'est jamais rendue comme « rien à proposer ».
import { execFileSync } from "node:child_process";
import { fileURLToPath } from "node:url";

export const RAW_REPO = "ak125/automecanik-raw";
export const RAW_DIR = "sources/seo-keywords/gammes";
export const SUIVI_PATH = "docs/gammes/SUIVI.md";
export const BRANCH = "chore/gammes-ads-suivi";
const UNKNOWN = "inconnu";

const code = (s) => "\x60" + s + "\x60";
export const mark = (ids) => "<!-- gammes-ads-suivi: pg_id=" + ids.join(",") + " -->";

/** Le tableau n'existe pas sur la ref lue : rien à comparer, rien à écrire. */
export class Blocked extends Error {}

// ---------------------------------------------------------------------------------------------
// Fonctions pures
// ---------------------------------------------------------------------------------------------

/** Champs utiles d'un manifeste RAW (bloc « cible »), sans dépendance YAML. */
export function parseManifest(text) {
  const block = /^cible:[ \t]*\r?\n((?:[ \t]+.*(?:\r?\n|$))+)/m.exec(text);
  const field = (name) => {
    const m = block && new RegExp("^[ \\t]+" + name + ":[ \\t]*(.*?)[ \\t]*$", "m").exec(block[1]);
    const value = m ? m[1].replace(/^(["'])(.*)\1$/, "$2") : "";
    return value === "" ? null : value;
  };
  return { type: field("type"), pgId: field("pg_id"), libelle: field("libelle") };
}

/** Cellules d'une ligne de tableau Markdown, ou null si la ligne n'en est pas une. */
function splitRow(line) {
  const t = line.trim();
  if (t.length < 2 || !t.startsWith("|") || !t.endsWith("|")) return null;
  return t.slice(1, -1).split(/(?<!\\)\|/).map((c) => c.trim());
}

/** Lit le tableau des gammes. Une forme inattendue lève : le script ne devine pas une colonne. */
export function parseSuivi(md) {
  const lines = md.split("\n");
  const header = lines.findIndex((l) => {
    const c = splitRow(l);
    return c !== null && c.includes("gamme") && c.includes("pg_id");
  });
  if (header < 0) throw new Error("tableau des gammes introuvable dans " + SUIVI_PATH + " (en-tête à colonnes « gamme » et « pg_id » attendu)");
  const columns = splitRow(lines[header]);
  const col = { gamme: columns.indexOf("gamme"), pgId: columns.indexOf("pg_id"), kw: columns.findIndex((c) => c.startsWith("mots-clés")), statut: columns.indexOf("statut") };
  if (col.statut < 0) throw new Error("colonne « statut » absente du tableau de " + SUIVI_PATH);
  const separator = splitRow(lines[header + 1] ?? "");
  if (!separator || separator.length !== columns.length || !separator.every((c) => /^:?-+:?$/.test(c))) {
    throw new Error("ligne de séparation attendue sous l'en-tête du tableau de " + SUIVI_PATH);
  }
  const pgIds = new Set();
  let unreadable = 0;
  let end = header + 2;
  for (; end < lines.length && lines[end].trim().startsWith("|"); end++) {
    const cells = splitRow(lines[end]);
    if (!cells || cells.length !== columns.length) {
      throw new Error("ligne " + (end + 1) + " de " + SUIVI_PATH + " : " + (cells ? cells.length : 0) + " colonnes, " + columns.length + " attendues");
    }
    if (/^\d+$/.test(cells[col.pgId])) pgIds.add(cells[col.pgId]);
    else unreadable++;
  }
  let counter = null;
  for (let i = header - 1; i >= 0 && !lines[i].startsWith("#"); i--) {
    const m = /^(\d+) gammes?(?![\p{L}\d-])/u.exec(lines[i]);
    if (m) {
      counter = { index: i, n: Number(m[1]), simple: /^\d+ gammes? :/.test(lines[i]) };
      break;
    }
  }
  return { lines, header, columns, col, end, rows: end - (header + 2), pgIds, unreadable, counter };
}

/** Texte libre dans une cellule de tableau Markdown : barre oblique inversée et barre verticale échappées, une seule ligne. */
const cell = (s) => String(s).replace(/\\/g, "\\\\").replace(/\|/g, "\\|").replace(/\s+/g, " ").trim();

/** La ligne proposée pour une gamme : ce que RAW prouve, « inconnu » partout ailleurs. */
export function proposeRow(table, gamme) {
  const ads = "Ads : " + gamme.csv.length + " CSV (" + gamme.csv.map((c) => code(c.sha.slice(0, 7)) + ", " + c.date.slice(0, 10)).join(" ; ") + ")";
  const cells = table.columns.map((_, i) => {
    if (i === table.col.gamme) return (gamme.libelle ? "« " + cell(gamme.libelle) + " »" : UNKNOWN) + " (slug à relever)";
    if (i === table.col.pgId) return gamme.pgId;
    if (i === table.col.kw) return ads + " · suggestions : " + UNKNOWN + " · V-Level : " + UNKNOWN;
    if (i === table.col.statut) return "en attente";
    return UNKNOWN;
  });
  return "| " + cells.join(" | ") + " |";
}

/**
 * Ajoute les lignes en fin de tableau. Le compteur n'est corrigé que s'il était juste et que sa
 * phrase est de la forme « N gammes : … » ; une phrase à plusieurs nombres reste à la main.
 */
export function applyRows(table, rows) {
  const lines = [...table.lines];
  lines.splice(table.end, 0, ...rows);
  let counter = "absent";
  if (table.counter) {
    if (table.counter.simple && table.counter.n === table.rows) {
      lines[table.counter.index] = lines[table.counter.index].replace(/^\d+/, String(table.rows + rows.length));
      counter = "passé de " + table.rows + " à " + (table.rows + rows.length);
    } else {
      counter = "laissé tel quel, à corriger à la main (il annonce " + table.counter.n + ", le tableau avait " + table.rows + " lignes avant l'ajout)";
    }
  }
  return { md: lines.join("\n"), counter };
}

/**
 * Corps de la PR : ce qui est proposé, d'où cela vient, ce qui reste à relever.
 * RAW est un dépôt privé et ce dépôt est public : d'un dossier écarté, le corps ne publie qu'un
 * pg_id ou un nombre, jamais un nom de dossier libre. Le détail reste dans la sortie locale.
 */
function prBody(gammes, rawHead, counter, skipped) {
  const out = [
    "Proposition de " + code("scripts/ops/gammes-ads-suivi.mjs") + " : " + gammes.length + " gamme(s) ont un export Google Ads dans RAW (" +
      code(RAW_DIR + "/") + ", RAW " + code(rawHead.slice(0, 7)) + ") et aucune ligne dans " + code(SUIVI_PATH) + ".",
    "",
    "| pg_id | libellé du manifeste | CSV | dépôt dans RAW |",
    "|---|---|---|---|",
  ];
  for (const g of gammes) {
    out.push("| " + g.pgId + " | " + (g.libelle ? cell(g.libelle) : UNKNOWN) + " | " + g.csv.length + " | " +
      g.csv.map((c) => code(c.sha.slice(0, 7)) + ", " + c.date.slice(0, 10)).join(" ; ") + " |");
  }
  out.push("", "Chaque ligne ajoutée ne porte que ce que RAW prouve. « " + UNKNOWN + " » veut dire non relevé ; le slug est à relever, il n'est pas déduit du libellé. Compteur du tableau : " + counter + ".");
  if (skipped.empty.length) out.push("", "Dossiers sans CSV, écartés : pg_id " + skipped.empty.join(", ") + ".");
  if (skipped.odd) out.push("", skipped.odd + " dossier(s) au nom non numérique, écarté(s) : détail dans la sortie locale du script.");
  out.push("", "Seul " + code(SUIVI_PATH) + " change. La fusion suit le circuit que calcule " + code("scripts/ci/merge-circuit.mjs") + ".", "", mark(gammes.map((g) => g.pgId)));
  return out.join("\n") + "\n";
}

// ---------------------------------------------------------------------------------------------
// Lecture et écriture par l'API GitHub (gh)
// ---------------------------------------------------------------------------------------------

function createGh(exec = execFileSync) {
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

const isNotFound = (e) => /HTTP 404/.test(String(e?.stderr ?? "") + String(e?.message ?? ""));
const fromBase64 = (s) => Buffer.from(s, "base64").toString("utf8");
const apiPath = (p) => p.split("/").map(encodeURIComponent).join("/");

function optional(gh, path) {
  try {
    return gh(path);
  } catch (e) {
    if (isNotFound(e)) return null;
    throw e;
  }
}

function readSuivi(gh, repo, ref) {
  const file = optional(gh, "repos/" + repo + "/contents/" + SUIVI_PATH + "?ref=" + encodeURIComponent(ref));
  if (!file) throw new Blocked(SUIVI_PATH + " est absent de " + repo + " (" + ref + ") : aucun tableau à comparer");
  return fromBase64(file.content);
}

/** Ce que RAW prouve pour un dossier de gamme : CSV, commit de dépôt de chacun, libellé du manifeste. */
function readRawGamme(gh, pgId) {
  const dir = RAW_DIR + "/" + pgId;
  const files = gh("repos/" + RAW_REPO + "/contents/" + apiPath(dir) + "?ref=main").filter((f) => f.type === "file");
  const manifests = files.filter((f) => f.name.endsWith(".csv.manifest.yaml")).map((f) => f.name).sort();
  let libelle = null;
  if (manifests.length) {
    const m = parseManifest(fromBase64(gh("repos/" + RAW_REPO + "/contents/" + apiPath(dir + "/" + manifests.at(-1)) + "?ref=main").content));
    if (m.pgId !== null && m.pgId !== pgId) throw new Error("RAW " + dir + " : le manifeste " + manifests.at(-1) + " déclare pg_id " + m.pgId);
    libelle = m.libelle;
  }
  const csv = files.filter((f) => f.name.endsWith(".csv")).map((f) => f.name).sort().map((name) => {
    const commits = gh("repos/" + RAW_REPO + "/commits?path=" + encodeURIComponent(dir + "/" + name) + "&per_page=100");
    const first = commits.at(-1);
    if (!first) throw new Error("RAW " + dir + "/" + name + " : aucun commit lu");
    return { name, sha: first.sha, date: first.commit.committer.date };
  });
  return { pgId, libelle, csv };
}

export function run(gh, { repo, suiviRef = "main", apply = false }) {
  if (apply && suiviRef !== "main") throw new Error("--appliquer ne propose que sur main : retirer --suivi-ref");
  const rawHead = gh("repos/" + RAW_REPO + "/commits/main").sha;
  const dirs = gh("repos/" + RAW_REPO + "/contents/" + RAW_DIR + "?ref=main").filter((e) => e.type === "dir");
  const ids = dirs.map((e) => e.name).filter((n) => /^\d+$/.test(n)).sort((a, b) => Number(a) - Number(b));
  const odd = dirs.map((e) => e.name).filter((n) => !/^\d+$/.test(n));
  const skipped = odd.map((n) => code(n) + " (nom non numérique)");
  const empty = [];
  const table = parseSuivi(readSuivi(gh, repo, suiviRef));
  const gammes = [];
  for (const id of ids.filter((i) => !table.pgIds.has(i))) {
    const g = readRawGamme(gh, id);
    if (g.csv.length) gammes.push(g);
    else {
      skipped.push(code(id) + " (aucun CSV)");
      empty.push(id);
    }
  }
  const rows = gammes.map((g) => proposeRow(table, g));
  const result = {
    raw: rawHead, suiviRef, dossiers: ids.length, lignes: table.rows, sansPgId: table.unreadable,
    manquantes: gammes.map((g) => g.pgId), ecartes: skipped, action: "none", reason: "aucune gamme manquante", pr: null, done: [], rows,
  };
  if (!gammes.length) return result;
  const next = applyRows(table, rows);
  result.counter = next.counter;
  result.action = "open";
  result.reason = gammes.length + " gamme(s) de RAW sans ligne au tableau";
  if (!apply) return result;

  const base = "repos/" + repo;
  const owner = repo.split("/")[0];
  const pulls = (state) => gh(base + "/pulls?state=" + state + "&head=" + encodeURIComponent(owner + ":" + BRANCH) + "&per_page=100");
  const open = pulls("open")[0] ?? null;
  const body = prBody(gammes, rawHead, next.counter, { empty, odd: odd.length });
  const target = mark(gammes.map((g) => g.pgId));
  result.pr = open ? open.number : null;
  if (!open) {
    const refused = pulls("closed").find((p) => !p.merged_at && (p.body ?? "").includes(target));
    if (refused) {
      result.action = "none";
      result.reason = "PR #" + refused.number + " fermée sans fusion pour ces mêmes gammes : pas de nouvelle proposition";
      return result;
    }
  } else {
    const onBranch = optional(gh, base + "/contents/" + SUIVI_PATH + "?ref=" + encodeURIComponent(BRANCH));
    if (onBranch && fromBase64(onBranch.content) === next.md) {
      result.action = "none";
      result.reason = "la PR #" + open.number + " propose déjà ces lignes";
      return result;
    }
  }
  const main = gh(base + "/git/ref/heads/main").object.sha;
  const blob = gh(base + "/git/blobs", { method: "POST", body: { content: next.md, encoding: "utf-8" } });
  const tree = gh(base + "/git/trees", { method: "POST", body: { base_tree: gh(base + "/git/commits/" + main).tree.sha, tree: [{ path: SUIVI_PATH, mode: "100644", type: "blob", sha: blob.sha }] } });
  const title = "docs(gammes): proposer " + gammes.length + " ligne(s) au tableau de suivi (pg_id " + gammes.map((g) => g.pgId).join(", ") + ")";
  const commit = gh(base + "/git/commits", { method: "POST", body: { message: title + "\n\nGamme(s) présentes dans " + RAW_DIR + "/ de RAW, absentes du tableau.", tree: tree.sha, parents: [main] } });
  if (optional(gh, base + "/git/ref/heads/" + BRANCH)) gh(base + "/git/refs/heads/" + BRANCH, { method: "PATCH", body: { sha: commit.sha, force: true } });
  else gh(base + "/git/refs", { method: "POST", body: { ref: "refs/heads/" + BRANCH, sha: commit.sha } });
  if (open) {
    gh(base + "/pulls/" + open.number, { method: "PATCH", body: { title, body } });
    result.action = "update";
    result.done.push("PR #" + open.number + " mise à jour");
  } else {
    const created = gh(base + "/pulls", { method: "POST", body: { title, head: BRANCH, base: "main", body, draft: true } });
    result.pr = created.number;
    result.done.push("PR brouillon #" + created.number + " ouverte");
  }
  return result;
}

export function summary(r) {
  return r.dossiers + " dossier(s) de gamme dans RAW, " + r.lignes + " ligne(s) au tableau (" + r.suiviRef + "), " + r.manquantes.length +
    " gamme(s) manquante(s)" + (r.manquantes.length ? " : pg_id " + r.manquantes.join(", ") : "") + " ; " + (r.done.length ? r.done.join(", ") : r.reason);
}

function main(argv) {
  const options = { repo: process.env.GITHUB_REPOSITORY || "ak125/nestjs-remix-monorepo", suiviRef: "main", apply: false };
  for (let i = 0; i < argv.length; i++) {
    if (argv[i] === "--appliquer") options.apply = true;
    else if (argv[i] === "--suivi-ref" && argv[i + 1]) options.suiviRef = argv[++i];
    else {
      console.error("usage : gammes-ads-suivi.mjs [--suivi-ref <ref>] [--appliquer]");
      return 2;
    }
  }
  try {
    const { rows, ...r } = run(createGh(), options);
    console.log(JSON.stringify(r, null, 2));
    if (rows.length) console.log("\n" + rows.join("\n"));
    console.log("\nRÉSUMÉ : " + summary({ ...r, rows }));
    return 0;
  } catch (e) {
    if (e instanceof Blocked) {
      console.log("RÉSUMÉ : BLOQUÉ, " + e.message);
      return 3;
    }
    const detail = String(e?.stderr ?? "").trim() || e.message;
    console.log("RÉSUMÉ : ÉCHEC, " + detail.split("\n")[0]);
    console.error("::error::gammes-ads-suivi : " + detail);
    return 1;
  }
}

if (process.argv[1] === fileURLToPath(import.meta.url)) process.exitCode = main(process.argv.slice(2));
