import { describe, expect, it } from "vitest";

import {
  getDefaultCompatErrors,
  getDefaultSafeTableRows,
  inferFamilyKey,
} from "~/utils/r1-family-defaults";

const conseils = (nom: string, famille: string) =>
  getDefaultCompatErrors(nom, inferFamilyKey(nom, famille));

describe("« Erreurs à éviter » : conseils par défaut d'une page gamme", () => {
  it.each([
    ["filtre d'habitacle", "Filtres"],
    ["filtre de boîte auto", "Filtres"],
    ["mâchoires de frein", "Freinage"],
    ["cylindre de roue", "Freinage"],
    ["rotule de direction", ""],
    ["bougie d'allumage", "Préchauffage et allumage"],
    ["serrure de capot-moteur", ""],
    ["filtre à air", "Filtres"],
    ["pièce inconnue", "Moteur"],
  ])("%s : trois conseils, sans conseil de famille", (nom, famille) => {
    expect(conseils(nom, famille)).toEqual([
      "Confondre deux motorisations proches (vérifiez la motorisation exacte)",
      `Se fier uniquement au modèle sans vérifier le type exact de ${nom}`,
      "Commander sans comparer la référence OE du constructeur",
    ]);
  });

  it.each([
    ["Disque de frein", "Freinage", "épaisseur minimale"],
    ["Étrier de frein", "Freinage", "épaisseur minimale"],
    ["Plaquette de frein", "Freinage", "épaisseur minimale"],
    ["Kit d'embrayage", "Embrayage", "volant moteur"],
    ["Compresseur de climatisation", "Climatisation", "réfrigérant"],
    ["Démarreur", "Système électrique", "ampérage"],
    ["Amortisseur", "Amortisseur et suspension", "sport et confort"],
    ["Turbo", "", "code moteur"],
    ["Témoin d'usure", "Freinage", "épaisseur minimale"],
    ["Guide d'embrayage", "", "volant moteur"],
  ])("%s : garde son conseil en deuxième position", (nom, famille, extrait) => {
    const liste = conseils(nom, famille);
    expect(liste).toHaveLength(4);
    expect(liste[1]).toContain(extrait);
  });

  it("le tableau de repli garde ses lignes de famille", () => {
    const lignes = getDefaultSafeTableRows(
      inferFamilyKey("Rotule de direction"),
    );
    expect(lignes).toHaveLength(4);
    expect(lignes[3].element).toBe("Version sport ou confort");
  });
});
