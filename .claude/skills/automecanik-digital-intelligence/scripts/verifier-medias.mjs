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
    provenance === "libre" && !(text(d.auteur) && text(d.licence)) && "licence",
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

if (import.meta.main) {
  const dir = process.argv[2];
  const { pg_id } = JSON.parse(readFileSync(join(dir, "mesures.json"), "utf8"));
  const doc = readFileSync(join(dir, "00-existant.md"), "utf8");
  const blocks = [...doc.matchAll(/^```json medias\r?\n([\s\S]*?)^```\s*$/gm)];
  if ((doc.match(/^```json medias/gm) ?? []).length !== blocks.length)
    throw Error("Inventaire mal délimité");
  if (blocks.length > 1) throw Error("Plusieurs inventaires");
  const previous = blocks.length ? JSON.parse(blocks[0][1]) : [];
  console.log(
    JSON.stringify(
      review(pg_id, previous, JSON.parse(readFileSync(0, "utf8"))),
      null,
      2,
    ),
  );
}
