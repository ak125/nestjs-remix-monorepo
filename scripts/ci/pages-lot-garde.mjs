// Refus d'un lot de contenu sans relevé d'avant, ou tant que le précédent n'est pas soldé.
// Appelé par pr-dod-gate.yml (`fusion`) et apply-supabase-migrations.yml (`ecriture`), toujours avec
// le code de main : la PR examinée n'est lue que comme une donnée. Voir frontend/tests/visual/README.md.
import { createHash } from "node:crypto";
import { execFileSync } from "node:child_process";
import {
  appendFileSync,
  existsSync,
  mkdtempSync,
  readFileSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { basename, join } from "node:path";
import {
  comparer,
  COPIE_LENTE_HEURES,
  copieLente,
  empreinteLot,
  incomplet,
  lancer,
  lireDeclaration,
  principal,
  sortie,
} from "./pages-lot.mjs";

export const AVANT_MAX_HEURES = 72;
/**
 * Instant UTC du démarrage, par exemple "2027-01-02T09:30:00Z". Tant qu'il est nul ou à venir, tout
 * est relevé et affiché, rien n'est refusé. Les lots écrits pendant les quatorze jours d'avant sont
 * repris : une correction urgente à cheval sur cet instant doit toujours son relevé d'après.
 */
export const DEPUIS = null;
export const actif = (depuis = DEPUIS, maintenant = Date.now()) =>
  depuis !== null && maintenant >= Date.parse(depuis);
// Les pièces d'un passage sont effacées par GitHub après ce délai (retention-days, visual-gate.yml).
const RETENTION_JOURS = 90;
const DOSSIER = "backend/supabase/migrations";

// ── Que touche une migration ? ─────────────────────────────────────────────
const AFFICHAGE =
  /^(?:__seo_(?:gamme\w*|r[1-8]_\w+|reference\w*|equip_gamme|marque|brand_editorial|item_switch|type_switch|family_gamme_car_switch|page|content_block\w*|role_template_pool|interpolation_\w+)|__blog_\w+|___legal_pages|___meta_tags\w*|pieces_gamme|catalog_\w+)$/;
const SUIVI =
  /^__seo_(?:event_log|audit_\w+|keyword\w*|observable\w*|gsc_\w+|ga4_\w+|crux_\w+|cwv_\w+|crawl_\w+|index_\w+|quality_\w+|snapshot_\w+|projection_\w+|outbox_event|admin_job|generation_log|entity_\w+|confusion_pairs|brief_template|page_brief|r8_snapshot_store|r4_batch_runs|interpolation_alerts|canon_runtime_flags)$/;
const CIBLE =
  /\b(?:update(?:\s+only)?|insert\s+into|delete\s+from(?:\s+only)?|merge\s+into|truncate(?:\s+table)?|copy)\s+(?:"?public"?\s*\.\s*)?"?([a-z_]\w*)/gi;
const NOM_CONTENU =
  /^(?:\d{8}|\d{14})_seo_(?:r\d|images|reference|gamme|titres)/;

const INDIRECT =
  /\b(?:select|perform|call)\s+(?:\w+\.)?\w*(?:refresh|rebuild|sync|publish|backfill|regenerate|populate|apply)\w*\s*\(|\brefresh\s+materialized\b/i;
const DE_GAMME = /^(?:__seo_(?:gamme|r[1-6]_)\w*|pieces_gamme)$/;

/** Ce qui ouvre une note, un nom, un texte ou un bloc en SQL PostgreSQL. */
const OUVERTURE =
  /--|\/\*|"|(?<![\w$\x80-\uffff])e'|'|(?<![\w$\x80-\uffff])\$(?:[a-z_\x80-\uffff][\w\x80-\uffff]*)?\$/gi;
const FINS = {
  "--": /[^\n\r]*/y,
  '"': /(?:[^"]|"")*"/y,
  "'": /(?:[^']|'')*'/y,
  "e'": /(?:[^'\\]|\\[\s\S]|'')*'/y,
};
/** Position juste après la fin du jeton ouvert, ou -1 s'il n'est jamais refermé. */
function finJeton(sql, jeton, suite) {
  if (jeton === "/*") {
    // PostgreSQL accepte les commentaires imbriqués.
    const bornes = /\/\*|\*\//g;
    bornes.lastIndex = suite;
    for (let profondeur = 1, b; (b = bornes.exec(sql)); ) {
      profondeur += b[0] === "/*" ? 1 : -1;
      if (!profondeur) return bornes.lastIndex;
    }
    return -1;
  }
  if (jeton[0] === "$") {
    const fin = sql.indexOf(jeton, suite);
    return fin < 0 ? -1 : fin + jeton.length;
  }
  const fin = FINS[jeton.toLowerCase()];
  fin.lastIndex = suite;
  return fin.test(sql) ? fin.lastIndex : -1;
}
/**
 * Sépare ce qui s'exécute des notes. Les textes sont vidés, sauf les nombres et le corps des blocs.
 * `ferme` est faux quand un jeton n'est jamais refermé : la suite du fichier n'a pas été lue.
 */
function lireSql(sql, blocs = true) {
  const notes = [];
  let ferme = true;
  const vider = (x) => {
    const ouverture = new RegExp(OUVERTURE);
    let code = "";
    let ici = 0;
    for (let m; (m = ouverture.exec(x)); ouverture.lastIndex = ici) {
      const jeton = m[0];
      code += x.slice(ici, m.index);
      const fin = finJeton(x, jeton, ouverture.lastIndex);
      if (fin < 0) {
        ferme = false;
        return code;
      }
      ici = fin;
      const texte = x.slice(m.index, fin);
      if (jeton === "--" || jeton === "/*") {
        notes.push(texte);
        code += " ";
      } else if (jeton[0] === "$") {
        const corps = texte.slice(jeton.length, -jeton.length);
        code +=
          blocs &&
          / \b(?:begin|update|insert|delete|select)\b/i.test(` ${corps}`) &&
          !/^\s*</.test(corps)
            ? ` ${vider(corps)} `
            : "''";
      } else code += jeton === '"' || /^'\d+'$/.test(texte) ? texte : "''";
    }
    return code + x.slice(ici);
  };
  const code = vider(String(sql));
  return { code, notes: notes.join("\n"), ferme };
}

/** « contenu », « autre », ou « ambigu » : à qualifier dans la PR plutôt qu'à deviner. */
export function classer(id, sql) {
  const { code } = lireSql(sql);
  const tables = [...code.matchAll(CIBLE)].map((m) => m[1].toLowerCase());
  const suivi = (t) => SUIVI.test(t);
  if (
    NOM_CONTENU.test(id) ||
    tables.some((t) => AFFICHAGE.test(t) && !suivi(t))
  )
    return "contenu";
  // Effet indirect : une fonction appelée ou une vue recalculée peut écrire ce que ce SQL ne montre pas.
  if (INDIRECT.test(code)) return "ambigu";
  const inconnue = tables.some(
    (t) => /^_{2,3}(?:seo|blog|legal|meta)_/.test(t) && !suivi(t),
  );
  // SQL fabriqué à l'exécution : la table écrite n'est pas lisible ici.
  return inconnue ||
    /\bexecute\s+(?:format\b|'|\$|[a-z_]\w*\s*(?:;|\|\||using\b))/i.test(code)
    ? "ambigu"
    : "autre";
}

/**
 * Gammes d'une migration : la liste « -- Gammes écrites : 1, 2 », obligatoire et complète. Elle ne se
 * déduit jamais du SQL, dont une condition peut se lire à moitié. Une gamme visible dans le SQL et
 * absente de la liste est un oubli ; l'inverse ne prouve rien, la revue de la PR vérifie la liste.
 */
export function gammesDe(sql) {
  const { code, notes } = lireSql(sql);
  const nombres = (t) => t.match(/\d+/g) ?? [];
  const gammes = [
    ...notes.matchAll(/^--\s*Gammes écrites : (\d+(?:, \d+)*)\s*$/gm),
  ].flatMap((m) => nombres(m[1]));
  // Un oubli n'est retenu que sur une égalité ou une liste de nombres lue en entier : ni calcul, ni
  // négation, ni comparaison du résultat. Le reste relève de la liste écrite et de la revue.
  const LUE =
    /(?<=(?:\b(?:where|and|or|on|when|set|if)\b|,)[\s(]*(?:"?\w+"?\s*\.\s*)*"?\w*)pg_id"?\s*\)?\s*(?:::\s*\w+\s*)?(?:=\s*('\d+'|\d+)|in\s*\(((?:\s*(?:'\d+'|\d+)\s*,?)+)\))(?:\s*::\s*\w+)?(?=[\s)]*(?:$|[;,]|\b(?:and|or|then|returning|order|group|limit|from|where|on|union|loop|set|when|else|end)\b))/gi;
  const vues = code
    .split(";")
    .filter(
      (i) => !/\bnot\s*\(|\bis\s+(?:not\s+)?(?:true|false|unknown)\b/i.test(i),
    )
    .flatMap((i) => [...i.matchAll(LUE)])
    .flatMap((m) => nombres(m[1] ?? m[2]));
  return {
    gammes: [...new Set(gammes)],
    oubliees: [...new Set(vues)].filter((g) => !gammes.includes(g)),
    ecrit: [...code.matchAll(CIBLE)].some((m) =>
      DE_GAMME.test(m[1].toLowerCase()),
    ),
  };
}
const alias = (url) =>
  basename(url)
    .replace(/\.html$/, "")
    .replace(/-\d+$/, "");

// ── GitHub et fichiers ─────────────────────────────────────────────────────
const REPO = process.env.GITHUB_REPOSITORY ?? "";
const enTetes = () => ({
  authorization: `Bearer ${process.env.GH_TOKEN}`,
  accept: "application/vnd.github+json",
});
async function api(chemin) {
  for (let essai = 1; ; essai++) {
    const r = await fetch(
      `${process.env.GITHUB_API_URL ?? "https://api.github.com"}/repos/${REPO}/${chemin}`,
      { headers: enTetes() },
    ).catch((e) => ({ ok: false, status: e.message }));
    if (r.ok) return r.json();
    if (essai === 3 || (r.status >= 400 && r.status < 500))
      throw new Error(`GitHub ${r.status} sur ${chemin.split("?")[0]}`);
    await new Promise((f) => setTimeout(f, essai * 2000));
  }
}
async function toutes(chemin, cle) {
  const lignes = [];
  for (let page = 1; ; page++) {
    const r = await api(
      `${chemin}${chemin.includes("?") ? "&" : "?"}per_page=100&page=${page}`,
    );
    // GitHub ne rend que mille résultats par recherche : au-delà, on refuse plutôt que d'en oublier.
    if (r.total_count > 1000) throw new Error(`trop de passages : ${chemin}`);
    const lot = cle ? r[cle] : r;
    lignes.push(...lot);
    if (lot.length < 100) return lignes;
  }
}
async function passagesDe(workflow, debut) {
  const lignes = [];
  const pas = 14 * 864e5;
  const iso = (x) => new Date(x).toISOString().slice(0, 19) + "Z";
  for (let t = debut; t <= Date.now(); t += pas)
    lignes.push(
      ...(await toutes(
        `actions/workflows/${workflow}/runs?branch=main&event=workflow_dispatch&created=${iso(t)}..${iso(t + pas - 1000)}`,
        "workflow_runs",
      )),
    );
  return lignes;
}
const debutSuivi = () =>
  (DEPUIS === null ? Date.now() : Date.parse(DEPUIS)) - 14 * 864e5;

/** Tout ce qui vient de l'extérieur, remplaçable par des données fixes dans les tests. */
export const github = {
  ecritures: () => passagesDe("apply-supabase-migrations.yml", debutSuivi()),
  releves: () =>
    // Un relevé d'avant peut précéder le démarrage.
    passagesDe("visual-gate.yml", debutSuivi() - AVANT_MAX_HEURES * 3600e3),
  artefacts: (run) => toutes(`actions/runs/${run}/artifacts`, "artifacts"),
  taches: (run) => toutes(`actions/runs/${run}/jobs`, "jobs"),
  pr: (n) => api(`pulls/${n}`),
  fichiers: (n) => toutes(`pulls/${n}/files`),
  avis: (n) => toutes(`pulls/${n}/reviews`),
  ecart: (a, b) => api(`compare/${a}...${b}`),
  /** Contenu d'un fichier de la PR, seulement s'il est octet pour octet celui que GitHub annonce. */
  sql(nom, blob) {
    for (const racine of [process.env.CANDIDAT, "."].filter(Boolean)) {
      const f = join(racine, DOSSIER, nom);
      if (!existsSync(f)) continue;
      const o = readFileSync(f);
      const h = createHash("sha1").update(`blob ${o.length}\0`).update(o);
      if (h.digest("hex") === blob) return o.toString("utf8");
    }
    throw new Error(`${nom} : fichier absent ou différent de celui de la PR`);
  },
};

// Ce qui accompagne toujours une migration de contenu, et rien d'autre.
const ACCOMPAGNE =
  /^(?:\.claude\/knowledge\/REPO_MAP\.md|\.spec\/00-canon\/repository-registry\/ownership\.yaml|audit\/.+\.(?:json|md))$/;

export async function lireLot(n, src = github) {
  const pr = await src.pr(n);
  const fichiers = (await src.fichiers(n)).filter(
    (f) => f.status !== "removed",
  );
  const sous = fichiers.filter(
    (f) => f.filename.startsWith(`${DOSSIER}/`) && f.filename.endsWith(".sql"),
  );
  const downs = new Map(
    sous
      .filter((f) => f.filename.endsWith(".down.sql"))
      .map((f) => [basename(f.filename, ".down.sql"), f.sha]),
  );
  const migrations = sous
    .filter((f) => !f.filename.endsWith(".down.sql"))
    .map((f) => {
      const id = basename(f.filename, ".sql");
      return { id, blob: f.sha, down: downs.get(id) ?? null };
    });
  return {
    numero: n,
    tete: pr.head.sha,
    fusionne: Boolean(pr.merged_at),
    declaration: lireDeclaration(pr.body),
    migrations,
    seul: fichiers.every(
      (f) => sous.includes(f) || ACCOMPAGNE.test(f.filename),
    ),
  };
}

/**
 * Correction de danger : décidée par l'approbation de Marwane sur ce SQL exact, jamais par le
 * corps de la PR, que son auteur peut modifier. Lignes attendues dans l'approbation :
 * « Correction de danger : motif », « Avis de Codex : référence », et si la PREPROD est en panne
 * « Avant impossible : motif ».
 */
export async function dangerDe(lot, src = github) {
  if (!lot.seul || !lot.migrations.length) return null;
  const responsable = REPO.split("/")[0] || "ak125";
  const avis = (await src.avis(lot.numero))
    .filter((a) => a.user?.login === responsable && a.state === "APPROVED")
    .at(-1);
  const champ = (nom) =>
    String(avis?.body ?? "")
      .replace(/\r/g, "")
      .match(new RegExp(`^${nom} : (\\S.{9,})$`, "m"))?.[1] ?? null;
  const motif = champ("Correction de danger");
  if (!motif || !champ("Avis de Codex")) return null;
  if (avis.commit_id !== lot.tete) {
    const e = await src.ecart(avis.commit_id, lot.tete);
    const change = new Set((e.files ?? []).map((f) => f.filename));
    if (
      !["ahead", "identical"].includes(e.status) ||
      change.size >= 300 ||
      lot.migrations.some((m) =>
        [".sql", ".down.sql"].some((s) => change.has(`${DOSSIER}/${m.id}${s}`)),
      )
    )
      return null;
  }
  return { motif, avantImpossible: champ("Avant impossible") };
}

/** Effet en base de chaque migration du lot : jamais, ecrite, annulee ou inconnue. */
function etatDuLot(lot, siennes, retours) {
  const derniere = (liste, id) =>
    liste
      .filter((e) => (e.etats[id] ?? "rien") !== "rien")
      .sort((a, b) => b.debut - a.debut)[0];
  return lot.migrations.map((m) => {
    const ecrite = derniere(siennes, m.id);
    if (!ecrite) return { id: m.id, etat: "jamais" };
    const retour = retours
      .flatMap(({ lot: r, ecritures }) =>
        r.migrations
          .filter((x) => x.blob === m.down)
          .map((x) => [derniere(ecritures, x.id), x.id]),
      )
      .filter(([e]) => e && e.debut > ecrite.debut)
      .sort(([a], [b]) => b.debut - a.debut)[0];
    if (!retour) return { id: m.id, etat: ecrite.etats[m.id] };
    return {
      id: m.id,
      etat: retour[0].etats[retour[1]] === "ecrite" ? "annulee" : "inconnue",
    };
  });
}

/**
 * Vrai si `retour` est fait des fichiers .down.sql de `lot`, à l'octet près, et les reprend pour
 * toutes les migrations écrites, ou peut-être écrites.
 */
export function estInverse(retour, lot, ecritures) {
  const ecrites = new Set(
    ecritures
      .filter((e) => e.lot === lot.numero)
      .flatMap((e) => e.ids.filter((id) => e.etats[id] !== "rien")),
  );
  const downs = lot.migrations.map((m) => m.down).filter(Boolean);
  const repris = retour.migrations.map((m) => m.blob);
  return (
    retour.seul &&
    repris.length > 0 &&
    new Set(repris).size === repris.length &&
    repris.every((b) => downs.includes(b)) &&
    lot.migrations.every(
      (m) => !ecrites.has(m.id) || (m.down && repris.includes(m.down)),
    )
  );
}

// ── Suivi : écritures et relevés, lus dans les passages de main ────────────
const ETATS = ["ecrite", "rien", "inconnue"];
/** État au registre des migrations, relu par le passage lui-même après le moteur. */
function auRegistre(taches, ids) {
  const lus = taches
    .filter((t) => t.conclusion === "success")
    .flatMap((t) => t.name.match(/^Registre · ([a-z,]+)$/)?.[1] ?? [])
    .map((x) => x.split(","));
  const bon =
    lus.length === 1 &&
    lus[0].length === ids.length &&
    lus[0].every((x) => ETATS.includes(x));
  return Object.fromEntries(
    ids.map((id, i) => [id, bon ? lus[0][i] : "inconnue"]),
  );
}

export async function lireSuivi(
  src = github,
  celuiCi = process.env.GITHUB_RUN_ID,
) {
  const tentatives = [],
    lectures = [];
  for (const r of await src.ecritures()) {
    const m = r.display_title.match(
      /^(Écriture|État) en base · lot (\d+) · (\S+)$/,
    );
    if (!m || r.head_branch !== "main" || String(r.id) === String(celuiCi))
      continue;
    const ids = m[3].split(",");
    const e = { run: r.id, lot: Number(m[2]), ids };
    e.debut = Date.parse(r.created_at);
    e.fin = r.status === "completed" ? Date.parse(r.updated_at) : Infinity;
    if (m[1] === "Écriture" && r.conclusion === "success")
      e.etats = Object.fromEntries(ids.map((id) => [id, "ecrite"]));
    else {
      const taches = r.status === "completed" ? await src.taches(r.id) : [];
      // Passage refusé avant le moteur : rien n'a été écrit.
      if (
        r.status === "completed" &&
        !taches.some(
          (t) => /migration engine/i.test(t.name) && t.conclusion !== "skipped",
        )
      )
        continue;
      e.etats = auRegistre(taches, ids);
    }
    (m[1] === "Écriture" ? tentatives : lectures).push(e);
  }
  // Une lecture du registre lève le doute laissé par la dernière tentative qui la précède.
  for (const l of lectures)
    for (const id of l.ids) {
      const e = tentatives
        .filter((x) => x.lot === l.lot && x.ids.includes(id) && x.fin < l.debut)
        .sort((a, b) => b.debut - a.debut)[0];
      if (e?.etats[id] === "inconnue") e.etats[id] = l.etats[id];
    }
  const ecritures = tentatives.filter((e) =>
    e.ids.some((id) => e.etats[id] !== "rien"),
  );
  const releves = [];
  for (const r of await src.releves()) {
    const m = r.display_title.match(/^Pages (avant|apres) · lot (\d+)$/);
    // Un passage relancé garde les pièces de l'essai précédent : seul un nouveau lancement compte.
    if (!m || r.head_branch !== "main" || r.run_attempt !== 1) continue;
    if (!["success", "failure"].includes(r.conclusion)) continue;
    releves.push({
      run: r.id,
      moment: m[1],
      lot: Number(m[2]),
      debut: Date.parse(r.created_at),
      reussi: r.conclusion === "success",
    });
  }
  return { ecritures, releves };
}

const NOM_PIECE = /^pages-(avant|apres)-(\d+)-([0-9a-f]{12})-(ok|refus)$/;
const NOM_PREUVE =
  /^Preuve (avant|apres) · lot (\d+) · ([0-9a-f]{12}) · (ok|refus)$/;

/**
 * Verdict d'un relevé : la tâche « Preuve » du passage, réussie, unique, et la pièce qu'elle a
 * vérifiée. GitHub efface la pièce après 90 jours, le nom de la tâche reste : un lot soldé ne se
 * rouvre pas. Une pièce absente ou expirée avant ce délai ne vaut rien.
 */
async function preuve(releve, src, maintenant = Date.now()) {
  const lire = (noms, forme) =>
    noms.flatMap(({ nom, ...x }) => {
      const m = nom.match(forme);
      return m && m[1] === releve.moment && Number(m[2]) === releve.lot
        ? [{ empreinte: m[3], verdict: m[4], ...x }]
        : [];
    });
  const taches = lire(
    (await src.taches(releve.run))
      .filter((t) => t.conclusion === "success")
      .map((t) => ({ nom: t.name })),
    NOM_PREUVE,
  );
  if (taches.length !== 1) return null;
  const [p] = taches;
  const pieces = lire(
    (await src.artefacts(releve.run)).map((a) => ({
      nom: a.name,
      id: a.id,
      expire: a.expired,
    })),
    NOM_PIECE,
  );
  const vieille = maintenant - releve.debut >= RETENTION_JOURS * 864e5;
  if (vieille && pieces.every((x) => x.expire)) return { ...p, expire: true };
  if (
    pieces.length !== 1 ||
    pieces[0].expire ||
    pieces[0].empreinte !== p.empreinte ||
    pieces[0].verdict !== p.verdict
  )
    return null;
  return pieces[0];
}

const perime = (avant, maintenant) =>
  Math.min(avant.premiere, maintenant) - avant.date > AVANT_MAX_HEURES * 3600e3;

/** Dernier relevé d'avant valable : ce SQL, ces pages, pris avant la première écriture du lot. */
export async function avantDe(
  numero,
  empreinte,
  suivi,
  src = github,
  maintenant = Date.now(),
) {
  const premiere = Math.min(
    ...suivi.ecritures.filter((e) => e.lot === numero).map((e) => e.debut),
  );
  const candidats = suivi.releves
    .filter(
      (r) =>
        r.lot === numero &&
        r.moment === "avant" &&
        r.reussi &&
        r.debut < premiere,
    )
    .sort((a, b) => b.debut - a.debut);
  for (const r of candidats) {
    const p = await preuve(r, src, maintenant);
    if (
      p &&
      !p.expire &&
      p.verdict === "ok" &&
      (!empreinte || p.empreinte === empreinte)
    )
      return { ...p, date: r.debut, premiere };
  }
  return null;
}

/**
 * Point de reprise : la dernière écriture dont le passage a lui-même constaté, contrôle démarré,
 * qu'aucun lot n'attendait. Il l'atteste par une tâche au nom de ce démarrage ; sans elle, tout
 * l'historique est relu et aucune dette ne s'efface.
 */
export const SOLDE = "Lots précédents soldés";
async function depuisDernierSolde(suivi, src) {
  for (const e of [...suivi.ecritures].sort((a, b) => b.debut - a.debut)) {
    const atteste = (await src.taches(e.run)).some(
      (t) => t.name === `${SOLDE} · ${DEPUIS}` && t.conclusion === "success",
    );
    if (!atteste) continue;
    const garde = new Set(
      suivi.ecritures.filter((x) => x.debut >= e.debut).map((x) => x.lot),
    );
    return suivi.ecritures.filter((x) => garde.has(x.lot));
  }
  return suivi.ecritures;
}

/** Lots écrits en base dont les pages n'ont pas encore été reconnues saines. Map numéro → motif. */
export async function dettes(suivi, src = github, maintenant = Date.now()) {
  const parLot = new Map();
  for (const e of await depuisDernierSolde(suivi, src))
    parLot.set(e.lot, [...(parLot.get(e.lot) ?? []), e]);
  const fin = (n) => Math.max(...parLot.get(n).map((e) => e.fin));
  const apres = (n) =>
    suivi.releves.filter(
      (r) => r.lot === n && r.moment === "apres" && r.debut > fin(n),
    );
  const lots = new Map();
  // Dernière écriture finie, puis relevé prouvé, pour les pages et le SQL de ce lot exactement.
  const juger = async (n) => {
    const { declaration, migrations } = await lot(n);
    const attendue = declaration && empreinteLot(declaration, migrations);
    let sain = false;
    for (const r of apres(n)) {
      const p = await preuve(r, src, maintenant);
      if (p?.verdict === "refus")
        return "ses pages se sont dégradées : retour en arrière d'abord";
      if (r.reussi && p?.verdict === "ok" && p.empreinte === attendue)
        sain = true;
    }
    return sain ? null : "son relevé d'après manque ou ne le prouve pas";
  };
  const lot = async (n) => {
    if (!lots.has(n)) lots.set(n, await lireLot(n, src));
    return lots.get(n);
  };
  const motifs = new Map();
  for (const n of parLot.keys()) motifs.set(n, await juger(n));
  // Un retour en arrière écrit pour le compte du lot qu'il annule : c'est ce lot qu'on relève.
  for (const n of [...parLot.keys()]) {
    if (!motifs.get(n)) continue;
    const cible = (await lot(n)).declaration?.retour;
    if (!cible || !parLot.has(cible)) continue;
    if (!estInverse(await lot(n), await lot(cible), suivi.ecritures)) continue;
    parLot.set(cible, [...parLot.get(cible), ...parLot.get(n)]);
    parLot.delete(n);
    motifs.delete(n);
    motifs.set(cible, await juger(cible));
  }
  // Une correction de danger ne s'annule pas : une suite saine sur les mêmes pages la solde.
  for (const [n, motif] of motifs) {
    if (!motif) continue;
    for (const s of parLot.keys()) {
      if (s === n || motifs.get(s) || fin(s) <= fin(n)) continue;
      if (couvre(await lot(s), await lot(n))) {
        motifs.set(n, null);
        break;
      }
    }
  }
  return new Map([...motifs].filter(([, m]) => m));
}
const couvre = (suite, lot) =>
  suite.declaration?.suite === lot.numero &&
  suite.declaration.pages.length === lot.declaration?.pages.length &&
  (lot.declaration?.pages ?? []).every((p) =>
    suite.declaration.pages.some((q) => q.url === p.url),
  );

// ── Règles ─────────────────────────────────────────────────────────────────
/** Motifs de refus d'un lot ; vide = il peut avancer. */
export async function garder(
  lot,
  suivi,
  src = github,
  maintenant = Date.now(),
  constat = {},
) {
  const d = lot.declaration;
  const sql = lot.migrations.map((m) => src.sql(`${m.id}.sql`, m.blob));
  const genres = lot.migrations.map((m, i) => classer(m.id, sql[i]));
  const contenu =
    genres.includes("contenu") ||
    (genres.includes("ambigu") && Boolean(d?.pages.length));
  const motifs = [...(d?.erreurs ?? [])];
  lot.migrations.forEach((m, i) => {
    if (genres[i] === "ambigu" && !d?.horsAffichage && !d?.pages.length)
      motifs.push(
        `${m.id} : effet sur les pages illisible ; déclarer ses pages, ou « Hors affichage : raison »`,
      );
  });
  if (!contenu && !d?.pages.length && !d?.retour) return motifs;
  if (!d)
    return [
      "section « Pages avant et après » absente du corps de la PR, alors que le lot écrit du contenu affiché",
    ];
  if (d.retour) {
    // Un retour en arrière débloque : il n'attend rien, mais ne fait que remettre l'état d'avant.
    const cible = await lireLot(d.retour, src);
    if (!cible.fusionne || !suivi.ecritures.some((e) => e.lot === d.retour))
      motifs.push(`le lot #${d.retour} n'a jamais été écrit en base`);
    else if (await dangerDe(cible, src))
      motifs.push(
        `le lot #${d.retour} corrige un danger : le remettre rétablirait la consigne dangereuse, faire une « Suite du lot »`,
      );
    else if (!estInverse(lot, cible, suivi.ecritures))
      motifs.push(
        `le retour n'est pas l'inverse exact du lot #${d.retour} (ses fichiers .down.sql, et rien d'autre)`,
      );
    return motifs;
  }
  if (!d.pages.length) motifs.push("aucune page déclarée");
  lot.migrations.forEach((m, i) => {
    if (genres[i] !== "contenu") return;
    if (!m.down) motifs.push(`${m.id} : fichier de retour .down.sql absent`);
    const role = m.id.match(/_seo_r([13])_/)?.[1];
    const siennes = d.pages.filter(
      (p) =>
        !role ||
        p.url.startsWith(
          role === "1" ? "/pieces/" : "/blog-pieces-auto/conseils/",
        ),
    );
    const { gammes, oubliees, ecrit } = gammesDe(sql[i]);
    if (ecrit && (!gammes.length || oubliees.length))
      motifs.push(
        `${m.id} : ${oubliees.length ? `gamme ${oubliees.join(", ")} absente de la liste` : "liste des gammes absente"} ; les nommer toutes dans le SQL, « -- Gammes écrites : 1, 2 »`,
      );
    const sans = gammes.filter((g) => !siennes.some((p) => p.gamme === g));
    if (sans.length)
      motifs.push(
        `${m.id} : pas de page${role ? ` R${role}` : ""} déclarée pour la gamme ${sans.slice(0, 8).join(", ")} ; écrire « /adresse (gamme ${sans[0]}) »`,
      );
    if (ecrit || gammes.length) return;
    const nom = m.id.replace(/_/g, "-");
    const noms = d.pages.map((p) => alias(p.url)).filter(Boolean);
    if (!noms.some((a) => nom.includes(a) || sql[i].includes(a)))
      motifs.push(`${m.id} : aucune page déclarée ne lui correspond`);
  });
  const danger = await dangerDe(lot, src);
  const avant = await avantDe(
    lot.numero,
    empreinteLot(d, lot.migrations),
    suivi,
    src,
    maintenant,
  );
  if (!avant && !danger?.avantImpossible)
    motifs.push(
      "relevé d'avant introuvable pour ces pages et ce SQL : lancer visual-gate.yml, moment « avant »",
    );
  else if (avant && perime(avant, maintenant) && !danger?.avantImpossible)
    motifs.push(`relevé d'avant vieux de plus de ${AVANT_MAX_HEURES} heures`);
  // Un danger passe devant les autres lots, sans les solder. Un lot sans contenu n'attend personne.
  if (danger || !contenu) return motifs;
  const dues = await dettes(suivi, src, maintenant);
  constat.solde = dues.size === 0;
  for (const [n, motif] of dues) {
    if (
      n === lot.numero ||
      (d.suite === n && couvre(lot, await lireLot(n, src)))
    )
      continue;
    motifs.push(`le lot #${n} attend : ${motif}`);
  }
  return motifs;
}

// ── Relevé : ce qu'il faut mesurer, et par rapport à quoi ──────────────────
export async function preparer(
  numero,
  moment,
  src = github,
  maintenant = Date.now(),
) {
  if (!/^[1-9]\d*$/.test(numero ?? "")) throw new Error("numéro de PR attendu");
  const n = Number(numero);
  const lot = await lireLot(n, src);
  const d = lot.declaration;
  if (!d || d.erreurs.length || !d.pages.length)
    throw new Error(
      `Déclaration inutilisable : ${d?.erreurs.join(" ; ") || "aucune page"}`,
    );
  const suivi = await lireSuivi(src);
  const siennes = suivi.ecritures.filter((e) => e.lot === n);
  const empreinte = empreinteLot(d, lot.migrations);
  if (moment === "avant") {
    if (siennes.length)
      throw new Error("lot déjà écrit en base : trop tard pour l'état d'avant");
    return { numero: n, moment, declaration: d, empreinte, attendu: "change" };
  }
  const premiere = Math.min(...siennes.map((e) => e.debut));
  const retours = [];
  for (const s of new Set(
    suivi.ecritures.filter((e) => e.debut > premiere).map((e) => e.lot),
  )) {
    if (s === n) continue;
    const r = await lireLot(s, src);
    if (r.declaration?.retour === n && estInverse(r, lot, suivi.ecritures))
      retours.push({
        lot: r,
        ecritures: suivi.ecritures.filter((e) => e.lot === s),
      });
  }
  const toutes = [...siennes, ...retours.flatMap((r) => r.ecritures)];
  if (toutes.some((e) => e.fin === Infinity))
    throw new Error("une écriture de ce lot est en cours");
  let attendu = "change";
  if (lot.migrations.length) {
    if (!siennes.length) throw new Error("ce lot n'a pas encore été écrit");
    const etats = etatDuLot(lot, siennes, retours);
    const ids = (e) => etats.filter((x) => x.etat === e).map((x) => x.id);
    if (ids("inconnue").length)
      throw new Error(
        `état en base inconnu : ${ids("inconnue").join(", ")} ; relire le registre (apply-supabase-migrations.yml, status_only, même lot, mêmes only_ids)`,
      );
    else if (!ids("ecrite").length) attendu = "origine";
    else if (ids("annulee").length)
      throw new Error(
        `retour incomplet, encore en base : ${ids("ecrite").join(", ")}`,
      );
    else if (ids("jamais").length)
      throw new Error(`reste à écrire : ${ids("jamais").join(", ")}`);
  } else if (!lot.fusionne) throw new Error("PR pas encore fusionnée");
  const libre =
    Math.max(...toutes.map((e) => e.fin)) + COPIE_LENTE_HEURES * 3600e3;
  if (d.pages.some((p) => copieLente(p.url)) && maintenant < libre)
    throw new Error(
      `une page du lot garde une copie ${COPIE_LENTE_HEURES} h : relever après ${new Date(libre).toISOString()}`,
    );
  // Une suite se compare à l'état d'avant du lot qu'elle répare, pas à l'état abîmé.
  let avant =
    (d.suite && (await avantDe(d.suite, null, suivi, src, maintenant))) ||
    (await avantDe(n, empreinte, suivi, src, maintenant));
  if (!avant || perime(avant, maintenant)) {
    // En panne justifiée, un avant trop vieux n'est pas une référence : la page est jugée seule.
    if ((await dangerDe(lot, src))?.avantImpossible) avant = null;
    else if (!avant) throw new Error("relevé d'avant introuvable pour ce lot");
  }
  return {
    numero: n,
    moment,
    declaration: d,
    empreinte,
    attendu,
    avant: avant?.id ?? null,
  };
}

/** Lit releve.json dans la pièce d'un passage. */
async function lirePiece(id) {
  const r = await fetch(
    `${process.env.GITHUB_API_URL}/repos/${REPO}/actions/artifacts/${id}/zip`,
    { headers: enTetes() },
  );
  if (!r.ok) throw new Error(`pièce ${id} illisible (${r.status})`);
  const t = mkdtempSync(join(tmpdir(), "piece-"));
  try {
    writeFileSync(join(t, "a.zip"), Buffer.from(await r.arrayBuffer()));
    return execFileSync(
      "python3",
      [
        "-I",
        "-c",
        "import sys,zipfile; sys.stdout.buffer.write(zipfile.ZipFile(sys.argv[1]).read('releve.json'))",
        join(t, "a.zip"),
      ],
      { maxBuffer: 256 << 20 },
    );
  } finally {
    rmSync(t, { recursive: true });
  }
}

export async function telechargerAvant(lot, cible) {
  if (!lot.avant)
    return console.log(
      "::notice::Aucun relevé d'avant : chaque page est jugée seule.",
    );
  writeFileSync(cible, await lirePiece(lot.avant));
}

/** Refait le jugement hors du poste de mesure, avec le code de main : la tâche « Preuve ». */
export function verifierPiece({ piece, releve, avant, attendu }) {
  const { numero, moment, empreinte } = attendu;
  const m = piece.name.match(NOM_PIECE);
  if (!m || m[1] !== moment || Number(m[2]) !== numero || m[3] !== empreinte)
    return "la pièce n'est pas celle de ce lot, de ce moment ou de ces pages";
  if (
    releve.lot?.numero !== numero ||
    releve.lot.moment !== moment ||
    releve.lot.empreinte !== empreinte ||
    JSON.stringify(releve.lot.declaration) !==
      JSON.stringify(attendu.declaration)
  )
    return "le contenu de la pièce ne correspond pas à son nom";
  for (const r of [releve, avant].filter(Boolean)) {
    const manque = incomplet(r, attendu.declaration);
    if (manque) return `relevé incomplet : ${manque}`;
  }
  const verdict =
    moment === "avant"
      ? "ok"
      : comparer(avant, releve, attendu.declaration, attendu.attendu).verdict;
  return verdict === m[4]
    ? null
    : `verdict annoncé ${m[4]}, verdict recalculé ${verdict}`;
}

/** Écriture demandée : `lot` est saisi au lancement et doit porter exactement ces migrations. */
export async function garderEcriture(
  { lot, ids, titre },
  src = github,
  constat = {},
) {
  const liste = ids
    .split(",")
    .map((s) => s.trim())
    .filter(Boolean);
  if (!liste.length)
    return [
      "nommer les migrations (only_ids) : sans liste, rien ne peut être vérifié",
    ];
  if (!liste.every((id) => /^[A-Za-z0-9_-]+$/.test(id)))
    return ["identifiant de migration illisible"];
  if (!lot) {
    // Sans numéro de lot, seule une migration sans effet sur les pages passe.
    return liste
      .filter((id) => {
        const f = join(DOSSIER, `${id}.sql`);
        return (
          !existsSync(f) || classer(id, readFileSync(f, "utf8")) !== "autre"
        );
      })
      .map((id) => `${id} : indiquer le numéro de la PR dans « lot »`);
  }
  if (titre !== `Écriture en base · lot ${lot} · ${liste.join(",")}`)
    return [
      "titre du passage illisible ou coupé : écrire moins de migrations à la fois, sans espace",
    ];
  const l = await lireLot(Number(lot), src);
  const motifs = liste
    .filter((id) => !l.migrations.some((m) => m.id === id))
    .map((id) => `${id} : ne vient pas de la PR #${lot}`);
  if (!l.fusionne) motifs.push(`PR #${lot} pas fusionnée`);
  return motifs.length
    ? motifs
    : garder(l, await lireSuivi(src), src, Date.now(), constat);
}

export function etatsLus(
  tableau,
  ids,
  lire = (id) => readFileSync(join(DOSSIER, `${id}.sql`), "utf8"),
) {
  return ids.split(",").map((id) => {
    const etat = tableau
      .split("\n")
      .map((l) => l.trim().split(/\s+/))
      .find((l) => l[0] === id)?.[1];
    if (etat === "applied" || etat === "drift") return "ecrite";
    // Hors du registre, une migration transactionnelle n'a rien laissé, sauf si le fichier ferme
    // lui-même la transaction du moteur : COMMIT, ou END, qui veut dire la même chose. Un jeton jamais
    // refermé pourrait cacher cette fin : l'état reste alors inconnu.
    const { code, ferme } = lireSql(lire(id), false);
    const instructions = code.replace(/"(?:[^"]|"")*"/g, " nom ");
    return etat === "pending" &&
      ferme &&
      !instructions.includes("*/") &&
      !/(?:^|;)\s*(?:commit|end|rollback|abort|prepare\s+transaction)\b/i.test(
        instructions,
      )
      ? "rien"
      : "inconnue";
  });
}

function conclure(titre, motifs, bloque = actif()) {
  const texte = motifs.length
    ? `${bloque ? "❌" : "⏸️ (contrôle pas encore démarré, rien n'est refusé)"} ${titre}\n${motifs.map((m) => `- ${m}`).join("\n")}`
    : `✅ ${titre}`;
  console.log(texte);
  if (process.env.GITHUB_STEP_SUMMARY)
    appendFileSync(process.env.GITHUB_STEP_SUMMARY, `${texte}\n`);
  if (motifs.length && bloque) process.exitCode = 1;
}

// Avant le démarrage, une panne de lecture ne doit pas non plus arrêter une PR ou une écriture.
const sansBloquer =
  (geste) =>
  async (...args) => {
    try {
      await geste(...args);
    } catch (e) {
      if (actif()) throw e;
      console.log(`::notice::Contrôle pas encore démarré : ${e.message}`);
    }
  };

if (principal(import.meta.url))
  await lancer({
    fusion: sansBloquer(async ([numero]) => {
      const lot = await lireLot(Number(numero));
      conclure(
        `Lot #${numero} : pages avant et après`,
        await garder(
          lot,
          lot.migrations.length || lot.declaration?.pages.length
            ? await lireSuivi()
            : { ecritures: [], releves: [] },
        ),
      );
    }),
    async preuve() {
      const run = process.env.GITHUB_RUN_ID;
      const attendu = await preparer(process.env.LOT, process.env.MOMENT);
      const pieces = (await github.artefacts(run)).filter(
        (a) => NOM_PIECE.test(a.name) && !a.expired,
      );
      if (pieces.length !== 1)
        throw new Error(
          `${pieces.length} pièce(s) dans ce passage, une attendue`,
        );
      const motif = verifierPiece({
        piece: pieces[0],
        releve: JSON.parse(await lirePiece(pieces[0].id)),
        avant: attendu.avant
          ? JSON.parse(await lirePiece(attendu.avant))
          : null,
        attendu,
      });
      conclure("Relevé vérifié", motif ? [motif] : [], true);
    },
    ecriture: sansBloquer(async () => {
      const moi = await api(`actions/runs/${process.env.GITHUB_RUN_ID}`);
      const constat = {};
      const motifs = await garderEcriture(
        {
          lot: process.env.LOT ?? "",
          ids: process.env.IDS ?? "",
          titre: moi.display_title,
        },
        github,
        constat,
      );
      conclure("Écriture en base : relevés des pages", motifs);
      if (!motifs.length && constat.solde && actif())
        sortie([`solde=${DEPUIS}`]);
    }),
    /** Tableau du moteur (--status) réduit à l'état de chaque migration demandée, dans l'ordre. */
    async registre([tableau]) {
      sortie([
        `etats=${etatsLus(readFileSync(tableau, "utf8"), process.env.IDS ?? "").join(",")}`,
      ]);
    },
    /** Avant de fixer DEPUIS : lots encore dus. */
    async bilan() {
      const dues = await dettes(await lireSuivi());
      conclure(
        "Lots écrits en attente de leur relevé d'après",
        [...dues].map(([n, motif]) => `#${n} : ${motif}`),
      );
    },
  });
