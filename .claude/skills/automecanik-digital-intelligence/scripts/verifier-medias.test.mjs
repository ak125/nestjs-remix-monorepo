import test from "node:test";
import { spawnSync } from "node:child_process";
import { mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import assert from "node:assert/strict";
import { controlerEtude, remise, review } from "./verifier-medias.mjs";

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
  largeur: 1200,
  affichee: 800,
  enLigne: "aucune",
};
const DEPART = "0123456789abcdef".repeat(4);
const PAIRE = `source ${DEPART.slice(0, 8)}, rendu ${bloc.fichier.slice(0, 8)}`;
const CONFORME = `conforme, Claude 11, 31 décembre 2026, ${PAIRE}`;
const GESTE = "geste ou panne sans photo de départ relue par le 11";
const fabriquee = {
  provenance: "générée",
  description: "Plaquette neuve, trois quarts, fond blanc",
  photoDepart: "https://x.example/originaux/plaquette.jpg",
  droitsDepart: "à nous",
  empreinteDepart: DEPART,
  ecartsDepart: "fond blanc, lumière",
  neuveSansGeste: true,
  articleVendu: false,
  auteur: "Codex",
  relecteur: "Claude",
  signalementIA: "« Visuel généré par IA » affiché sous l'image",
};
const sansPhoto = {
  photoDepart: "aucune",
  empreinteDepart: undefined,
  droitsDepart: undefined,
  ecartsDepart: undefined,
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
    ...["pièce", "contenu livré", "voyant"].map((type) => [
      "image fabriquée sans autre relecteur pour " + type,
      "relecteur",
      { ...fabriquee, type, relecteur: "codex" },
    ]),
    ...Object.entries({
      "sans description": { description: "" },
      "adresse à ouvrir dans la description": {
        description: "Comme sur https://x.example/plaquette",
      },
      "sans auteur": { auteur: "" },
      "photo d'un article vendu": { articleVendu: true },
      "article vendu non déclaré": { articleVendu: undefined },
    }).map(([nom, champs]) => [
      "image fabriquée, " + nom,
      "image fabriquée",
      { ...fabriquee, ...champs },
    ]),
    ...[
      "démontage",
      "remontage",
      "panne",
      "usure",
      "diagnostic",
      "erreur à éviter",
    ].map((type) => [
      "image refaite sans relecture du 11 pour " + type,
      GESTE,
      { ...fabriquee, type },
    ]),
    [
      "usure fabriquée sans photo de départ",
      GESTE,
      {
        ...fabriquee,
        type: "panne",
        ...sansPhoto,
        relecture11: CONFORME,
      },
    ],
    ...[
      "non faite",
      "conforme, Codex 11",
      "refus",
      "conforme, Claude 11, 31 décembre 2026",
      CONFORME.replace("conforme", "non conforme"),
      CONFORME.replace("Claude 11", "Codex"),
      CONFORME.replace("Claude 11", " "),
      CONFORME.replace("31 décembre", "31 février"),
      CONFORME.replace("31 décembre 2026", "2026-02-31"),
      CONFORME.replace("décembre", "brumaire"),
      CONFORME.replace("source 0", "source 1"),
      CONFORME.replace("rendu b", "rendu d"),
      "conforme, 2026",
      "à faire",
      "codex",
      "conforme",
      "pas conforme, 11, 31 déc. 2026",
    ].map((relecture11) => [
      "geste, relecture « " + relecture11 + " »",
      GESTE,
      { ...fabriquee, type: "remontage", relecture11 },
    ]),
    ...["pièce", "contenu livré"].map((type) => [
      type + " fabriquée, neuve et sans geste non confirmé",
      "pièce neuve, sans défaut ni geste : à confirmer",
      { ...fabriquee, type, neuveSansGeste: undefined },
    ]),
    [
      "pièce sans photo de départ, avis du 11 resté là",
      "pièce neuve, sans défaut ni geste : à confirmer",
      {
        ...fabriquee,
        ...sansPhoto,
        neuveSansGeste: false,
        relecture11: CONFORME,
      },
    ],
    [
      "geste sans liste des détails changés",
      GESTE,
      {
        ...fabriquee,
        type: "remontage",
        relecture11: CONFORME,
        ecartsDepart: "",
      },
    ],
    ...[
      "Plaquette abîmée",
      "Plaquette cassée",
      "Garniture absente",
      "Main qui repousse le piston",
      "Garniture écaillée",
      "Sans fissure, mais usée",
      "Main qui règle le frein à main",
    ].map((detail) => [
      "défaut classé « pièce » : " + detail,
      GESTE,
      { ...fabriquee, detail },
    ]),
    ...["alt", "legende", "detail", "description"].map((champ) => [
      "usure classée « pièce », dite dans " + champ,
      GESTE,
      { ...fabriquee, [champ]: "Usure de la garniture" },
    ]),
    ...Object.entries({
      "non notée": { photoDepart: undefined },
      "sans droits": { droitsDepart: undefined },
      "sans empreinte": { empreinteDepart: undefined },
      "droits à voir": { droitsDepart: "à voir" },
      "prise chez un concurrent": { droitsDepart: "site concurrent" },
      "CC BY sans auteur": { droitsDepart: "CC BY 4.0" },
      "CC BY d'un inconnu": {
        droitsDepart: "CC BY 4.0",
        creditDepart: "inconnu",
      },
      ...Object.fromEntries(
        ["non renseigné", "Non précisé", "à compléter", "sans auteur", "?"].map(
          (creditDepart) => [
            "CC BY, auteur « " + creditDepart + " »",
            { droitsDepart: "CC BY 4.0", creditDepart },
          ],
        ),
      ),
      "CC0 sans auteur": { droitsDepart: "CC0" },
      "empreinte sans photo": { ...sansPhoto, empreinteDepart: DEPART },
      "droits sans photo": { ...sansPhoto, droitsDepart: "à nous" },
      "crédit sans photo": { ...sansPhoto, creditDepart: "Atelier" },
      "aucune photo": { photoDepart: "aucune photo" },
      néant: { photoDepart: "néant" },
      "article vendu": {
        photoDepart: "https://x.example/rack-images/13/402.jpg",
      },
      ...Object.fromEntries(
        [
          "CC BY-SA 4.0",
          "CC BY-ND 4.0",
          "CC BY-NC 4.0",
          "CC BY",
          "CC BY NonCommercial",
          "CC BY ShareAlike",
          "pas CC0",
          "à nous ?",
          "à nous, non vérifié",
        ].map((l) => [l, { droitsDepart: l, creditDepart: "X" }]),
      ),
    }).map(([nom, champs]) => [
      "photo de départ, " + nom,
      "photo de départ",
      { ...fabriquee, ...champs },
    ]),
    [
      "image fabriquée, mention niée",
      "signalement IA",
      { ...fabriquee, signalementIA: "pas de Visuel généré par IA" },
    ],
    ...Object.entries({
      "image d'avant non notée": { enLigne: undefined },
      "image d'avant remplacée sans raison": {
        enLigne: "https://x.example/ancienne.webp",
        planche: "planche-1.png",
      },
      "image d'avant remplacée sans comparaison": {
        enLigne: "https://x.example/ancienne.webp",
        remplacement: "trop petite",
      },
      "image d'avant sans adresse": {
        enLigne: "l'ancienne",
        remplacement: "trop petite",
        planche: "planche-1.png",
      },
    }).map(([nom, champs]) => [nom, "image en ligne", champs]),
    [
      "image fabriquée sans signalement décidé",
      "signalement IA",
      { ...fabriquee, signalementIA: undefined },
    ],
    [
      "image fabriquée, signalement à voir",
      "signalement IA",
      { ...fabriquee, signalementIA: "à voir" },
    ],
    ["fichier agrandi", "netteté", { largeur: 640 }],
    ["largeur inconnue", "netteté", { largeur: undefined }],
    [
      "tailles écrites en texte",
      "netteté",
      { largeur: "900", affichee: "1200" },
    ],
    ["taille infinie", "netteté", { largeur: Infinity }],
    ["taille nulle", "netteté", { affichee: 0 }],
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
      fabriquee,
      { ...bloc, type: "panne" },
      {
        enLigne: "https://x.example/ancienne.webp",
        remplacement: "225 px pour 364 affichés",
        planche: "planche-1.png, regardée par Claude neuf",
      },
      { ...fabriquee, type: "voyant" },
      { ...fabriquee, ...sansPhoto },
      { ...fabriquee, droitsDepart: "CC BY 4.0", creditDepart: "X" },
      { ...fabriquee, type: "panne", relecture11: CONFORME },
      {
        ...fabriquee,
        detail: "Garniture usée",
        relecture11: `conforme, Claude 11, 2026-12-31, ${PAIRE}`,
      },
      { ...fabriquee, droitsDepart: "CC0", creditDepart: "inconnu" },
      { ...fabriquee, detail: "Plaquette neuve, sans usure, aucune fissure" },
      { ...fabriquee, detail: "Câble de frein à main neuf" },
      { ...fabriquee, neuveSansGeste: false, relecture11: CONFORME },
      { ...fabriquee, photoDepart: "originaux/plaquette été.jpg" },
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
    "netteté",
    "image en ligne",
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
  largeur: 800,
  affichee: 800,
  enLigne: "aucune",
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
const etudePour = (inventaire) => ({
  pg_id: 7,
  selection: "Vues et lisibilité du joint comparées",
  arret: "Plus de geste nouveau",
  videos: ["fr", "en"].map((langue) => ({
    langue,
    titre: "Filtre",
    chaine: "Atelier",
    vues: 1500,
    licence: "standard",
    url: "https://video.example/" + langue,
    date: "2026-12-30",
    niveau: "extraits",
    moment: "00:15",
    observation: "Le joint reste sur le support",
  })),
  plans: inventaire.map((d) => ({
    role: d.role,
    section: d.section,
    visuel: d.choix === "garder" ? d.enLigne : d.fichier,
    passage: "Contrôler le joint",
    detail: "Portée du joint",
    idee: "Vue de profil",
    inspiration: "https://video.example/fr",
    capture: false,
  })),
});
const rendre = (inventaire, releves = trois, options = {}) =>
  remise("R3", 7, inventaire, releves, {
    maintenant,
    etude: etudePour(inventaire),
    ...options,
  });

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
  "original recadré": {
    original: photo("HERO").original,
    recadrage: "détail du joint",
  },
  "fichier déjà posé": { fichier: photo("HERO").fichier },
}))
  test(`remise : image non comptée, ${nom}`, () => {
    const { manques } = rendre(avec({ ...photo("S3"), ...champs }));
    assert.equal(manques.length, 1);
    assert.match(manques[0], /^image S3( \(.+\))?$/);
  });
test("remise : texte seul sans motif ne compte pas", () => {
  const d = { ...seul("S3"), motif: "" };
  assert.deepEqual(rendre(avec(d)).manques, ["image S3"]);
});
test("remise : un original refusé ailleurs, même en R1, ne compte pas", () => {
  const refus = { ...photo("S2"), role: "R1", statut: "refuse" };
  assert.deepEqual(rendre([...page, refus]).manques, [
    "image S2 (original refusé)",
  ]);
});
test("remise : attente et ancienne approbation sont comptés et dits", () => {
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
    photo("S3"),
    ancienne,
    photo("S1"),
    photo("S4_REPOSE"),
  ]);
  assert.deepEqual(r.manques, []);
  assert.match(
    r.ligne,
    /HERO \(en attente\), S1, S2, S3, S4_DEPOSE \(champs à compléter\)/,
  );
  assert.deepEqual(
    rendre(
      page.map((p, i) => (i === 3 ? { ...ancienne, statut: "attente" } : p)),
    ).manques,
    ["image S4_DEPOSE (véhicule, type, provenance, preuve, références)"],
  );
});
test("remise : une image en R1 et en R3 garde un seul usage, et la cause est dite", () => {
  const r1 = {
    ...photo("S2"),
    role: "R1",
    section: "HERO",
    fichier: "9".repeat(64),
  };
  const cote = (role, inventaire) =>
    remise(
      role,
      7,
      inventaire,
      trois.map((r) => ({ ...r, roles: ["R1", "R3"] })),
      { maintenant, etude: etudePour(inventaire) },
    ).manques;
  const types = { ...seul("TYPES"), role: "R1" };
  // À égalité, R1 garde l'image, quel que soit l'ordre d'écriture.
  for (const tout of [
    [...page, r1, types],
    [types, r1, ...page],
  ]) {
    assert.deepEqual(cote("R1", tout), []);
    assert.deepEqual(cote("R3", tout), ["image S2 (déjà utilisée en R1 HERO)"]);
  }
  // L'usage approuvé passe avant celui en attente.
  const attente = [...page, { ...r1, statut: "attente" }, types];
  assert.deepEqual(cote("R3", attente), []);
  assert.deepEqual(cote("R1", attente), [
    "image HERO (déjà utilisée en R3 S2)",
    "aucune image sur la page",
  ]);
  // Un usage refusé pour un autre motif ne réserve pas l'image.
  const floue = [...page, { ...r1, largeur: 100 }, types];
  assert.deepEqual(cote("R3", floue), []);
  assert.deepEqual(cote("R1", floue), [
    "image HERO (netteté, déjà utilisée en R3 S2)",
    "aucune image sur la page",
  ]);
});
test("remise : l'image d'origine gardée compte, une seule fois pour R1 et R3", () => {
  const enLigne = "https://x.example/plaquette.webp";
  const garder = (role, section) => ({
    ...a,
    original: undefined,
    fichier: undefined,
    role,
    section,
    choix: "garder",
    enLigne,
  });
  const r = rendre(avec(garder("R3", "S3")));
  assert.deepEqual(r.manques, []);
  assert.match(r.ligne, /S3 \(image d'origine gardée\)/);
  assert.deepEqual(
    rendre([...avec(garder("R3", "S3")), garder("R1", "HERO")]).manques,
    ["image S3 (déjà utilisée en R1 HERO)"],
  );
  assert.deepEqual(
    rendre(avec({ ...garder("R3", "S3"), enLigne: "" })).manques,
    ["image S3 (adresse de l'image en ligne)"],
  );
  assert.equal(review(7, [], [garder("R1", "HERO")])[0].decision, "garder");
  for (const [champs, attendu] of [
    [{ statut: "refuse" }, "image S3"],
    [{ motif: "" }, "image S3 (motif de la garder)"],
  ])
    assert.deepEqual(
      rendre(avec({ ...garder("R3", "S3"), ...champs })).manques,
      [attendu],
    );
});
test("remise : deux images refaites d'après la même photo comptent pour une seule", () => {
  const depart = "https://x.example/originaux/plaquette.jpg";
  const refaite = (role, section, n, x = {}) => ({
    ...photo("S3"),
    ...fabriquee,
    role,
    section,
    original: n.repeat(64),
    fichier: `${n}a`.repeat(32),
    photoDepart: depart,
    ...x,
  });
  const r3 = refaite("R3", "S3", "7");
  assert.deepEqual(rendre(avec(r3)).manques, []);
  // R1 et R3 refaites de la même photo, réglages d'adresse différents compris.
  for (const x of [{}, { photoDepart: `${depart}?width=1200` }])
    assert.deepEqual(
      rendre([...avec(r3), refaite("R1", "HERO", "8", x)]).manques,
      ["image S3 (déjà utilisée en R1 HERO)"],
    );
  // Photo gardée en R1, refaite en R3, et l'inverse.
  const garder = (role, section) => ({
    ...a,
    original: undefined,
    role,
    section,
    choix: "garder",
    enLigne: depart,
  });
  assert.deepEqual(rendre([...avec(r3), garder("R1", "HERO")]).manques, [
    "image S3 (déjà utilisée en R1 HERO)",
  ]);
  assert.deepEqual(
    rendre([...avec(garder("R3", "S3")), refaite("R1", "HERO", "8")]).manques,
    ["image S3 (déjà utilisée en R1 HERO)"],
  );
  // Photo posée telle quelle en R1, refaite en R3 ; adresse redimensionnée du stockage.
  const stock = (vue) => `https://x.example/storage/v1/${vue}/public/a/b.jpg`;
  const posee = {
    ...photo("HERO"),
    role: "R1",
    original: "8".repeat(64),
    fichier: "9".repeat(64),
    photoDepart: stock("object"),
  };
  assert.deepEqual(
    rendre([
      ...avec(refaite("R3", "S3", "7", { photoDepart: stock("render/image") })),
      posee,
    ]).manques,
    ["image S3 (déjà utilisée en R1 HERO)"],
  );
  // Adresse oubliée sur la photo posée : son fichier d'origine suffit à la reconnaître.
  assert.deepEqual(
    rendre([
      ...avec(r3),
      { ...posee, photoDepart: undefined, original: DEPART },
    ]).manques,
    ["image S3 (déjà utilisée en R1 HERO)"],
  );
  // Gardée en R1, refaite en R3 depuis un fichier local : l'original noté la fait reconnaître.
  const local = refaite("R3", "S3", "7", { photoDepart: "originaux/p.jpg" });
  assert.deepEqual(
    rendre([...avec(local), { ...garder("R1", "HERO"), original: DEPART }])
      .manques,
    ["image S3 (déjà utilisée en R1 HERO)"],
  );
  // Autre adresse servie, même photo de départ notée sur l'image gardée.
  const servie = {
    ...garder("R1", "HERO"),
    enLigne: "https://x.example/b.jpg",
  };
  assert.deepEqual(
    rendre([...avec(r3), { ...servie, photoDepart: depart }]).manques,
    ["image S3 (déjà utilisée en R1 HERO)"],
  );
  assert.deepEqual(rendre([...avec(r3), servie]).manques, []);
  // Deux descriptions sans photo de départ ne sont pas la même image.
  assert.deepEqual(
    rendre([
      ...avec(refaite("R3", "S3", "7", sansPhoto)),
      refaite("R1", "HERO", "8", sansPhoto),
    ]).manques,
    [],
  );
});
test("une image remplacée puis approuvée, avec sa planche, est réutilisable", () => {
  const d = {
    ...bloc,
    enLigne: "https://x.example/ancienne.webp",
    remplacement: "225 px pour 364 affichés",
    planche: "planche-1.png, regardée par Claude neuf",
  };
  assert.equal(review(7, [d], [d])[0].decision, "réutiliser");
});
test("remise : une image approuvée avant de noter celle d'avant est gardée et signalée", () => {
  const r = rendre(avec({ ...photo("S3"), enLigne: undefined }));
  assert.deepEqual(r.manques, []);
  assert.match(r.ligne, /S3 \(image d'avant à noter\)/);
});
test("remise : une image approuvée avant les tailles est gardée et signalée", () => {
  const sans = { ...photo("S3"), largeur: undefined, affichee: undefined };
  const r = rendre(avec(sans));
  assert.deepEqual(r.manques, []);
  assert.match(r.ligne, /S3 \(largeur à compléter\)/);
  assert.deepEqual(rendre(avec({ ...sans, statut: "attente" })).manques, [
    "image S3 (netteté)",
  ]);
  assert.deepEqual(rendre(avec({ ...photo("S3"), largeur: 100 })).manques, [
    "image S3 (netteté)",
  ]);
});
test("remise : chaque image d'un bloc est contrôlée, pas seulement la première", () => {
  const seconde = {
    ...photo("S4_REPOSE"),
    original: "7".repeat(64),
    fichier: "8".repeat(64),
  };
  assert.deepEqual(rendre([...page, seconde]).manques, []);
  for (const [champs, cause] of [
    [{ largeur: 100, affichee: 1440 }, "netteté"],
    [{ original: photo("HERO").original }, "déjà utilisée en R3 HERO"],
  ])
    assert.deepEqual(rendre([...page, { ...seconde, ...champs }]).manques, [
      `image S4_REPOSE n° 2 (${cause})`,
    ]);
  const retiree = { ...seconde, largeur: 100, affichee: 1440, stale: true };
  assert.deepEqual(rendre([...page, retiree]).manques, []);
});
test("remise : l'image de partage reprend une image de la page sans être comptée", () => {
  const og = { ...photo("HERO"), section: "OG", fichier: "9".repeat(64) };
  for (const role of ["R1", "R3"]) {
    const r = rendre([...page, { ...og, role }]);
    assert.deepEqual(r.manques, []);
    assert.doesNotMatch(r.ligne, /OG/);
  }
  // Hors du compte, mais pas hors du contrôle.
  for (const [champs, cause] of [
    [{ provenance: "catalogue" }, "catalogue"],
    [{ vehiculeVisible: true }, "véhicule"],
    [{ largeur: 10 }, "netteté"],
  ])
    assert.deepEqual(rendre([...page, { ...og, ...champs }]).manques, [
      `image OG (${cause})`,
    ]);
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
  for (const [champs, cause] of [
    [{ droits: "inconnus" }, "droits"],
    [{ fichier: photo("HERO").fichier }, "déjà utilisée en R3 HERO"],
  ])
    assert.deepEqual(rendre([...page, { ...bonne, ...champs }]).manques, [
      `image S6 (${cause})`,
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
test("une mention de droits réservés contredit la provenance libre", () => {
  for (const licence of ["Tous droits réservés", "All rights reserved"]) {
    const d = { ...photo("S3"), licence };
    assert.deepEqual(review(7, [], [d])[0].bloc, ["licence"]);
    assert.deepEqual(rendre(avec(d)).manques, ["image S3 (licence)"]);
  }
});
test("R3 refusé : libre en CC BY-SA", () => {
  const [r] = review(7, [], [{ ...photo("S2"), licence: "CC BY-SA 3.0" }]);
  assert.deepEqual(r.bloc, ["licence"]);
});

test("étude avant conception et remise, preuves par gamme, langue et vidéo distincte", () => {
  const etude = etudePour(page);
  for (const modifier of [
    (e) => e.pg_id++,
    (e) => (e.selection = ""),
    (e) => (e.arret = ""),
    (e) => (e.videos[1].niveau = "inaccessible"),
    (e) => (e.videos[1].niveau = "sous-titres seuls"),
    (e) => (e.videos[0].moment = ""),
    (e) => (e.videos[0].langue = "en"),
    (e) => (e.videos[0].date = "2031-02-02"),
    (e) => (e.videos[1].url = e.videos[0].url + "#t=8"),
    (e) => (e.videos[1].observation = ""),
  ]) {
    const copie = structuredClone(etude);
    modifier(copie);
    assert.ok(rendre(page, trois, { etude: copie }).manques.length);
  }
  assert.ok(rendre(page, trois, { etude: null }).manques.length);
  assert.deepEqual(rendre([], trois, { titre: true, etude: null }).manques, []);
});
for (const [url, partage] of [
  ["https://vimeo.com/123", "share=copy"],
  ["https://player.vimeo.com/video/123", "h=xyz"],
  ["https://www.tiktok.com/@a/video/1", "is_from_webapp=1&sender_device=pc"],
  ["https://www.dailymotion.com/video/x1", "playlist=z"],
  ["https://v.example/a", "fbclid=1&gclid=2&msclkid=3"],
]) {
  test("un lien de partage ne crée pas une deuxième vidéo " + url, () => {
    const etude = etudePour(page);
    etude.videos[0].url = url;
    etude.videos[1].url = url + "?" + partage;
    assert.ok(controlerEtude(7, etude).manque);
  });
}
test("les URL équivalentes ne doublent pas une vidéo et les identifiants distincts restent séparés", () => {
  const etude = etudePour(page);
  const [fr, en] = etude.videos;
  fr.url = "https://youtu.be/abcd";
  en.url = "https://www.youtube-nocookie.com/embed/abcd?start=12";
  assert.ok(controlerEtude(7, etude).manque);
  fr.url = "https://video.example/watch?id=123&lang=fr";
  en.url = "https://video.example/watch?lang=fr&id=123&t=15&utm_source=test";
  assert.ok(controlerEtude(7, etude).manque);
  en.url = "https://video.example/watch?id=456";
  for (const p of etude.plans) p.inspiration = fr.url;
  assert.deepEqual(rendre(page, trois, { etude }).manques, []);
  etude.plans[0].inspiration = "https://video.example/watch?id=789";
  assert.match(rendre(page, trois, { etude }).manques.join(), /inspiration/);
});
const referenceImage = {
  source: "https://photo.example/portee.jpg",
  niveau: "vue",
  date: "2026-12-30",
  observation: "Un profil montre les deux lèvres du joint",
};

test("une photo étudiée suffit au cadrage du bloc sans scène ni photo de départ", () => {
  const etude = etudePour(page);
  etude.images = [referenceImage];
  etude.plans[0].inspiration = referenceImage.source;
  etude.plans[0].typeInspiration = "image";
  assert.deepEqual(rendre(page, trois, { etude }).manques, []);
  for (const champs of [
    { niveau: "inaccessible" },
    { date: "2099-01-01" },
    { observation: "" },
    { capture: true },
    { source: "https://youtu.be/abcd" },
  ]) {
    const image = { ...referenceImage, ...champs };
    etude.images = [image];
    etude.plans[0].inspiration = image.source;
    assert.match(rendre(page, trois, { etude }).manques.join(), /HERO/);
  }
});
test("la référence observée ne remplace ni le type ni la preuve du visuel", () => {
  const etude = etudePour(page);
  const plan = etude.plans[0];
  for (const typeInspiration of ["image", "inconnu"]) {
    plan.typeInspiration = typeInspiration;
    assert.match(rendre(page, trois, { etude }).manques.join(), /HERO/);
  }
  plan.typeInspiration = "image";
  plan.inspiration = referenceImage.source;
  etude.images = [referenceImage];
  plan.visuel = referenceImage.source;
  assert.match(rendre(page, trois, { etude }).manques.join(), /HERO/);
});
test("le plan lie le passage et le visuel exact à une idée observée", () => {
  for (const champs of [
    { visuel: "périmé" },
    { role: "R1" },
    { section: "TYPES" },
    { passage: "" },
    { detail: "" },
    { idee: "" },
    { capture: true },
    { inspiration: "https://autre.example/" },
  ]) {
    const etude = etudePour(page);
    Object.assign(etude.plans[0], champs);
    assert.match(rendre(page, trois, { etude }).manques.join(), /HERO/);
  }
});
test("un crédit et un accord historique ne valident pas une capture pour une nouvelle remise", () => {
  const base = {
    ...photo("S3"),
    choix: "garder",
    enLigne: "https://exemple.org/photo.jpg",
    momentVideo: "00:15",
    auteur: "Chaîne",
    licence: "Creative Commons, réutilisation autorisée",
    licenceLe: "2026-12-31",
    accordCapture: "Marwane, 2026-12-31",
  };
  const capture = (champs, pg_id = 402) => {
    const inventaire = avec({ ...base, ...champs }).map((d) => ({
      ...d,
      pg_id,
    }));
    const etude = { ...etudePour(inventaire), pg_id };
    return /capture vidéo/.test(
      remise("R3", pg_id, inventaire, trois, {
        maintenant,
        etude,
      }).manques.join(),
    );
  };
  assert.equal(capture({}), true);
  assert.equal(capture({}, 2), true);
  // Hors des quatre pages : R3 filtre à huile, R3 cardan.
  assert.equal(capture({}, 7), true);
  assert.equal(capture({}, 13), true);
  const r1 = { ...base, role: "R1", pg_id: 7 };
  const motifs = (d) => JSON.stringify(review(d.pg_id, [d], [d])[0]);
  assert.match(motifs(r1), /capture/i);
  assert.match(motifs({ ...r1, pg_id: 402 }), /capture/i);
  assert.equal(capture({ momentVideo: undefined }), true);
  assert.match(motifs({ ...r1, pg_id: 13 }), /capture/i);
  for (const champs of [
    { accordCapture: undefined },
    { accordCapture: "Marwane, 2027-01-02" },
    { auteur: "" },
    { licence: "" },
    { licenceLe: undefined },
    { enLigne: "https://youtu.be/abcd" },
    { photoDepart: "https://youtu.be/abcd" },
    { photoDepart: "https://www.youtube-nocookie.com/embed/abcd" },
  ])
    assert.equal(capture(champs), true, JSON.stringify(champs));
});
test("aucune capture vidéo, même libre ou conservée", () => {
  for (const champs of [
    { momentVideo: "00:15" },
    { photoDepart: "https://youtu.be/abcd" },
    { photoDepart: "https://exemple.org/film.mp4" },
    {
      choix: "garder",
      enLigne: "https://exemple.org/photo.jpg",
      momentVideo: "00:15",
    },
  ]) {
    const d = { ...photo("S3"), ...champs };
    assert.match(rendre(avec(d)).manques.join(), /capture vidéo/);
    assert.equal(review(7, [d], [d])[0].decision, "revoir");
  }
});

test("dossier réel en ligne de commande, du relevé à la remise et aux images clés", (t) => {
  const dir = mkdtempSync(join(tmpdir(), "medias-"));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const cli = fileURLToPath(new URL("verifier-medias.mjs", import.meta.url));
  function verifier(code, ...args) {
    const r = spawnSync(process.execPath, [cli, ...args], { encoding: "utf8" });
    assert.equal(r.status, code, r.stderr + r.stdout);
    return r.stdout;
  }
  const e = etudePour(page);
  const enregistrer = () =>
    writeFileSync(
      join(dir, "08-medias.md"),
      "```json videos\n" + JSON.stringify(e) + "\n```\n",
    );
  writeFileSync(
    join(dir, "mesures.json"),
    JSON.stringify({
      pg_id: 7,
      google_fr: trois.map((x) => ({ ...x, lu_le: new Date().toISOString() })),
    }),
  );
  const inventaire = (lignes) =>
    writeFileSync(
      join(dir, "00-existant.md"),
      "```json medias\n" + JSON.stringify(lignes) + "\n```\n",
    );
  inventaire(page);
  verifier(1, "--etude", dir);
  verifier(1, "--etude-images", dir);
  verifier(1, "--remise", "R3", dir);
  verifier(0, "--remise", "R3", dir, "--titre");
  enregistrer();
  verifier(0, "--etude", dir);
  verifier(0, "--etude-images", dir);
  assert.match(verifier(0, "--remise", "R3", dir), /manque : rien/);
  verifier(1, "--avant-rendu", dir);
  e.presentation = "Planche montrée, journal du lot";
  e.imagesMontrees = true;
  const scene = {
    imageCle: "a".repeat(64),
    inspiration: e.videos[1].url,
    capture: false,
    vue: "Joint vu du dessus",
    duree: "5 s",
    texte: "Regarder le joint",
    preuve: "fiche du lot",
    droits: "verifies",
  };
  const depart = {
    photoDepart: fabriquee.photoDepart,
    empreinteDepart: DEPART,
    droitsDepart: "à nous",
  };
  for (const modification of [
    { capture: true },
    { droits: "inconnus" },
    { imageCle: "" },
    { inspiration: "" },
    { ...depart, photoDepart: "https://youtu.be/abcd" },
    { ...depart, momentVideo: "00:20" },
    { ...depart, photoDepart: [depart.photoDepart] },
    { ...depart, photoDepart: "https://www.dailymotion.com/video/x1" },
    { ...depart, photoDepart: "https://exemple.org/rack-images/x.jpg" },
    { ...depart, droitsDepart: "CC BY-SA 4.0" },
    { ...depart, droitsDepart: "CC BY 4.0" },
    { ...depart, empreinteDepart: "" },
    { empreinteDepart: DEPART },
    { ...depart, photoDepart: "aucune" },
  ]) {
    e.scenes = [{ ...scene, ...modification }];
    enregistrer();
    verifier(1, "--avant-rendu", dir);
  }
  e.scenes = [scene];
  enregistrer();
  verifier(0, "--avant-rendu", dir);
  e.plans[0].capture = true;
  enregistrer();
  verifier(1, "--avant-rendu", dir);
  const servie = gardee({ fichier: scene.imageCle });
  e.plans[0].visuel = servie.enLigne + "?width=320";
  inventaire([servie]);
  enregistrer();
  verifier(1, "--avant-rendu", dir);
  e.plans[0].visuel = page[0].fichier;
  e.plans[0].capture = false;
  enregistrer();
  for (const marque of [
    { capture: true, statut: "refuse" },
    { momentVideo: "00:25" },
    { disponible: false },
    { statut: "refuse" },
  ]) {
    inventaire([{ ...page[0], ...marque }]);
    verifier(1, "--avant-rendu", dir);
  }
  inventaire([]);
  verifier(0, "--avant-rendu", dir);
  for (const champs of [
    { photoDepart: "aucune" },
    depart,
    { ...depart, droitsDepart: "CC BY 4.0", creditDepart: "Atelier" },
  ]) {
    e.scenes = [{ ...scene, ...champs }];
    enregistrer();
    verifier(0, "--avant-rendu", dir);
  }
  for (const marque of [
    { capture: true },
    { statut: "refuse" },
    { disponible: false },
  ]) {
    for (const lien of [
      { original: DEPART },
      { choix: "garder", enLigne: depart.photoDepart + "?width=320" },
    ]) {
      inventaire([autreImage({ ...marque, ...lien })]);
      verifier(1, "--avant-rendu", dir);
    }
  }
  inventaire([
    autreImage({ ...fabriquee, fichier: "9".repeat(64), statut: "refuse" }),
  ]);
  verifier(0, "--avant-rendu", dir);
  e.scenes = [scene];
  enregistrer();
  rmSync(join(dir, "00-existant.md"));
  assert.match(verifier(1, "--avant-rendu", dir), /00-existant\.md/);
  inventaire(page);
  // Le film a son propre choix. Aucun besoin des visuels de la page pour le rendre.
  e.images = [referenceImage];
  e.scenes = [
    { ...scene, typeInspiration: "image", inspiration: referenceImage.source },
  ];
  enregistrer();
  verifier(0, "--avant-rendu", dir);
  verifier(0, "--remise", "R3", dir);
  // Sens inverse : photo pour la page et vidéo pour le film, sans autre lien.
  e.scenes = [scene];
  e.plans[0].inspiration = referenceImage.source;
  e.plans[0].typeInspiration = "image";
  enregistrer();
  verifier(0, "--remise", "R3", dir);
  verifier(0, "--avant-rendu", dir);
  e.scenes = [
    { ...scene, typeInspiration: "image", inspiration: referenceImage.source },
  ];
  e.plans = [];
  enregistrer();
  verifier(0, "--avant-rendu", dir);
  verifier(1, "--remise", "R3", dir);
  e.images = [];
  enregistrer();
  verifier(1, "--avant-rendu", dir);
  e.images = [referenceImage];
  const imagesSeules = { pg_id: e.pg_id, images: e.images };
  writeFileSync(
    join(dir, "08-medias.md"),
    "```json videos\n" + JSON.stringify(imagesSeules) + "\n```\n",
  );
  verifier(0, "--etude-images", dir);
  verifier(1, "--etude", dir);
  verifier(1, "--avant-rendu", dir);
  verifier(1, "--remise", "R3", dir);
  e.videos[0].url = "https://youtu.be/abcd";
  e.videos[1].url = "https://www.youtube.com/watch?v=abcd&t=30";
  enregistrer();
  verifier(1, "--etude", dir);
  e.images = [];
  e.videos.pop();
  delete e.selection;
  delete e.arret;
  enregistrer();
  verifier(0, "--etude-images", dir);
  verifier(1, "--etude", dir);
  verifier(1, "--avant-rendu", dir);
  e.videos[0].moment = "";
  enregistrer();
  verifier(1, "--etude-images", dir);
  writeFileSync(
    join(dir, "08-medias.md"),
    "```json videos\n{}\n```\n".repeat(2),
  );
  verifier(1, "--etude", dir);
});

test("une capture inconnue, remplacée ou refusée reste exclue", () => {
  const d = {
    ...photo("S3"),
    pg_id: 402,
    choix: "garder",
    enLigne: "https://exemple.org/nouvelle.jpg",
    momentVideo: "00:15",
    capture: true,
    auteur: "Chaîne",
    licence: "Creative Commons",
    licenceLe: "2026-12-31",
    accordCapture: "Marwane, 2026-12-31",
  };
  const autre = {
    ...d,
    enLigne: "https://exemple.org/historique.jpg",
    original: "8".repeat(64),
    fichier: "9".repeat(64),
    actif: "autre",
  };
  for (const avant of [[], [autre], [{ ...d, statut: "refuse" }]]) {
    assert.equal(review(402, avant, [d])[0].decision, "revoir");
  }
  const inventaire = avec(d).map((x) => ({ ...x, pg_id: 402 }));
  const etude = { ...etudePour(inventaire), pg_id: 402 };
  etude.plans[2].capture = true;
  const r = remise("R3", 402, inventaire, trois, { maintenant, etude });
  assert.match(r.manques.join(), /capture vidéo/);
});

test("effacer le minutage ne permet pas de reprendre une capture connue", () => {
  const d = {
    ...photo("S3"),
    choix: "garder",
    enLigne: "https://exemple.org/visuel.jpg",
  };
  const ancienne = { ...d, momentVideo: "00:15" };
  const modifiee = {
    ...d,
    original: undefined,
    fichier: undefined,
    enLigne: d.enLigne + "?width=900",
  };
  for (const avant of [ancienne, { ...ancienne, statut: "refuse" }]) {
    assert.equal(review(7, [avant], [modifiee])[0].motif, "capture vidéo");
    if (avant.statut === "refuse")
      assert.match(
        rendre([...avec(modifiee), avant]).manques.join(),
        /capture vidéo/,
      );
  }
  assert.equal(
    review(
      7,
      [ancienne],
      [{ ...d, enLigne: "https://exemple.org/autre.jpg" }],
    )[0].motif,
    "capture vidéo",
  );
  const archive = { ...ancienne, choix: "image", disponible: false };
  assert.match(rendre([...avec(d), archive]).manques.join(), /capture vidéo/);
  const neuve = {
    ...photo("S3"),
    enLigne: d.enLigne,
    original: "8".repeat(64),
    fichier: "9".repeat(64),
    actif: "nouvelle",
    remplacement: "création originale",
    planche: "comparaison vérifiée",
  };
  assert.notEqual(review(7, [ancienne], [neuve])[0].motif, "capture vidéo");
  assert.deepEqual(rendre([...avec(neuve), archive]).manques, []);
});
test("garder ne rétablit pas un original refusé, même sans minutage", () => {
  const d = {
    ...photo("S3"),
    choix: "garder",
    enLigne: "https://exemple.org/visuel.jpg",
  };
  const refus = { ...d, statut: "refuse" };
  assert.equal(review(7, [refus], [d])[0].motif, "original refusé");
  assert.match(rendre([...avec(d), refus]).manques.join(), /original refusé/);
});

test("revue par entrée standard, inventaire absent, mal délimité ou en double", (t) => {
  const dir = mkdtempSync(join(tmpdir(), "medias-"));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const cli = fileURLToPath(new URL("verifier-medias.mjs", import.meta.url));
  writeFileSync(join(dir, "mesures.json"), JSON.stringify({ pg_id: 7 }));
  const lancer = (doc) => {
    writeFileSync(join(dir, "00-existant.md"), doc);
    return spawnSync(process.execPath, [cli, dir], {
      encoding: "utf8",
      input: JSON.stringify([a]),
    });
  };
  const vide = lancer("Aucun média existant\n");
  assert.equal(vide.status, 0, vide.stderr);
  assert.deepEqual(JSON.parse(vide.stdout), review(7, [], [a]));
  writeFileSync(join(dir, "08-medias.md"), "Plans à écrire\n");
  const sansPlans = lancer("Aucun média existant\n");
  assert.equal(sansPlans.status, 0);
  assert.match(sansPlans.stderr, /Plans non lus/);
  const debut = "```json medias\n[]\n";
  const bloc = debut + "```\n";
  for (const [doc, erreur] of [
    [debut, /Inventaire mal délimité/],
    [bloc + bloc, /Plusieurs inventaires/],
  ]) {
    const refus = lancer(doc);
    assert.equal(refus.status, 1);
    assert.match(refus.stderr, erreur);
    assert.equal(refus.stdout, "");
  }
});

test("chaque image gardée est contrôlée, dans tous les blocs et à côté d'une autre", () => {
  const garder = (section, champs = {}) => ({
    ...photo("S3"),
    section,
    choix: "garder",
    enLigne: "https://exemple.org/servie.jpg",
    actif: "servie",
    original: "8".repeat(64),
    fichier: "9".repeat(64),
    ...champs,
  });
  const pleine = avec(seul("S3"));
  const manques = (...ajouts) =>
    rendre([...pleine, ...ajouts]).manques.join(" ; ");
  assert.equal(manques(), "");
  for (const bloc of ["S6", "S7", "OG", "S4_REPOSE", "S2_DIAG"]) {
    const d = garder(bloc);
    assert.equal(manques(d), "", bloc);
    for (const [ajouts, motif] of [
      [[d, { ...d, statut: "refuse" }], "original refusé"],
      [[{ ...d, capture: true }], "capture vidéo"],
      [[{ ...d, disponible: false }], "image retirée"],
      [[{ ...d, motif: "" }], "motif de la garder"],
      [[{ ...d, enLigne: "aucune" }], "adresse de l'image en ligne"],
    ])
      assert.equal(manques(...ajouts), `image ${bloc} (${motif})`);
  }
  assert.equal(
    manques(
      garder("S6", { disponible: false }),
      garder("S6", {
        enLigne: "https://exemple.org/b.jpg",
        original: "7".repeat(64),
        fichier: "6".repeat(64),
      }),
    ),
    "image S6 gardée n° 1 (image retirée)",
  );
  assert.match(
    rendre([...pleine, garder("S6", { stale: true })]).ligne,
    /S6 \(image d'origine gardée, à réexaminer\)/,
  );
  const og = rendre([...pleine, garder("OG", { stale: true })]).ligne;
  assert.match(
    og,
    /image de partage : OG \(image d'origine gardée, à réexaminer\)/,
  );
  assert.equal(og.match(/OG/g).length, 1);
});

test("un refus suit l'adresse de l'image gardée, pas celle qu'une nouvelle remplace", () => {
  const d = {
    ...photo("S3"),
    choix: "garder",
    enLigne: "https://exemple.org/servie.jpg",
  };
  const refus = { ...d, statut: "refuse" };
  const sans = ({ original, ...reste }) => reste;
  const revue = (avant, apres) => review(7, [avant], [apres])[0];
  for (const [avant, apres] of [
    [refus, sans(d)],
    [sans(refus), d],
    [
      refus,
      {
        ...d,
        original: "8".repeat(64),
        fichier: "9".repeat(64),
        actif: "autre",
      },
    ],
    [refus, { ...sans(d), enLigne: d.enLigne + "?width=900" }],
  ]) {
    assert.equal(revue(avant, apres).motif, "original refusé");
    assert.match(
      rendre([...avec(apres), avant]).manques.join(),
      /original refusé/,
    );
  }
  // Une proposition refusée ne condamne pas l'image en ligne qu'elle devait remplacer.
  const proposee = { ...photo("S3"), enLigne: d.enLigne, statut: "refuse" };
  const servie = {
    ...d,
    original: "8".repeat(64),
    fichier: "9".repeat(64),
    actif: "servie",
  };
  assert.equal(revue(proposee, servie).decision, "garder");
  assert.deepEqual(rendre([...avec(servie), proposee]).manques, []);
  // Une image retirée ne revient pas, et une image neuve peut la remplacer.
  const retiree = { ...servie, disponible: false };
  assert.equal(revue(servie, retiree).motif, "image retirée");
  assert.deepEqual(
    rendre([...avec(photo("S3")), { ...servie, statut: "refuse" }]).manques,
    [],
  );
});

const gardee = (champs = {}) => ({
  ...photo("S3"),
  choix: "garder",
  enLigne: "https://exemple.org/servie.jpg",
  actif: "servie",
  original: "8".repeat(64),
  fichier: "9".repeat(64),
  ...champs,
});
const autreImage = (champs = {}) => ({
  ...photo("S3"),
  role: "R1",
  section: "TYPES",
  actif: undefined,
  original: undefined,
  fichier: undefined,
  ...champs,
});

for (const role of ["R1", "R3"]) {
  test(role + " : « aucune » ne masque pas l’empreinte d’une capture", () => {
    const d = {
      ...photo("S3"),
      ...fabriquee,
      ...sansPhoto,
      role,
      empreinteDepart: DEPART,
    };
    const capture = autreImage({
      role: role === "R1" ? "R3" : "R1",
      fichier: DEPART,
      capture: true,
      disponible: false,
    });
    assert.equal(review(7, [capture], [d])[0].motif, "capture vidéo");
    assert.equal(review(7, [capture, d], [d])[0].motif, "capture vidéo");
    if (role === "R3") {
      assert.match(rendre(avec(d)).manques.join(), /photo de départ/);
      assert.match(
        rendre([...avec(d), capture]).manques.join(),
        /capture vidéo/,
      );
    }
  });
}

test("un refus ou un retrait suit les octets, source et fichier croisés", () => {
  const d = gardee();
  for (const [marque, motif] of [
    [{ statut: "refuse" }, "original refusé"],
    [{ disponible: false }, "image retirée"],
  ]) {
    for (const octets of [
      { original: d.original },
      { fichier: d.fichier },
      { original: d.fichier },
      { fichier: d.original },
    ]) {
      const avant = autreImage({ ...octets, ...marque });
      for (const servie of [d, { ...d, disponible: undefined }]) {
        const r = review(7, [avant], [servie])[0];
        assert.deepEqual([r.decision, r.motif], ["revoir", motif]);
        assert.deepEqual(rendre([...avec(servie), avant]).manques, [
          `image S3 (${motif})`,
        ]);
      }
    }
    // Deux empreintes absentes ou invalides ne se rapprochent pas.
    for (const octets of [{}, { original: "à relever" }]) {
      const sans = { ...d, original: undefined, ...octets, fichier: undefined };
      const avant = autreImage({ ...octets, ...marque });
      assert.equal(review(7, [avant], [sans])[0].decision, "garder");
      assert.deepEqual(rendre([...avec(sans), avant]).manques, []);
    }
  }
  // Même règle pour une image proposée ; une remplaçante distincte reste possible.
  const retrait = {
    ...photo("S3"),
    role: "R1",
    section: "TYPES",
    disponible: false,
  };
  assert.equal(review(7, [retrait], [photo("S3")])[0].motif, "image retirée");
  assert.match(
    rendre([...avec(photo("S3")), retrait]).manques.join(),
    /image S3 \(image retirée\)/,
  );
  assert.equal(
    review(7, [{ ...d, disponible: false }], [d])[0].motif,
    "image retirée",
  );
  assert.deepEqual(
    rendre([...avec(photo("S3")), { ...d, statut: "refuse" }]).manques,
    [],
  );
});

test("une capture déclarée dans une scène bloque la même image de page", () => {
  const d = photo("S3");
  const etude = etudePour(avec(d));
  etude.scenes = [{ imageCle: d.fichier, capture: true }];
  assert.equal(review(7, [d], [d], etude)[0].motif, "capture vidéo");
  assert.deepEqual(rendre(avec(d), trois, { etude }).manques, [
    "image S3 (capture vidéo)",
  ]);
  etude.scenes = [
    {
      imageCle: "9".repeat(64),
      photoDepart: "prise.jpg",
      empreinteDepart: d.fichier,
      capture: true,
    },
  ];
  assert.equal(review(7, [d], [d], etude)[0].motif, "capture vidéo");
});

for (const [marque, motif] of [
  [{ statut: "refuse" }, "original refusé"],
  [{ disponible: false }, "image retirée"],
]) {
  test(
    "une photo de départ signalée en R1 bloque aussi la remise R3 et la réutilisation — " +
      motif,
    () => {
      const d = { ...photo("S3"), ...fabriquee };
      for (const lien of [
        { original: DEPART },
        { fichier: DEPART },
        { choix: "garder", enLigne: fabriquee.photoDepart + "?width=320" },
        { photoDepart: fabriquee.photoDepart },
      ]) {
        const avant = autreImage({ ...lien, ...marque });
        assert.equal(review(7, [avant, d], [d])[0].motif, motif);
        assert.match(
          rendre([...avec(d), avant]).manques.join(),
          new RegExp(motif),
        );
      }
      const avant = autreImage({
        ...fabriquee,
        original: "7".repeat(64),
        fichier: "8".repeat(64),
        ...marque,
      });
      const reprise = gardee({
        original: DEPART,
        enLigne: fabriquee.photoDepart,
      });
      assert.equal(review(7, [avant], [reprise])[0].decision, "garder");
      for (const candidat of [
        reprise,
        {
          ...photo("S3"),
          original: DEPART,
          photoDepart: fabriquee.photoDepart,
        },
        d,
      ]) {
        assert.deepEqual(rendre([...avec(candidat), avant]).manques, []);
      }
      assert.equal(review(7, [avant, d], [d])[0].decision, "réutiliser");
      const derive = {
        ...d,
        empreinteDepart: avant.fichier,
        photoDepart: "autre.jpg",
      };
      assert.equal(review(7, [avant], [derive])[0].motif, motif);
      const suivant = {
        ...d,
        original: "b1".repeat(32),
        fichier: "b2".repeat(32),
        actif: "autre",
        empreinteDepart: derive.fichier,
        photoDepart: "suite.jpg",
      };
      for (const lot of [
        [derive, avant],
        [avant, derive],
      ]) {
        assert.equal(review(7, lot, [suivant])[0].motif, motif);
      }
      const nouvelle = {
        ...d,
        ...sansPhoto,
        enLigne: fabriquee.photoDepart,
        remplacement: "Détail du joint invisible",
        planche: "Avant et après relus",
      };
      assert.deepEqual(rendre([...avec(nouvelle), avant]).manques, []);
    },
  );
}

test("une capture déclarée dans le plan seul bloque, partage et plans contraires compris", () => {
  for (const section of ["S3", "S6", "OG"]) {
    const d = gardee({ section });
    const inventaire = [...avec(section === "S3" ? d : seul("S3"))];
    if (section !== "S3") inventaire.push(d);
    const etude = etudePour(inventaire);
    assert.deepEqual(rendre(inventaire, trois, { etude }).manques, []);
    for (const visuel of [d.enLigne, d.enLigne + "?width=900", d.fichier]) {
      const plan = { ...etude.plans[0], section, visuel, capture: true };
      const avecPlan = { ...etude, plans: [...etude.plans, plan] };
      assert.deepEqual(rendre(inventaire, trois, { etude: avecPlan }).manques, [
        `image ${section} (capture vidéo)`,
      ]);
      assert.equal(review(7, [], [d], avecPlan)[0].motif, "capture vidéo");
    }
  }
});

test("des droits non établis bloquent la remise sans retirer la photo servie", () => {
  for (const champs of [
    { droits: "inconnus" },
    { droits: undefined },
    { auteur: "non renseigné" },
    { auteur: "?" },
    { auteur: "Auteur inconnu" },
    { licence: "à vérifier" },
    { licence: "à confirmer" },
    { licence: "Aucune" },
    { licence: "n/a" },
    { auteur: "version inconnue" },
    { auteur: "Creative Commons, version non précisée" },
    { licence: "version inconnue" },
    { licence: "Version non précisée" },
    { licence: "Licence libre, version inconnue" },
    { licence: "Tous droits réservés" },
    { auteur: undefined },
    { licence: undefined },
    { auteur: undefined, licence: undefined },
    { licence: "CC BY-SA 4.0" },
    // Une licence écrite vaut photo libre, même sans provenance.
    { provenance: undefined, auteur: undefined },
  ]) {
    const d = gardee(champs);
    const cas = JSON.stringify(champs);
    const nouvelle = review(7, [], [d])[0];
    assert.deepEqual(
      [nouvelle.decision, nouvelle.motif],
      ["revoir", "droits à vérifier"],
      cas,
    );
    const constat = review(7, [d], [{ ...d }])[0];
    assert.deepEqual(
      [constat.decision, constat.motif],
      ["garder", "droits à vérifier"],
      cas,
    );
    assert.deepEqual(rendre(avec(d)).manques, ["image S3 (droits à vérifier)"]);
    assert.deepEqual(
      rendre([...avec(seul("S3")), { ...d, section: "OG" }]).manques,
      ["image OG (droits à vérifier)"],
    );
  }
  for (const champs of [
    // Image de Marwane : ni provenance libre, ni licence.
    { provenance: undefined, auteur: undefined, licence: undefined },
    { provenance: "prise", auteur: "Marwane", licence: undefined },
    { licence: "Creative Commons, version non précisée" },
    { auteur: "Ada Verifier", licence: "CC0" },
  ]) {
    assert.equal(review(7, [], [gardee(champs)])[0].decision, "garder");
    assert.deepEqual(rendre(avec(gardee(champs))).manques, []);
  }
  for (const champs of [
    { auteur: "à vérifier" },
    { licence: "non renseignée" },
    { auteur: "version inconnue" },
    { licence: "version inconnue" },
  ])
    assert.match(
      rendre(avec({ ...photo("S3"), ...champs })).manques.join(),
      /image S3 \(licence\)/,
    );
  // Crédit de la photo de départ sous CC BY : un auteur, pas une réserve de version.
  for (const [creditDepart, attendu] of [
    ["version inconnue", true],
    ["version non précisée", true],
    ["Photographe XYZ", false],
  ]) {
    const d = {
      ...photo("S3"),
      ...fabriquee,
      droitsDepart: "CC BY 4.0",
      creditDepart,
    };
    const { manques } = rendre(avec(d));
    assert.equal(/photo de départ/.test(manques.join()), attendu, creditDepart);
  }
  // Déplacer une photo sans crédit est un usage nouveau.
  const d = gardee({ auteur: undefined });
  const ailleurs = review(7, [d], [{ ...d, section: "S6" }])[0];
  assert.equal(ailleurs.decision, "revoir");
});
