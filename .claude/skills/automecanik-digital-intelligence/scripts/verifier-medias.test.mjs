import test from "node:test";
import assert from "node:assert/strict";
import { review } from "./verifier-medias.mjs";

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
    const d = { ...a, pg_id };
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
