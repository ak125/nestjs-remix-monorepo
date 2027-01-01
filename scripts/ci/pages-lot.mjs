// Relevé des pages d'un lot, avant et après, lancé par visual-gate.yml. Les refus à la
// fusion et à l'écriture en base sont dans pages-lot-garde.mjs. Voir frontend/tests/visual/README.md.
//
//   declaration <json>          pages de la PR, lignes GITHUB_OUTPUT, refus si l'après vient trop tôt
//   copies <json> vider|revues  copies Redis de ces pages, et d'elles seules
//   assembler <json> <dossier> <relevé>     réunit les constats Playwright
//   vitesse <relevé> <dossier> <cle>        ajoute une série Lighthouse au relevé
//   avant <json> <fichier>      relevé d'avant qui fait foi
//   comparer <json> <avant> <relevé>        verdict : ok | refus | perime | a-confirmer
import { createHash } from "node:crypto";
import { execFileSync } from "node:child_process";
import {
  appendFileSync,
  existsSync,
  readFileSync,
  readdirSync,
  writeFileSync,
} from "node:fs";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";

export const RALENTISSEMENT_MAX = 0.05;
// Une page prend environ 25 s par passage Lighthouse, sur un seul poste de mesure.
export const PAGES_MAX = 40;
export const passages = (servies) => (servies > 8 ? 3 : 5);
const METRIQUES = [
  "first-contentful-paint",
  "largest-contentful-paint",
  "total-blocking-time",
  "cumulative-layout-shift",
];
const LCP = METRIQUES[1];

// ── Déclaration dans le corps de la PR ─────────────────────────────────────
const S = "[a-z0-9]+(?:-[a-z0-9]+)*";
const ROUTES = [
  /^\/$/,
  new RegExp(`^/pieces/${S}-\\d+\\.html$`),
  new RegExp(`^/blog-pieces-auto/(?:conseils|guide-achat|article)/${S}$`),
  new RegExp(`^/reference-auto/${S}$`),
  new RegExp(`^/diagnostic-auto/${S}$`),
  new RegExp(`^/constructeurs/${S}(?:/${S}){0,2}\\.html$`),
  new RegExp(`^/legal/${S}$`),
  /^\/(?:conditions-generales-de-vente\.html|mentions-legales|politique-confidentialite|politique-cookies)$/,
];
const ETATS = {
  "": "change",
  cachée: "cachee",
  "sans changement visible": "stable",
};
const ELEMENTS = ["sections", "texte", "images"];

/** Retire les notes HTML. Comme à l'affichage, une note jamais refermée cache toute la suite. */
function sansNotes(texte) {
  const [debut, ...suites] = texte.split("<!--");
  return suites.reduce((visible, suite) => {
    const fin = suite.indexOf("-->");
    return fin < 0 ? visible : `${visible} ${suite.slice(fin + 3)}`;
  }, debut);
}

/** Section « ## Pages avant et après ». Toute ligne non reconnue est une erreur : rien ne se perd en silence. */
export function lireDeclaration(corps) {
  const texte = sansNotes(String(corps ?? "").replace(/\r/g, ""));
  const debut = texte.search(/^## Pages avant et après[ \t]*$/m);
  if (debut < 0) return null;
  const section = texte
    .slice(debut)
    .split("\n")
    .slice(1)
    .join("\n")
    .split(/^#{1,2} /m)[0];
  const d = {
    pages: [],
    retraits: [],
    retour: null,
    suite: null,
    horsAffichage: "",
    erreurs: [],
  };
  for (const brute of section.split("\n")) {
    const l = brute.replace(/^[ \t]*[-*][ \t]+/, "").trim();
    if (!l) continue;
    let m;
    if ((m = l.match(/^`?(\/[^\s`]*)`?(?:[ \t]+\(([^)]*)\))?$/))) {
      // « (gamme 402) », « (cachée) » ou « (gamme 402, cachée) ».
      const [, dite, reste] = (m[2] ?? "").match(
        /^(?:gamme (\d+)(?:, |$))?(.*)$/,
      );
      const etat = ETATS[reste];
      const lue = m[1].match(/^\/pieces\/.*-(\d+)\.html$/)?.[1];
      const gamme = lue ?? dite;
      if (!etat || !ROUTES.some((r) => r.test(m[1])))
        d.erreurs.push(`page refusée : ${l.slice(0, 120)}`);
      else if (d.pages.some((p) => p.url === m[1]))
        d.erreurs.push(`page déclarée deux fois : ${m[1]}`);
      else if (lue && dite && lue !== dite)
        d.erreurs.push(`${m[1]} n'est pas la page de la gamme ${dite}`);
      else d.pages.push({ url: m[1], etat, ...(gamme && { gamme }) });
    } else if (
      (m = l.match(
        /^Retrait prévu sur `?(\/[^\s`,]*)`?, (\S+) : (\S.{4,})$/i,
      )) &&
      ELEMENTS.includes(m[2])
    )
      d.retraits.push({ url: m[1], element: m[2], motif: m[3] });
    else if ((m = l.match(/^(Retour arrière|Suite) du lot : #(\d+)$/i)))
      d[/^r/i.test(m[1]) ? "retour" : "suite"] = Number(m[2]);
    else if ((m = l.match(/^Hors affichage : (\S.{9,})$/i)))
      d.horsAffichage = m[1];
    else d.erreurs.push(`ligne non comprise : ${l.slice(0, 120)}`);
  }
  for (const r of d.retraits)
    if (!d.pages.some((p) => p.url === r.url))
      d.erreurs.push(`retrait prévu sur une page non déclarée : ${r.url}`);
  if (d.pages.length > PAGES_MAX)
    d.erreurs.push(
      `${d.pages.length} pages déclarées, ${PAGES_MAX} au plus par lot`,
    );
  return d;
}

// Pages dont la copie ne se vide pas d'ici (mémoire du site, clés par identifiant interne). La plus
// longue vit deux heures : le relevé d'après attend ce délai. Les autres routes sont soit vidées par
// clesCopies, soit lues en base à chaque visite (/reference-auto, /legal et pages légales).
const COPIE_LENTE =
  /^\/(?:diagnostic-auto|constructeurs|blog-pieces-auto\/(?:guide-achat|article))\//;
export const COPIE_LENTE_HEURES = 2;
export const copieLente = (url) => COPIE_LENTE.test(url);

/** Lie un relevé à ses pages et au SQL exact du lot : un octet changé demande un nouveau relevé d'avant. */
export const empreinteLot = (d, migrations) =>
  createHash("sha256")
    .update(
      JSON.stringify([
        d.pages,
        d.retraits,
        migrations.map((m) => [m.id, m.blob]).sort(),
      ]),
    )
    .digest("hex")
    .slice(0, 12);

// ── Copies Redis de la PREPROD ─────────────────────────────────────────────
// Mêmes clés que gamme-rpc.service.ts (cacheKeysOf) et r3-guide.service.ts (invalidateCache) ;
// pages-lot.test.mjs échoue si ces fichiers changent de nom de clé.
const SEGMENTS = ["r6c0", "r6c0.r4c1", "r6c1", "r6c1.r4c1"];
export function clesCopies(url) {
  const id = url.match(/^\/pieces\/.*-(\d+)\.html$/)?.[1];
  if (id)
    return [
      `gamme:rpc:v2:${id}`,
      `gamme:rpc:v2:stale:${id}`,
      ...SEGMENTS.map((s) => `gamme:resp:v2:${s}:${id}`),
      `gamme:brands:v2:${id}`,
      `gamme:price-preview:${id}`,
    ];
  const alias = url.match(/^\/blog-pieces-auto\/conseils\/(.+)$/)?.[1];
  if (alias) return SEGMENTS.map((s) => `r3-guide:v5:${s}:${alias}`);
  return url === "/" ? ["homepage:below-fold:v2"] : [];
}

// ── Comparaison ────────────────────────────────────────────────────────────
export function mediane(valeurs) {
  const t = [...valeurs].sort((a, b) => a - b);
  if (t.length === 0) return NaN;
  const m = t.length >> 1;
  return t.length % 2 ? t[m] : (t[m - 1] + t[m]) / 2;
}

const VUES = { mobile: "téléphone", desktop: "ordinateur" };
const compte = (images, cle) => images.filter((i) => i[cle]).length;

/** Nombre de bits différents entre deux empreintes d'image de 64 bits. */
export function ecart(a, b) {
  let x = BigInt(`0x${a}`) ^ BigInt(`0x${b}`);
  let n = 0;
  for (; x; x &= x - 1n) n++;
  return n;
}

/** Paires d'images de contenu identiques, dans une page ou entre deux pages du lot. */
export function doublons(releve) {
  const paires = [];
  for (const vue of Object.keys(VUES)) {
    const images = releve.pages.flatMap((p) =>
      (p.vues[vue]?.images ?? [])
        .filter((i) => i.contenu && i.empreinte)
        .map((i) => ({ page: p.url, ...i })),
    );
    images.forEach((a, k) =>
      images.slice(k + 1).forEach((b) => {
        if (a.src === b.src || ecart(a.empreinte, b.empreinte) <= 4)
          paires.push(
            `${vue}|${[`${a.page} ${a.src}`, `${b.page} ${b.src}`].sort().join(" = ")}`,
          );
      }),
    );
  }
  return paires;
}

const valeur = (releve, serie, url) =>
  mediane(releve?.[serie]?.[url]?.[LCP] ?? []);

/**
 * Verdict d'un lot. `attendu` vaut « change » après une écriture, « origine » après un retour en
 * arrière ou une écriture qui a échoué : la page doit alors être redevenue celle d'avant.
 * `perime` ne solde rien et ne condamne rien : copie ancienne, ou écriture invisible.
 * Sans relevé d'avant (`avant` nul, danger en panne seulement), chaque page est jugée seule.
 */
export function comparer(avant, apres, declaration, attendu = "change") {
  const defauts = [],
    perime = [],
    vitesse = [],
    lentes = [],
    notes = [];
  const prevu = (url, element) =>
    declaration.retraits.find((r) => r.url === url && r.element === element);
  for (const { url, etat } of declaration.pages) {
    const b = apres.pages.find((p) => p.url === url);
    const a = avant ? avant.pages.find((p) => p.url === url) : null;
    if (!b || (avant && !a)) {
      defauts.push(`${url} : page absente d'un des deux relevés`);
      continue;
    }
    if (a && attendu === "origine" && a.version !== b.version)
      perime.push(`${url} : pas encore revenue à l'état d'avant`);
    if (
      a &&
      attendu === "change" &&
      etat === "change" &&
      a.version === b.version
    )
      perime.push(`${url} : rien n'a changé`);
    for (const [vue, nom] of Object.entries(VUES)) {
      const y = b.vues[vue],
        ou = `${url} (${nom})`;
      // Sans avant, la référence est une page saine de même taille.
      const x = a?.vues[vue] ?? {
        ...y,
        statut: etat === "cachee" ? y.statut : 200,
        adresse: url,
        noindex: false,
        h1: "attendu",
        debordement: 0,
        images: y.images.map((i) => ({ ...i, cassee: false, floue: false })),
      };
      if (x.statut !== y.statut || x.adresse !== y.adresse) {
        defauts.push(
          `${ou} : réponse ${x.statut} ${x.adresse}, puis ${y.statut} ${y.adresse}`,
        );
        continue;
      }
      if (!x.noindex && y.noindex) defauts.push(`${ou} : page fermée à Google`);
      if (x.canonique !== y.canonique)
        defauts.push(`${ou} : adresse canonique changée`);
      if (x.h1 && !y.h1) defauts.push(`${ou} : titre principal absent`);
      const contenu = [
        compte(x.images, "contenu"),
        compte(y.images, "contenu"),
      ];
      for (const [element, moins, message] of [
        [
          "sections",
          y.sections < x.sections,
          `${x.sections} sections, puis ${y.sections}`,
        ],
        [
          "texte",
          y.texte < x.texte * 0.9,
          `${x.texte} caractères de texte, puis ${y.texte}`,
        ],
        [
          "images",
          contenu[1] < contenu[0],
          `${contenu[0]} images de contenu, puis ${contenu[1]}`,
        ],
      ]) {
        const p = moins && prevu(url, element);
        if (moins)
          (p ? notes : defauts).push(
            `${ou} : ${message}${p ? ` (prévu : ${p.motif})` : ""}`,
          );
      }
      if (y.debordement > Math.max(1, x.debordement))
        defauts.push(
          `${ou} : la page déborde de ${y.debordement} px en largeur`,
        );
      for (const [cle, libelle] of [
        ["cassee", "cassée(s)"],
        ["floue", "agrandie(s) au-delà de sa taille, donc floue(s)"],
      ])
        if (compte(y.images, cle) > compte(x.images, cle))
          defauts.push(
            `${ou} : ${compte(y.images, cle)} image(s) ${libelle}, ${compte(x.images, cle)} avant`,
          );
    }
    if (!avant || attendu === "origine" || b.vues.mobile.statut !== 200)
      continue;
    const base = valeur(avant, "vitesse", url),
      un = valeur(apres, "vitesse", url),
      deux = valeur(apres, "vitesse2", url);
    const trop = (v) => v > base * (1 + RALENTISSEMENT_MAX);
    const s = (v) => `${(v / 1000).toFixed(2)} s`;
    if (!Number.isFinite(base) || !Number.isFinite(un))
      defauts.push(`${url} : vitesse non mesurée`);
    else if (trop(un) && !Number.isFinite(deux)) lentes.push(url);
    else if (trop(un) && trop(deux))
      vitesse.push(
        `${url} : contenu principal affiché en ${s(base)}, puis ${s(un)} et ${s(deux)} au second passage`,
      );
    else if (trop(un))
      notes.push(`${url} : ralentissement non retrouvé au second passage`);
  }
  if (!avant)
    notes.push(
      "aucun relevé d'avant valable : seul l'état de santé des pages est attesté, pas l'absence de dégradation",
    );
  if (avant?.site && apres.site && avant.site !== apres.site)
    notes.push(
      `le code du site a aussi changé entre les deux relevés (${avant.site.slice(0, 10)}, puis ${apres.site.slice(0, 10)})`,
    );
  const [d1, d2] = [avant ? doublons(avant) : [], doublons(apres)];
  if (d2.length > d1.length)
    defauts.push(
      `${d2.length} paire(s) d'images répétées, ${d1.length} avant ; par exemple ${d2.find((p) => !d1.includes(p))}`,
    );
  // Une page périmée ne dit rien du lot : l'ancien contenu ne peut ni le condamner ni le solder.
  const verdict = perime.length
    ? "perime"
    : defauts.length || vitesse.length
      ? "refus"
      : lentes.length
        ? "a-confirmer"
        : "ok";
  return { verdict, defauts, perime, vitesse, lentes, notes };
}

export function rapport(r) {
  const bloc = (titre, lignes) =>
    lignes.length
      ? [
          `### ${titre}`,
          "",
          ...lignes.map((l) => `- ${l.replace(/[|<>`]/g, " ")}`),
          "",
        ]
      : [];
  const tete = {
    ok: "aucune dégradation",
    refus: "dégradation, retour en arrière d'abord",
    perime: "ancienne page encore servie, relevé à refaire",
    "a-confirmer": "ralentissement à confirmer",
  }[r.verdict];
  return [
    `## Pages avant et après : ${tete}`,
    "",
    ...bloc("Texte, images et référencement", r.defauts),
    ...bloc("Pages pas à jour", r.perime),
    ...bloc("Vitesse", r.vitesse),
    ...bloc("À savoir", r.notes),
  ].join("\n");
}

/** Ce qui manque à un relevé pour servir de preuve, ou null. Sans `mesures`, la vitesse n'est pas exigée. */
export function incomplet(releve, declaration, mesures = true) {
  if (!/^[0-9a-f]{40}$/.test(releve.site ?? "")) return "version du site";
  if (releve.pages?.length !== declaration.pages.length) return "pages";
  const n = passages(servies(releve).length);
  for (const { url, etat } of declaration.pages) {
    const p = releve.pages.find((x) => x.url === url);
    if (!p?.version) return url;
    for (const [vue, nom] of Object.entries(VUES)) {
      const v = p.vues?.[vue];
      if (!v) return `${url} (${nom})`;
      if (![200, 404, 410].includes(v.statut))
        return `${url} répond ${v.statut ?? "sans statut"}`;
      if ((v.statut === 200) === (etat === "cachee"))
        return `${url} répond ${v.statut} : la déclarer ${v.statut === 200 ? "sans" : "avec"} « (cachée) »`;
      if (v.adresse !== url) return `${url} mène à ${v.adresse}`;
      if (
        !Array.isArray(v.images) ||
        [v.sections, v.texte, v.debordement].some((x) => !Number.isFinite(x)) ||
        [v.h1, v.canonique].some((x) => typeof x !== "string") ||
        typeof v.noindex !== "boolean"
      )
        return `constats de ${url} (${nom})`;
    }
    if (!mesures || p.vues.mobile.statut !== 200) continue;
    for (const k of METRIQUES) {
      const t = releve.vitesse?.[url]?.[k];
      if (t?.length !== n || !t.every(Number.isFinite))
        return `vitesse de ${url}`;
    }
  }
  return null;
}

/** Commit servi par la PREPROD : il doit rester le même du début à la fin du relevé. */
async function siteServi() {
  const r = await fetch(`${process.env.PLAYWRIGHT_BASE_URL}/health`);
  const { revision } = await r.json();
  if (!/^[0-9a-f]{40}$/.test(revision ?? ""))
    throw new Error("version servie inconnue : /health ne donne pas de commit");
  return revision;
}

// ── Commandes ──────────────────────────────────────────────────────────────
const json = (f) => JSON.parse(readFileSync(f, "utf8"));
const ecrire = (f, o) => writeFileSync(f, JSON.stringify(o, null, 1));
export const sortie = (lignes) =>
  process.env.GITHUB_OUTPUT &&
  appendFileSync(process.env.GITHUB_OUTPUT, `${lignes.join("\n")}\n`);
const servies = (releve) =>
  releve.pages.filter((p) => p.vues.mobile.statut === 200).map((p) => p.url);
const adresses = (nom, urls) =>
  sortie([
    `${nom}<<FIN`,
    ...urls.map((u) => `${process.env.PLAYWRIGHT_BASE_URL}${u}`),
    "FIN",
  ]);

const commandes = {
  async declaration([fichier]) {
    const { preparer } = await import("./pages-lot-garde.mjs");
    const lot = await preparer(process.env.LOT, process.env.MOMENT);
    ecrire(fichier, { ...lot, site: await siteServi() });
    sortie([
      `pages=${JSON.stringify(lot.declaration.pages.map((p) => p.url))}`,
      `empreinte=${lot.empreinte}`,
    ]);
  },
  copies([fichier, geste, releve]) {
    // DEL et EXISTS rendent un nombre : tout autre retour (panne, mauvaise cible) arrête le relevé.
    const redis = (...args) => {
      const r = execFileSync(
        "docker",
        ["exec", "redis-preprod", "redis-cli", "--raw", ...args],
        { encoding: "utf8" },
      ).trim();
      if (!/^\d+$/.test(r)) throw new Error(`Redis : ${r.slice(0, 80)}`);
      return Number(r);
    };
    const { declaration } = json(fichier);
    if (geste === "vider") {
      const cles = declaration.pages.flatMap((p) => clesCopies(p.url));
      if (!cles.length) return console.log("Aucune copie connue à vider.");
      const n = redis("DEL", ...cles);
      if (redis("EXISTS", ...cles) !== 0)
        throw new Error("copies encore présentes après le vidage");
      return console.log(`${n} copie(s) vidée(s) sur ${cles.length} clés.`);
    }
    // La visite doit avoir recréé la copie dans CE Redis : preuve que la page vue était fraîche.
    for (const u of servies(json(releve))) {
      const cles = clesCopies(u);
      if (cles.length && redis("EXISTS", ...cles) === 0)
        throw new Error(
          `${u} : aucune copie recréée, ce Redis n'est pas le sien`,
        );
    }
  },
  assembler([fichier, dossier, cible]) {
    const vues = readdirSync(dossier)
      .filter((n) => n.endsWith(".json"))
      .map((n) => json(join(dossier, n)));
    const releve = {
      date: new Date().toISOString(),
      lot: json(fichier),
      site: json(fichier).site,
      pages: json(fichier).declaration.pages.map(({ url }) => {
        const v = Object.fromEntries(
          vues
            .filter((x) => x.url === url)
            .map(({ vue, url: _u, ...x }) => [vue, x]),
        );
        return {
          url,
          version: Object.keys(VUES)
            .map((k) => v[k]?.version ?? "")
            .join("-"),
          vues: v,
        };
      }),
    };
    const manque = incomplet(releve, json(fichier).declaration, false);
    if (manque) throw new Error(`Relevé incomplet : ${manque}`);
    ecrire(cible, releve);
    const urls = servies(releve);
    adresses("vitesse", urls);
    sortie([`passages=${passages(urls.length)}`]);
  },
  async vitesse([fichier, dossier, serie]) {
    const releve = json(fichier);
    if ((await siteServi()) !== releve.site)
      throw new Error("le site a été redéployé pendant le relevé : à refaire");
    const attendues = serie === "vitesse2" ? releve.lentes : servies(releve);
    const mesures = {};
    for (const f of (existsSync(dossier) ? readdirSync(dossier) : []).filter(
      (n) => /^lhr-.*\.json$/.test(n),
    )) {
      const l = json(join(dossier, f));
      if (l.runtimeError?.code && l.runtimeError.code !== "NO_ERROR")
        throw new Error(`Lighthouse : ${l.runtimeError.code}`);
      const url = new URL(l.requestedUrl).pathname;
      if (new URL(l.finalDisplayedUrl ?? l.finalUrl).pathname !== url)
        throw new Error(`Lighthouse a mesuré une autre page que ${url}`);
      const m = (mesures[url] ??= {});
      for (const k of METRIQUES) {
        const v = l.audits?.[k]?.numericValue;
        if (!Number.isFinite(v)) throw new Error(`Mesure absente : ${k}`);
        (m[k] ??= []).push(v);
      }
    }
    const n = passages(servies(releve).length);
    for (const u of attendues)
      if (mesures[u]?.[LCP]?.length !== n)
        throw new Error(`Vitesse incomplète : ${u}`);
    ecrire(fichier, { ...releve, [serie]: mesures });
  },
  async avant([fichier, cible]) {
    const { telechargerAvant } = await import("./pages-lot-garde.mjs");
    await telechargerAvant(json(fichier), cible);
  },
  comparer([fichier, avant, cible]) {
    const lot = json(fichier),
      releve = json(cible);
    const r = comparer(
      existsSync(avant) ? json(avant) : null,
      releve,
      lot.declaration,
      lot.attendu,
    );
    ecrire(cible, { ...releve, lentes: r.lentes, resultat: r });
    console.log(rapport(r));
    if (process.env.GITHUB_STEP_SUMMARY && r.verdict !== "a-confirmer")
      appendFileSync(process.env.GITHUB_STEP_SUMMARY, rapport(r));
    sortie([`verdict=${r.verdict}`]);
    adresses("lentes", r.lentes);
  },
};

export async function lancer(table) {
  const [nom, ...args] = process.argv.slice(2);
  try {
    if (!table[nom]) throw new Error(`Commande inconnue : ${nom}`);
    await table[nom](args);
  } catch (e) {
    console.error(`::error::${String(e.message).split("\n")[0]}`);
    process.exitCode = 1;
  }
}
export const principal = (meta) =>
  process.argv[1] && meta === pathToFileURL(resolve(process.argv[1])).href;
if (principal(import.meta.url)) await lancer(commandes);
