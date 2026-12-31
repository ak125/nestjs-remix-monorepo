import test from "node:test";
import assert from "node:assert/strict";
import { remise, review } from "./verifier-medias.mjs";

const a = {
  pg_id: 7,
  role: "R1",
  section: "critère",
  intention: "identifier le montage",
  application: "Clio III 2010",
  question: "Vissé ou cartouche ?",
  motif: "Reconnaître la forme",
  vigilance: "La photo ne valide pas la référence",
  action: "Conserver la sélection en cas de doute",
  test: "Distinguer les deux formes",
  sources: [{ id: "fixture", version: "a" }],
  choix: "image",
  statut: "approuve",
  droits: "verifies",
  lecteur: true,
  disponible: true,
  actif: "source",
  original: "a".repeat(64),
  fichier: "b".repeat(64),
  alt: "Formes",
  legende: "Vue comparative",
  detail: "Enveloppe",
  erreur: "Confondre les montages",
  annotations: "interface",
  comparaison: true,
  variantes: ["vissé", "cartouche"],
};
const b = {
  ...a,
  role: "R3",
  section: "contrôle",
  intention: "Identifier le montage !",
  question: "Que contrôler ?",
  motif: "Repérer le joint",
  fichier: "c".repeat(64),
  actif: "recadrage",
};
test("même besoin, deux usages justifiés, un original, une seule preuve changée", () => {
  const state = [a, b],
    before = structuredClone(state);
  const first = review(7, state, state);
  assert.deepEqual(first, review(7, state, structuredClone(state)));
  assert.equal(new Set(first.map((v) => v.original)).size, 1);
  assert.equal(new Set(first.map((v) => v.besoin)).size, 1);
  assert.equal(new Set(first.map((v) => v.usage)).size, 2);
  assert.deepEqual(
    first.map((v) => v.decision),
    ["réutiliser", "réutiliser"],
  );
  const changed = review(7, state, [
    { ...a, sources: [{ id: "fixture", version: "b" }] },
    b,
  ]);
  assert.equal(changed[0].decision, "revoir");
  assert.equal(changed[0].conserver, "approuve");
  assert.deepEqual(first[1], changed[1]);
  assert.deepEqual(state, before);
});
for (const [motif, changes] of Object.entries({
  périmé: { stale: true },
  droits: { droits: "inconnus" },
  attente: { statut: "attente" },
  refus: { statut: "refuse" },
  lecteur: { lecteur: false },
  actif: { disponible: false },
  variante: { variantes: ["vissé"] },
  montage: { localisation: true, application: "inconnue" },
  video: { choix: "video" },
  annotations: { annotations: "texte incrusté" },
  texte: { choix: "texte", sources: [], manque: "historique" },
})) {
  test("texte maintenu : " + motif, () => {
    const d = { ...a, ...changes };
    const [r] = review(7, [d], [d]);
    assert.equal(r.decision, "texte");
    assert.equal(r.motif, motif);
  });
}
// Champs de medias.md §7, exigés des seules propositions nouvelles.
const bloc = {
  ...a,
  type: "Pièce",
  vehiculeVisible: false,
  provenance: "prise",
  preuvePiece: "Référence lisible sur la pièce",
  referencesReelles: ["fabricant 1", "fabricant 2", "tutoriel 1"],
};
for (const role of ["R1", "R3"]) {
  for (const [nom, motif, changes] of [
    ["véhicule visible", "véhicule", { vehiculeVisible: true }],
    ["véhicule non déclaré", "véhicule", { vehiculeVisible: undefined }],
    ["type manquant", "type", { type: undefined }],
    ["type hors liste", "type", { type: "ambiance" }],
    ["provenance manquante", "provenance", { provenance: "" }],
    ["provenance hors liste", "provenance", { provenance: "internet" }],
    ["image du catalogue", "catalogue", { provenance: "catalogue" }],
    ["preuve de la pièce absente", "preuve", { preuvePiece: undefined }],
    ["preuve de la pièce vide", "preuve", { preuvePiece: "  " }],
    ["références absentes", "références", { referencesReelles: undefined }],
    [
      "une référence notée trois fois",
      "références",
      { referencesReelles: ["fabricant 1", "Fabricant 1", "fabricant 1 "] },
    ],
    ...["pièce", "contenu livré", "démontage", "remontage", "panne"].map(
      (type) => [
        "image générée pour " + type,
        "image générée",
        { type, provenance: "générée" },
      ],
    ),
    ["libre sans auteur", "licence", { provenance: "libre", licence: "CC0" }],
    ["libre sans licence", "licence", { provenance: "libre", auteur: "X" }],
  ]) {
    test(role + " refusé : " + nom, () => {
      const [r] = review(7, [], [{ ...bloc, role, ...changes }]);
      assert.equal(r.decision, "texte");
      assert.equal(r.motif, motif);
      assert.deepEqual(r.bloc, [motif]);
    });
  }
  test(role + " accepté pour examen : champs du bloc complets", () => {
    for (const changes of [
      {},
      { provenance: "libre", auteur: "X", licence: "CC BY 4.0" },
      { type: "diagnostic", provenance: "generee" },
    ]) {
      const [r] = review(7, [], [{ ...bloc, role, ...changes }]);
      assert.equal(r.decision, "revoir");
      assert.equal(r.motif, "nouvel usage");
      assert.equal(r.bloc, undefined);
    }
  });
}
test("un contrôle actuel garde son motif, les manques du bloc s’ajoutent", () => {
  const [r] = review(
    7,
    [],
    [{ ...bloc, statut: "attente", vehiculeVisible: true, type: "" }],
  );
  assert.equal(r.motif, "attente");
  assert.deepEqual(r.bloc, ["véhicule", "type"]);
});
test("une décision antérieure sans ces champs reste lisible et réutilisable", () => {
  const [same, other] = review(7, [a, b], [a, { ...b, legende: "Autre" }]);
  assert.equal(same.decision, "réutiliser");
  assert.equal(same.bloc, undefined);
  // Modifiée, elle devient une proposition nouvelle ; l’approbation reste notée.
  assert.equal(other.decision, "revoir");
  assert.equal(other.conserver, "approuve");
  assert.deepEqual(other.bloc, [
    "véhicule",
    "type",
    "provenance",
    "preuve",
    "références",
  ]);
});
test("une décision antérieure tirée du catalogue reste lisible et réutilisable", () => {
  const d = { ...bloc, provenance: "catalogue" };
  const [same] = review(7, [d], [d]);
  assert.equal(same.decision, "réutiliser");
  assert.equal(same.bloc, undefined);
});
test("ni un texte ni un refus n’exigent les champs du bloc", () => {
  for (const changes of [{ choix: "texte" }, { statut: "refuse" }])
    assert.equal(review(7, [], [{ ...a, ...changes }])[0].bloc, undefined);
});
test("un doublon ou une filiation ambiguë ne passe pas", () => {
  assert.throws(() => review(7, [a], [a, a]), /dupliqué/);
  assert.throws(
    () => review(7, [a], [{ ...a, original: "f".repeat(64) }]),
    /Filiation/,
  );
  assert.throws(
    () => review(1516, [{ ...a, pg_id: 8 }], [{ ...a, pg_id: 1516 }]),
    /Identité/,
  );
});
test("pas de statut hérité pour un nouvel usage", () => {
  for (const pg_id of [50, 298, 82, 15, 99999991]) {
    const d = { ...bloc, pg_id };
    assert.equal(review(pg_id, [], [d])[0].decision, "revoir");
  }
});

test("un recadrage ne contourne pas le refus de l’original", () => {
  const [out] = review(7, [{ ...a, statut: "refuse" }, b], [b]);
  assert.equal(out.decision, "revoir");
  assert.equal(out.motif, "original refusé");
  assert.equal(out.conserver, "approuve");
});
test("une vidéo documentée reste soumise au lecteur et au consentement de lecture", () => {
  const v = {
    ...b,
    choix: "video",
    gainTemporel: "Voir le changement de position",
    scenes: [
      {
        duree: 6,
        vue: "large",
        texte: "Position",
        preuve: "fixture",
        droits: "verifies",
      },
    ],
    transcription: "fixture",
    affiche: "fixture",
    commandes: true,
    lectureVolontaire: true,
    sansSon: true,
    mobile: true,
    paroles: false,
  };
  assert.equal(review(7, [v], [v])[0].decision, "réutiliser");
  for (const change of [
    { lectureVolontaire: false },
    { paroles: true },
    { transcription: "" },
    { gainTemporel: "" },
    { disponible: false },
  ]) {
    const bad = { ...v, ...change };
    assert.equal(review(7, [bad], [bad])[0].decision, "texte");
  }
});

test("un refus dans la même proposition bloque aussi l’original déjà approuvé, dans les deux ordres", () => {
  const denied = { ...a, statut: "refuse" };
  for (const batch of [
    [denied, b],
    [b, denied],
  ]) {
    const out = review(7, [b], batch);
    const other = out[batch.indexOf(b)];
    assert.equal(other.motif, "original refusé");
    assert.equal(other.decision, "revoir");
    assert.equal(other.conserver, "approuve");
  }
});

// Ligne « Images et Google » de la remise.
const maintenant = Date.parse("2026-12-31T12:00:00Z");
const EMPL = ["HERO", "S1", "S2", "S3", "S4_DEPOSE", "S4_REPOSE"];
const photo = (section) => ({
  ...a,
  role: "R3",
  section,
  original: String(EMPL.indexOf(section) + 1).repeat(64),
  fichier: "abcdef"[EMPL.indexOf(section)].repeat(64),
  type: "pièce",
  provenance: "libre",
  auteur: "x",
  licence: "CC BY 4.0",
  vehiculeVisible: false,
  preuvePiece: "titre",
  referencesReelles: ["1", "2", "3"],
});
const seul = (section) => ({ ...a, role: "R3", section, choix: "texte" });
const releve = (recherche) => ({
  roles: ["R3"],
  recherche,
  lu_le: "2026-12-31T05:53:00Z",
  pays: "FR",
  en_tete: ["https://a.example/1", "https://b.example/", "https://c.example/"],
  ouvertes: ["https://a.example/1", "https://b.example/", "https://d.example/"],
  bloquees: ["https://c.example/"],
  images_vues: "pièce déposée, gros plan",
  manque_chez_nous: "le jeu du joint",
});
const trois = ["un", "deux", "trois"].map(releve);
const page = [
  photo("HERO"),
  photo("S2"),
  seul("S3"),
  photo("S4_DEPOSE"),
  photo("S1"),
  photo("S4_REPOSE"),
];
const avec = (d) => page.map((p, i) => (i === 2 ? d : p));
const rendre = (inventaire, releves = trois, options = {}) =>
  remise("R3", 7, inventaire, releves, { maintenant, ...options });

test("remise complète : rien ne manque, une raison écrite suffit et reste visible", () => {
  const r = rendre(page);
  assert.deepEqual(r.manques, []);
  assert.match(r.ligne, /texte seul, raison écrite : S3/);
  assert.match(r.ligne, /manque : rien/);
});
test("remise : page sans images ni relevé, tout est nommé", () => {
  const { manques } = rendre([], null);
  assert.equal(manques.length, 9);
  assert.ok(manques.includes("aucune image sur la page"));
  assert.ok(manques.includes("relevé google.fr 0 sur 3"));
});
for (const [nom, champs] of Object.entries({
  "statut inconnu": { statut: "autre" },
  refusée: { statut: "refuse" },
  "droits inconnus": { droits: "inconnus" },
  "véhicule visible": { vehiculeVisible: true },
  "autre rôle": { role: "R1" },
  "autre gamme": { pg_id: 8 },
  indisponible: { disponible: false },
  périmée: { stale: true },
  "CC BY-SA": { licence: "CC BY-SA 4.0" },
  "CC BY-NC-SA": { licence: "cc-by-nc-sa" },
  "CC BY-SA en français": {
    licence: "Attribution, Partage dans les Mêmes Conditions 4.0",
  },
  "original déjà posé": { original: photo("HERO").original },
  "fichier déjà posé": { fichier: photo("HERO").fichier },
}))
  test(`remise : image non comptée, ${nom}`, () => {
    const d = { ...photo("S3"), ...champs };
    assert.deepEqual(rendre(avec(d)).manques, ["image S3"]);
  });
test("remise : texte seul sans motif ne compte pas", () => {
  const d = { ...seul("S3"), motif: "" };
  assert.deepEqual(rendre(avec(d)).manques, ["image S3"]);
});
test("remise : un original refusé ailleurs, même en R1, ne compte pas", () => {
  const refus = { ...photo("S2"), role: "R1", statut: "refuse" };
  assert.deepEqual(rendre([...page, refus]).manques, ["image S2"]);
});
test("remise : attente, recadrage justifié et ancienne approbation sont comptés et dits", () => {
  const ancienne = photo("S4_DEPOSE");
  for (const c of [
    "type",
    "provenance",
    "preuvePiece",
    "referencesReelles",
    "vehiculeVisible",
    "auteur",
    "licence",
  ])
    delete ancienne[c];
  const r = rendre([
    { ...photo("HERO"), statut: "attente" },
    photo("S2"),
    {
      ...photo("S3"),
      original: photo("S2").original,
      recadrage: "détail du joint",
    },
    ancienne,
    photo("S1"),
    photo("S4_REPOSE"),
  ]);
  assert.deepEqual(r.manques, []);
  assert.match(
    r.ligne,
    /HERO \(en attente\), S1, S2, S3 \(recadrage de S2\), S4_DEPOSE \(champs à compléter\)/,
  );
  assert.deepEqual(
    rendre(
      page.map((p, i) => (i === 3 ? { ...ancienne, statut: "attente" } : p)),
    ).manques,
    ["image S4_DEPOSE"],
  );
});
test("remise : que des raisons écrites reste un manque, à trancher par Marwane", () => {
  assert.deepEqual(rendre(EMPL.map(seul)).manques, [
    "aucune image sur la page",
  ]);
});
for (const [nom, champs] of Object.entries({
  "recherche répétée": { recherche: "un" },
  "de plus de 90 jours": { lu_le: "2026-10-01T00:00:00Z" },
  "daté du futur": { lu_le: "2027-01-02T00:00:00Z" },
  "sans date": { lu_le: undefined },
  "en tête sans adresse": { en_tete: ["a", "b", "c"] },
  "même page trois fois": { en_tete: Array(3).fill("https://a.example/") },
  "pays inconnu": { pays: "inconnu" },
  "autre rôle": { roles: ["R1"] },
  "images non décrites": { images_vues: "" },
}))
  test(`remise : relevé non compté, ${nom}`, () => {
    assert.deepEqual(
      rendre(page, [trois[0], trois[1], { ...trois[2], ...champs }]).manques,
      ["relevé google.fr 2 sur 3"],
    );
  });
test("remise : les pages ouvertes se comptent sur tout le relevé, sans les bloquées", () => {
  assert.match(
    rendre(page).ligne,
    /3 recherches, 3 pages ouvertes, 1 bloquées/,
  );
  const peu = trois.map((r) => ({ ...r, ouvertes: ["https://a.example/1"] }));
  assert.deepEqual(rendre(page, peu).manques, ["pages ouvertes 1 sur 3"]);
});
test("remise : une image hors emplacement est dite, sans remplacer celle qui manque", () => {
  const r = rendre([
    ...page.slice(0, 5),
    { ...photo("S4_REPOSE"), section: "S6" },
  ]);
  assert.deepEqual(r.manques, ["image S4_REPOSE"]);
  assert.match(r.ligne, /à signaler au 07 : S6/);
});
test("remise : une image hors emplacement suit les mêmes critères", () => {
  const bonne = {
    ...photo("HERO"),
    section: "S6",
    original: "7".repeat(64),
    fichier: "8".repeat(64),
  };
  assert.deepEqual(rendre([...page, bonne]).manques, []);
  for (const champs of [
    { droits: "inconnus" },
    { fichier: photo("HERO").fichier },
  ])
    assert.deepEqual(rendre([...page, { ...bonne, ...champs }]).manques, [
      "image S6",
    ]);
});
test("remise : une page ouverte et bloquée ne compte pas comme ouverte", () => {
  const r = trois.map((x) => ({ ...x, bloquees: ["https://d.example/"] }));
  assert.deepEqual(rendre(page, r).manques, ["pages ouvertes 2 sur 3"]);
});
test("remise : l'erreur nomme le champ absent", () => {
  assert.throws(() => remise("R3", undefined, page, trois), /pg_id/);
  assert.throws(() => remise("R3", 7, {}, trois), /json medias/);
});
test("remise : un titre seul demande le relevé, pas les images", () => {
  assert.deepEqual(rendre([], trois, { titre: true }).manques, []);
  assert.deepEqual(rendre([], [], { titre: true }).manques, [
    "relevé google.fr 0 sur 3",
    "pages ouvertes 0 sur 3",
  ]);
  assert.throws(() => remise("R7", 7, page, trois));
});
test("R3 refusé : libre en CC BY-SA", () => {
  const [r] = review(7, [], [{ ...photo("S2"), licence: "CC BY-SA 3.0" }]);
  assert.deepEqual(r.bloc, ["licence"]);
});
