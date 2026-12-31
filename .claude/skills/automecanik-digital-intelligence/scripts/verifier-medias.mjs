import { readFileSync } from "node:fs";
import { join } from "node:path";
import { isDeepStrictEqual } from "node:util";

// Relecture privée du dossier existant. Aucune écriture ou approbation.
const text = (value) => typeof value === "string" && value.trim().length > 0;
const norm = (value) =>
  value
    .normalize("NFKC")
    .toLowerCase()
    .replace(/[\p{P}\s]+/gu, " ")
    .trim();
const need = (d) => [d.pg_id, norm(d.intention), norm(d.application)];
const usage = (d) => JSON.stringify([...need(d), d.role, norm(d.section)]);
const sha = (value) =>
  typeof value === "string" && /^[0-9a-f]{64}$/.test(value);

// Champs de references/medias.md §7. Une valeur hors liste vaut un
// champ manquant : « générée » mal écrit ne doit pas passer pour une photo.
const sansAccent = (value) =>
  text(value) ? norm(value.normalize("NFD").replace(/\p{M}/gu, "")) : "";
const SANS_GENERATION = [
  "piece",
  "contenu livre",
  "demontage",
  "remontage",
  "panne",
];
const TYPES = [
  ...SANS_GENERATION,
  "voyant",
  "intervalle",
  "diagnostic",
  "erreur a eviter",
];
const PROVENANCES = ["catalogue", "prise", "libre", "schema", "generee"];

// §7 : une licence libre, sauf CC BY-SA.
const partageIdentique = (d) =>
  text(d.licence) &&
  /\bby( nc)? sa\b|share ?alike|partage.*identique|m[eê]mes conditions/.test(
    norm(d.licence),
  );

function manquesBloc(d) {
  if (!["image", "video"].includes(d.choix) || d.statut === "refuse") return [];
  const type = sansAccent(d.type),
    provenance = sansAccent(d.provenance),
    references = Array.isArray(d.referencesReelles) ? d.referencesReelles : [];
  return [
    d.vehiculeVisible !== false && "véhicule",
    !TYPES.includes(type) && "type",
    !PROVENANCES.includes(provenance) && "provenance",
    provenance === "catalogue" && "catalogue",
    !text(d.preuvePiece) && "preuve",
    new Set(references.filter(text).map(norm)).size < 3 && "références",
    provenance === "generee" &&
      SANS_GENERATION.includes(type) &&
      "image générée",
    provenance === "libre" &&
      (!(text(d.auteur) && text(d.licence)) || partageIdentique(d)) &&
      "licence",
  ].filter(Boolean);
}

function reason(d) {
  if (d.choix === "texte") return "texte";
  if (!["image", "video"].includes(d.choix)) return "format";
  if (d.statut === "refuse") return "refus";
  if (d.statut !== "approuve") return "attente";
  if (d.stale === true) return "périmé";
  if (d.droits !== "verifies") return "droits";
  if (d.lecteur !== true) return "lecteur";
  if (
    !text(d.actif) ||
    !sha(d.original) ||
    !sha(d.fichier) ||
    d.disponible !== true
  )
    return "actif";
  if (!text(d.alt) || !text(d.legende) || !text(d.detail) || !text(d.erreur))
    return "description";
  if (d.annotations !== "interface") return "annotations";
  if (
    d.comparaison &&
    new Set((d.variantes ?? []).filter(text).map(norm)).size < 2
  )
    return "variante";
  if (
    d.localisation &&
    (["generique", "générique", "inconnue"].includes(norm(d.application)) ||
      !text(d.repere) ||
      d.memeMontage !== true)
  )
    return "montage";
  if (
    d.choix === "video" &&
    (!text(d.gainTemporel) ||
      !d.scenes?.length ||
      !d.scenes.every(
        (s) =>
          Number.isFinite(s.duree) &&
          s.duree > 0 &&
          [s.vue, s.texte, s.preuve].every(text) &&
          s.droits === "verifies",
      ) ||
      !text(d.transcription) ||
      !text(d.affiche) ||
      d.commandes !== true ||
      d.lectureVolontaire !== true ||
      d.sansSon !== true ||
      d.mobile !== true ||
      (d.paroles !== false && !text(d.sousTitres)))
  )
    return "video";
  return null;
}

export function review(pgId, previous, proposals) {
  if (
    !Number.isSafeInteger(pgId) ||
    pgId < 1 ||
    !Array.isArray(previous) ||
    !Array.isArray(proposals) ||
    !proposals.length
  )
    throw Error("Dossier ou propositions manquants");
  const known = new Map(),
    needs = new Map(),
    originals = new Map(),
    assets = new Map(),
    files = new Map();
  for (const d of [...previous, ...proposals]) {
    if (
      d.pg_id !== pgId ||
      !["R1", "R3"].includes(d.role) ||
      ![
        d.section,
        d.intention,
        d.question,
        d.application,
        d.motif,
        d.vigilance,
        d.action,
        d.test,
      ].every((v) => text(v) && norm(v)) ||
      !Array.isArray(d.sources) ||
      !d.sources.every((s) => text(s.id) && text(s.version)) ||
      (!d.sources.length && (d.choix !== "texte" || !text(d.manque)))
    )
      throw Error("Identité, provenance ou justification incomplète");
    if (sha(d.original)) {
      for (const [index, id] of [
        [assets, d.actif],
        [files, d.fichier],
      ]) {
        if (!text(id)) continue;
        if (index.has(id) && index.get(id) !== d.original)
          throw Error("Filiation ambiguë");
        index.set(id, d.original);
      }
    }
  }
  for (const d of previous) {
    if (known.has(usage(d))) throw Error("Décisions antérieures ambiguës");
    known.set(usage(d), d);
  }
  // Un refus documenté suit la source, y compris après recadrage.
  const refused = new Set(
    [...previous, ...proposals]
      .filter((d) => d.statut === "refuse" && sha(d.original))
      .map((d) => d.original),
  );
  const seen = new Set();
  for (const d of [...previous, ...proposals]) {
    const key = usage(d);
    const group = JSON.stringify(need(d));
    if (!needs.has(group)) needs.set(group, key);
    if (sha(d.original) && !originals.has(d.original))
      originals.set(d.original, key);
  }
  return proposals.map((d) => {
    const key = usage(d),
      old = known.get(key);
    const group = needs.get(JSON.stringify(need(d)));
    const asset = originals.get(d.original);
    const result = { usage: key, besoin: group, original: asset ?? null };
    // Une décision antérieure inchangée n’est pas soumise à ces champs.
    const bloc = old && isDeepStrictEqual(old, d) ? [] : manquesBloc(d);
    if (bloc.length) result.bloc = bloc;
    if (seen.has(key)) throw Error("Usage dupliqué");
    seen.add(key);
    if (refused.has(d.original) && d.statut !== "refuse")
      return {
        ...result,
        decision: "revoir",
        motif: "original refusé",
        conserver: old?.statut,
      };
    if (old && !isDeepStrictEqual(old, d))
      return { ...result, decision: "revoir", conserver: old.statut };
    const block = reason(d) ?? bloc[0];
    if (block) return { ...result, decision: "texte", motif: block };
    if (!old) return { ...result, decision: "revoir", motif: "nouvel usage" };
    return { ...result, decision: "réutiliser" };
  });
}

// Emplacements de references/medias.md §7 qui attendent une image ou une raison.
const EMPLACEMENTS = {
  R1: ["HERO", "TYPES"],
  R3: ["HERO", "S1", "S2", "S3", "S4_DEPOSE", "S4_REPOSE"],
};

const CHAMPS_BLOC = [
  "type",
  "provenance",
  "preuvePiece",
  "referencesReelles",
  "vehiculeVisible",
];
const RELEVE_JOURS = 90;
const JOUR = 86_400_000;

function adresse(value) {
  try {
    const url = new URL(value);
    return url.protocol === "https:" && url.hostname.includes(".")
      ? url.href
      : null;
  } catch {
    return null;
  }
}

const adresses = (liste) => [
  ...new Set((Array.isArray(liste) ? liste : []).map(adresse).filter(Boolean)),
];

function choixImages(role, pgId, inventaire) {
  const refuses = new Set(
    inventaire
      .filter((d) => d.statut === "refuse" && sha(d.original))
      .map((d) => d.original),
  );
  const poses = new Map(),
    fichiers = new Set(),
    images = [],
    textes = [],
    manques = [];
  // Blocs sans emplacement prévu : mêmes critères, dès qu'une image y est proposée.
  const ailleurs = [
    ...new Set(
      inventaire
        .filter(
          (d) =>
            d.pg_id === pgId &&
            d.role === role &&
            ["image", "video"].includes(d.choix) &&
            d.statut !== "refuse" &&
            text(d.section) &&
            !EMPLACEMENTS[role].some((nom) => norm(nom) === norm(d.section)),
        )
        .map((d) => d.section.trim()),
    ),
  ];
  for (const nom of [...EMPLACEMENTS[role], ...ailleurs]) {
    const choix = inventaire.filter(
      (d) =>
        d.pg_id === pgId &&
        d.role === role &&
        text(d.section) &&
        norm(d.section) === norm(nom),
    );
    // Approuvée avant les champs du §7 : gardée, et signalée à compléter.
    const ancienne = (d) =>
      d.statut === "approuve" && CHAMPS_BLOC.every((c) => d[c] === undefined);
    const image = choix.find(
      (d) =>
        ["image", "video"].includes(d.choix) &&
        ["approuve", "attente"].includes(d.statut) &&
        text(d.actif) &&
        sha(d.original) &&
        sha(d.fichier) &&
        d.droits === "verifies" &&
        d.disponible === true &&
        d.stale !== true &&
        !partageIdentique(d) &&
        !refuses.has(d.original) &&
        !fichiers.has(d.fichier) &&
        (!poses.has(d.original) || text(d.recadrage)) &&
        (ancienne(d) || !manquesBloc(d).length),
    );
    if (image) {
      const notes = [
        image.statut === "attente" && "en attente",
        ancienne(image) && "champs à compléter",
        poses.has(image.original) &&
          `recadrage de ${poses.get(image.original)}`,
      ].filter(Boolean);
      images.push(notes.length ? `${nom} (${notes.join(", ")})` : nom);
      fichiers.add(image.fichier);
      if (!poses.has(image.original)) poses.set(image.original, nom);
    } else if (choix.some((d) => d.choix === "texte" && text(d.motif)))
      textes.push(nom);
    else manques.push(`image ${nom}`);
  }
  if (!images.length) manques.push("aucune image sur la page");
  return { images, textes, manques, ailleurs };
}

// Ligne « Images et Google » de la remise (references/pages-r.md).
export function remise(
  role,
  pgId,
  inventaire,
  releves,
  { titre = false, maintenant = Date.now() } = {},
) {
  if (!Object.hasOwn(EMPLACEMENTS, role)) throw Error("Rôle R1 ou R3 attendu");
  if (!Number.isSafeInteger(pgId))
    throw Error("mesures.json : pg_id absent ou invalide");
  if (!Array.isArray(inventaire))
    throw Error("00-existant.md : le bloc json medias doit être une liste");
  const lus = (Array.isArray(releves) ? releves : []).filter((r) => {
    const age = maintenant - Date.parse(r?.lu_le);
    return (
      text(r?.recherche) &&
      Array.isArray(r.roles) &&
      r.roles.includes(role) &&
      age >= 0 &&
      age <= RELEVE_JOURS * JOUR &&
      /^[A-Z]{2}$/.test(r.pays) &&
      text(r.images_vues) &&
      text(r.manque_chez_nous) &&
      adresses(r.en_tete).length >= 3
    );
  });
  const recherches = new Set(lus.map((r) => norm(r.recherche))).size;
  const refusees = adresses(lus.flatMap((r) => r.bloquees ?? []));
  const bloquees = refusees.length;
  const ouvertes = adresses(lus.flatMap((r) => r.ouvertes ?? [])).filter(
    (page) => !refusees.includes(page),
  ).length;
  const google = [
    recherches < 3 && `relevé google.fr ${recherches} sur 3`,
    ouvertes < 3 && `pages ouvertes ${ouvertes} sur 3`,
  ].filter(Boolean);
  const { images, textes, manques, ailleurs } = titre
    ? { images: [], textes: [], manques: [], ailleurs: [] }
    : choixImages(role, pgId, inventaire);
  manques.push(...google);
  const dates = lus.map((r) => r.lu_le.slice(0, 10)).sort();
  const ligne = [
    `Images et Google, ${role} gamme ${pgId}`,
    ...(titre
      ? ["titre ou description seuls, images non demandées"]
      : [
          `images : ${images.join(", ") || "aucune"}`,
          `texte seul, raison écrite : ${textes.join(", ") || "aucun"}`,
        ]),
    ailleurs.length &&
      `hors emplacements prévus, à signaler au 07 : ${ailleurs.join(", ")}`,
    `google.fr : ${recherches} recherches, ${ouvertes} pages ouvertes, ${bloquees} bloquées${dates.length ? `, depuis le ${dates[0]}` : ""}`,
    `manque : ${manques.join(", ") || "rien"}`,
  ]
    .filter(Boolean)
    .join(" ; ");
  return { ligne, manques };
}

function lireDossier(dir) {
  const mesures = JSON.parse(readFileSync(join(dir, "mesures.json"), "utf8"));
  const doc = readFileSync(join(dir, "00-existant.md"), "utf8");
  const blocks = [...doc.matchAll(/^```json medias\r?\n([\s\S]*?)^```\s*$/gm)];
  if ((doc.match(/^```json medias/gm) ?? []).length !== blocks.length)
    throw Error("Inventaire mal délimité");
  if (blocks.length > 1) throw Error("Plusieurs inventaires");
  return {
    mesures,
    inventaire: blocks.length ? JSON.parse(blocks[0][1]) : [],
  };
}

if (import.meta.main) {
  if (process.argv[2] === "--remise") {
    const { mesures, inventaire } = lireDossier(process.argv[4]);
    const { ligne, manques } = remise(
      process.argv[3],
      mesures.pg_id,
      inventaire,
      mesures.google_fr,
      { titre: process.argv[5] === "--titre" },
    );
    console.log(ligne);
    if (manques.length) process.exitCode = 1;
  } else {
    const { mesures, inventaire } = lireDossier(process.argv[2]);
    console.log(
      JSON.stringify(
        review(mesures.pg_id, inventaire, JSON.parse(readFileSync(0, "utf8"))),
        null,
        2,
      ),
    );
  }
}
